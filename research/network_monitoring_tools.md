# Network Monitoring Basics
Research by Jay

Purpose: Identify and explain tools to monitor network traffic and activity

## `netstat` (Network Statistics)

* **Command:** `sudo netstat -tulnp`
* **Key Output to Watch For:**
    * `LISTEN` state for TCP: Indicates open ports waiting for connections.
    * `Local Address:Port`: See which IPs/ports are exposed (`0.0.0.0` means public, `127.0.0.1` means local only).
    * `PID/Program name`: Identify the application behind an open port.
* **Vital For:** Discovering exposed services, spotting unexpected open ports (potential security risks), and initial network troubleshooting on older systems.

---

## `ss` (Socket Statistics)

* **Command:** `sudo ss -tulnp`
* **Key Output to Watch For:**
    * Similar to `netstat`, look for `LISTEN` ports and their `Local Address:Port` and `Process`.
    * Non-standard or unexpected listening ports.
* **Vital For:** Identifying exposed services, quick security checks, and detailed network analysis on modern Linux systems, especially under heavy load.

---

## `netstat` vs. `ss` Comparison

`ss` is generally **faster and more efficient** than `netstat` because it queries the kernel directly. `netstat` is older and parses `/proc/net` files, making it slower. `ss` also offers **more detailed information** (like TCP timers) and better built-in filtering. Use `netstat` for older systems or if specifically required; otherwise, `ss` is the **recommended modern tool**.

---

## `ping` (Packet Internet Groper)

* **Command:** `ping -c 4 google.com`
* **Key Output to Watch For:**
    * `time=X ms`: **Low values are good**; high values indicate latency/slow connection.
    * `% packet loss`: **Should be 0%**; any loss indicates network problems.
    * `rtt min/avg/max/mdev`: Shows consistency of connection. High `mdev` means instability.
* **Vital For:** Quick connectivity checks, diagnosing reachability issues, and assessing network performance/stability.

---

## `ip a` (IP Address / Interface Information)

* **Command:** `ip a`
* **Key Output to Watch For:**
    * `state UP`: Confirms the network interface is active and ready.
    * `<UP,LOWER_UP>`: Ensures both the interface and its physical link are active.
    * `inet [IPv4 Address]/[Subnet Mask]`: Verify correct IP address assignment.
    * `link/ether [MAC Address]`: Hardware address for identification.
* **Vital For:** Verifying active network interfaces, diagnosing basic connectivity problems (e.g., interface `DOWN`), and confirming correct IP addresses.

## `iftop` (Interface TOP)

* **Command:** `sudo iftop -i eth0` (Replace `eth0` with your actual network interface, e.g., `enp0s3`, `wlan0`).
* **Key Output to Watch For:**
    * **Bandwidth spikes:** Unusually high transfer rates, especially to/from unfamiliar IP addresses.
    * **Top talkers:** Which IP addresses are consuming the most bandwidth.
* **Vital For:** Spotting abnormal data transfer, identifying bandwidth hogs, and quickly seeing active connections and their data volume. Requires `sudo` and often needs to be installed (`sudo apt install iftop`).

---

## `nethogs` (Net Hogs)

* **Command:** `sudo nethogs`
* **Key Output to Watch For:**
    * **Unfamiliar processes:** Programs you don't recognize sending or receiving data.
    * **High traffic from unexpected apps:** E.g., a text editor using gigabytes of data.
    * `SENT`/`RECEIVED` columns: See real-time data rates for each process.
* **Vital For:** Identifying which specific applications are generating network traffic, detecting unexpected background communications (potential malware, data exfiltration), and troubleshooting application-level network issues. Requires `sudo` and often needs to be installed (`sudo apt install nethogs`).

---

## `tcpdump` (Packet Sniffer)

* **Basic Command:** `sudo tcpdump -i eth0` (Captures all traffic on `eth0`).

* **Filtered Capture Example (by port):**
    This example captures only traffic on port 80 (HTTP), which is useful for focusing on web traffic.
    ```bash
    sudo tcpdump -i eth0 port 80
    ```
    **Example Output of Filtered Capture:**
    ```
    tcpdump: verbose output suppressed, use -v[v]... for full protocol decode
    listening on eth0, link-type EN10MB (Ethernet), snapshot length 262144 bytes
    11:39:31.807534 IP 172.29.131.94.43332 > par21s22-in-f14.1e100.net.http: Flags [S], seq 3486941879, win 65160, options [mss 1448,sackOK,TS val 1501392614 ecr 0,nop,wscale 7], length 0
    11:39:31.829015 IP par21s22-in-f14.1e100.net.http > 172.29.131.94.43332: Flags [S.], seq 2161963522, ack 3486941880, win 65535, options [mss 1412,sackOK,TS val 1617952994 ecr 1501392614,nop,wscale 8], length 0
    11:39:31.829274 IP 172.29.131.94.43332 > par21s22-in-f14.1e100.net.http: Flags [.], ack 1, win 510, options [nop,nop,TS val 1501392636 ecr 1617952994], length 0
    11:39:31.829621 IP 172.29.131.94.43332 > par21s22-in-f14.1e100.net.http: Flags [P.], seq 1:74, ack 1, win 510, options [nop,nop,TS val 1501392637 ecr 1617952994], length 73: HTTP: GET / HTTP/1.1
    11:39:31.845945 IP par21s22-in-f14.1e100.net.http > 172.29.131.94.43332: Flags [.], ack 74, win 1050, options [nop,nop,TS val 1617953010 ecr 1501392637], length 0
    11:39:31.853544 IP par21s22-in-f14.1e100.net.http > 172.29.131.94.43332: Flags [P.], seq 1:774, ack 74, win 1050, options [nop,nop,TS val 1617953017 ecr 1501392637], length 773: HTTP: HTTP/1.1 301 Moved Permanently
    11:39:31.853578 IP 172.29.131.94.43332 > par21s22-in-f14.1e100.net.http: Flags [.], ack 774, win 504, options [nop,nop,TS val 1501392660 ecr 1617953017], length 0
    11:39:31.853935 IP 172.29.131.94.43332 > par21s22-in-f14.1e100.net.http: Flags [F.], seq 74, ack 774, win 504, options [nop,nop,TS val 1501392661 ecr 1617953017], length 0
    11:39:31.869490 IP par21s22-in-f14.1e100.net.http > 172.29.131.94.43332: Flags [F.], seq 774, ack 75, win 1050, options [nop,nop,TS val 1617953032 ecr 1501392661], length 0
    11:39:31.869522 IP 172.29.131.94.43332 > par21s22-in-f14.1e100.net.http: Flags [.], ack 775, win 504, options [nop,nop,TS val 1501392676 ecr 1617953032], length 0
    ```

* **Key Output to Watch For:**
    * **Suspicious connections:** Traffic to/from unknown IPs or unusual ports.
    * **Clear-text credentials:** If you see passwords in unencrypted traffic.
    * **High volume of specific packets:** E.g., many SYN packets (DDoS attempt).
* **Vital For:** In-depth analysis of suspicious traffic, debugging network problems, and security investigations. Can save captures to a `.pcap` file (`-w filename.pcap`) for later analysis with tools like Wireshark. Requires `sudo`.

---

## `traceroute` (Trace Route)

* **Command:** `traceroute 8.8.8.8` (Traces route to Google's DNS server).
* **Key Output to Watch For:**
    * **Long delays (high times):** Indicates network congestion or problems at a specific hop/router.
    * **Asterisks (`*`):** Represents no response from a hop, suggesting a firewall, dropped packets, or an unreachable router.
    * **Unexpected paths:** If the route takes an unusual path or goes through unfamiliar networks.
* **Vital For:** Diagnosing network latency issues, identifying bottlenecks, and mapping network paths to a destination.

---

## `mtr` (My Traceroute)

* **Command:** `mtr 1.1.1.1` (Continuously pings and traces route to Cloudflare DNS).
* **Key Output to Watch For:**
    * **Packet Loss (%) column:** Non-zero values at specific hops indicate network issues (e.g., overloaded router).
    * **Loss rate (Av. Loss):** Average packet loss over time for each hop.
    * **Last/Avg/Best/Wrst columns:** Detailed latency statistics for each hop, showing consistency.
* **Vital For:** Pinpointing exactly where packet loss or latency is occurring on a network path, more reliable diagnosis than `ping` or `traceroute` alone for intermittent issues. Often needs to be installed (`sudo apt install mtr`).

---

## `watch` (Execute a Program Periodically)

* **Command:** `watch -n 2 netstat -plant`
    * `watch`: The command itself.
    * `-n 2`: Refreshes the output every 2 seconds.
    * `netstat -plant`: The command that `watch` will run repeatedly.
* **Key Output to Watch For:**
    * **Dynamic changes:** See connections appear/disappear, states change (e.g., from `SYN_SENT` to `ESTABLISHED`).
    * **Connection spikes:** Rapid increase in connections, possibly indicating a brute-force attack or a sudden traffic surge.
    * **Stuck states:** Connections remaining in
---

## Real-time Anomaly Detection

Real-time anomaly detection in network monitoring means continuously watching live network traffic and system states to immediately spot anything unusual or unexpected. These 'anomalies' can be early signs of security threats, misconfigurations, or performance issues.

* **How it Works:** We achieve this by looking for deviations from a defined 'normal' behavior, often using baseline comparisons and live traffic analysis.

### Detecting Repeated SYN Packets (Potential DoS/DDoS)

* **Key Output to Watch For:**
    * **High Volume of SYN Packets:** Using `tcpdump`, a rapid and sustained increase in `SYN` (synchronize) packets, especially without corresponding acknowledgments, suggests a SYN flood attack.
    * **Connection Spikes/Stuck States:** Observing `netstat` or `ss` output with `watch` for a sudden surge in connections or many connections stuck in `SYN_RECV` states (indicating an incomplete handshake) can also signal a brute-force or Denial-of-Service attempt.
* **Vital For:** Immediately identifying network-based attacks designed to overwhelm or disrupt services.

### Detecting Unknown Services (Potential Backdoors/Malware)

* **Methodology:**
    * **Baseline Comparison:** We maintain a `known_ports.txt` file listing all legitimate and expected listening ports on the system.
    * **Live Port Scan:** A custom Bash script (`detect_unknown_ports.sh`) periodically queries the system's live listening ports using `netstat` or `ss`.
    * **Anomaly Flagging:** The script then compares the live list against the `known_ports.txt` baseline. Any port found listening that is *not* in the baseline is flagged as an unknown or suspicious service.
* **Key Output to Watch For:**
    * **"ALERT: Suspicious or unknown listening ports found!"** message from the `detect_unknown_ports.sh` script, followed by the listed unfamiliar port numbers.
    * The appearance of unexpected `LISTEN` states for unfamiliar PIDs/Program names in `netstat` or `ss` output.
* **Vital For:** Uncovering unauthorized applications, backdoors, or malware attempting to establish covert communication channels (Command and Control).

### Detecting High Traffic and Unknown IP Connections

High or unusual network traffic, or connections to unfamiliar IPs, can indicate data exfiltration, C2 communication, or other malicious activity.

* **High Traffic:** Use `iftop` to spot bandwidth spikes (e.g., `sudo iftop -i eth0`) or `nethogs` (`sudo nethogs`) to see which processes are using unusual amounts of data. A sudden, sustained increase from an unexpected process is suspicious.
* **Unknown IPs:** Examine `netstat -antp` or `ss -antp` output for `ESTABLISHED` connections to unfamiliar "Foreign Addresses." These might be to command-and-control servers or other malicious infrastructure. You can then use tools like `whois` or online IP reputation checkers to investigate these IPs.

### Recognizing Potential Malware or Lateral Movement

Interpreting combined anomalies is key:

* **Malware:** An **unknown listening port** found by your script, combined with **high outgoing traffic** from an unfamiliar process (seen via `nethogs`), is a strong indicator of malware (e.g., a backdoor exfiltrating data). Connections to known malicious IPs also point to malware.
* **Lateral Movement:** Look for **unusual internal connections** (e.g., SSH, RDP, or SMB) between machines that don't normally communicate, as seen in `netstat`/`ss`. A spike in traffic between internal hosts on `iftop` might also suggest data transfer or attack tools being moved between compromised systems.
