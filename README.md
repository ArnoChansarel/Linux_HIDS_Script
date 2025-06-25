# Understanding This Host Intrusion Detection System (HIDS) Script

---

⚠️ DISCLAIMER ⚠️ : 
The collaborative project is in /scripts/hids/ folder.  
We delibaretely left the separated folders with '_name' for grading purposes.  ⚠️ 

Hey! If you’re new to this stuff, no worries — I’ll explain what this script does in simple terms.

### What’s the script all about?

This script is designed to help you keep an eye on your Linux system. It does two main things:

- Checks if important system files have been changed (this helps catch tampering or hacks).
- Keeps tabs on network activity to spot suspicious connections or open ports.
- Seeks for performace issues.

Basically, it’s like a watchdog for your system.

---

### How do you use it?

You run this script in the linux terminal with one of five commands:

- `init` — This sets up a baseline by recording fingerprints (called hashes) of important files.
- `check` — This compares your current files to that baseline and tells you if anything has changed.
- `network` — This scans your network and writes a report about what’s going on.
- `resources` — This scans your device and writes a report about what’s going on hardware wise like huge cpu load.
- `logs` — This provides the logs of the users activity.

---

### What’s happening under the hood? Step-by-step:

1. **Setup:**  
   The script defines a few important files and locations:
   - A list of files/folders to watch (`hids_filelist.txt`). > Which can be modified anytime .
   - A file to save the baseline hashes.
   - A log file where it writes messages.
   - A report file for the network scan.
   - A hardware/performance load check.

2. **Check for root:**  
   Since this script needs to read sensitive files and check network info, it makes sure you’re running it as root (the admin). If not, it tries to restart itself using `sudo`.

3. **Logging:**  
   There’s a small function that adds messages to the log with timestamps, so you can keep track of what the script is doing.

4. **File integrity checks:**  
   - First, it creates the list of important files to watch.
   - Then it runs through that list, calculates a unique fingerprint (SHA-256 hash) for each file, and saves them as the baseline.
   - When you run the check, it recalculates those fingerprints and compares them with the baseline. If anything changed, it will alert you and tell you exactly what.

   Bonus: There’s a progress bar so you can see how far along it is.

5. **Network monitoring:**  
   This part scans your network:
   - Lists what ports and services are listening.
   - Shows active network connections.
   - Points out suspicious ports (usually anything above 1024).
   - Does a quick scan for SYN packets (these could hint at scanning or attacks).

   It saves all this info in a markdown file you can open anytime.

---

### What’s a “hash” and why should I care?

Think of a hash like a file’s fingerprint — it’s a unique code generated from the file’s contents. Even a tiny change makes the fingerprint totally different. So if a bad guy messes with your system files, this script will catch it.

---

### How’s the progress bar work?

As the script goes through the list of files, it updates a simple progress bar so you know how much is done. It also shows how many files have been checked and how long it’s been running.

---
### Design ?

- File monitoring.
- Network monitoring.
- Resources Monitoring.
- Activity Logs Monitoring.

#### Why ?

 1. File Monitoring (Integrity Checking)

- Core to HIDS: File integrity is the primary function of any HIDS — detecting unauthorized modifications (e.g., web shell uploads, altered binaries, tampered configs).

- Fast breach indicator: Malicious activity often leaves a footprint (e.g., replaced ssh, modified crontabs, etc.).

- Baseline-dependent: This step usually compares against a known-good state (hashes.txt), which must exist before any further monitoring is meaningful.

------
 2. Network Monitoring

- Detect lateral movement or exfiltration: After a breach (e.g., detected in file monitoring), attackers often open backdoors, C2 channels, or scan the network.

- Time-sensitive: Active connections can disappear fast. Monitoring them early increases the chance of catching unusual behavior live.

- Complements integrity checks: If a suspicious file is found, unusual outbound connections are strong indicators of compromise.

------
 3. Resources Monitoring (CPU/RAM)

- Behavioral indicator: Malware often causes abnormal resource usage (e.g., crypto miners, malicious loops, memory-resident payloads).

- Lower priority than file/network: On its own, high usage is not necessarily malicious — it’s more about correlating it with other signs.

- Lightweight and quick: Helps to catch subtle signs of compromise if file/network checks miss anything.

------
4. Activity Logs Monitoring

- Post-event correlation: Logs are typically used for forensic analysis or confirmation after initial detection.

- Slower and heavier: Parsing logs takes more time and may require tools like journalctl, auditd, or custom parsers.

- Used to track attacker actions: Once a suspicious change is detected, logs help understand what the attacker did, when, and how.
---

### A few quick tips

- You need to run the script as root (use `sudo` if needed).
- The first time you run `init` it can take a while because it’s hashing a lot of files.
- If you just want to test things quickly, you can shrink the file list to just a few files.
- The network report is saved as a markdown file (`report/network_report.md`), so you can open it easily in any text editor.

---

### To wrap up

This script is a handy tool to help spot weird changes or suspicious network activity on your system. If you run it regularly, you’ll get alerts about anything fishy, helping you keep your system safer.

---

If you want me to help you with any part of this or explain something in more detail, just ask!
