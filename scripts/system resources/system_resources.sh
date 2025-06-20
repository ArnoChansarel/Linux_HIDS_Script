#!/bin/bash

REPORT="system_resources.md"
WHITE='\033[0m'

# echo "# 🛡️ System Resources Monitoring Report" > $REPORT
# echo "" >> "$REPORT"
# echo "---" >> "$REPORT"
# echo "" >> "$REPORT"
echo "_Generated on: $(date)_" > "$REPORT"


# Function to get CPU usage
get_cpu_usage() {
    echo "## CPU Monitoring" >> "$REPORT"
    echo '```bash' >> "$REPORT"
    CPU_USAGE=$(top -bn1 | grep "Cpu(s)" | \
                sed "s/.*, *\([0-9.]*\)%* id.*/\1/" | \
                awk '{print 100 - $1}')

    if (( $(echo "$CPU_USAGE > 90.0" | bc -l))); then
        COLOR='\033[0;31m'
    elif (( $(echo "$CPU_USAGE > 75.0" | bc -l))); then
        COLOR='\033[1;33m'
    else
        COLOR='\033[0;32m'
    fi

    # for term
    # echo -e "CPU Usage: ${COLOR}$CPU_USAGE%${WHITE}"
    # echo -e "Cores: $(nproc), Load Average : $(uptime | cut -d' ' -f12-15)"

    # for report
    echo -e "CPU Usage: ${COLOR}$CPU_USAGE%${WHITE}" >> $REPORT
    echo -e "Cores: $(nproc), Load Average : $(uptime | cut -d' ' -f12-15)" >> $REPORT
    echo '```' >> "$REPORT"

    THRESHOLD=90
    if (( $(echo "$CPU_USAGE > $THRESHOLD" | bc -l))); then
        echo "Warning : Important CPU load ($CPU_USAGE)" >> $REPORT # 
    fi
}

# Function to get Memory usage
get_memory_usage() {

    echo "## Memory Monitoring" >> "$REPORT"
    memory_usage=$(free -m | awk 'NR==2{printf "Memory Usage: %.2f%%\n", $3*100/$2 }')
    swap_usage=$(free -m | awk 'NR==3{printf "%.2f\n", $3*100/$2 }')
    paste <(echo "$memory_usage") <(echo "Swap Usage : $swap_usage%") | expand -t 5
    echo '```bash' >> "$REPORT"
    paste <(echo "$memory_usage") <(echo "Swap Usage : $swap_usage%") | expand -t 5 >> $REPORT
    echo '```' >> "$REPORT"

    swap_usage=90 # just to test the warning condition
    THRESHOLD=85
    if (( $(echo "$swap_usage > $THRESHOLD" | bc -l))); then
        echo "Warning : Important use of swap memory ($swap_usage)" >> $REPORT
        echo "" >> $REPORT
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
        echo "Warning. No use of swap memory detected." >> $REPORT
        echo "A system without swap can crash when RAM is overused." >> $REPORT
    fi
}

get_system_uptime() {
    system_start_time=$(uptime -s)
    current_time=$(date +%s)
    start_time=$(date -d "$system_start_time" +%s)
    uptime_seconds=$((current_time - start_time))
    uptime_days=$((uptime_seconds / 86400))
    uptime_hours=$(( (uptime_seconds % 86400) / 3600 ))
    uptime_minutes=$(( (uptime_seconds % 3600) / 60 ))
    echo -e "\nSystem Uptime: $uptime_days days, $uptime_hours hours, $uptime_minutes minutes"
    # echo '```bash' >> "$REPORT"
    echo -e "\nSystem Uptime: $uptime_days days, $uptime_hours hours, $uptime_minutes minutes" >> $REPORT
    # echo '```' >> "$REPORT"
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

get_disk_usage() {

    echo "## Disk Usage" >> "$REPORT"
    DISKS=$(df -hT | grep -E '^/dev/' | awk '{sub(".*/", "", $1); print $1" :", $6, "("$4,"/"$3")"}')
    echo '```bash' >> "$REPORT"
    echo "$DISKS"
    echo "$DISKS" >> $REPORT
    echo ""

    # here add condition ?
    df -hT >> $REPORT
    echo '```' >> "$REPORT"

    # Add warning
    # THRESHOLD=90
    # if (( $(echo "$DIS > $THRESHOLD" | bc -l))); then
    #     echo "Warning : Important use of swap memory ($swap_usage)" >> $REPORT
    # fi
}

get_system_uptime
get_cpu_usage
get_memory_usage
get_consuming_processes
get_disk_usage




# SWAP CHEKING-----------------------------------------------------------------------


# if something seems weird, color code

# 1 general infos
# 2 top process consuming 
# 3 specific infos
# 4 color on md file
