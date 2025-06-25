# During my testing I found some walls...

- Ensure report directories exist
  
      mkdir -p report

- Check root permission for parts that require it

      if [[ "$EUID" -ne 0 ]]; then
      echo "[!] Script needs root. Trying sudo..."
      exec sudo "$0" "$@"
      fi

- When merging the different parts found myself needing some libs. So I had to force them in any linux variant.

### Ensure bc is installed (used for floating point comparisons)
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


### Logging funtion for the hids for the encrytion to be able to track changes.
 
    log() {
      echo "[$(date "+%Y-%m-%d %H:%M:%S")] $1" | tee -a "$LOG_FILE"
    }

### FILE INTEGRITY SECTION (Gathered from chatgpt as overall linux systems important paths/files as they will be a common ground)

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

### Progress bar snippet that display hashtag when progressing, only issue had been taking time with the syntax.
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

### Use encryption methods - Issue, GIVE ROOT YOU ARE DUMB DOGAN.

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

### Integrity check - no issues followed youtube tutorial.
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

---

### Other part issues I encountered while merging.
    Display order.
    bc lib missing, due to be using floats we needed them to be usable in every VM.
    Yara tool merging was done by Arno Since I had no clue about the existing tool.
    Response time of the script while encrypting and integrity checking.

    On the other side learned how to prepare list and prepare multitasking to make it smoother.



    
