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
#   attempts (via SYN packet analysis).
# - **Reporting:** Compiles all findings into a human-readable, timestamped Markdown report
#   (`report/network_report.md`) for quick review and investigation.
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

# Filename for output report
report="network_report.md"

# Start fresh report with title and timestamp (Redirection to overwrite each time monitor_network.sh is executed)
echo "# 🛡️ Network Monitoring Report" > "$report"
echo "_Generated on: $(date)_" >> "$report"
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
# Try netstat, fallback to ss
if command -v netstat &> /dev/null; then
    netstat -tulnp 2>/dev/null >> "$report"
elif command -v ss &> /dev/null; then
    ss -tulnp 2>/dev/null >> "$report"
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
# tulnp Shows LISTENing ports (explicitly bound) & associated PIDs/programs. Will show 0.0.0.0 (all interfaces) or specific IPs it's bound to.
# Process names (-p) aren't always reliable; might just see PID if executable is unknown/gone. For full active connections & more reliable process details, ss -tunap is often better.

echo "## 🔗 Active Network Connections" >> "$report"
echo '```bash' >> "$report"
if command -v ss &> /dev/null; then
    ss -tunap 2>/dev/null >> "$report"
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
    netstat -tulnp 2>/dev/null | awk '$4 ~ /:[1-9][0-9]{3,}/' >> "$report"
else
    echo "netstat command not found." >> "$report"
fi
echo '```' >> "$report"
echo "" >> "$report"

# 4. Quick SYN packet summary - using tcpdump with timeout
# Explanation of Quick SYN Packet Check (tcpdump):
# Purpose: To detect if someone is scanning your system's ports, looking for weaknesses.
# `timeout 10`: Makes sure the scan stops quickly (after 10 seconds).
# `tcpdump -l -nn -c 20 'tcp[tcpflags] & tcp-syn != 0'`:
#   - It's like a network camera:
#   - `-l`: Sends captured info instantly.
#   - `-nn`: Shows only raw numbers (IPs, ports) for clarity.
#   - `-c 20`: Stops after seeing 20 packets.
#   - The rest: Focuses on "SYN" packets, which are like initial "hello, are you open?" messages from scanners.
# `| grep -E 'Flags \[S\]'`: Filters for lines that specifically show a SYN packet.
# `| awk ... | cut ...`: Extracts just the IP address of who sent the SYN packet.
# `| sort | uniq -c | sort -nr`: Counts how many SYNs came from each unique IP, showing the most active scanners first.

echo "## ⚠️ Quick SYN Packet Check (tcpdump)" >> "$report"
if command -v tcpdump &> /dev/null; then
    echo "_Capturing max 20 SYN packets or max 10 seconds..." >> "$report"
    echo '```bash' >> "$report"
    # Run tcpdump with timeout to avoid long waits, only SYN packets, no DNS resolution
    timeout 10 tcpdump -l -nn -c 20 'tcp[tcpflags] & tcp-syn != 0' 2>&1 | \
        grep -E 'Flags \[S\]' | \
        awk '{print $3}' | cut -d. -f1-4 | sort | uniq -c | sort -nr >> "$report"
    echo '```' >> "$report"
else
    echo "_tcpdump not installed or not accessible._" >> "$report"
fi
echo "" >> "$report"

# 5. Summary recommendations (static text)
echo "## ✅ Summary and Recommendations" >> "$report"
echo "- Review listening ports for unknown or unexpected services." >> "$report"
echo "- High numbered ports (>1024) might be unusual and worth investigating." >> "$report"
echo "- Frequent SYN packets from same IP may indicate scanning or attack attempts." >> "$report"
echo "- Keep tcpdump and packet capturing commands optional due to permissions and runtime." >> "$report"
echo "" >> "$report"
echo "Report generated. Review and investigate as needed." >> "$report"

# Finished message for console
echo "✅ Network scan complete."
echo "Report saved as: $report"

