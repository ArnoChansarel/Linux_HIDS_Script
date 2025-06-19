# 🛡️ Network Monitoring Report
_Generated on: Thu Jun 19 09:15:37 CEST 2025_

---

## 🔒 Listening Ports and Services
```bash
Active Internet connections (only servers)
Proto Recv-Q Send-Q Local Address           Foreign Address         State       PID/Program name    
tcp        0      0 127.0.0.1:8461          0.0.0.0:*               LISTEN      207/python3         
tcp        0      0 0.0.0.0:80              0.0.0.0:*               LISTEN      274/nginx: master p 
tcp        0      0 127.0.0.53:53           0.0.0.0:*               LISTEN      172/systemd-resolve 
tcp        0      0 10.255.255.254:53       0.0.0.0:*               LISTEN      -                   
tcp        0      0 127.0.0.54:53           0.0.0.0:*               LISTEN      172/systemd-resolve 
tcp6       0      0 :::80                   :::*                    LISTEN      274/nginx: master p 
udp        0      0 127.0.0.54:53           0.0.0.0:*                           172/systemd-resolve 
udp        0      0 127.0.0.53:53           0.0.0.0:*                           172/systemd-resolve 
udp        0      0 10.255.255.254:53       0.0.0.0:*                           -                   
udp        0      0 127.0.0.1:323           0.0.0.0:*                           -                   
udp6       0      0 ::1:323                 :::*                                -                   
```

## 🔗 Active Network Connections
```bash
Netid State  Recv-Q Send-Q  Local Address:Port Peer Address:PortProcess                                                                                                                                                                                                                                                                                                                                                                                                        
udp   UNCONN 0      0          127.0.0.54:53        0.0.0.0:*    users:(("systemd-resolve",pid=172,fd=16))                                                                                                                                                                                                                                                                                                                                                                     
udp   UNCONN 0      0       127.0.0.53%lo:53        0.0.0.0:*    users:(("systemd-resolve",pid=172,fd=14))                                                                                                                                                                                                                                                                                                                                                                     
udp   UNCONN 0      0      10.255.255.254:53        0.0.0.0:*                                                                                                                                                                                                                                                                                                                                                                                                                  
udp   UNCONN 0      0           127.0.0.1:323       0.0.0.0:*                                                                                                                                                                                                                                                                                                                                                                                                                  
udp   UNCONN 0      0               [::1]:323          [::]:*                                                                                                                                                                                                                                                                                                                                                                                                                  
tcp   LISTEN 0      100         127.0.0.1:8461      0.0.0.0:*    users:(("mta-sts-daemon",pid=207,fd=46))                                                                                                                                                                                                                                                                                                                                                                      
tcp   LISTEN 0      511           0.0.0.0:80        0.0.0.0:*    users:(("nginx",pid=295,fd=5),("nginx",pid=294,fd=5),("nginx",pid=293,fd=5),("nginx",pid=291,fd=5),("nginx",pid=290,fd=5),("nginx",pid=289,fd=5),("nginx",pid=287,fd=5),("nginx",pid=286,fd=5),("nginx",pid=285,fd=5),("nginx",pid=283,fd=5),("nginx",pid=282,fd=5),("nginx",pid=281,fd=5),("nginx",pid=279,fd=5),("nginx",pid=278,fd=5),("nginx",pid=277,fd=5),("nginx",pid=276,fd=5),("nginx",pid=274,fd=5))
tcp   LISTEN 0      4096    127.0.0.53%lo:53        0.0.0.0:*    users:(("systemd-resolve",pid=172,fd=15))                                                                                                                                                                                                                                                                                                                                                                     
tcp   LISTEN 0      1000   10.255.255.254:53        0.0.0.0:*                                                                                                                                                                                                                                                                                                                                                                                                                  
tcp   LISTEN 0      4096       127.0.0.54:53        0.0.0.0:*    users:(("systemd-resolve",pid=172,fd=17))                                                                                                                                                                                                                                                                                                                                                                     
tcp   LISTEN 0      511              [::]:80           [::]:*    users:(("nginx",pid=295,fd=6),("nginx",pid=294,fd=6),("nginx",pid=293,fd=6),("nginx",pid=291,fd=6),("nginx",pid=290,fd=6),("nginx",pid=289,fd=6),("nginx",pid=287,fd=6),("nginx",pid=286,fd=6),("nginx",pid=285,fd=6),("nginx",pid=283,fd=6),("nginx",pid=282,fd=6),("nginx",pid=281,fd=6),("nginx",pid=279,fd=6),("nginx",pid=278,fd=6),("nginx",pid=277,fd=6),("nginx",pid=276,fd=6),("nginx",pid=274,fd=6))
```

## 🚩 Suspicious Open Ports (>1024)
```bash
tcp        0      0 127.0.0.1:8461          0.0.0.0:*               LISTEN      207/python3         
```

## ⚠️ Quick SYN Packet Check (tcpdump)
_Capturing max 20 SYN packets or max 5 seconds..._
```bash
      1 
```

## ✅ Summary and Recommendations
- Review listening ports for unknown or unexpected services.
- High numbered ports (>1024) might be unusual and worth investigating.
- Frequent SYN packets from same IP may indicate scanning or attack attempts.
- Keep tcpdump and packet capturing commands optional due to permissions and runtime.

Report generated. Review and investigate as needed.
