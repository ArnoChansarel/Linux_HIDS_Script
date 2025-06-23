_Generated on: Mon 23 Jun 10:38:20 BST 2025_

System Uptime: 0 days, 2 hours, 28 minutes
## CPU Monitoring
```bash
CPU Usage: 🟢 20 🟢
Cores: 2, Load Average : 0.42, 0.33, 0.27
```
⚠️ Warning: Load average exceeds number of CPU cores
This may indicate a CPU bottleneck or overloaded system.
Check below the 10 heaviest processes or use 'top'/'htop' for more details.

## Most Consuming Processes
```bash

TOP CPU PROCESS						    TOP MEMORY PROCESS
USER         PID %CPU %MEM COMMAND                USER         PID %CPU %MEM COMMAND
achansar    2022  4.5 25.0 code                   achansar    2022  4.5 25.0 code
achansar    1955  1.5 10.0 code                   achansar    1955  1.5 10.0 code
achansar    1441  0.4  1.3 xfwm4                  achansar    1906  0.4  8.3 code
achansar    1906  0.4  8.3 code                   achansar    2073  0.1  8.2 code
achansar    1496  0.3  1.3 wrapper-2.0            achansar   32504  0.0  5.9 code
achansar    2206  0.2  4.8 code                   achansar    2091  0.0  4.9 code
```
## Memory Monitoring
```bash
Memory Usage: 79.04%     Swap Usage : 43.18%
```
⚠️ Warning : Important use of swap memory (90). 
Here are the 10 most swap memory consuming processes :
```bash
  33700KB - PID 1441 (xfwm4)
  29164KB - PID 1474 (xfce4-panel)
  24068KB - PID 1547 (blueman-applet)
  22952KB - PID 1488 (xfdesktop)
  21492KB - PID 2091 (code)
  21268KB - PID 2094 (code)
  20800KB - PID 1906 (code)
  18512KB - PID 2073 (code)
  18344KB - PID 2206 (code)
  18084KB - PID 1609 (applet.py)
```
## Disk Usage
sda1: 81% used (15G/20G)
⚠️ Warning: sda1 is over 80% full (81%)
Here's the detailed use of your computer memory :
```bash
Filesystem     Type      Size  Used Avail Use% Mounted on
udev           devtmpfs  651M     0  651M   0% /dev
tmpfs          tmpfs     144M  1.2M  143M   1% /run
/dev/sda1      ext4       20G   15G  3.7G  81% /
tmpfs          tmpfs     716M   48M  669M   7% /dev/shm
tmpfs          tmpfs     5.0M     0  5.0M   0% /run/lock
tmpfs          tmpfs     1.0M     0  1.0M   0% /run/credentials/systemd-journald.service
tmpfs          tmpfs     716M   32K  716M   1% /tmp
tmpfs          tmpfs     1.0M     0  1.0M   0% /run/credentials/getty@tty1.service
tmpfs          tmpfs     144M  128K  144M   1% /run/user/1000
```
