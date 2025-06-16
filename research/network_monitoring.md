# Network Monitoring Basics

## Key Tool: `ss` (Socket Statistics)

The `ss` command is a powerful utility for investigating network sockets, showing active connections and listening ports. It's essential for understanding what services are exposed on the network and identifying potential security risks.

### `ss -tulnp` Command Explanation

This specific combination of flags provides a comprehensive view of listening TCP and UDP ports, along with the processes using them.

* `ss`: The main command, short for "Socket Statistics."
* `-t`: Filters the output to show only **TCP** (Transmission Control Protocol) sockets.
* `-u`: Filters the output to show only **UDP** (User Datagram Protocol) sockets.
* `-l`: Shows only **listening** sockets – these are ports that are open and waiting for incoming connections.
* `-n`: Displays **numeric** port numbers and IP addresses, rather than trying to resolve them into names, which makes the output faster and clearer.
* `-p`: Shows the **process ID (PID)** and the **program name** that is using the socket. This is crucial for knowing which application owns an open port. (Note: Running with `sudo` often provides full process names).

### Example Output and Analysis (from my WSL test):

```text
Netid State  Recv-Q Send-Q   Local Address:Port    Peer Address:Port Process
udp  UNCONN 0      0        127.0.0.54:53         0.0.0.0:*
udp  UNCONN 0      0        127.0.0.53%lo:53      0.0.0.0:*
udp  UNCONN 0      0        10.255.255.254:53     0.0.0.0:*
udp  UNCONN 0      0        127.0.0.1:323         0.0.0.0:*
udp  UNCONN 0      0        [::1]:323             [::]:*
tcp  LISTEN 0      1000     10.255.255.254:53     0.0.0.0:*
tcp  LISTEN 0      4096     127.0.0.54:53         0.0.0.0:*
tcp  LISTEN 0      10       127.0.0.1:25          0.0.0.0:*
tcp  LISTEN 0      100      127.0.0.1:8461        0.0.0.0:*
tcp  LISTEN 0      10       127.0.0.1:587         0.0.0.0:*
tcp  LISTEN 0      4096     127.0.0.53%lo:53      0.0.0.0:*
```

### Concise Output Explanation of `ss -tulnp`

Understanding the output columns helps in **quick network assessment**:

1.  **`Netid`**: Indicates the network protocol: **`udp`** (connectionless) or **`tcp`** (connection-oriented).

2.  **`State`**:
    * **`LISTEN` (TCP)**: The port is **open and actively waiting for incoming connections**. This is a **key indicator of exposed services**.
    * **`UNCONN` (UDP)**: The UDP socket is open and ready for data, but **not actively connected** to a specific peer.

3.  **`Recv-Q` / `Send-Q`**: Data queued for receiving/sending. Usually **`0` for listening ports**.

4.  **`Local Address:Port`**: **Your system's IP address** and the **port** the service is listening on.
    * **`127.0.0.1` (`[::1]`)**: **Localhost**; service is **only accessible from within your system** (secure for internal services).
    * **`10.x.x.x` (private IPs)**: Internal network address, potentially accessible from other machines in your local/virtual network.
    * **Common Ports**: **`:53`** (DNS), **`:25`** (SMTP), **`:587`** (SMTP Submission), **`:323`** (NTP). **Non-standard ports** (like `:8461`) **require investigation**.

5.  **`Peer Address:Port`**: For listening sockets, **`0.0.0.0:*`** means listening from any remote address and port.

6.  **`Process`**: (Requires `sudo`) Shows the **program's PID and name** using the socket, helping identify the source of the open port.

---

### Why this command is vital for Network Monitoring:

`ss -tulnp` is a **fundamental tool** for:
* **Identifying unexpected open ports**, which could indicate vulnerabilities or malicious activity.
* **Understanding which services are exposed** and accessible on your network.
* Performing initial **security assessments** and **troubleshooting network-related issues**.

---

## Key Tool: `ping` (Packet InterNet Groper)

The `ping` command is a fundamental utility used to **test connectivity** to other network devices or servers and to **measure network latency**. It sends small data packets to a target and listens for a response, providing quick insight into network health.

### `ping -c 4 google.com` Command Explanation

This command sends a limited number of ICMP (Internet Control Message Protocol) "echo request" packets to a specified host.

* `ping`: The main command.
* `-c 4`: Specifies to send only **4 packets**. This prevents the command from running indefinitely.
* `google.com`: The target hostname or IP address to test connectivity against.

### Example Output and Analysis (from my WSL test):

```text
PING google.com (142.250.179.110) 56(84) bytes of data.
64 bytes from par21s20-in-f14.1e100.net (142.250.179.110): icmp_seq=1 ttl=116 time=20.7 ms
64 bytes from par21s20-in-f14.1e100.net (142.250.179.110): icmp_seq=2 ttl=116 time=20.3 ms
64 bytes from par21s20-in-f14.1e100.net (142.250.179.110): icmp_seq=3 ttl=116 time=21.1 ms
64 bytes from par21s20-in-f14.1e100.net (142.250.179.110): icmp_seq=4 ttl=116 time=20.0 ms

--- google.com ping statistics ---
4 packets transmitted, 4 received, 0% packet loss, time 2999ms
rtt min/avg/max/mdev = 19.953/20.518/21.094/0.421 ms
```

### Key Metrics for Network Monitoring:

1.  **`time=X ms` (Round-Trip Time / Latency)**:
    * This is the duration in milliseconds (`ms`) it took for a packet to travel to the target and receive a response.
    * **Monitoring Insight**: **High `time` values** indicate network congestion, poor routing, or a slow/overloaded target host. Ideal latency is low.

2.  **`X packets transmitted, Y received`**:
    * Shows how many packets were sent versus how many responses were received.
    * **Monitoring Insight**: A discrepancy (e.g., `4 transmitted, 2 received`) means there's **packet loss**.

3.  **`Z% packet loss`**:
    * The percentage of packets that did not receive a response.
    * **Monitoring Insight**: **Any packet loss (greater than 0%)** is a strong indicator of network issues, such as faulty cables, overloaded networks, or misconfigured devices. For critical services, even a small percentage of loss is a problem.

4.  **`rtt min/avg/max/mdev`**:
    * **`min/avg/max`**: The minimum, average, and maximum round-trip times observed during the `ping` session.
    * **`mdev` (mean deviation)**: Indicates the consistency of the response times. A high `mdev` suggests unstable network conditions.
    * **Monitoring Insight**: The **`avg` (average)** `rtt` is your typical latency. A large difference between `min` and `max` (or a high `mdev`) indicates network instability.

### Why this command is vital for Network Monitoring:

`ping` is essential for:
* Quickly verifying **basic network connectivity**.
* Diagnosing **network reachability issues**.
* Assessing **network performance** (latency and stability).
* Identifying **packet loss**, which can severely impact application performance and reliability.

---

## Key Tool: `ip a` (IP Address / Interface Information)

The `ip a` command (short for `ip address show`) is used to display detailed information about all network interfaces on your system. This is crucial for verifying that network adapters are operational, have the correct IP addresses, and are ready for communication.

### `ip a` Command Explanation

This command provides a comprehensive overview of your system's network interfaces, including their status, assigned IP addresses (both IPv4 and IPv6), and hardware (MAC) addresses.

* `ip`: The main utility for showing and manipulating routing, devices, policy routing and tunnels.
* `a`: Short for `address`, indicating we want to see address information for interfaces.

### Example Output and Analysis (from my WSL test):

```text
1: lo: <LOOPBACK,UP,LOWER_UP> mtu 65536 qdisc noqueue state UNKNOWN group default qlen 1000
    link/loopback 00:00:00:00:00:00 brd 00:00:00:00:00:00
    inet 127.0.0.1/8 scope host lo
       valid_lft forever preferred_lft forever
    inet 10.255.255.254/32 brd 10.255.255.254 scope global lo
       valid_lft forever preferred_lft forever
    inet6 ::1/128 scope host
       valid_lft forever preferred_lft forever
2: eth0: <BROADCAST,MULTICAST,UP,LOWER_UP> mtu 1488 qdisc mq state UP group default qlen 1000
    link/ether 00:15:5d:11:8b:d1 brd ff:ff:ff:ff:ff:ff
    inet 172.29.131.94/20 brd 172.29.143.255 scope global eth0
       valid_lft forever preferred_lft forever
    inet6 fe80::215:5dff:fe11:8bd1/64 scope link
       valid_lft forever preferred_lft forever
```

### Key Metrics for Network Monitoring:

1.  **Interface Name (`lo`, `eth0`, etc.)**:
    * **`lo` (Loopback)**: A virtual interface for the system to communicate with itself (`127.0.0.1`). Always present and `UP`.
    * **`eth0` (Ethernet)**: Your primary network adapter (virtual in WSL) for external communication.
    * **Monitoring Insight**: Identify all active network interfaces.

2.  **`state UP` (Interface Status)**:
    * **What it is**: Indicates if the network interface is active and ready to transmit/receive data.
    * **Monitoring Insight**: **Crucial for health checks.** If an expected interface shows `state DOWN`, it signifies a network problem (e.g., cable disconnected, driver issue, or administrative shutdown).

3.  **`<UP,LOWER_UP>` (Interface Flags)**:
    * **What it is**: Flags within angle brackets (`<>`) describe the interface's capabilities and current operational state.
    * **`UP`**: The interface is enabled and can process packets.
    * **`LOWER_UP`**: The physical layer (link) of the interface is active.
    * **Monitoring Insight**: Both `UP` and `LOWER_UP` should be present for healthy, connected interfaces.

4.  **`link/ether [MAC Address]`**:
    * **What it is**: The **MAC (Media Access Control) address** of the network interface. This is a unique hardware identifier.
    * **Monitoring Insight**: Useful for network inventory and sometimes for troubleshooting specific hardware issues.

5.  **`inet [IPv4 Address]/[Subnet Mask]`**:
    * **What it is**: The **IPv4 address** assigned to the interface, followed by its subnet mask in CIDR notation (e.g., `/20`).
    * **Monitoring Insight**: Verify that interfaces have the **expected and correct IP addresses**. Incorrect IPs can lead to connectivity problems.

6.  **`inet6 [IPv6 Address]/[Prefix Length]`**:
    * **What it is**: The **IPv6 address** assigned to the interface.
    * **Monitoring Insight**: Essential for monitoring IPv6 network environments.

---

### Why this command is vital for Network Monitoring:

`ip a` is a foundational command for:
* Verifying that network interfaces are **active and configured correctly**.
* **Diagnosing basic connectivity issues** (e.g., if an interface is `DOWN`).
* Confirming **IP address assignments** for troubleshooting and security contexts.
* Understanding the **network footprint** of the system.