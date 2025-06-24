_Generated on: [Tue 24 Jun 14:48:50 BST 2025]

System Uptime: 0 days, 0 hours, 29 minutes
## CPU Monitoring
```bash
CPU Usage: 🟢 9.5 🟢
Cores: 4, Load Average : 0.46 (1min), 0.45 (5min), 0.50 (15min)
```
## Processes Monitoring
Total running processes: 254
Find below the heaviest processes
```bash

TOP CPU PROCESS						    TOP MEMORY PROCESS
USER         PID %CPU %MEM COMMAND                USER         PID %CPU %MEM COMMAND
achansar    1896  8.2  5.0 code                   achansar    1896  8.2  5.0 code
achansar    1835  4.8  2.8 code                   achansar    1835  4.8  2.8 code
achansar    1786  1.1  2.3 code                   achansar    1786  1.1  2.3 code
achansar    1321  0.7  1.6 xfwm4                  achansar    1967  0.5  2.0 code
achansar    1967  0.5  2.0 code                   achansar    1321  0.7  1.6 xfwm4
achansar    2043  0.3  1.4 code                   achansar    1973  0.1  1.4 code
```
Performing YARA check on processes...
[Tue 24 Jun 14:49:01 BST 2025] 🔴 ALERT 🔴 : Process malwareIvy (PID: 233075) matched Yara rules:
Rule:  PoisonIvy_Generic_3    
Path:  /proc/233075/exe

## Memory Monitoring
```bash
Memory Usage: 22.66%     Swap Usage : 0.00%
```
⚠️ Warning. No use of swap memory detected.
Advice: Consider enabling swap memory to help RAM when exhausted.
## Disk Usage
sda1: 81% used (15G/20G)
⚠️ Warning : sda1 is over 80% full (81%)
Here's the detailed disk usage:
```bash
Filesystem     Type      Size  Used Avail Use% Mounted on
udev           devtmpfs  3.8G     0  3.8G   0% /dev
tmpfs          tmpfs     791M  1.5M  790M   1% /run
/dev/sda1      ext4       20G   15G  3.7G  81% /
tmpfs          tmpfs     3.9G   63M  3.9G   2% /dev/shm
tmpfs          tmpfs     5.0M     0  5.0M   0% /run/lock
tmpfs          tmpfs     1.0M     0  1.0M   0% /run/credentials/systemd-journald.service
tmpfs          tmpfs     3.9G   32K  3.9G   1% /tmp
tmpfs          tmpfs     1.0M     0  1.0M   0% /run/credentials/getty@tty1.service
tmpfs          tmpfs     791M  128K  791M   1% /run/user/1000
```
Advice: Clean up large files, old logs, or uninstall unused apps.
