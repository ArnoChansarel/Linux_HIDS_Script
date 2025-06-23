_Generated on: [Mon 23 Jun 15:11:47 BST 2025]

System Uptime: 0 days, 6 hours, 46 minutes
## CPU Monitoring
```bash
CPU Usage: 🟢 28.6 🟢
Cores: 2, Load Average : 0.10, 0.31, 0.29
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
achansar    2022  4.0 28.5 code                   achansar    2022  4.0 28.5 code
achansar    1955  1.6  9.3 code                   achansar    1955  1.6  9.3 code
achansar    1441  0.4  1.1 xfwm4                  achansar    1906  0.3  6.9 code
achansar    1906  0.3  6.9 code                   achansar    2073  0.1  5.1 code
achansar    1496  0.3  1.0 wrapper-2.0            achansar    2206  0.2  3.2 code
achansar    2206  0.2  3.2 code                   achansar    2091  0.0  3.1 code
```
[Mon 23 Jun 15:11:59 BST 2025] 🔴 ALERT 🔴 : Process malwareIvy (PID: 235106) matched Yara rules:  
Rule:  PoisonIvy_Generic_3 
Path:  /home/achansar/Documents/monitoring_101/scripts/system
## Memory Monitoring
```bash
Memory Usage: 77.50%     Swap Usage : 60.03%
```
⚠️ Warning : Important use of swap memory (90%).  
Please check below the 10 most swap memory consuming processes :
```bash
  116089KB - PID 2022 (code)
  40112KB - PID 2073 (code)
  36744KB - PID 1441 (xfwm4)
  36004KB - PID 1906 (code)
  28906KB - PID 1955 (code)
  26828KB - PID 1014 (Xorg)
  26804KB - PID 2091 (code)
  26016KB - PID 2206 (code)
  24640KB - PID 1547 (blueman-applet)
  24296KB - PID 2094 (code)
```
## Disk Usage
sda1: 81% used (15G/20G)  
⚠️ Warning : sda1 is over 80% full (81%)  
Here's the detailed use of your computer memory :  
```bash
Filesystem     Type      Size  Used Avail Use% Mounted on
udev           devtmpfs  651M     0  651M   0% /dev
tmpfs          tmpfs     144M  1.2M  143M   1% /run
/dev/sda1      ext4       20G   15G  3.7G  81% /
tmpfs          tmpfs     716M   59M  658M   9% /dev/shm
tmpfs          tmpfs     5.0M     0  5.0M   0% /run/lock
tmpfs          tmpfs     1.0M     0  1.0M   0% /run/credentials/systemd-journald.service
tmpfs          tmpfs     716M   32K  716M   1% /tmp
tmpfs          tmpfs     1.0M     0  1.0M   0% /run/credentials/getty@tty1.service
tmpfs          tmpfs     144M  128K  144M   1% /run/user/1000
```
