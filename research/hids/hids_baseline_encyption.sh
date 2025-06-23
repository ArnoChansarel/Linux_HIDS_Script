#!/bin/bash

# Host Intrusion Detection System (HIDS)
# Combines:
#   - File encyption baseline
#   - File Integrity Checking
#   - Logging data.

# PATHS & INITIAL SETUP

MONITORED_LIST="hids_filelist.txt"
BASELINE_HASHES="/var/lib/hids_baseline.sha256"
LOG_FILE="/var/log/hids.log"
DATE=$(date "+%Y-%m-%d %H:%M:%S")

# ROOT PERMISSION CHECK

if [[ "$EUID" -ne 0 ]]; then
  echo "[!] Script needs root. Trying sudo..."
  exec sudo "$0" "$@"
fi

# -------LOGGING FUNCTION-------

log() {
  echo "[$DATE] $1" | tee -a "$LOG_FILE"
}

# FILE INTEGRITY SECTION
# Comment part of the list if you are busy testing the script.
# Improve file handling with multitasking. find "$path" -type f | xargs -P 4 -I {} sha256sum {} >> "$BASELINE_HASHES" 2>/dev/null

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

# Progress bar function for better visuals
progress_bar() {
  local progress=$1
  local total=50  # length of bar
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

case "$1" in
  init)
    create_file_list
    generate_hashes
    ;;
  check)
    if [[ ! -f "$BASELINE_HASHES" ]]; then
      log "No baseline found. Run './$0 init' first."
      exit 1
    fi
    check_integrity
    ;;
  *)
    echo "Usage: $0 {init|check}"
    ;;
esac


