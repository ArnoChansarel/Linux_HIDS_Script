#!/bin/bash
#
# # 🛡️ Network HIDS Component
#
# This script is a core component of the **Bash-based Host Intrusion Detection System (HIDS) toolkit**.
# Its primary role is to **monitor, detect, and report suspicious network activity directly on a Linux system
# (the host it's run on).**
#
# ### Key Functions:
# - **Local Network State:** Identifies all listening ports and active network connections.
# - **Threat Detection:** Flags unusual high-numbered open ports (potential backdoors) and detects network scanning
#   attempts (via SYN packet analysis).
# - **Reporting:** Compiles all findings into a human-readable, timestamped Markdown report
#   (`network_report.md`) for quick review and investigation.
# - **Email Notification:** Sends a basic email alert if any changes are detected in the network report
#   compared to the previous run.
#
# This script leverages native Linux tools like `ss`, `netstat`, and `tcpdump` to provide host-centric network visibility.
#
# ---
#
# ### Dependencies
#
# To ensure full functionality, this script relies on several standard Linux utilities.
# You will need to install the following:
#
# * `tcpdump`
# * `netstat` (part of `net-tools`)
# * `ss` (part of `iproute2`)
# * `timeout` (part of `coreutils`)
# * `mailutils` (provides the `mail` command for sending emails)
# * A configured Mail Transfer Agent (MTA) like Postfix or Sendmail to actually send the email to external addresses.
#   You will need to set this up on your system for email alerts to work.
#
# On Debian/Ubuntu-based systems (like Kali), you can install the necessary tools using:
# ```bash
# sudo apt update && sudo apt install net-tools iproute2 tcpdump coreutils mailutils
# ```
# For MTA configuration (e.g., Postfix to send via Gmail), search for "Kali Linux configure Postfix to send external email"
# or similar, as this setup varies by system and email provider.

# --- Configuration ---
# Define the output report file name.
# This uses an absolute path to ensure the report is always saved
# in the SAME directory as the script itself, regardless of where cron executes it from.
report="$(dirname "$0")/network_report.md"

# Define the file to store the hash of the previous report.
# This file needs to be in a location writable by the user running the cron job (usually root).
# Using the same directory as the script is convenient if root runs it.
PREVIOUS_REPORT_HASH_FILE="$(dirname "$0")/network_report_hash.txt"

# Define the log file for cron job output from monitor_network.sh
CRON_LOG_FILE="/var/log/network_monitor.log"

# Define the email address to send alerts to.
RECIPIENT_EMAIL="jay.h.park.naf@gmail.com"

# Define the cron schedule entries for demo purposes (to achieve every 10 seconds).
CRON_SCHEDULE_ENTRIES=(
    "* * * * * /bin/bash -c \"sleep 0; $(readlink -f "$0") >> ${CRON_LOG_FILE} 2>&1\""
    "* * * * * /bin/bash -c \"sleep 10; $(readlink -f "$0") >> ${CRON_LOG_FILE} 2>&1\""
    "* * * * * /bin/bash -c \"sleep 20; $(readlink -f "$0") >> ${CRON_LOG_FILE} 2>&1\""
    "* * * * * /bin/bash -c \"sleep 30; $(readlink -f "$0") >> ${CRON_LOG_FILE} 2>&1\""
    "* * * * * /bin/bash -c \"sleep 40; $(readlink -f "$0") >> ${CRON_LOG_FILE} 2>&1\""
    "* * * * * /bin/bash -c \"sleep 50; $(readlink -f "$0") >> ${CRON_LOG_FILE} 2>&1\""
)
# A unique comment to identify cron job entries.
CRON_COMMENT="# Network Monitor Job"

# --- Email Function ---
# This function sends a simple email.
# Arguments: $1 = subject, $2 = body
send_alert_email() {
    local subject="$1"
    local body="$2"
    if command -v mail &> /dev/null; then
        echo -e "$body" | mail -s "$subject" "$RECIPIENT_EMAIL"
        echo "$(date): Email alert sent to $RECIPIENT_EMAIL with subject: '$subject'" >> "${CRON_LOG_FILE}"
    else
        echo "$(date): Mail command not found. Cannot send email alert for '$subject'." >> "${CRON_LOG_FILE}"
        echo "Please install mailutils (e.g., sudo apt install mailutils) and configure an MTA."
    fi
}

# --- Cron Job Management Functions ---
# These functions are called only when the script is run with --install-cron or --uninstall-cron.

# Function to install the cron job
install_cron_job() {
    echo "Attempting to install cron job for continuous monitoring..."

    # Get current crontab entries, filter out any existing entries related to this script
    local current_crontab
    current_crontab=$(sudo crontab -l 2>/dev/null | grep -vF "${CRON_COMMENT}")

    # Add each scheduled entry to the crontab content
    for entry in "${CRON_SCHEDULE_ENTRIES[@]}"; do
        # Add a unique comment for each specific line to help with precise removal
        local specific_comment="${CRON_COMMENT} --entry-$(echo "$entry" | md5sum | cut -c1-8)"
        local full_cron_line="${entry} ${specific_comment}"

        # Check if this specific line (with its unique comment) already exists
        if ! echo "${current_crontab}" | grep -Fq "${full_cron_line}"; then
            current_crontab+=$'\n' # Add a newline before appending
            current_crontab+="${full_cron_line}"
        else
            echo "Cron entry already present, skipping: ${full_cron_line}"
        fi
    done

    # Apply the new crontab content
    echo "${current_crontab}" | sudo crontab -
    if [ $? -eq 0 ]; then
        echo "Cron job for Network Monitor installed successfully."
        echo "It will run every 10 seconds for demo purposes."
        echo "Output will be logged to ${CRON_LOG_FILE}"
        echo "You can check its status using: sudo less ${CRON_LOG_FILE}"
    else
        echo "Failed to install cron job."
    fi
    exit 0 # Exit after cron operation
}

# Function to uninstall the cron job
uninstall_cron_job() {
    echo "Attempting to uninstall cron job for Network Monitor..."
    # Filter out all lines containing our CRON_COMMENT
    local crontab_content
    crontab_content=$(sudo crontab -l 2>/dev/null | grep -vF "${CRON_COMMENT}")

    # Apply the filtered content to remove our entries
    echo "${crontab_content}" | sudo crontab -
    if [ $? -eq 0 ]; then
        echo "Cron job for Network Monitor uninstalled successfully."
    else
        echo "Failed to uninstall cron job."
    fi
    exit 0 # Exit after cron operation
}

# --- Check command-line arguments for cron management (THIS IS THE ENTRY POINT) ---
# If --install-cron or --uninstall-cron is given, run the respective function and exit.
if [[ "$1" == "--install-cron" ]]; then
    install_cron_job
elif [[ "$1" == "--uninstall-cron" ]]; then
    uninstall_cron_job
fi

# --- Main Monitoring Logic (This part runs if no --install/--uninstall flag is given) ---

# Start fresh report with title and timestamp (Redirection to overwrite each time monitor_network.sh is executed)
echo "# 🛡️ Network Monitoring Report" > "$report"
echo "" >> "$report" # Add blank line after title
echo "Generated on: $(date)" >> "$report"
echo "" >> "$report"
echo "---" >> "$report"
echo "" >> "$report"

# 1. Listening ports and associated processes- Focus: Listening Services & Open Doors
# Explanation of netstat -tulnp flags:
# -t : Show TCP (Transmission Control Protocol) connections.
# -u : Show UDP (User Datagram Protocol) connections.
# -l : Display only listening sockets (open ports waiting for connections).
# -n : Show numeric IP addresses and port numbers (no name resolution for speed/clarity).
# -p : Show the PID (Process ID) and program name owning each socket (crucial for identifying services/malware).

echo "## 🔒 Listening Ports and Services" >> "$report"
echo '```bash' >> "$report"
if command -v netstat &> /dev/null; then
    sudo netstat -tulnp 2>/dev/null >> "$report"
elif command -v ss &> /dev/null; then
    sudo ss -tulnp 2>/dev/null >> "$report"
else
    echo "Neither netstat nor ss command found." >> "$report"
fi
echo '```' >> "$report"
echo "" >> "$report"

# 2. Active network connections- Focus: All Active Connections & Actual Communication
# Explanation of ss -tunap flags:
# -t : Show TCP connections.
# -u : Show UDP connections.
# -n : Show numeric IP addresses and port numbers.
# -a : Display all sockets (listening AND established/connected).
# -p : Show the PID and program name.
#
# Key difference from -tulnp: '-a' shows ALL connections (active & listening), not just listening ones ('-l').

echo "## 🔗 Active Network Connections" >> "$report"
echo '```bash' >> "$report"
if command -v ss &> /dev/null; then
    sudo ss -tunap 2>/dev/null >> "$report"
elif command -v netstat &> /dev/null; then # Fallback to netstat if ss isn't available
    sudo netstat -natp 2>/dev/null >> "$report" # netstat equivalent for all connections
else
    echo "ss command not found." >> "$report"
fi
echo '```' >> "$report"
echo "" >> "$report"

# 3. Suspicious open ports (high ports > 1024)
# Filter: Uses netstat -tulnp output, then 'awk' to pick specific lines.
# This uses netstat for its consistent output format (columns stay in predictable places),
# making awk parsing simpler and more reliable for this specific filter compared to ss.
# awk logic: Looks at the "Local Address:Port" column (the 4th one).
#   It only keeps lines where the port number is 1000 or higher.
#   (e.g., 1025, 8080, 4444) because these are often used by custom apps or can be suspicious.

echo "## 🚩 Suspicious Open Ports (>1024)" >> "$report"
echo '```bash' >> "$report"
if command -v netstat &> /dev/null; then
    sudo netstat -tulnp 2>/dev/null | awk '$4 ~ /:[1-9][0-9]{3,}/' >> "$report"
else
    echo "netstat command not found." >> "$report"
fi
echo '```' >> "$report"
echo "" >> "$report"

# 4. Quick SYN Packet Check (tcpdump)
# Explanation of Quick SYN Packet Check (tcpdump):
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

echo "## ⚠️ Quick SYN Packet Check (tcpdump)" >> "$report"
if command -v tcpdump &> /dev/null; then
    echo "_Capturing max 20 SYN packets or max 10 seconds..." >> "$report"
    echo '```bash' >> "$report"
    # Run tcpdump with timeout to avoid long waits, only SYN packets, no DNS resolution
    sudo timeout 10 tcpdump -l -nn -c 20 'tcp[tcpflags] & tcp-syn != 0' 2>&1 | \
        grep -E 'Flags \[S\]' | \
        awk '{print $3}' | cut -d. -f1-4 | sort | uniq -c | sort -nr >> "$report"
    echo '```' >> "$report"
else
    echo "_tcpdump not installed or not accessible._" >> "$report"
fi
echo "" >> "$report"

# 5. Summary recommendations (static text)
echo "## ✅ Summary and Recommendations" >> "$report"
echo "" >> "$report" # Add blank line before first recommendation
echo "- Review listening ports for unknown or unexpected services." >> "$report"
echo "- High numbered ports (>1024) might be unusual and worth investigating." >> "$report"
echo "- Frequent SYN packets from same IP may indicate scanning or attack attempts." >> "$report"
echo "- Keep tcpdump and packet capturing commands optional due to permissions and runtime." >> "$report"
echo "" >> "$report"
echo "Report generated. Review and investigate as needed." >> "$report"

# --- Email Notification Logic (UPDATED SECTION) ---
# Calculate current report hash, EXCLUDING the "Generated on:" line
# and EXCLUDING the tcpdump "Capturing..." line.
CURRENT_REPORT_HASH=$(grep -v "Generated on:" "$report" | \
                      grep -v "_Capturing max 20 SYN packets or max 10 seconds..." | \
                      md5sum | awk '{print $1}')


# Read previous report hash (if file exists)
PREVIOUS_REPORT_HASH=""
if [[ -f "$PREVIOUS_REPORT_HASH_FILE" ]]; then
    PREVIOUS_REPORT_HASH=$(cat "$PREVIOUS_REPORT_HASH_FILE")
fi

# Compare hashes and send alert if different
if [[ "$CURRENT_REPORT_HASH" != "$PREVIOUS_REPORT_HASH" ]]; then
    ALERT_SUBJECT="HIDS Alert: Network Activity Change Detected on $(hostname)"
    ALERT_BODY="The network monitoring report (network_report.md) on your system ($(hostname)) has changed.\n"
    ALERT_BODY+="This indicates new or changed network activity (e.g., SYN scan, new connections, or port changes).\n\n"
    ALERT_BODY+="Please log in to $(hostname) and review the report at: $(dirname "$0")/network_report.md\n"
    ALERT_BODY+="Generated on: $(date)" # Keep original timestamp for the email for context

    send_alert_email "$ALERT_SUBJECT" "$ALERT_BODY"
    echo "$CURRENT_REPORT_HASH" > "$PREVIOUS_REPORT_HASH_FILE" # Update hash for next run
fi

# Finished message for console
echo "✅ Network scan complete."
echo "Report saved as: $report"