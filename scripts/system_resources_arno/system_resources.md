_Generated on: [Tue 24 Jun 13:39:57 BST 2025]

System Uptime: 0 days, 13 hours, 38 minutes
## CPU Monitoring
```bash
CPU Usage: 🟢 21.1% 🟢
Cores: 2, Load Average : 0.14 (1min), 0.28 (5min), 0.22 (15min)
```
## Processes Monitoring
Total running processes: 224  
Find below the heaviest processes, sorted by CPU and RAM consuming :  
```bash

TOP CPU PROCESS					    TOP MEMORY PROCESS
USER         PID %CPU %MEM COMMAND                USER         PID %CPU %MEM COMMAND
achansar    2022  3.5 27.0 code                   achansar    2022  3.5 27.0 code
achansar    1955  1.4  8.7 code                   achansar    1955  1.4  8.7 code
achansar    1441  0.4  0.7 xfwm4                  achansar    1906  0.2  5.3 code
achansar    1496  0.3  0.7 wrapper-2.0            achansar    2073  0.0  5.1 code
achansar    1906  0.2  5.3 code                   achansar    2091  0.0  3.1 code
achansar    2206  0.2  2.8 code                   achansar    2206  0.2  2.8 code
```
Performing YARA check for suspicious processes...  
 🟢 No pattern found 🟢

## Memory Monitoring
```bash
Memory Usage: 78.48%     Swap Usage: 79.50%
Cache: 451MB (31.51%)
```
🔴 Consider clearing cache 🔴  
## Disk Usage
sda1: 81% used (15G/20G)  
⚠️ Warning : sda1 is over 80% full (81%)  
Here's the detailed use of your computer memory :  
```bash
Filesystem     Type      Size  Used Avail Use% Mounted on
udev           devtmpfs  651M     0  651M   0% /dev
tmpfs          tmpfs     144M  1.2M  143M   1% /run
/dev/sda1      ext4       20G   15G  3.7G  81% /
tmpfs          tmpfs     716M   67M  650M  10% /dev/shm
tmpfs          tmpfs     5.0M     0  5.0M   0% /run/lock
tmpfs          tmpfs     1.0M     0  1.0M   0% /run/credentials/systemd-journald.service
tmpfs          tmpfs     716M   32K  716M   1% /tmp
tmpfs          tmpfs     1.0M     0  1.0M   0% /run/credentials/getty@tty1.service
tmpfs          tmpfs     144M  128K  144M   1% /run/user/1000
```
Advice: Consider cleaning up large unused files, old logs, or uninstalling unnecessary applications.  
