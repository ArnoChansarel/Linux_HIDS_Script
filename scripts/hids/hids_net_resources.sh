#!/bin/bash

# Host Intrusion Detection System (HIDS) + System Resource Monitoring
# Combines:
#   - File Integrity Checking
#   - Network Monitoring & Threat Detection
#   - System Resource Usage Monitoring (CPU, Memory, Disk, Processes)
#   - Logging and Reporting

MONITORED_LIST="hids_filelist.txt"
BASELINE_HASHES="/var/lib/hids_baseline.sha256"
LOG_FILE="/var/log/hids.log"
NETWORK_REPORT="report/network_report.md"
SYSTEM_REPORT="report/system_resources.md"

DATE=$(date "+%Y-%m-%d %H:%M:%S")

# Ensure report directories exist
mkdir -p report

# Check root permission for parts that require it
if [[ "$EUID" -ne 0 ]]; then
  echo "[!] Script needs root. Trying sudo..."
  exec sudo "$0" "$@"
fi

# Ensure bc is installed (used for floating point comparisons)
if ! command -v bc &>/dev/null; then
  echo "[!] 'bc' not found. Attempting to install..."
  if command -v apt-get &>/dev/null; then
    sudo apt-get update && sudo apt-get install -y bc
  elif command -v yum &>/dev/null; then
    sudo yum install -y bc
  else
    echo "[!] Could not install 'bc'. Please install it manually."
    exit 1
  fi
fi

# ------- LOGGING FUNCTION -------
log() {
  echo "[$(date "+%Y-%m-%d %H:%M:%S")] $1" | tee -a "$LOG_FILE"
}

# FILE INTEGRITY SECTION

create_file_list() {
  cat <<EOF > "$MONITORED_LIST"
/etc/passwd
/etc/shadow
/etc/group
/etc/gshadow
/etc/sudoers
/etc/hostname
/etc/hosts
/etc/resolv.conf
/etc/ssh/sshd_config
/etc/fstab
/etc/crontab
/etc/sysctl.conf
/etc/profile
/etc/environment
/etc/bash.bashrc
/etc/login.defs
/etc/pam.d/
/etc/cron.d/
/etc/cron.daily/
/etc/systemd/
/etc/default/
/root/.bashrc
/root/.profile
/boot/
/bin/
/sbin/
/usr/bin/
/usr/sbin/
/usr/local/bin/
/lib/
/lib64/
/var/log/auth.log
/var/log/syslog
EOF
}

progress_bar() {
  local progress=$1
  local total=50
  local filled=$(( progress * total / 100 ))
  local empty=$(( total - filled ))

  printf "\r["
  for ((i=0; i<filled; i++)); do printf "#"; done
  for ((i=0; i<empty; i++)); do printf "-"; done
  printf "] %d%%" "$progress"
}

generate_hashes() {
  log "Creating baseline hash file..."
  > "$BASELINE_HASHES"

  total=$(grep -cve '^\s*$' "$MONITORED_LIST")
  current=0

  while read -r path; do
    ((current++))
    progress=$(( current * 100 / total ))
    progress_bar "$progress"

    if [[ -d "$path" ]]; then
      find "$path" -type f -exec sha256sum {} \; >> "$BASELINE_HASHES" 2>/dev/null
    elif [[ -f "$path" ]]; then
      sha256sum "$path" >> "$BASELINE_HASHES" 2>/dev/null
    fi
  done < "$MONITORED_LIST"
  echo -e "\n"
  log "Baseline saved to $BASELINE_HASHES"
}

check_integrity() {
  log "Checking file integrity..."
  TMP_FILE=$(mktemp)

  total=$(grep -cve '^\s*$' "$MONITORED_LIST")
  current=0

  while read -r path; do
    ((current++))
    progress=$(( current * 100 / total ))
    progress_bar "$progress"

    if [[ -d "$path" ]]; then
      find "$path" -type f -exec sha256sum {} \; >> "$TMP_FILE" 2>/dev/null
    elif [[ -f "$path" ]]; then
      sha256sum "$path" >> "$TMP_FILE" 2>/dev/null
    fi
  done < "$MONITORED_LIST"
  echo -e "\n"

  DIFF_OUTPUT=$(diff -u "$BASELINE_HASHES" "$TMP_FILE")
  if [[ -n "$DIFF_OUTPUT" ]]; then
    log "[ALERT] Changes found:"
    echo "$DIFF_OUTPUT" | tee -a "$LOG_FILE"
  else
    log "No changes found."
  fi

  rm "$TMP_FILE"
}

# NETWORK MONITORING

network_monitor() {
  echo "# 🛡️ Network Monitoring Report" > "$NETWORK_REPORT"
  echo "_Generated on: $(date)_" >> "$NETWORK_REPORT"
  echo -e "\n---\n" >> "$NETWORK_REPORT"

  echo "## 🔒 Listening Ports and Services" >> "$NETWORK_REPORT"
  echo '```bash' >> "$NETWORK_REPORT"
  if command -v netstat &> /dev/null; then
    netstat -tulnp 2>/dev/null >> "$NETWORK_REPORT"
  elif command -v ss &> /dev/null; then
    ss -tulnp 2>/dev/null >> "$NETWORK_REPORT"
  else
    echo "Neither netstat nor ss command found." >> "$NETWORK_REPORT"
  fi
  echo '```' >> "$NETWORK_REPORT"

  echo "## 🔗 Active Network Connections" >> "$NETWORK_REPORT"
  echo '```bash' >> "$NETWORK_REPORT"
  if command -v ss &> /dev/null; then
    ss -tunap 2>/dev/null >> "$NETWORK_REPORT"
  else
    echo "ss command not found." >> "$NETWORK_REPORT"
  fi
  echo '```' >> "$NETWORK_REPORT"

  echo "## 🚩 Suspicious Open Ports (>1024)" >> "$NETWORK_REPORT"
  echo '```bash' >> "$NETWORK_REPORT"
  if command -v netstat &> /dev/null; then
    netstat -tulnp 2>/dev/null | awk '$4 ~ /:[1-9][0-9]{3,}/' >> "$NETWORK_REPORT"
  else
    echo "netstat command not found." >> "$NETWORK_REPORT"
  fi
  echo '```' >> "$NETWORK_REPORT"

  echo "## ⚠️ Quick SYN Packet Check (tcpdump)" >> "$NETWORK_REPORT"
  if command -v tcpdump &> /dev/null; then
    echo "_Capturing max 20 SYN packets or max 10 seconds..." >> "$NETWORK_REPORT"
    echo '```bash' >> "$NETWORK_REPORT"
    timeout 10 tcpdump -l -nn -c 20 'tcp[tcpflags] & tcp-syn != 0' 2>&1 | \
      grep -E 'Flags \[S\]' | \
      awk '{print $3}' | cut -d. -f1-4 | sort | uniq -c | sort -nr >> "$NETWORK_REPORT"
    echo '```' >> "$NETWORK_REPORT"
  else
    echo "_tcpdump not installed or not accessible._" >> "$NETWORK_REPORT"
  fi

  echo "## ✅ Summary and Recommendations" >> "$NETWORK_REPORT"
  echo "- Review unknown services listening on ports." >> "$NETWORK_REPORT"
  echo "- High ports may suggest custom apps or malware." >> "$NETWORK_REPORT"
  echo "- Repeated SYN packets may indicate scanning." >> "$NETWORK_REPORT"

  echo "✅ Network scan complete."
  echo "Report saved as: $NETWORK_REPORT"
}

# SYSTEM RESOURCES MONITORING (code 2 merged)

get_system_uptime() {
    system_start_time=$(uptime -s)
    current_time=$(date +%s)
    start_time=$(date -d "$system_start_time" +%s)
    uptime_seconds=$((current_time - start_time))
    uptime_days=$((uptime_seconds / 86400))
    uptime_hours=$(( (uptime_seconds % 86400) / 3600 ))
    uptime_minutes=$(( (uptime_seconds % 3600) / 60 ))

    echo -e "\nSystem Uptime: $uptime_days days, $uptime_hours hours, $uptime_minutes minutes" >> "$SYSTEM_REPORT"
}

get_cpu_usage() {
    echo "## CPU Monitoring" >> "$SYSTEM_REPORT"
    echo '```bash' >> "$SYSTEM_REPORT"
    CPU_USAGE=$(top -bn1 | grep "Cpu(s)" | \
                sed "s/.*, *\([0-9.]*\)%* id.*/\1/" | \
                awk '{print 100 - $1}')

    # Use bc for floating comparison - already ensured installed above
    if (( $(echo "$CPU_USAGE > 90.0" | bc -l) )); then
        MESSAGE="🔴 ${CPU_USAGE} 🔴"
    elif (( $(echo "$CPU_USAGE > 75.0" | bc -l) )); then
        MESSAGE="🟡 ${CPU_USAGE} 🟡"
    else
        MESSAGE="🟢 ${CPU_USAGE} 🟢"
    fi

    NB_PROC=$(nproc)

    # Extract load averages from uptime command
    rawUPTIME1=$(uptime | awk -F'load average:' '{ print $2 }' | cut -d',' -f1 | xargs)
    rawUPTIME5=$(uptime | awk -F'load average:' '{ print $2 }' | cut -d',' -f2 | xargs)
    rawUPTIME15=$(uptime | awk -F'load average:' '{ print $2 }' | cut -d',' -f3 | xargs)

    echo -e "CPU Usage: ${MESSAGE}" >> "$SYSTEM_REPORT"
    echo -e "Cores: ${NB_PROC}, Load Average : ${rawUPTIME1} (1min), ${rawUPTIME5} (5min), ${rawUPTIME15} (15min)" >> "$SYSTEM_REPORT"
    echo '```' >> "$SYSTEM_REPORT"

    THRESHOLD=90
    if (( $(echo "$CPU_USAGE > $THRESHOLD" | bc -l) )); then
        echo "⚠️ Warning : Important CPU load ($CPU_USAGE)" >> "$SYSTEM_REPORT"
        echo "Find in the 'Processes Monitoring' section the heaviest processes or use 'top'/'htop' for details." >> "$SYSTEM_REPORT"
        echo "" >> "$SYSTEM_REPORT"
    fi

    # Check if load average exceeds CPU cores count
    if (( $(echo "$rawUPTIME1 > $NB_PROC" | bc -l) )) || \
        (( $(echo "$rawUPTIME5 > $NB_PROC" | bc -l) )) || \
        (( $(echo "$rawUPTIME15 > $NB_PROC" | bc -l) )); then

        echo "⚠️ Warning : Load average exceeds number of CPU cores." >> "$SYSTEM_REPORT"
        echo "This may indicate a CPU bottleneck or overloaded system." >> "$SYSTEM_REPORT"
        echo "Find in the 'Processes Monitoring' section the heaviest processes or use 'top'/'htop' for details." >> "$SYSTEM_REPORT"
        echo "" >> "$SYSTEM_REPORT"
    fi
}

yara_process_check() {

    YARA_RULES="./yara/RAT_PoisonIvy.yar"
    TEMP_DIR="/tmp/yara_scan"
    
    mkdir -p "$TEMP_DIR"
    YARA_FLAG=0
    
    echo "Performing YARA check on processes..." >> $SYSTEM_REPORT
    
    for pid in $(ps -eo pid --no-headers); do
        if [ -d "/proc/$pid" ]; then
            proc_name=$(ps -p "$pid" -o comm= 2>/dev/null)
            proc_exe="/proc/$pid/exe"
            if [ -n "$proc_exe" ] && [ -f "$proc_exe" ]; then
                result=$(yara -w "$YARA_RULES" "$proc_exe" 2>/dev/null)
                if [ -n "$result" ]; then
                    echo "[$(date)] 🔴 ALERT 🔴 : Process $proc_name (PID: $pid) matched Yara rules:" >> "$SYSTEM_REPORT"
                    echo -e "$result" | awk '{print "Rule: ", $1, "   \nPath: ", $2}' >> "$SYSTEM_REPORT"
                    echo "" >> "$SYSTEM_REPORT"
                    YARA_FLAG=1
                fi
            fi
        fi
    done
    
    if (( YARA_FLAG == 0 )); then
        echo " 🟢 No pattern found 🟢" >> $SYSTEM_REPORT
        echo "" >> $SYSTEM_REPORT
    fi
}

get_consuming_processes() {
    echo "## Processes Monitoring" >> "$SYSTEM_REPORT"
    echo "Total running processes: $(ps aux | wc -l)" >> "$SYSTEM_REPORT"

    echo "Find below the heaviest processes" >> "$SYSTEM_REPORT"
    CPU_PROCESS=$(ps -eo user,pid,%cpu,%mem,comm --sort=-%cpu | awk '$1 != "root" && $1 != "nobody"' | head -7)
    MEM_PROCESS=$(ps -eo user,pid,%cpu,%mem,comm --sort=-%mem | awk '$1 != "root" && $1 != "nobody"' | head -7)

    echo '```bash' >> "$SYSTEM_REPORT"
    echo -e "\nTOP CPU PROCESS\t\t\t\t\t\t    TOP MEMORY PROCESS" >> "$SYSTEM_REPORT"
    paste <(echo "$CPU_PROCESS") <(echo "$MEM_PROCESS") | expand -t 25 >> "$SYSTEM_REPORT"
    echo '```' >> "$SYSTEM_REPORT"

    yara_process_check
}

get_memory_usage() {
    echo "## Memory Monitoring" >> "$SYSTEM_REPORT"
    memory_usage=$(free -m | awk 'NR==2{printf "Memory Usage: %.2f%%\n", $3*100/$2 }')
    swap_usage=$(free -m | awk 'NR==3{printf "%.2f\n", $3*100/$2 }')

    echo '```bash' >> "$SYSTEM_REPORT"
    paste <(echo "$memory_usage") <(echo "Swap Usage : $swap_usage%") | expand -t 5 >> "$SYSTEM_REPORT"
    echo '```' >> "$SYSTEM_REPORT"

    THRESHOLD=85
    if (( $(echo "$swap_usage > $THRESHOLD" | bc -l) )); then
        echo "⚠️ Warning : Important use of swap memory ($swap_usage%)." >> "$SYSTEM_REPORT"
        echo "Please check below the 10 most swap memory consuming processes:" >> "$SYSTEM_REPORT"
        echo '```bash' >> "$SYSTEM_REPORT"
        for file in /proc/*/smaps; do
            awk '/SwapPss:/ {swap += $2} END {print swap, FILENAME}' "$file" 2>/dev/null
        done | sort -rn | head -10 | while read swap pid; do
            if [[ $swap -gt 0 ]]; then
                process_name=$(ps -p "$(basename "$(dirname "$pid")")" -o comm= 2>/dev/null)
                echo "  ${swap}KB - PID $(basename "$(dirname "$pid")") ($process_name)" >> "$SYSTEM_REPORT"
            fi
        done
        echo '```' >> "$SYSTEM_REPORT"
        echo "Advice: High swap usage usually means your system is low on RAM." >> "$SYSTEM_REPORT"
    elif (( $(echo "$swap_usage <= 0.00" | bc -l) )); then
        echo "⚠️ Warning. No use of swap memory detected." >> "$SYSTEM_REPORT"
        echo "Advice: Consider enabling swap memory to help RAM when exhausted." >> "$SYSTEM_REPORT"
    fi
}

get_disk_usage() {
    echo "## Disk Usage" >> "$SYSTEM_REPORT"

    THRESHOLD=80
    DETAIL=0

    # Read output of df -hT for mounted filesystems on /dev devices
    while read -r DISK_PATH type FULL USED FREE USAGE MOUNTPOINT; do
        disk_name=$(basename "$DISK_PATH")
        echo "$disk_name: $USAGE used ($USED/$FULL)" >> "$SYSTEM_REPORT"

        PERC=${USAGE%\%} # Remove trailing % to get numeric

        if (( PERC > THRESHOLD )); then
            echo "⚠️ Warning : $disk_name is over $THRESHOLD% full ($USAGE)" >> "$SYSTEM_REPORT"
            DETAIL=1
        fi
    done < <(df -hT | grep -E '^/dev/')

    if [ $DETAIL -gt 0 ]; then
        echo "Here's the detailed disk usage:" >> "$SYSTEM_REPORT"
        echo '```bash' >> "$SYSTEM_REPORT"
        df -hT >> "$SYSTEM_REPORT"
        echo '```' >> "$SYSTEM_REPORT"
        echo "Advice: Clean up large files, old logs, or uninstall unused apps." >> "$SYSTEM_REPORT"
    else
        echo "🟢 Free disk(s) space is fine." >> "$SYSTEM_REPORT"
    fi
}

# SYSTEM RESOURCES MONITORING (code 3 merged)

activity_logs() {

  # LOGS_REPORT="./report/logs_users_report$(date '+%Y%m%d_%H%M%S').txt"
  LOGS_REPORT="./report/logs_users_report.txt"

  > "$LOGS_REPORT"
  #----------------------------------------------------------------
  # VARIABLES

  # Date of the analysis
  NOW=$(date "+%Y-%m-%d %H:%M:%S")

  # Current username
  USER_NAME=$(whoami)

  # Machine hostname
  USER_MACHINE=$(hostname)

  # Destination email for alerts
  EMAIL="arjadoto@gmail.com"

  # Lock file to avoid repeated email alerts
  LOCK="/tmp/security_alert.lock"

  LOGFILE="/var/log/auth.log"

  #----------------------------------------------------------------

  # Block 1
  echo "Hello $USER_NAME, welcome" > "$LOGS_REPORT"
  echo "Your machine name is $USER_MACHINE" >> "$LOGS_REPORT"
  echo "Date and time: $NOW" >> "$LOGS_REPORT"
  echo "" >> "$LOGS_REPORT"

  # Block 2 - Users currently connected
  echo "Users currently connected:" >> "$LOGS_REPORT"
  RESULT=$(who)
  if [ -z "$RESULT" ]; then
    echo "Nothing to show for now." >> "$LOGS_REPORT"
  else
    echo "$RESULT" >> "$LOGS_REPORT"
  fi
  echo "" >> "$LOGS_REPORT"

  # Block 3 - Last 5 login sessions
  echo "Last 5 login sessions:" >> "$LOGS_REPORT"
  RESULT=$(last -n 5)
  if [ -z "$RESULT" ]; then
    echo "Nothing to show for now." >> "$LOGS_REPORT"
  else
    echo "$RESULT" >> "$LOGS_REPORT"
  fi
  echo "" >> "$LOGS_REPORT"

  # Block 4 - Failed login attempts
  echo "Failed login attempts:" >> "$LOGS_REPORT"
  RESULT=$(grep -i "Failed password" /var/log/auth.log | tail -n 10)
  if [ -z "$RESULT" ]; then
    echo "Nothing to show for now." >> "$LOGS_REPORT"
  else
    echo "$RESULT" >> "$LOGS_REPORT"
  fi
  echo "" >> "$LOGS_REPORT"

  # Block 5 - Suspicious login times
  echo "Suspicious login times (00:00 - 05:59):" >> "$LOGS_REPORT"
  RESULT=$(awk '$3 ~ /^[0][0-5]:[0-9][0-9]/' /var/log/auth.log | tail -n 5)
  if [ -z "$RESULT" ]; then
    echo "Nothing to show for now." >> "$LOGS_REPORT"
  else
    echo "$RESULT" >> "$LOGS_REPORT"
  fi
  echo "" >> "$LOGS_REPORT"
 
  # Block 6 - Log file integrity
  echo "Log file integrity check:" >> "$LOGS_REPORT"
  echo "SHA256: $(sha256sum $LOGFILE | awk '{print $1}')" >> "$LOGS_REPORT"
  echo "Last modified: $(stat -c %y $LOGFILE)" >> "$LOGS_REPORT"
  echo "Permissions: $(stat -c %A $LOGFILE)" >> "$LOGS_REPORT"
  echo "" >> "$LOGS_REPORT"

  # Block 7 - Append-only attribute check (root only)
  if [[ $EUID -eq 0 ]]; then
    echo "Append-only attribute (security check):" >> "$LOGS_REPORT"
    lsattr $LOGFILE >> "$LOGS_REPORT"
  else
    echo "Append-only attribute check unavailable (not root)" >> "$LOGS_REPORT"
  fi
  echo "" >> "$LOGS_REPORT"

  # Block 8 - Terminal summary preview
  echo "===================================="
  echo "  🔒 Security Alert – Logs & Users  "
  echo "  Date: $NOW | Host: $USER_MACHINE"
  echo "  LOGS_Report file: $LOGS_REPORT"
  echo "===================================="
  tail -n 10 "$LOGS_REPORT"
  echo "===================================="

  # Block 9 - Email alert logic
  if [[ ! -s "$LOGS_REPORT" ]]; then
    echo "Empty or missing LOGS_report no alert sent"
    exit 1
  fi

  if [[ -f "$LOCK" && $(find "$LOCK" -mmin -30) ]]; then
    echo "Alert already sent recently skipping"
    exit 0
  fi

  ALERT=$(tail -n 30 "$LOGS_REPORT" | grep -Ei "Failed password|authentication failure|0[0-5]:[0-9]{2}")

  if [ -n "$ALERT" ]; then
    NOW=$(date '+%Y-%m-%d %H:%M:%S')
    SUBJECT="Security Alert – Suspicious Activity Detected at $NOW"

    echo "Sending email to $EMAIL..."
    mail -s "$SUBJECT" "$EMAIL" < "$LOGS_REPORT"

    echo "$(date): ALERT sent to $EMAIL" >> /var/log/alert_mail.log
    touch "$LOCK"
  else
    echo " No suspicious activity detected. No mail sent."
  fi

  chmod 600 "$LOGS_REPORT"

}


# -------------------- MAIN --------------------

case "$1" in
  init)
    create_file_list
    generate_hashes
    ;;

  check)
    check_integrity
    ;;

  logs)
    activity_logs
    ;;

  network)
    network_monitor
    ;;

  resources)
    echo "_Generated on: [$(date)]" > "$SYSTEM_REPORT"
    get_system_uptime
    get_cpu_usage
    get_consuming_processes
    get_memory_usage
    get_disk_usage
    echo "System resource monitoring report generated: $SYSTEM_REPORT"
    ;;

  *)
    echo "Usage: $0 {init|check|network|resources|logs}"
    ;;
esac
