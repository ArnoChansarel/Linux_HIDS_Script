_Generated on: [Tue 24 Jun 14:08:35 BST 2025]

System Uptime: 0 days, 14 hours, 6 minutes
## CPU Monitoring
```bash
CPU Usage: 🟢 50 🟢
Cores: 2, Load Average : 1.41 (1min), 0.73 (5min), 0.37 (15min)
```
## Processes Monitoring
Total running processes: 226
Find below the heaviest processes
```bash

TOP CPU PROCESS						    TOP MEMORY PROCESS
USER         PID %CPU %MEM COMMAND                USER         PID %CPU %MEM COMMAND
achansar    2022  3.6 27.4 code                   achansar    2022  3.6 27.4 code
achansar    1955  1.4  9.5 code                   achansar    1955  1.4  9.5 code
achansar    1441  0.4  0.7 xfwm4                  achansar    2073  0.0  5.3 code
achansar    1496  0.3  0.7 wrapper-2.0            achansar    1906  0.2  5.2 code
achansar    1906  0.2  5.2 code                   achansar    2206  0.2  2.9 code
achansar    2206  0.2  2.9 code                   achansar    2091  0.0  2.8 code
```
Performing YARA check on processes...
 🟢 No pattern found 🟢

## Memory Monitoring
```bash
Memory Usage: 79.39%     Swap Usage : 81.41%
```
## Disk Usage
sda1: 81% used (15G/20G)
⚠️ Warning : sda1 is over 80% full (81%)
Here's the detailed disk usage:
```bash
Filesystem     Type      Size  Used Avail Use% Mounted on
udev           devtmpfs  651M     0  651M   0% /dev
tmpfs          tmpfs     144M  1.2M  143M   1% /run
/dev/sda1      ext4       20G   15G  3.7G  81% /
tmpfs          tmpfs     716M   76M  641M  11% /dev/shm
tmpfs          tmpfs     5.0M     0  5.0M   0% /run/lock
tmpfs          tmpfs     1.0M     0  1.0M   0% /run/credentials/systemd-journald.service
tmpfs          tmpfs     716M   32K  716M   1% /tmp
tmpfs          tmpfs     1.0M     0  1.0M   0% /run/credentials/getty@tty1.service
tmpfs          tmpfs     144M  128K  144M   1% /run/user/1000
```
Advice: Clean up large files, old logs, or uninstall unused apps.
