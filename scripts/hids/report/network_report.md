# 🛡️ Network Monitoring Report
_Generated on: Tue 24 Jun 14:32:23 BST 2025_

---

## 🔒 Listening Ports and Services
```bash
Active Internet connections (only servers)
Proto Recv-Q Send-Q Local Address           Foreign Address         State       PID/Program name    
udp        0      0 192.168.12.131:68       0.0.0.0:*                           1374/dhcpcd: [BOOTP 
udp6       0      0 fe80::8b60:1b66:eaa:546 :::*                                1040/dhcpcd: [DHCP6 
```
## 🔗 Active Network Connections
```bash
Netid State  Recv-Q Send-Q                    Local Address:Port   Peer Address:PortProcess                          
udp   UNCONN 0      0                        192.168.12.131:68          0.0.0.0:*    users:(("dhcpcd",pid=1374,fd=3))
udp   UNCONN 0      0      [fe80::8b60:1b66:eaa5:f258]%eth0:546            [::]:*    users:(("dhcpcd",pid=1040,fd=3))
tcp   ESTAB  0      0                        192.168.12.131:41882 52.178.17.235:443  users:(("code",pid=1844,fd=16)) 
```
## 🚩 Suspicious Open Ports (>1024)
```bash
```
## ⚠️ Quick SYN Packet Check (tcpdump)
_Capturing max 20 SYN packets or max 10 seconds...
```bash
```
## ✅ Summary and Recommendations
- Review unknown services listening on ports.
- High ports may suggest custom apps or malware.
- Repeated SYN packets may indicate scanning.
