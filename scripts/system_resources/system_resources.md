_Generated on: [Mon 23 Jun 15:58:30 BST 2025]

System Uptime: 0 days, 7 hours, 30 minutes
## CPU Monitoring
```bash
CPU Usage: 🟢 14.3 🟢
Cores: 2, Load Average : 0.63, 0.34, 0.23
```
⚠️ Warning : Load average exceeds number of CPU cores. 
This may indicate a CPU bottleneck or overloaded system.  
Find in the 'Monitoring Process' secetion the heaviest processes or use 'top'/'htop' for more details.  

## Processes Monitoring
Total running processes: 230  
Host: kali | User : root  
Find below the heaviest processes
```bash

TOP CPU PROCESS						    TOP MEMORY PROCESS
USER         PID %CPU %MEM COMMAND                USER         PID %CPU %MEM COMMAND
achansar    2022  4.1 29.0 code                   achansar    2022  4.1 29.0 code
achansar    1955  1.6  8.9 code                   achansar    1955  1.6  8.9 code
achansar    1441  0.4  1.1 xfwm4                  achansar    1906  0.3  7.1 code
achansar    1906  0.3  7.1 code                   achansar    2073  0.1  5.6 code
achansar    1496  0.3  1.0 wrapper-2.0            achansar    2206  0.2  3.2 code
achansar    2206  0.2  3.2 code                   achansar    2091  0.0  3.1 code
```
[Mon 23 Jun 15:58:41 BST 2025] 🔴 ALERT 🔴 : Process malwareIvy (PID: 261831) matched Yara rules:  
Rule:  PoisonIvy_Generic_3    
Path:  /home/achansar/Documents/monitoring_101/scripts/system_resources/yara_rules/malwareIvy

## Memory Monitoring
```bash
Memory Usage: 79.32%     Swap Usage : 63.60%
```
⚠️ Warning : Important use of swap memory (90%).  
Please check below the 10 most swap memory consuming processes :
```bash
  135918KB - PID 2022 (code)
  45204KB - PID 1906 (code)
  38272KB - PID 1441 (xfwm4)
  36772KB - PID 2073 (code)
  30434KB - PID 1955 (code)
  27220KB - PID 2091 (code)
  26828KB - PID 1014 (Xorg)
  26140KB - PID 2206 (code)
  25492KB - PID 1474 (xfce4-panel)
  24892KB - PID 1488 (xfdesktop)
```
Advice: High swap usage usually means your system is low on RAM. Consider closing memory-heavy applications or adding more RAM.  
## Disk Usage
sda1: 81% used (15G/20G)  
⚠️ Warning : sda1 is over 80% full (81%)  
Here's the detailed use of your computer memory :  
```bash
Filesystem     Type      Size  Used Avail Use% Mounted on
udev           devtmpfs  651M     0  651M   0% /dev
tmpfs          tmpfs     144M  1.2M  143M   1% /run
/dev/sda1      ext4       20G   15G  3.7G  81% /
tmpfs          tmpfs     716M   74M  643M  11% /dev/shm
tmpfs          tmpfs     5.0M     0  5.0M   0% /run/lock
tmpfs          tmpfs     1.0M     0  1.0M   0% /run/credentials/systemd-journald.service
tmpfs          tmpfs     716M   32K  716M   1% /tmp
tmpfs          tmpfs     1.0M     0  1.0M   0% /run/credentials/getty@tty1.service
tmpfs          tmpfs     144M  128K  144M   1% /run/user/1000
```
Advice: Consider cleaning up large unused files, old logs, or uninstalling unnecessary applications.  
