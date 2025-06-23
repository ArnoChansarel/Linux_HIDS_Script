#!/bin/bash

REPORT="system_resources.md"
WHITE='\033[0m'

echo "_Generated on: $(date)_" > "$REPORT"

get_system_uptime() {
    system_start_time=$(uptime -s)
    current_time=$(date +%s)
    start_time=$(date -d "$system_start_time" +%s)
    uptime_seconds=$((current_time - start_time))
    uptime_days=$((uptime_seconds / 86400))
    uptime_hours=$(( (uptime_seconds % 86400) / 3600 ))
    uptime_minutes=$(( (uptime_seconds % 3600) / 60 ))

    echo -e "\nSystem Uptime: $uptime_days days, $uptime_hours hours, $uptime_minutes minutes" >> $REPORT
}

get_cpu_usage() {
    echo "## CPU Monitoring" >> "$REPORT"
    echo '```bash' >> "$REPORT"
    CPU_USAGE=$(top -bn1 | grep "Cpu(s)" | \
                sed "s/.*, *\([0-9.]*\)%* id.*/\1/" | \
                awk '{print 100 - $1}')

    if (( $(echo "$CPU_USAGE > 90.0" | bc -l))); then
        MESSAGE="🔴 ${CPU_USAGE} 🔴"
    elif (( $(echo "$CPU_USAGE > 75.0" | bc -l))); then
        MESSAGE="🟡 ${CPU_USAGE} 🟡"
    else
        MESSAGE="🟢 ${CPU_USAGE} 🟢"
    fi

    NB_PROC=$(nproc)
    rawUPTIME1=$(uptime | cut -d' ' -f12)
    UPTIME1=${rawUPTIME1%,} # explain this
    rawUPTIME5=$(uptime | cut -d' ' -f13)
    UPTIME5=${rawUPTIME5%,}
    UPTIME15=$(uptime | cut -d' ' -f14)

    echo -e "CPU Usage: ${MESSAGE}" >> $REPORT
    echo -e "Cores: ${NB_PROC}, Load Average : ${UPTIME1}, ${UPTIME5}, ${UPTIME15}" >> $REPORT
    echo '```' >> "$REPORT"

    THRESHOLD=90
    if (( $(echo "$CPU_USAGE > $THRESHOLD" | bc -l))); then
        echo "⚠️ Warning : Important CPU load ($CPU_USAGE)" >> $REPORT # Advice ?
    fi

    if (( $(echo "$UPTIME1 > $NB_PROC" | bc -l) )) || \
        (( $(echo "$UPTIME5 > $NB_PROC" | bc -l) )) || \
        (( $(echo "$UPTIME15 > $NB_PROC" | bc -l) )); then

        echo "⚠️ Warning: Load average exceeds number of CPU cores" >> "$REPORT"
        echo "This may indicate a CPU bottleneck or overloaded system." >> "$REPORT"
        echo "Check below the 10 heaviest processes or use 'top'/'htop' for more details." >> "$REPORT"
    fi
}

get_consuming_processes() {

    echo "## Most Consuming Processes" >> "$REPORT"
    CPU_PROCESS=$(ps -eo user,pid,%cpu,%mem,comm --sort=-%cpu | awk '$1 != "root" && $1 != "nobody"' | head -7)
    MEM_PROCESS=$(ps -eo user,pid,%cpu,%mem,comm --sort=-%mem | awk '$1 != "root" && $1 != "nobody"' | head -7)

    echo '```bash' >> "$REPORT"
    echo -e "\nTOP CPU PROCESS\t\t\t\t\t\t    TOP MEMORY PROCESS"
    echo -e "\nTOP CPU PROCESS\t\t\t\t\t\t    TOP MEMORY PROCESS" >> $REPORT
    paste <(echo "$CPU_PROCESS") <(echo "$MEM_PROCESS") | expand -t 25
    paste <(echo "$CPU_PROCESS") <(echo "$MEM_PROCESS") | expand -t 25 >> $REPORT
    echo '```' >> "$REPORT"

    # add a warning fro processes
    #- too much memory ?
    #- weird process ?

}


get_memory_usage() {

    echo "## Memory Monitoring" >> "$REPORT"
    memory_usage=$(free -m | awk 'NR==2{printf "Memory Usage: %.2f%%\n", $3*100/$2 }')
    swap_usage=$(free -m | awk 'NR==3{printf "%.2f\n", $3*100/$2 }')
    # paste <(echo "$memory_usage") <(echo "Swap Usage : $swap_usage%") | expand -t 5
    echo '```bash' >> "$REPORT"
    paste <(echo "$memory_usage") <(echo "Swap Usage : $swap_usage%") | expand -t 5 >> $REPORT
    echo '```' >> "$REPORT"

    swap_usage=90 # just to test the warning condition
    THRESHOLD=85


    if (( $(echo "$swap_usage > $THRESHOLD" | bc -l))); then
        echo "⚠️ Warning : Important use of swap memory ($swap_usage). " >> $REPORT
        echo "Here are the 10 most swap memory consuming processes :" >> $REPORT
        echo '```bash' >> "$REPORT"
            for file in /proc/*/smaps; do
                awk '/SwapPss:/ {swap += $2} END {print swap, FILENAME}' "$file" 2>/dev/null
            done | sort -rn | head -10 | while read swap pid; do
                if [[ $swap -gt 0 ]]; then
                    process_name=$(ps -p "$(basename "$(dirname "$pid")")" -o comm= 2>/dev/null)
                    echo "  ${swap}KB - PID $(basename "$(dirname "$pid")") ($process_name)" >> $REPORT
                fi
            done
        echo '```' >> "$REPORT"
    elif (( $(echo "$swap_usage <= 0.00" | bc -l))); then
        echo "⚠️ Warning. No use of swap memory detected." >> $REPORT
        echo "A system without swap can crash when RAM is overused." >> $REPORT # Add advice ?
    fi
}

get_disk_usage() {

    echo "## Disk Usage" >> "$REPORT"

    THRESHOLD=80
    DETAIL=0

    while read DISK_PATH type FULL USED free USAGE mountpoint; do
        disk_name=$(basename "$DISK_PATH") # ??
        echo "$disk_name: $USAGE used ($USED/$FULL)" >> "$REPORT"

        PERC=${USAGE%\%} # ??

        if (( PERC > THRESHOLD )); then
            echo "⚠️ Warning: $disk_name is over $THRESHOLD% full ($USAGE)" >> "$REPORT"
            DETAIL=1
        fi
    done < <(df -hT | grep -E '^/dev/') # epxlain the piping redirection

    if [ $DETAIL -gt 0 ]; then
        echo "Here's the detailed use of your computer memory :" >> $REPORT
        echo '```bash' >> "$REPORT"
        df -hT >> $REPORT
        echo '```' >> "$REPORT"
    fi

}


get_system_uptime
get_cpu_usage
get_consuming_processes
get_memory_usage
get_disk_usage


# SWAP CHEKING-----------------------------------------------------------------------


# if something seems weird, color code

# 1 general infos
# 2 top process consuming 
# 3 specific infos
# 4 color on md file
