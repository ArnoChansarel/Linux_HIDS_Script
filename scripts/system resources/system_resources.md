_Generated on: [Mon 23 Jun 15:05:02 BST 2025]

System Uptime: 0 days, 6 hours, 40 minutes
## CPU Monitoring
```bash
CPU Usage: 🟢 19 🟢
Cores: 2, Load Average : 1.08, 0.42, 0.29
```
⚠️ Warning : Load average exceeds number of CPU cores. 
This may indicate a CPU bottleneck or overloaded system.  
Find in the 'Monitoring Process' secetion the heaviest processes or use 'top'/'htop' for more details.  

## Processes Monitoring
Total running processes: 231
Host: kali
Find below the heaviest processes
```bash

TOP CPU PROCESS						    TOP MEMORY PROCESS
USER         PID %CPU %MEM COMMAND                USER         PID %CPU %MEM COMMAND
achansar    2022  4.0 28.5 code                   achansar    2022  4.0 28.5 code
achansar    1955  1.6  9.4 code                   achansar    1955  1.6  9.4 code
achansar    1441  0.4  1.3 xfwm4                  achansar    1906  0.3  6.4 code
achansar    1906  0.3  6.4 code                   achansar    2073  0.1  5.2 code
achansar    1496  0.3  1.0 wrapper-2.0            achansar    2206  0.2  3.3 code
achansar    2206  0.2  3.3 code                   achansar    2091  0.0  3.1 code
```
[Mon 23 Jun 15:05:13 BST 2025] 🔴 ALERT 🔴 : Process malwareIvy (PID: 227651) matched Yara rules:  
PoisonIvy_Generic_3 /home/achansar/Documents/monitoring_101/scripts/system resources/yara_rules/malwareIvy
## Memory Monitoring
```bash
Memory Usage: 77.15%     Swap Usage : 58.56%
```
⚠️ Warning : Important use of swap memory (90%).  
Please check below the 10 most swap memory consuming processes :
```bash
  106119KB - PID 2022 (code)
  41344KB - PID 1906 (code)
  39252KB - PID 2073 (code)
  36688KB - PID 1441 (xfwm4)
  26708KB - PID 2091 (code)
  25990KB - PID 1955 (code)
  24760KB - PID 1014 (Xorg)
  24640KB - PID 1547 (blueman-applet)
  24464KB - PID 2094 (code)
  24432KB - PID 2206 (code)
```
## Disk Usage
sda1: 81% used (15G/20G)  
⚠️ Warning : sda1 is over 80% full (81%)  
Here's the detailed use of your computer memory :  
```bash
Filesystem     Type      Size  Used Avail Use% Mounted on
udev           devtmpfs  651M     0  651M   0% /dev
tmpfs          tmpfs     144M  1.2M  142M   1% /run
/dev/sda1      ext4       20G   15G  3.7G  81% /
tmpfs          tmpfs     716M   72M  644M  11% /dev/shm
tmpfs          tmpfs     5.0M     0  5.0M   0% /run/lock
tmpfs          tmpfs     1.0M     0  1.0M   0% /run/credentials/systemd-journald.service
tmpfs          tmpfs     716M   32K  716M   1% /tmp
tmpfs          tmpfs     1.0M     0  1.0M   0% /run/credentials/getty@tty1.service
tmpfs          tmpfs     144M  128K  144M   1% /run/user/1000
```
