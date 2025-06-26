### **Linux HIDS Toolkit - Presentation Cue Cards**

**Overall Goal:** Demonstrate Bash HIDS toolkit for Linux availability, reliability, security.

---

#### **Dogan (Team Lead):**

* **Intro:** Welcome. Project mission: Linux monitoring for availability, reliability, security. Introduce team.
* **Toolkit Overview:** Main script orchestrates all functions. Root/dependency checks.
* **File Integrity (FIM):**
    * Purpose: Detect unauthorized file changes via **hashing**.
    * `init`: Creates baseline.
    * `check`: Compares to baseline, alerts on changes.
* **Demo:**
    * Run `init` (baseline).
    * Run `check` (no change).
    * Modify file, run `check` (show alert).
* **Learnings:** Native tool efficiency, merging challenges.
* **Transition:** To Arno (System Resources).

---

#### **Arno:**

* **Focus:** **CPU, Memory, Disk, Processes**. Health & Performance.
* **Commands:** `uptime`, `top`, `free`, `df`.
* **Advanced:** **YARA integration (optional?)** for malware process scanning.
* **Demo:**
    * Run `resources` command.
    * Show generated report: CPU status, top processes, memory/disk usage/warnings.
* **Learnings:** Confirmed detection. Improvements: thresholds, trending.
* **Transition:** To Jay (Network).

---

#### **Jay:**

* **Focus:** **Network Traffic, Open Ports, Connections**. Detect intrusion.
* **Commands:** `netstat`, `ss`, `tcpdump`.
* **Automation:** Cron jobs for continuous monitoring (`--install-cron`).
* **Demo:**
    * Run `network` command.
    * Show report: Listening ports, active connections, suspicious ports, SYN checks.
    * **Simulate Attack:** Demo port scan detection in report.
* **Learnings:** False positive challenges (hashing refinement). Improvements: threat intel.
* **Transition:** To Tommy (Logs & Users).

---

#### **Tommy:**

* **Focus:** **User Activity, Log Files**. Auditing & Incident Response.
* **Commands:** `who`, `last`, `grep`, `awk` (auth logs), `sha256sum`, `stat`, `lsattr`.
* **Alerting:** Automated **email alerts** for suspicious activity.
* **Demo:**
    * Run `logs` command.
    * Show report: Current/last logins, failed attempts, suspicious times, log file integrity.
    * **Simulate Activity:** Demo failed SSH login, re-run `logs`.
    * Explain email alert logic.
* **Learnings:** Granular log analysis. Improvements: SIEM integration.
* **Transition:** To Conclusion.

---

#### **All (Dogan leading):**

* **Summary:** Recap core capabilities: FIM, Resources, Network, Logs/Users.
* **Value:** Proactive security, troubleshooting, maintaining Linux system health.
* **Deliverables:** End-user documentation (user guide).
* **Future:** Briefly mention next steps (SIEM, advanced detection).
* **Q&A:** Open for questions.