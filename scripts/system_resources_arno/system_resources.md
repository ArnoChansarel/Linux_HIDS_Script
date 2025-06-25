_Generated on: [Wed 25 Jun 08:50:22 BST 2025]

System Uptime: 0 days, 2 hours, 49 minutes
## CPU Monitoring
```bash
CPU Usage: 🟢 11.4% 🟢
Cores: 4, Load Average : 0.41 (1min), 0.20 (5min), 0.12 (15min)
```
## Processes Monitoring
Total running processes: 253  
Find below the heaviest processes, sorted by CPU and RAM consuming :  
```bash

TOP CPU PROCESS					    TOP MEMORY PROCESS
USER         PID %CPU %MEM COMMAND                USER         PID %CPU %MEM COMMAND
achansar    1896  6.6  7.4 code                   achansar    1896  6.6  7.4 code
achansar    1835  4.2  2.9 code                   achansar    1835  4.2  2.9 code
achansar    1786  0.7  2.5 code                   achansar    1786  0.7  2.5 code
achansar    1321  0.5  1.6 xfwm4                  achansar    1967  0.2  2.1 code
achansar    2043  0.2  1.5 code                   achansar    1321  0.5  1.6 xfwm4
achansar    1429  0.2  0.7 wrapper-2.0            achansar    2043  0.2  1.5 code
```
Performing YARA check for suspicious processes...  
 🟢 No pattern found 🟢

## Memory Monitoring
```bash
Memory Usage: 26.32%     Swap Usage: 0.00%
Cache: 6086MB (76.95%)
```
🔴 Consider clearing cache 🔴  

⚠️ Warning. No use of swap memory detected.  
Advice: Consider enabling swap memory to help RAM when exhausted.  

## Disk Usage
sda1: 81% used (15G/20G)  
⚠️ Warning : sda1 is over 80% full (81%)  
Here's the detailed use of your computer memory :  
```bash
Filesystem     Type      Size  Used Avail Use% Mounted on
udev           devtmpfs  3.8G     0  3.8G   0% /dev
tmpfs          tmpfs     791M  1.5M  790M   1% /run
/dev/sda1      ext4       20G   15G  3.7G  81% /
tmpfs          tmpfs     3.9G   59M  3.9G   2% /dev/shm
tmpfs          tmpfs     5.0M     0  5.0M   0% /run/lock
tmpfs          tmpfs     1.0M     0  1.0M   0% /run/credentials/systemd-journald.service
tmpfs          tmpfs     3.9G   32K  3.9G   1% /tmp
tmpfs          tmpfs     1.0M     0  1.0M   0% /run/credentials/getty@tty1.service
tmpfs          tmpfs     791M  128K  791M   1% /run/user/1000
```
Advice: Consider cleaning up large unused files, old logs, or uninstalling unnecessary applications.  
