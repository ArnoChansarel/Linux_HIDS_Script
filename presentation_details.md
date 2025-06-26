# Linux Monitoring 101: Bash HIDS Toolkit Team Presentation Guide

**Overall Goal:** To demonstrate a Bash-based HIDS toolkit, showcasing its capabilities in ensuring Linux system availability, reliability, and security, and presenting the comprehensive research and implementation.

**Presentation Order:**

1.  **Dogan (Team Lead):** Introduction & Overall HIDS Toolkit Explanation
2.  **Arno:** System Resources Monitoring
3.  **Jay:** Network Monitoring
4.  **Tommy:** Logs & User Activity Monitoring
5.  **All (Dogan leading):** Conclusion, User Documentation & Open Q&A

---

## I. Dogan's Slot: Introduction & Overall HIDS Toolkit Explanation

* **Introduction:**
    * Welcome the audience.
    * State the project's mission: ensuring Linux system **availability, reliability, and security**.
    * Introduce team members and their roles.
    * Present the solution: A **Bash-based Host Intrusion Detection System (HIDS) toolkit** using native Linux tools.
    * Briefly outline the presentation flow.

* **Our Central Toolkit:**
    * Explain that a main script orchestrates all monitoring functions (e.g., `init`, `check`, `network`, `resources`, `logs`).
    * Mention essential setup requirements: **root permissions** and **dependency checks** (e.g., for `bc`), noting challenges encountered during integration as documented.

* **Core HIDS: File Integrity Monitoring (FIM):**
    * Explain FIM's purpose: detecting unauthorized modifications to critical system files.
    * Describe **hashing** (SHA-256) as the "unique fingerprint" to detect changes.
    * Refer to a pre-defined list of critical files and directories being monitored.
    * Explain the `init` command: It creates the baseline of file hashes.
    * Explain the `check` command: It compares current hashes to the baseline and alerts on changes.
    * Mention the **progress bar** for user feedback.

* **Demonstration of File Integrity:**
    * **Demo 1: Initial Baseline:** Run the `init` command of the main script.
    * **Demo 2: No Changes:** Run the `check` command immediately after.
    * **Demo 3: Detect Change:** Modify a monitored file. Then run the `check` command and show the alert output with detected changes.

* **Justification & Learnings:**
    * Justify using native tools for efficiency and reliability.
    * Discuss challenges encountered during FIM development and their resolution, referencing personal testing documentation.

* **Transition:** Hand over to Arno to discuss system resources.
* **Optional Group Experience:** Comment on team interaction and work division.

---

## II. Arno's Slot: System Resources Monitoring

* **Introduction to System Resources:**
    * Explain the focus on monitoring **CPU load, Memory (RAM & Swap), Disk Usage, and running Processes**.
    * State that the `resources` command in the main toolkit generates the system resources report.

* **Research & Commands:**
    * Explain research into key metrics for system health.
    * Mention the specific native Linux commands used: `uptime`, `top`/`ps aux`, `free -m`, `df -hT`.
    * Justify command choices for efficiency and native availability.
    * Discuss advanced detection capabilities like **YARA integration (optional?)**.

* **Demonstration of System Resources:**
    * Run the `resources` command of the main script.
    * Open and navigate through the generated system resources report.
        * **Uptime & CPU:** Show system uptime, CPU usage indicators (green/yellow/red), and load averages.
        * **Processes:** Display top CPU and memory-consuming processes.
        * **Memory:** Show RAM, Swap, and Cache usage. Highlight any warnings (e.g., high cache, low/no swap) and associated advice.
        * **Disk Usage:** Show disk utilization and warnings for high usage.
    * Explain how the sample report illustrates detection of system resource issues.

* **Improvements & Learnings:**
    * Discuss how testing confirmed detection of various resource pressures.
    * Suggest future enhancements like configurable thresholds and historical trending.
    * If YARA is mentioned, explain that its integration aimed for advanced malware detection but requires further refinement for production use.
* **Q&A Preparation:** Prepared for questions about system resource monitoring.
* **Optional Group Experience:** Comment on team interaction and work division.

---

## III. Jay's Slot: Network Monitoring

* **Introduction to Network Monitoring:**
    * Explain the focus on **network traffic, open ports, and connection states** for detecting reconnaissance and active intrusion.
    * State that the `network` command in the main toolkit generates the network report.

* **Research & Commands:**
    * Explain research into identifying network anomalies and common attack patterns.
    * Mention the native Linux network utilities used: `netstat`, `ss` (for listening ports and active connections), and `tcpdump` (for SYN packet checks).
    * Justify tool choices for their real-time visibility and host-centric analysis.

* **Automated Monitoring (Cron Jobs):**
    * Discuss the implementation of **cron job automation** for continuous monitoring.
    * Explain how specific flags in the network monitoring module allow for automated scheduling (e.g., running every 10 seconds for demo).

* **Demonstration of Network Monitoring:**
    * Run the `network` command of the main script.
    * Open and navigate through the generated network report.
        * **Listening Ports & Services:** Show open ports and processes.
        * **Active Network Connections:** Show current connections.
        * **Suspicious Open Ports (>1024):** Highlight how the script flags these.
        * **Quick SYN Packet Check:** Demonstrate this section.
    * **Simulate Attack Scenario:**
        * Explain a simulated multi-stage attack.
        * **Demo Port Scan Detection:** Briefly initiate an `nmap` scan from an attacker VM. Then, re-run the `network` command on the target and show how the `SYN Packet Check` section of the report highlights the attacker's IP.
        * **Demo Suspicious Open Port:** (Optional, if previously set up to demonstrate a backdoor) Explain how an unexpected listening port would be detected.

* **Improvements & Learnings:**
    * Discuss challenges like **false positives in automated alerting** and the meticulous refinement using filtering commands (e.g., `grep -v`, `sed`) to ensure meaningful alerts.
    * Suggest future improvements such as integration with threat intelligence.
* **Q&A Preparation:** Prepared for questions regarding network monitoring and attack detection.
* **Optional Group Experience:** Comment on team interaction and work division.

---

## IV. Tommy's Slot: Logs & User Activity Monitoring

* **Introduction to Logs & User Activity:**
    * Explain the focus on **user auditing, login analysis, and log file integrity** for forensic analysis and incident response.
    * State that the `logs` command in the main toolkit generates the logs and users report.

* **Research & Commands:**
    * Explain research into key log files and user commands for auditing.
    * Mention the native Linux commands and files used: `who`, `last`, `grep`, `awk` (for authentication log analysis), `sha256sum`, `stat`, `lsattr` (for log file integrity).
    * Justify these choices for providing detailed audit trails.

* **Automated Email Alerting:**
    * Discuss the implementation of **automated email alerting** for suspicious user activities (e.g., failed logins, suspicious login times).
    * Explain the alert logic and the use of a lock file to prevent excessive notifications.

* **Demonstration of Logs & User Activity:**
    * Run the `logs` command of the main script.
    * Open and navigate through the generated logs and users report.
        * **Current/Last Logins:** Show currently connected users and recent login sessions.
        * **Failed Login Attempts:** Highlight detected failed login attempts.
        * **Suspicious Login Times:** Point out logins during non-standard hours.
        * **Log File Integrity:** Show the hash, last modified date, and permissions of the main authentication log file, and the append-only attribute check.
    * **Simulate Activity:** Briefly perform a few failed SSH login attempts. Then re-run the `logs` command and show how the new failed attempts are captured in the report.
    * **Email Alert (Explain):** Briefly explain *how* an email alert would trigger if suspicious activity is detected.

* **Improvements:** Suggest future enhancements like more granular log parsing, integration with centralized log management, and tracking specific commands executed by users.
* **Q&A Preparation:** Prepared for questions about log analysis and user activity monitoring.
* **Optional Group Experience:** Comment on team interaction and work division.

---

## V. Conclusion & Open Q&A (All Members)

* **Summary of Value (Dogan leads):**
    * Recap that the Bash-based HIDS toolkit provides essential capabilities for **File Integrity Monitoring, System Resource Monitoring, Network Monitoring, and User Activity/Log Analysis.**
    * Reiterate that the solution empowers proactive security, enables faster troubleshooting, and helps maintain **availability, reliability, and security** of Linux systems.

* **End-User Documentation & Future Enhancements:**
    * Present the **comprehensive end-user documentation** (the user guide markdown file) as a key deliverable, explaining its purpose and content.
    * Briefly mention high-level future ideas for the toolkit (e.g., integration with a SIEM, more advanced anomaly detection, automated remediation).

* **Open for Questions (All):**
    * Thank the audience.
    * Open the floor for questions about the Linux monitoring toolkit, research, or implementation.
    * Demonstrate collective knowledge of the Linux environment when answering.