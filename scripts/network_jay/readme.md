# 🛡️ Network Monitor (`monitor_network.sh`)

This Bash script serves as a **Host Intrusion Detection System (HIDS) component** specifically designed to **monitor, detect, and report suspicious network activity directly on a Linux system**. It runs on the host to analyze its network state from an internal perspective.

### Key Functions:

* **Local Network State Insight:** Identifies all listening ports and active network connections.

* **Threat Detection:** Automatically flags unusual high-numbered open ports (potential backdoors) and detects network scanning attempts (by analyzing incoming SYN packets).

* **Actionable Reporting:** Compiles all collected data and findings into a clear, timestamped Markdown report (`network_report.md`), which is easy to review and investigate.

This script leverages standard Linux network utilities to provide essential host-centric network visibility for security monitoring.

## 🚀 Getting Started

### Prerequisites

To run this script effectively, you will need a Linux environment (e.g., Kali Linux, Ubuntu, Debian, WSL). Ensure the following essential command-line utilities are installed:

* `tcpdump` (for packet capture)

* `net-tools` (provides `netstat`)

* `iproute2` (provides `ss`)

* `coreutils` (provides `timeout`)

On Debian/Ubuntu-based systems (like Kali), you can install them using:

```bash
sudo apt update
sudo apt install net-tools iproute2 tcpdump coreutils
```

### Installation

1.  Place the `monitor_network.sh` script into your desired project directory.

2.  Make the script executable:

    ```bash
    chmod +x monitor_network.sh
    ```

## ⚙️ How to Use the Network Monitor

You have three ways to run this script:

1.  **Run Manually (Single Scan):**

    * **Navigate to the script's directory:**
        Open your terminal and `cd` into the directory where you have saved `monitor_network.sh`.
        *(Example: `cd /path/to/your/monitoring_101/`)*

    * **Execute the script with `sudo`:**

        ```bash
        sudo ./monitor_network.sh
        ```

        * `sudo` is necessary because `netstat`, `ss`, and especially `tcpdump` require elevated privileges to access network information and capture packets.

        * The script will execute and display a completion message in your terminal when done.

2.  **Install as a Continuous Cron Job (Automated Monitoring):**

    * This will set the script to run automatically every 10 seconds (for demo purposes) in the background.

    * From the script's directory, run:

        ```bash
        sudo ./monitor_network.sh --install-cron
        ```

    * You will see a confirmation message. The script will now run continuously without requiring manual execution. Its output will be logged to `/var/log/network_monitor_cron.log`.

3.  **Uninstall the Cron Job:**

    * To stop the automated monitoring, run:

        ```bash
        sudo ./monitor_network.sh --uninstall-cron
        ```

    * You will see a confirmation message that the cron job has been removed.

## 📊 Accessing and Understanding the Report (`network_report.md`)

* The comprehensive report will be saved as `network_report.md` in the **same directory** where you ran the script (or where the cron job executes it).

* You can view it using any Markdown-aware text editor (like VS Code), a web browser (if it supports local Markdown rendering), or directly in your terminal using a pager:

    ```bash
    less network_report.md
    ```

The `network_report.md` file is structured into several sections to help you efficiently review and understand the network state of your system and quickly identify potential security concerns:

* **🛡️ Network Monitoring Report:** The main title of the report, followed by a timestamp indicating when it was generated.

* **🔒 Listening Ports and Services:**

    * **Content:** Lists all ports currently open on your system and actively waiting for incoming connections. This includes the process (PID and name) that owns each port.

    * **Focus:** Look for any unexpected services, ports that should not be open, or processes running under unusual user accounts. Pay close attention to services listening on `0.0.0.0` (all network interfaces) if they should be restricted to specific IPs.

* **🔗 Active Network Connections:**

    * **Content:** Displays all currently established, active, or in-transition network connections originating from or terminating at your host.

    * **Focus:** Investigate connections to unknown or suspicious external IP addresses, unusual protocols, or a high number of connections you cannot account for. Established connections from an unfamiliar remote IP are particularly critical.

* **🚩 Suspicious Open Ports (>1024):**

    * **Content:** A filtered subset of the "Listening Ports and Services" section, specifically highlighting ports numbered above 1024. These are often used by user-defined applications, but can also be leveraged by malware for command and control (C2) or data exfiltration.

    * **Focus:** Carefully examine any ports in this range that you do not recognize or that are not expected for your system's normal operation. Cross-reference with the "Listening Ports and Services" section for details on the associated process.

* **⚠️ Quick SYN Packet Check (tcpdump):**

    * **Content:** A summary of SYN (synchronize) packets received within a brief capture window (e.g., 5-10 seconds). Each entry lists the count of SYN packets from a unique source IP address.

    * **Focus:** A high count of SYN packets from a single external or unexpected source IP indicates potential reconnaissance or port scanning activity targeting your host. This could be an attacker trying to discover open services.

* **✅ Summary and Recommendations:**

    * **Content:** Provides general security recommendations based on the types of network information collected by the script.

    * **Focus:** Use these recommendations as a checklist for further investigation steps or security hardening measures.

Always investigate any unfamiliar or suspicious entries within these sections, as they could be indicators of compromise or security vulnerabilities.
