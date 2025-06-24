#!/bin/bash

REPORT="system_resources.md"
echo "_Generated on: [$(date)]" > "$REPORT"

get_system_uptime() {
    system_start_time=$(uptime -s)
    current_time=$(date +%s)
    start_time=$(date -d "$system_start_time" +%s)
    uptime_seconds=$((current_time - start_time))
    uptime_days=$((uptime_seconds / 86400))
    uptime_hours=$(( (uptime_seconds % 86400) / 3600 ))
    uptime_minutes=$(( (uptime_seconds % 3600) / 60 ))

    echo -e "\nSystem Uptime: $uptime_days days, $uptime_hours hours, $uptime_minutes minutes" >> "$REPORT"
}

get_cpu_usage() {
    echo "## CPU Monitoring" >> "$REPORT"
    echo '```bash' >> "$REPORT"
    CPU_USAGE=$(top -bn1 | grep "Cpu(s)" | \
                sed "s/.*, *\([0-9.]*\)%* id.*/\1/" | \
                awk '{print 100 - $1}')

    if (( $(echo "$CPU_USAGE > 90.0" | bc -l))); then
        MESSAGE="🔴 ${CPU_USAGE}% 🔴"
    elif (( $(echo "$CPU_USAGE > 75.0" | bc -l))); then
        MESSAGE="🟡 ${CPU_USAGE}% 🟡"
    else
        MESSAGE="🟢 ${CPU_USAGE}% 🟢"
    fi

    NB_PROC=$(nproc)

    rawUPTIME1=$(uptime | cut -d' ' -f11)
    UPTIME1=${rawUPTIME1%,} # explain this
    rawUPTIME5=$(uptime | cut -d' ' -f12)
    UPTIME5=${rawUPTIME5%,}
    UPTIME15=$(uptime | cut -d' ' -f13)

    echo -e "CPU Usage: ${MESSAGE}" >> "$REPORT"
    echo -e "Cores: ${NB_PROC}, Load Average : ${UPTIME1} (1min), ${UPTIME5} (5min), ${UPTIME15} (15min)" >> "$REPORT"
    echo '```' >> "$REPORT"

    THRESHOLD=90
    if (( $(echo "$CPU_USAGE > $THRESHOLD" | bc -l))); then
        echo "⚠️ Warning : Important CPU load ($CPU_USAGE)" >> "$REPORT"
        echo "Find in the 'Monitoring Process' secetion the heaviest processes or use 'top'/'htop' for more details.  " >> "$REPORT"
        echo "" >> "$REPORT"
    fi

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

    YARA_RULES="yara/RAT_PoisonIvy.yar"
    TEMP_DIR="/tmp/yara_scan"

    mkdir -p "$TEMP_DIR"
    YARA_FLAG=0
    
    echo "Performing YARA check for suspicious processes...  " >> $REPORT

    for pid in $(ps -eo pid --no-headers); do
        if [ -d "/proc/$pid" ]; then

            proc_name=$(ps -p "$pid" -o comm= 2>/dev/null)
            proc_exe="/proc/$pid/exe"
            
            if [ -n "$proc_exe" ] && [ -f "$proc_exe" ]; then

                result=$(yara -w "$YARA_RULES" "$proc_exe" 2>/dev/null)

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

    echo "## Processes Monitoring" >> "$REPORT"
    echo "Total running processes: $(ps aux | wc -l)  " >> "$REPORT"

    echo "Find below the heaviest processes, sorted by CPU and RAM consuming :  " >> "$REPORT"
    CPU_PROCESS=$(ps -eo user,pid,%cpu,%mem,comm --sort=-%cpu | awk '$1 != "root" && $1 != "nobody"' | head -7)
    MEM_PROCESS=$(ps -eo user,pid,%cpu,%mem,comm --sort=-%mem | awk '$1 != "root" && $1 != "nobody"' | head -7)

    echo '```bash' >> "$REPORT"
    echo -e "\nTOP CPU PROCESS\t\t\t\t\t    TOP MEMORY PROCESS" >> "$REPORT"
    paste <(echo "$CPU_PROCESS") <(echo "$MEM_PROCESS") | expand -t 25 >> "$REPORT"
    echo '```' >> "$REPORT"

    yara_process_check
}


get_memory_usage() {

    echo "## Memory Monitoring" >> "$REPORT"

    memory_line=$(free -m | sed -n '2p')
    total_ram=$(echo "$memory_line" | awk '{print $2}')
    used_ram=$(echo "$memory_line" | awk '{print $3}')
    available_ram=$(echo "$memory_line" | awk '{print $7}')
    cache_ram=$(echo "$memory_line" | awk '{print $6}')

    cache_percentage=$(echo "scale=2; $cache_ram * 100 / $total_ram" | bc)
    memory_usage=$(free -m | awk 'NR==2{printf "Memory Usage: %.2f%%\n", $3*100/$2 }')
    swap_usage=$(free -m | awk 'NR==3{printf "%.2f\n", $3*100/$2 }')
    cache_info=$(printf "Cache: %dMB (%.2f%%)" $cache_ram $cache_percentage)

    if (( $(echo "$cache_percentage > 30" | bc -l) )); then
        MESSAGE="🔴 Consider clearing cache 🔴  "
    elif (( $(echo "$cache_percentage > 20" | bc -l) )); then
        MESSAGE="🟡 Cache usage is moderate 🟡  "
    else
        MESSAGE="🟢 Cache usage is normal 🟢  "
    fi

    echo '```bash' >> "$REPORT"
    paste <(echo "$memory_usage") <(echo "Swap Usage: $swap_usage%") | expand -t 5 >> "$REPORT"
    echo "$cache_info" >> "$REPORT"
    echo "$MESSAGE" >> "$REPORT"
    echo '```' >> "$REPORT"

    # swap_usage=90 # just to test the warning condition
    THRESHOLD=85


    if (( $(echo "$swap_usage > $THRESHOLD" | bc -l))); then
        echo "⚠️ Warning : Important use of swap memory ($swap_usage%).  " >> "$REPORT"
        echo "Please check below the 10 most swap memory consuming processes :" >> "$REPORT"
        echo '```bash' >> "$REPORT"
            for file in /proc/*/smaps; do
                awk '/SwapPss:/ {swap += $2} END {print swap, FILENAME}' "$file" 2>/dev/null
            done | sort -rn | head -10 | while read swap pid; do
                if [[ $swap -gt 0 ]]; then
                    process_name=$(ps -p "$(basename "$(dirname "$pid")")" -o comm= 2>/dev/null)
                    echo "  ${swap}KB - PID $(basename "$(dirname "$pid")") ($process_name)" >> "$REPORT"
                fi
            done
        echo '```' >> "$REPORT"
        echo "Advice: High swap usage usually means your system is low on RAM. Consider closing memory-heavy applications or adding more RAM.  " >> "$REPORT"
    elif (( $(echo "$swap_usage <= 0.00" | bc -l))); then
        echo "⚠️ Warning. No use of swap memory detected.  " >> "$REPORT"
        echo "Advice: Consider enabling swap memory to help RAM when exhausted.  "
    fi
}

get_disk_usage() {

    echo "## Disk Usage" >> "$REPORT"

    THRESHOLD=80
    DETAIL=0

    while read DISK_PATH type FULL USED free USAGE mountpoint; do
        disk_name=$(basename "$DISK_PATH") # ??
        echo "$disk_name: $USAGE used ($USED/$FULL)  " >> "$REPORT"

        PERC=${USAGE%\%} # ??

        if (( PERC > THRESHOLD )); then
            echo "⚠️ Warning : $disk_name is over $THRESHOLD% full ($USAGE)  " >> "$REPORT"
            DETAIL=1
        fi
    done < <(df -hT | grep -E '^/dev/') # epxlain the piping redirection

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
