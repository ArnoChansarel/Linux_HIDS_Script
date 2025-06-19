#!/bin/bash
#
# # 🛡️ Network HIDS Component (`monitor_network.sh`)
#
# This script is a core component of the **Bash-based Host Intrusion Detection System (HIDS) toolkit**.
# Its primary role is to **monitor, detect, and report suspicious network activity directly on a Linux system
# (the host it's run on).**
#
# ### Key Functions:
# - **Local Network State:** Identifies all listening ports and active network connections.
# - **Threat Detection:** Flags unusual high-numbered open ports (potential backdoors) and detects network scanning
#   attempts (via SYN packet analysis).
# - **Reporting:** Compiles all findings into a human-readable, timestamped Markdown report
#   (`network_report.md`) for quick review and investigation.
#
# This script leverages native Linux tools like `ss`, `netstat`, and `tcpdump` to provide host-centric network visibility.
#
# ---
#
# ### Dependencies
#
# To ensure full functionality, this script relies on several standard Linux utilities.
# While most are commonly pre-installed, you might need to install the following:
#
# * `tcpdump`
# * `netstat` (part of `net-tools`)
# * `ss` (part of `iproute2`)
# * `timeout` (part of `coreutils`)
#
# On Debian/Ubuntu-based systems (like Kali), you can install them using:
# ```bash
# sudo apt update && sudo apt install net-tools iproute2 tcpdump coreutils
# ```

# --- Configuration ---
# Define the output report file name
report="$(dirname "$0")/network_report.md" # Keeping 'report' as requested

# Define the log file for cron job output
CRON_LOG_FILE="/var/log/network_monitor_cron.log"

# Define the cron schedule for demo purposes (every 10 seconds).
# NOTE: This is extremely frequent for continuous monitoring in a production
# environment and can cause high resource usage and overlapping tcpdump instances.
# For typical monitoring, consider "*/5 * * * *" (every 5 minutes) or less frequent.
# The 'printf' trick ensures execution at 0, 10, 20, 30, 40, 50 seconds past the minute.
CRON_SCHEDULE="* * * * * $(printf 'sleep %s; ' $(seq 0 10 50))"

# The command that will be added to crontab.
# Uses readlink -f "$0" to get the absolute path of the script itself.
# Output is appended to a log file to prevent email spam from cron.
CRON_COMMAND="${CRON_SCHEDULE} $(readlink -f "$0") >> ${CRON_LOG_FILE} 2>&1"
CRON_COMMENT="# Network Monitor HIDS Job" # A unique comment to identify your cron job

# --- CRON JOB INSTALLATION / UNINSTALLATION ---
# This section handles setting up or removing the script as a recurring cron job.
# It requires the script to be run with sudo for crontab modification.

# Function to install the cron job
install_cron_job() {
    echo "Attempting to install cron job for continuous monitoring..."
    # Check if the cron job already exists for this script's command
    # We cut the beginning of CRON_COMMAND to only match the actual script execution part,
    # as the 'sleep' schedule might make the full string too dynamic for a simple grep.
    local script_part=$(echo "${CRON_COMMAND}" | cut -d' ' -f6-)
    if sudo crontab -l 2>/dev/null | grep -Fq "${script_part}"; then
        echo "Cron job for Network Monitor already exists. No action needed."
    else
        # Add the cron job entry to root's crontab
        (sudo crontab -l 2>/dev/null; echo "${CRON_COMMAND} ${CRON_COMMENT}") | sudo crontab -
        if [ $? -eq 0 ]; then
            echo "Cron job for Network Monitor installed successfully. It will run every 10 seconds for demo."
            echo "Output will be logged to ${CRON_LOG_FILE}"
        else
            echo "Failed to install cron job."
        fi
    fi
    exit 0 # Exit after cron operation
}

# Function to uninstall the cron job
uninstall_cron_job() {
    echo "Attempting to uninstall cron job for Network Monitor..."
    local script_part=$(echo "${CRON_COMMAND}" | cut -d' ' -f6-)
    if sudo crontab -l 2>/dev/null | grep -Fq "${script_part}"; then
        # Remove the specific cron job entry using grep -vF
        sudo crontab -l | grep -vF "${script_part}" | sudo crontab -
        if [ $? -eq 0 ]; then
            echo "Cron job for Network Monitor uninstalled successfully."
        else
            echo "Failed to uninstall cron job."
        fi
    else
        echo "Cron job for Network Monitor not found. No action needed."
    fi
    exit 0 # Exit after cron operation
}

# Check command-line arguments for cron management
if [[ "$1" == "--install-cron" ]]; then
    install_cron_job
elif [[ "$1" == "--uninstall-cron" ]]; then
    uninstall_cron_job
fi

# --- Main Monitoring Logic ---

# Start fresh report with title and timestamp (Redirection to overwrite each time monitor_network.sh is executed)
echo "# 🛡️ Network Monitoring Report" > "$report"
echo "" >> "$report" # Add blank line after title
echo "Generated on: $(date)" >> "$report"
echo "" >> "$report"
echo "---" >> "$report"
echo "" >> "$report"

# Function to safely execute commands and append to report
# This function is now correctly used for all report sections below.
run_and_report() {
    local section_title="$1"
    local command_to_run="$2"
    local no_data_message="${3:-No data found.}"

    echo "## ${section_title}" >> "$report"
    echo '```bash' >> "$report" # Start code block

    local output=""
    local cmd_status=0

    # Extract the base command name (e.g., 'netstat' from 'netstat -tulnp')
    local base_cmd_name=$(echo "$command_to_run" | awk '{print $1}')

    if command -v "${base_cmd_name}" &>/dev/null; then
        # Execute the command, capturing its stdout and stderr (for potential errors/warnings)
        # We use a temporary file to capture output and then decide what to print.
        # This is more robust than direct redirection when checking for "no data".
        output=$(sudo bash -c "${command_to_run}" 2>&1)
        cmd_status=$?

        if [ -z "$output" ] && [ "$cmd_status" -eq 0 ]; then
            # If command ran successfully but produced no output
            echo "${no_data_message}" >> "$report"
        elif [ "$cmd_status" -ne 0 ]; then
            # If command returned an error
            echo "Error running command: \`${command_to_run}\`" >> "$report"
            echo "Output/Error: ${output}" >> "$report"
            echo "Please ensure all necessary utilities are installed and permissions are correct." >> "$report"
        else
            # Command ran successfully and produced output
            echo "${output}" >> "$report"
        fi
    else
        echo "Utility missing: \`${base_cmd_name}\`. Please install it to enable this check." >> "$report"
    fi

    echo '```' >> "$report" # End code block
    echo "" >> "$report" # Blank line after section
}


# --- Section 1: Listening Ports and Services ---
# Explanation of netstat -tulnp flags:
# -t : Show TCP (Transmission Control Protocol) connections.
# -u : Show UDP (User Datagram Protocol) connections.
# -l : Display only listening sockets (open ports waiting for connections).
# -n : Show numeric IP addresses and port numbers (no name resolution for speed/clarity).
# -p : Show the PID (Process ID) and program name owning each socket (crucial for identifying services/malware).
run_and_report \
    "🔒 Listening Ports and Services" \
    "netstat -tulnp" \
    "No listening ports detected."

# --- Section 2: Active Network Connections ---
# Explanation of ss -tunap flags:
# -t : Show TCP connections.
# -u : Show UDP connections.
# -n : Show numeric IP addresses and port numbers.
# -a : Display all sockets (listening AND established/connected).
# -p : Show the PID and program name.
#
# Key difference from -tulnp: '-a' shows ALL connections (active & listening), not just listening ones ('-l').
run_and_report \
    "🔗 Active Network Connections" \
    "ss -tunap" \
    "No active network connections found."

# --- Section 3: Suspicious Open Ports (>1024) ---
# Filter: Uses netstat -tulnp output, then 'awk' to pick specific lines.
# This uses netstat for its consistent output format (columns stay in predictable places),
# making awk parsing simpler and more reliable for this specific filter compared to ss.
# awk logic: Looks at the "Local Address:Port" column (the 4th one).
#   It only keeps lines where the port number is 1000 or higher.
#   (e.g., 1025, 8080, 4444) because these are often used by custom apps or can be suspicious.
run_and_report \
    "🚩 Suspicious Open Ports (>1024)" \
    "netstat -tulnp | awk '\$4 ~ /:[1-9][0-9]{3,}/'" \
    "No suspicious high-numbered open ports detected."

# --- Section 4: Quick SYN Packet Check (tcpdump) ---
# Purpose: To detect if someone is scanning your system's ports, looking for weaknesses.
# `timeout 10`: Makes sure the scan stops quickly (after 10 seconds).
# `tcpdump -l -nn -c 20 'tcp[tcpflags] & tcp-syn != 0'`:
#   - It's like a network camera:
#   - `-l`: Sends captured info instantly.
#   - `-nn`: Shows only raw numbers (IPs, ports) for clarity.
#   - `-c 20`: Stops after seeing 20 packets.
#   - The rest: Focuses on "SYN" packets, which are like initial "hello, are you open?" messages from scanners.
# `2>&1`: Merges any extra messages (like errors) from tcpdump into the main output.
# `| grep -E 'Flags \[S\]'`: Filters for lines that specifically show a SYN packet.
# `| awk ... | cut ...`: Extracts just the IP address of who sent the SYN packet.
# `| sort | uniq -c | sort -nr`: Counts how many SYNs came from each unique IP, showing the most active scanners first.
run_and_report \
    "⚠️ Quick SYN Packet Check (tcpdump)" \
    "timeout 10 tcpdump -l -nn -c 20 'tcp[tcpflags] & tcp-syn != 0' 2>&1 | grep -E 'Flags \[S\]' | awk '{print \$3}' | cut -d. -f1-4 | sort | uniq -c | sort -nr" \
    "No significant SYN packet activity detected (likely no active port scanning)."


# --- Summary and Recommendations ---
echo "## ✅ Summary and Recommendations" >> "$report"
echo "" >> "$report" # Add blank line before first recommendation
echo "- Review listening ports for unknown or unexpected services." >> "$report"
echo "- High numbered ports (>1024) might be unusual and worth investigating." >> "$report"
echo "- Frequent SYN packets from same IP may indicate scanning or attack attempts." >> "$report"
echo "- Keep tcpdump and packet capturing commands optional due to permissions and runtime." >> "$report"
echo "" >> "$report"
echo "Report generated. Review and investigate as needed." >> "$report"

# Finished message for console
echo "✅ Network scan complete."
echo "Report saved as: $report"