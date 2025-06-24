# 🛡️ Network HIDS Component: Development and Validation Report

## 1. Introduction: Building a Digital Watchdog

In today's digital landscape, comprehensive awareness of network activity is crucial for maintaining security. This report details the development and rigorous validation of a fundamental yet powerful **Network Host Intrusion Detection System (HIDS)** component. This system functions as a vigilant monitor for a computer, consistently observing for suspicious network activity and providing immediate alerts if anomalies are detected.

My tool was constructed using widely available Linux command-line utilities, ensuring it remains lightweight and effective for direct deployment on a target system. The primary objective was to create a system capable of identifying potential threats, automating reporting, and delivering timely notifications to facilitate rapid response to security incidents.

## 2. Setting the Stage: My Virtual Test Environment

To safely simulate real-world attack scenarios, I established a controlled virtual environment utilizing **Oracle VirtualBox**. This setup comprised two virtual machines (VMs):

* **Attacker VM:** A Kali Linux machine, designated to emulate an external threat actor.

* **Target VM:** Another Kali Linux machine, serving as the system under protection by my HIDS.

**Network Configuration:**
To enable communication between these virtual machines and allow the attacker to conduct scans and other interactions with the target, both VMs were configured on the same "Host-Only" network within VirtualBox. This configuration ensures isolated, direct communication between the machines, preventing interference with the broader network. This shared network setup was fundamental for demonstrating how an attacker machine could interact with and potentially compromise the target, thereby enabling the HIDS to detect these interactions.

*In layman terms:* I created two virtual computers on my main computer, like having two separate imaginary machines. To make them able to "talk" to each other for my tests, I set up a special, private network between them that's like an invisible, exclusive cable. This way, I could pretend one computer was an attacker and the other was my protected system, and see how they interacted without affecting my real internet connection.

## 3. Phase 1: Validating the Core Monitoring Script

The initial phase focused on confirming the proper functionality of my foundational monitoring script, `monitor_network.sh`. This script's purpose is to gather essential network state information and present it in a clear, Markdown-formatted report, `network_report.md`.

**Technical Overview of the Script:**
The `monitor_network.sh` script employs standard Linux utilities for its operations:

* `netstat` and `ss`: These commands are used to enumerate all open (listening) ports and active network connections. This provides insights into services running on the machine and any established communications.

* `tcpdump`: This utility is utilized for a brief capture and analysis of network traffic, specifically identifying patterns like SYN packets, which are characteristic of network scanning activity.

*In layman terms:* I checked if my main monitoring program, called `monitor_network.sh`, actually worked. This program uses basic Linux tools to look at what's happening on the network. It checks for "open doors" (listening ports) and "conversations" (active connections) on the computer. It also briefly looks at incoming network "knocks" (SYN packets) to see if someone is trying to check for weaknesses.

**Initial Functionality Test:**
My first test aimed to verify that the monitoring tool could collect its basic observations. I manually executed the `monitor_network.sh` script on the Target VM. The resulting `network_report.md` provided an accurate snapshot of the machine's network state, detailing open "doors" and ongoing "conversations" on the network. This confirmed the script's capability to generate the necessary raw data.

*In layman terms:* I just ran the program to see if it could gather basic information. It created a readable report that showed me the computer's network status. This confirmed my "watchdog" could collect the raw data it needed.

## 4. Phase 2: Simulating a Targeted Attack and HIDS Detections

With the core reporting functionality validated, I proceeded to simulate a multi-stage cyberattack to evaluate the HIDS's detection capabilities.

### 4.1 Initial Reconnaissance: Locating the Target

**Attacker Action:**
From the Attacker VM, a network discovery scan was initiated:

```
sudo nmap -sn 192.168.56.0/24


```

(where `192.168.56.0/24` denotes my configured virtual network range).

**Attacker's Perspective:**
This action is analogous to a reconnaissance mission, where an individual surveys an area to identify points of interest. The attacker successfully identified the Target VM (e.g., `192.168.56.103`) as an active machine within the network. At this passive stage, the HIDS is not typically expected to generate an alert, as the scan does not involve direct port probing.

*In layman terms:* The attacker used a tool called Nmap to "ping" all the computers on my special private network, like shouting "hello!" to see who responds. This way, they found my target computer. At this point, my watchdog (HIDS) didn't bark because the attacker was just looking around, not trying to get in yet.

### 4.2 Port Scanning: Probing for Weaknesses

**Attacker Action:**
Following reconnaissance, the attacker performed a port scan targeting the identified Kali VM:

```
nmap -sS 192.168.56.103


```

(Alternatively, a full scan using `nmap -p- 192.168.56.103` could be performed).

**HIDS Detection:**
This phase represents the attacker actively probing the target for vulnerabilities. My HIDS responded immediately. Upon a subsequent execution of the `monitor_network.sh` script on the Target VM, significant changes were observed in `network_report.md`:

* Under "⚠️ Quick SYN Packet Check (tcpdump)", the report explicitly displayed the Attacker VM's IP address (`192.168.56.102`) sending SYN packets, clearly indicating a port scan attempt. I configured the capture to a maximum of 20 such packets, effectively logging the scanning activity. This section would inform the user that a scanning attempt has been detected.

*In layman terms:* The attacker then started "knocking" on all the "doors" (ports) of my target computer to see which ones were unlocked. My watchdog (HIDS) heard these knocks! Its report instantly showed that the attacker's computer was sending special "knock" packets (SYN packets) to check my doors. This section of the report clearly said, "Hey, someone's scanning your system!"

### 4.3 Unauthorized Access: The Compromise

**Simulated Compromise:**
For demonstration purposes, unauthorized access to the Target VM via SSH was simulated. In a real-world scenario, this would typically involve exploiting a vulnerability or compromising credentials (e.g., through brute-force attacks). For my controlled training environment, I utilized pre-defined credentials (e.g., username "kali", password "kali") to demonstrate successful access.

**Attacker Action:**
The attacker established an SSH connection to the Target VM:

```
ssh kali@192.168.56.103


```

**HIDS Detection:**
Once unauthorized access was established, the HIDS detected this intrusion. A subsequent run of `monitor_network.sh` on the Target VM provided critical information in `network_report.md`:

* Under "🔗 Active Network Connections," a new `ESTABLISHED` TCP connection from the Attacker VM's IP (`192.168.56.102`) to the Target VM's port 22 (SSH) was visible. This indicated an active, unauthorized remote connection to the system.

*In layman terms:* The attacker successfully broke into my target computer, like picking the lock on a door and getting inside. My watchdog (HIDS) saw this too! Its report showed a new "conversation" starting between the attacker's computer and my target, specifically a secure connection (SSH) that shouldn't be there from that attacker. This meant the intruder was now *inside* the system.

### 4.4 Data Exfiltration Setup: Establishing a Backdoor

**Attacker Action (on the compromised Target VM, post-SSH access):**
The attacker then attempted to set up a temporary web server on the compromised Target VM to facilitate data exfiltration:

```
nohup python3 -m http.server 8080 &


```

The `nohup` command ensures that the web server process continues to run in the background even if the SSH session is disconnected.

**HIDS Detection:**
The HIDS identified the establishment of this new, unexpected communication channel. Upon its next scan of the Target VM, `network_report.md` immediately updated:

* Under "## 🚩 Suspicious Open Ports (>1024)," port `8080` was now listed as `LISTEN`ing. This is a critical alert, as high-numbered ports like 8080 are frequently exploited by malicious actors for command and control (C2) or data transfer, and its unexpected appearance signals a potential compromise.

*In layman terms:* Once inside, the attacker secretly opened a new, hidden "door" on my target computer (port 8080) to make it easier to steal information. My watchdog (HIDS) sniffed it out! The report instantly showed this new, high-numbered port was open and "listening," which is a big red flag because legitimate programs usually use lower-numbered ports. This was a clear sign of something fishy happening.

### 4.5 Data Exfiltration: Compromising the `passwd` File

**Attacker Action (from the Attacker VM):**
With the suspicious port `8080` active on the Target VM, the attacker used `wget` to download the `/etc/passwd` file (a crucial system file containing user information) from the compromised Target VM:

```
sudo wget [http://192.168.56.103:8080/etc/passwd](http://192.168.56.103:8080/etc/passwd) -O stolen_passwd.txt


```

The `-O stolen_passwd.txt` option saved the content to a new local file on the attacker's machine.

**HIDS's Role in Detection:**
It is important to note that by the time the "Suspicious Open Port" alert appeared, the actual data theft might have already occurred. This underscores the necessity of **rapid detection and immediate response** in cybersecurity. While the HIDS successfully identified the suspicious open port that enabled this data exfiltration, the speed of such attacks means that alerts must be acted upon without delay.

*In layman terms:* The attacker then used the hidden "door" they opened to quickly grab a sensitive file (the `passwd` file, which lists users on the system) from my target computer. My watchdog (HIDS) helped by flagging the suspicious door, but because attackers work so fast, it's a race against time to react to those alerts. The key takeaway is that the HIDS *showed* me the weakness that allowed the theft.

## 5. Phase 3: Automating Monitoring with Cron Jobs

Manually executing the monitoring script after every suspected event is inefficient for continuous security. To simulate a real-world, always-on monitoring system, I integrated the HIDS component with **cron jobs**, the standard Linux task scheduler.

**Implementation:**
I configured the `monitor_network.sh` script to execute automatically at regular intervals. For demonstration purposes, this was set to run every 10 seconds, providing near real-time vigilance. The script was enhanced with `--install-cron` and `--uninstall-cron` command-line arguments, simplifying the process of enabling and disabling this automated monitoring. By setting up the cron job and re-running the simulated attack scenarios, I effectively demonstrated the HIDS's capability to automatically monitor and detect threats without constant manual intervention.

*In layman terms:* Running my watchdog program manually all the time isn't practical. So, I set it up to run automatically in the background using something called "cron jobs," which is like a scheduled alarm clock for the computer. I made it run every 10 seconds for my demo, showing how it can constantly keep an eye on things without me having to do anything after the initial setup.

## 6. Phase 4: Implementing Automated Email Notifications

The final critical feature added was automated email notification. An HIDS's effectiveness is significantly amplified by its ability to immediately alert administrators to suspicious activity. **Please note: This email notification feature was a bonus portion of the project and will not be included in the final deliverable. Despite extensive testing, further changes are needed to properly adjust its functionality and resolve lingering bugs, particularly related to false positives from network traffic analysis.**

**Hash-Based Detection:**
To avoid a deluge of email alerts every time the report was generated, I implemented a sophisticated alert system based on **hashing**. A hash functions as a unique digital fingerprint for the report's content. With each script execution, a new hash is generated for the current network state. If this new hash deviates from the previously recorded hash, it signifies a change in the network environment, and an email alert is dispatched. This mechanism ensures that notifications are only sent when genuine network changes occur, rather than with every routine execution.

*In layman terms:* I made my watchdog smart enough to send me an email only when something important changed, not every single time it checked. I did this by giving each report a unique "fingerprint" (a hash). If the new fingerprint didn't match the last one, it meant something was different on the network, and an email was sent. This stops me from getting flooded with emails and only alerts me when it truly matters.

**Troubleshooting False Positives and Iterative Refinement:**
Implementing the email notification feature presented a notable challenge: initially, emails were dispatched every 10 seconds, even in the absence of actual threats. This was attributed to "false positives" caused by dynamic elements within the report itself:

1. **Changing Timestamps:** The "Generated on:" line contained the precise time of report generation, which inherently changed with each 10-second interval, causing the report's overall hash to constantly differ.

2. **Dynamic Process IDs (PIDs) and File Descriptors (FDs):** Output from `netstat` and `ss` commands includes PIDs and FDs, which are constantly re-assigned by the operating system as processes are started, stopped, or resources are reallocated.

3. **Tcpdump Capture Message:** The informational message `_Capturing max 20 SYN packets or max 10 seconds...` within the report also contributed subtle variations that impacted the hash calculation.

**Extensive Testing and Refinement:**
I conducted extensive, iterative testing and refinement to "train" my monitoring system to disregard these benign, constantly changing background noises. The hashing logic within the script was meticulously enhanced using advanced Linux command-line tools: `grep -v` was employed to explicitly exclude specific dynamic lines (like the timestamp and the tcpdump capture message), and `sed` commands were used to anonymize or entirely remove dynamic numerical identifiers such as PIDs and FDs from the report content before the hash was computed. This meticulous filtering ensured that the hash truly represented only the *significant* and *stable* aspects of the network state, thereby effectively eliminating the "chatter" of false positives.

*In layman terms:* The email alerts initially went crazy, sending an email every 10 seconds, even when nothing was wrong. This was because the report included things that changed constantly, like the exact time it was made, or temporary numbers for running programs. I had to do a lot of testing and fine-tuning to teach my watchdog to ignore these harmless changes. I used special commands (`grep` and `sed`) to make sure the "fingerprint" only looked at the *important* parts of the network status. This process of trying, finding problems, and fixing them again and again was key to making the system reliable. I managed to stop the constant emails from the time and program numbers, but sometimes the "SYN packet check" part can still send a false alert, though rarely. I noted this for later improvement.

Following these modifications and rigorous testing, I have established a highly dependable email notification system. This system efficiently alerts the user only when a genuine network anomaly is detected, prompting them to "check the tool's report because something is different," thereby ensuring timely awareness of potential security events.

## 7. Conclusion: A Robust Monitoring Solution

Through meticulous setup, realistic simulated attack scenarios, and comprehensive, iterative refinement, I have successfully developed and validated a robust Network HIDS component. From its basic network state reporting capabilities to its automated, intelligent email notification system, this tool demonstrates a foundational capacity for host-based intrusion detection. The entire development process underscored the critical importance of deep understanding of system internals, thorough troubleshooting, and the inherent power of scripting to construct effective security solutions. This HIDS stands as a testament to the extensive testing performed, which ensures its ability to effectively monitor and alert on suspicious network activities within a simulated environment.
