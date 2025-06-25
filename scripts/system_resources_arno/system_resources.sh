#!/bin/bash

REPORT="system_resources.md"
echo "_Generated on: [$(date)]" > "$REPORT"

get_system_uptime() {

    # This function calculates and displays 
    # how long the system has been running since the last boot

    # Get the system start time (boot time)
    system_start_time=$(uptime -s)

    # Get current time and convert both to seconds and calculate total uptime
    current_time=$(date +%s)
    start_time=$(date -d "$system_start_time" +%s)
    uptime_seconds=$((current_time - start_time))

    uptime_days=$((uptime_seconds / 86400))
    uptime_hours=$(( (uptime_seconds % 86400) / 3600 ))
    uptime_minutes=$(( (uptime_seconds % 3600) / 60 ))

    # Append formatted uptime to the report
    echo -e "\nSystem Uptime: $uptime_days days, $uptime_hours hours, $uptime_minutes minutes" >> "$REPORT"
}

get_cpu_usage() {

    # Function that monitors the system's CPU usage and load averages.
    # If usage exceeds thresholds, it appends warnings and recommendations to the report.

    echo "## CPU Monitoring" >> "$REPORT"
    echo '```bash' >> "$REPORT"

    # Getting the CPU usage by extracting data from a table of processes snapshot
    CPU_USAGE=$(top -bn1 | grep "Cpu(s)" | awk '{print 100 - $8}')

    # Building up the CPU message based on the value
    if (( $(echo "$CPU_USAGE > 90.0" | bc -l))); then
        MESSAGE="🔴 ${CPU_USAGE}% 🔴"
    elif (( $(echo "$CPU_USAGE > 75.0" | bc -l))); then
        MESSAGE="🟡 ${CPU_USAGE}% 🟡"
    else
        MESSAGE="🟢 ${CPU_USAGE}% 🟢"
    fi

    # getting the number of CPU cores
    NB_PROC=$(nproc)

    # extracting the 3 time values of load average
    rawUPTIME1=$(uptime | cut -d' ' -f12)
    UPTIME1=${rawUPTIME1%,} # simply rmeoving the ',' at end using suffix pattern removal
    rawUPTIME5=$(uptime | cut -d' ' -f13)
    UPTIME5=${rawUPTIME5%,}
    UPTIME15=$(uptime | cut -d' ' -f14)

    # Health informations display for CPU and Load average
    echo -e "CPU Usage: ${MESSAGE}" >> "$REPORT"
    echo -e "Cores: ${NB_PROC}, Load Average : ${UPTIME1} (1min), ${UPTIME5} (5min), ${UPTIME15} (15min)" >> "$REPORT"
    echo '```' >> "$REPORT"

    # Display warning for important CPU USAGE
    THRESHOLD=90
    if (( $(echo "$CPU_USAGE > $THRESHOLD" | bc -l))); then
        echo "⚠️ Warning : Important CPU load ($CPU_USAGE)" >> "$REPORT"
        echo "Find in the 'Monitoring Process' secetion the heaviest processes or use 'top'/'htop' for more details.  " >> "$REPORT"
        echo "" >> "$REPORT"
    fi

    # Display warning for important load average (using bc for float math)
    if (( $(echo "$UPTIME1 > $NB_PROC" | bc -l) )) || \
        (( $(echo "$UPTIME5 > $NB_PROC" | bc -l) )) || \
        (( $(echo "$UPTIME15 > $NB_PROC" | bc -l) )); then

        echo "⚠️ Warning : Load average exceeds number of CPU cores. " >> "$REPORT"
        echo "This may indicate a CPU bottleneck or overloaded system.  " >> "$REPORT"
        echo "Find in the 'Monitoring Process' secetion the heaviest processes or use 'top'/'htop' for more details.  " >> "$REPORT"
        echo "" >> "$REPORT"
    fi
}

yara_process_check() {

    # Function that uses the open-source tool YARA to scan running processes
    # for malware signatures. This basic example only uses a set of rules for the 
    # PoisonIvy RAT (Remote Access Trojan), for demonstration purposes only.

    # the set of rules and the tmp folder used by yara
    YARA_RULES="yara/RAT_PoisonIvy.yar"
    TEMP_DIR="/tmp/yara_scan"

    mkdir -p "$TEMP_DIR"
    YARA_FLAG=0
    
    echo "Performing YARA check for suspicious processes...  " >> $REPORT

    # Loop over all running $pid 
    for pid in $(ps -eo pid --no-headers); do
        if [ -d "/proc/$pid" ]; then

            proc_name=$(ps -p "$pid" -o comm= 2>/dev/null)
            # the '/proc/$pid/exe' is a symbolic link to the binary that launched the process
            proc_exe="/proc/$pid/exe"
            
            # check path and validity of file
            if [ -n "$proc_exe" ] && [ -f "$proc_exe" ]; then

                # performing the yara check on each process
                result=$(yara -w "$YARA_RULES" "$proc_exe" 2>/dev/null)

                # Alerts if a match is found 
                if [ -n "$result" ]; then
                    echo "[$(date)] 🔴 ALERT 🔴 : Process $proc_name (PID: $pid) matched Yara rules:  " >> "$REPORT"
                    echo -e "$result" | awk '{print "Rule: ", $1, "   \nPath: ", $2}' >> "$REPORT"
                    echo "" >> "$REPORT"
                    YARA_FLAG=1
                fi
            fi
        fi
    done

    if (( $(echo "$YARA_FLAG == 0" | bc -l) )); then
        echo " 🟢 No pattern found 🟢" >> $REPORT
        echo "" >> $REPORT
    fi
}

get_consuming_processes() {

    # Function that displays the most CPU and memory consuming processes (excluding root/nobody).
    # we exclude root to clear the view from all low level system processes (not relevant)
    # in any case a suspricious process would be run as root, the yara check would find it
    # nobody is a username for safe and low privilege processes (not relevant)
    # Also displays the total number of running processes on the system.

    echo "## Processes Monitoring" >> "$REPORT"

    # performing a line count on all the machine processes
    echo "Total running processes: $(ps aux | wc -l)  " >> "$REPORT"

    # listing the top processes
    echo "Find below the heaviest processes, sorted by CPU and RAM consuming :  " >> "$REPORT"
    CPU_PROCESS=$(ps -eo user,pid,%cpu,%mem,comm --sort=-%cpu | awk '$1 != "root" && $1 != "nobody"' | head -7)
    MEM_PROCESS=$(ps -eo user,pid,%cpu,%mem,comm --sort=-%mem | awk '$1 != "root" && $1 != "nobody"' | head -7)

    # doing a line-by-line concatenation for more optimized view
    echo '```bash' >> "$REPORT"
    echo -e "\nTOP CPU PROCESS\t\t\t\t\t    TOP MEMORY PROCESS" >> "$REPORT"
    paste <(echo "$CPU_PROCESS") <(echo "$MEM_PROCESS") | expand -t 25 >> "$REPORT"
    echo '```' >> "$REPORT"

    # calling the yara check function
    yara_process_check
}


get_memory_usage() {

    # Function that monitors system RAM swap and cache usage.
    # It also appends a warning if swap or cache usage is high.

    echo "## Memory Monitoring" >> "$REPORT"

    # getting 2nd line of free + retrieving infos
    # the 'NR==X' notation specifies the line to apply the awk command
    # the '(%.2f%%)' notation specify in printf a 2 decimal float + '%' symbol
    memory_line=$(free -m | sed -n '2p')
    total_ram=$(echo "$memory_line" | awk '{print $2}')
    memory_usage=$(free -m | awk 'NR==2{printf "Memory Usage: %.2f%%\n", $3*100/$2 }')
    swap_usage=$(free -m | awk 'NR==3{printf "%.2f\n", $3*100/$2 }')

    # calculate cache percentage with bc (scale is a bc parameter for decimals)
    cache_ram=$(echo "$memory_line" | awk '{print $6}')
    cache_percentage=$(echo "scale=2; $cache_ram * 100 / $total_ram" | bc)
    cache_info=$(printf "Cache: %dMB (%.2f%%)" $cache_ram $cache_percentage)

    if (( $(echo "$cache_percentage > 45" | bc -l) )); then
        MESSAGE="🔴 Consider clearing cache 🔴  "
    elif (( $(echo "$cache_percentage > 35" | bc -l) )); then
        MESSAGE="🟡 Cache usage is moderate 🟡  "
    else
        MESSAGE="🟢 Cache usage is normal 🟢  "
    fi

    # Append memory, swap, and cache info to report
    echo '```bash' >> "$REPORT"
    paste <(echo "$memory_usage") <(echo "Swap Usage: $swap_usage%") | expand -t 5 >> "$REPORT"
    echo "$cache_info" >> "$REPORT"
    echo '```' >> "$REPORT"
    echo "$MESSAGE" >> "$REPORT"
    echo "" >> "$REPORT"

    THRESHOLD=85

    # Warn if swap usage too high
    if (( $(echo "$swap_usage > $THRESHOLD" | bc -l))); then
        echo "⚠️ Warning : Important use of swap memory ($swap_usage%).  " >> "$REPORT"
        echo "Please check below the 10 most swap memory consuming processes :" >> "$REPORT"
        
        # List top 10 processes consuming the most swap memory 
        # checkin in the /proc/$pid/ filesystem (where the processes are stored)
        # using the '2>/dev/null' notation to silence potential error messag (like not found)
        # sorting all output lines formatted as 'swap, FILENAME' out of first loop
        echo '```bash' >> "$REPORT"
            for file in /proc/*/smaps; do
                awk '/SwapPss:/ {swap += $2} END {print swap, FILENAME}' "$file" 2>/dev/null
            done | sort -rn | head -10 | while read swap pid; do
                if [[ $swap -gt 0 ]]; then
                    # extrating the process name by selecting the 'comm=' column
                    process_name=$(ps -p "$(basename "$(dirname "$pid")")" -o comm= 2>/dev/null)
                    echo "  ${swap}KB - PID $(basename "$(dirname "$pid")") ($process_name)" >> "$REPORT"
                fi
            done
        echo '```' >> "$REPORT"
        echo "Advice: High swap usage usually means your system is low on RAM. Consider closing memory-heavy applications or adding more RAM.  " >> "$REPORT"
    
    # Warn if no swap is in use
    elif (( $(echo "$swap_usage <= 0.00" | bc -l))); then
        echo "⚠️ Warning. No use of swap memory detected.  " >> "$REPORT"
        echo "Advice: Check with 'free -m' if there's swap memory available.  " >> "$REPORT"
        echo "Advice: If not, consider enabling swap memory to help RAM when exhausted.  " >> "$REPORT"
        echo "" >> "$REPORT"
    fi
}

get_disk_usage() {

    # Function that monitors disk usage
    # Append a warning to report if usage too high

    echo "## Disk Usage" >> "$REPORT"

    THRESHOLD=80
    DETAIL=0

    # using the read function to create variables for each value in 'df -hT | grep -E '^/dev/'' output
    # The used variables are set as UPPERCASE
    # using the basename command to extract end of path 
    # ----
    # the command is at the end of the loop to perform a process substituion :
    # it allows the command ouptu to be interpreted as a file (using a file descriptor)
    # and prevents this mechanism from creating a subshell. That way, it is possible to 
    # modify the value of $DETAIL and keep its new value out of the loop, instead of having 2 different $DETAIL variables
    while read DISK_PATH type FULL USED free USAGE mountpoint; do
        disk_name=$(basename "$DISK_PATH")
        echo "$disk_name: $USAGE used ($USED/$FULL)  " >> "$REPORT"

        PERC=${USAGE%\%} # rmeoving the '%' at end using suffix pattern removal

        if (( PERC > THRESHOLD )); then
            echo "⚠️ Warning : $disk_name is over $THRESHOLD% full ($USAGE)  " >> "$REPORT"
            DETAIL=1
        fi
    done < <(df -hT | grep -E '^/dev/')

    # if usage exceeds threshold, raise warning + print memory usage detail in report
    if [ $DETAIL -gt 0 ]; then
        echo "Here's the detailed use of your computer memory :  " >> "$REPORT"
        echo '```bash' >> "$REPORT"
        df -hT >> "$REPORT"
        echo '```' >> "$REPORT"
        echo "Advice: Consider cleaning up large unused files, old logs, or uninstalling unnecessary applications.  " >> "$REPORT"

    else
        echo "🟢 Free disk(s) space is fine" >> "$REPORT"
    fi
}


get_system_uptime
get_cpu_usage
get_consuming_processes
get_memory_usage
get_disk_usage