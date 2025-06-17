# Network Monitoring Basics
# Research by Jay
# Purpose: Identify and explain tools to monitor network traffic and activity

---

## Key Tool: `netstat` (Network Statistics)

`netstat` is a traditional command for viewing network connections, routing tables, and interface stats. It helps identify open ports and what's using them.

* **Command:** `sudo netstat -tulnp`
* **Key Output to Watch For:**
    * `LISTEN` state for TCP: Indicates open ports waiting for connections.
    * `Local Address:Port`: See which IPs/ports are exposed (`0.0.0.0` means public, `127.0.0.1` means local only).
    * `PID/Program name`: Identify the application behind an open port.
* **Vital For:** Discovering exposed services, spotting unexpected open ports (potential security risks), and initial network troubleshooting on older systems.

---

## Key Tool: `ss` (Socket Statistics)

`ss` is the modern, faster alternative to `netstat` for displaying detailed socket statistics. It's crucial for quick, efficient network assessment.

* **Command:** `sudo ss -tulnp`
* **Key Output to Watch For:**
    * Similar to `netstat`, look for `LISTEN` ports and their `Local Address:Port` and `Process`.
    * Non-standard or unexpected listening ports.
* **Vital For:** Identifying exposed services, quick security checks, and detailed network analysis on modern Linux systems, especially under heavy load.

---

## `netstat` vs. `ss` Comparison

`ss` is generally **faster and more efficient** than `netstat` because it queries the kernel directly. `netstat` is older and parses `/proc/net` files, making it slower. `ss` also offers **more detailed information** (like TCP timers) and better built-in filtering. Use `netstat` for older systems or if specifically required; otherwise, `ss` is the **recommended modern tool**.

---

## Key Tool: `ping` (Packet Internet Groper)

`ping` tests basic network connectivity to a host and measures network latency.

* **Command:** `ping -c 4 google.com`
* **Key Output to Watch For:**
    * `time=X ms`: **Low values are good**; high values indicate latency/slow connection.
    * `% packet loss`: **Should be 0%**; any loss indicates network problems.
    * `rtt min/avg/max/mdev`: Shows consistency of connection. High `mdev` means instability.
* **Vital For:** Quick connectivity checks, diagnosing reachability issues, and assessing network performance/stability.

---

## Key Tool: `ip a` (IP Address / Interface Information)

`ip a` displays detailed information about all network interfaces on your system. It's essential for verifying network adapter status and IP configurations.

* **Command:** `ip a`
* **Key Output to Watch For:**
    * `state UP`: Confirms the network interface is active and ready.
    * `<UP,LOWER_UP>`: Ensures both the interface and its physical link are active.
    * `inet [IPv4 Address]/[Subnet Mask]`: Verify correct IP address assignment.
    * `link/ether [MAC Address]`: Hardware address for identification.
* **Vital For:** Verifying active network interfaces, diagnosing basic connectivity problems (e.g., interface `DOWN`), and confirming correct IP addresses.

## Key Tool: `iftop` (Interface TOP)

`iftop` provides a real-time, visual overview of network bandwidth usage per connection on a specific interface. It's like `top` for your network traffic.

* **Command:** `sudo iftop -i eth0` (Replace `eth0` with your actual network interface, e.g., `enp0s3`, `wlan0`).
* **Key Output to Watch For:**
    * **Bandwidth spikes:** Unusually high transfer rates, especially to/from unfamiliar IP addresses.
    * **Top talkers:** Which IP addresses are consuming the most bandwidth.
* **Vital For:** Spotting abnormal data transfer, identifying bandwidth hogs, and quickly seeing active connections and their data volume. Requires `sudo` and often needs to be installed (`sudo apt install iftop`).

---

## Key Tool: `nethogs` (Net Hogs)

`nethogs` shows real-time network bandwidth usage **per process**, similar to how `top` shows CPU/memory per process.

* **Command:** `sudo nethogs`
* **Key Output to Watch For:**
    * **Unfamiliar processes:** Programs you don't recognize sending or receiving data.
    * **High traffic from unexpected apps:** E.g., a text editor using gigabytes of data.
    * `SENT`/`RECEIVED` columns: See real-time data rates for each process.
* **Vital For:** Identifying which specific applications are generating network traffic, detecting unexpected background communications (potential malware, data exfiltration), and troubleshooting application-level network issues. Requires `sudo` and often needs to be installed (`sudo apt install nethogs`).

---

## Key Tool: `tcpdump` (Packet Sniffer)

`tcpdump` is a powerful command-line packet analyzer. It captures and displays network traffic that passes through an interface.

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

## Key Tool: `traceroute` (Trace Route)

`traceroute` tracks the path that data packets take to reach a destination host, showing each "hop" (router) along the way and the time taken for each hop.

* **Command:** `traceroute 8.8.8.8` (Traces route to Google's DNS server).
* **Key Output to Watch For:**
    * **Long delays (high times):** Indicates network congestion or problems at a specific hop/router.
    * **Asterisks (`*`):** Represents no response from a hop, suggesting a firewall, dropped packets, or an unreachable router.
    * **Unexpected paths:** If the route takes an unusual path or goes through unfamiliar networks.
* **Vital For:** Diagnosing network latency issues, identifying bottlenecks, and mapping network paths to a destination.

---

## Key Tool: `mtr` (My Traceroute)

`mtr` combines the functionality of `ping` and `traceroute` into a single, continuously updating real-time tool, providing statistics on packet loss and latency for each hop.

* **Command:** `mtr 1.1.1.1` (Continuously pings and traces route to Cloudflare DNS).
* **Key Output to Watch For:**
    * **Packet Loss (%) column:** Non-zero values at specific hops indicate network issues (e.g., overloaded router).
    * **Loss rate (Av. Loss):** Average packet loss over time for each hop.
    * **Last/Avg/Best/Wrst columns:** Detailed latency statistics for each hop, showing consistency.
* **Vital For:** Pinpointing exactly where packet loss or latency is occurring on a network path, more reliable diagnosis than `ping` or `traceroute` alone for intermittent issues. Often needs to be installed (`sudo apt install mtr`).

---

## Key Tool: `watch` (Execute a Program Periodically)

`watch` is a utility that runs a specified command repeatedly and displays its output in full screen. It's not a monitoring tool itself but is incredibly useful for **real-time monitoring** with other commands.

* **Command:** `watch -n 2 netstat -plant`
    * `watch`: The command itself.
    * `-n 2`: Refreshes the output every 2 seconds.
    * `netstat -plant`: The command that `watch` will run repeatedly.
* **Key Output to Watch For:**
    * **Dynamic changes:** See connections appear/disappear, states change (e.g., from `SYN_SENT` to `ESTABLISHED`).
    * **Connection spikes:** Rapid increase in connections, possibly indicating a brute-force attack or a sudden traffic surge.
    * **Stuck states:** Connections remaining in unusual states for too long (e.g., `SYN_RECV`, `CLOSE_WAIT`).
* **Vital For:** Continuous, real-time observation of network activity, quickly catching transient events, and dynamic troubleshooting of network connections. Can be used with almost any command (e.g., `watch -n 1 'df -h'`).