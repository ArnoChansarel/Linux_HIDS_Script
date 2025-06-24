#!/bin/bash

# This script creates a temporary file to log system/user activity and checks for anomalies.
# If suspicious activity is detected (like failed logins), an email alert is sent.
# Author: Tommy

# Create a temporary scan report and clear it at every execution
REPORT="/tmp/logs_users_report$(date '+%Y%m%d_%H%M%S').txt"
> "$REPORT"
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
echo "Hello $USER_NAME, welcome" >> "$REPORT"
echo "Your machine name is $USER_MACHINE" >> "$REPORT"
echo "Date and time: $NOW" >> "$REPORT"
echo "" >> "$REPORT"

# Block 2 - Users currently connected
echo "Users currently connected:" >> "$REPORT"
RESULT=$(who)
if [ -z "$RESULT" ]; then
  echo "Nothing to show for now." >> "$REPORT"
else
  echo "$RESULT" >> "$REPORT"
fi
echo "" >> "$REPORT"

# Block 3 - Last 5 login sessions
echo "Last 5 login sessions:" >> "$REPORT"
RESULT=$(last -n 5)
if [ -z "$RESULT" ]; then
  echo "Nothing to show for now." >> "$REPORT"
else
  echo "$RESULT" >> "$REPORT"
fi
echo "" >> "$REPORT"

# Block 4 - Failed login attempts
echo "Failed login attempts:" >> "$REPORT"
RESULT=$(grep -i "Failed password" /var/log/auth.log | tail -n 10)
if [ -z "$RESULT" ]; then
  echo "Nothing to show for now." >> "$REPORT"
else
  echo "$RESULT" >> "$REPORT"
fi
echo "" >> "$REPORT"

# Block 5 - Suspicious login times
echo "Suspicious login times (00:00 - 05:59):" >> "$REPORT"
RESULT=$(awk '$3 ~ /^[0][0-5]:[0-9][0-9]/' /var/log/auth.log | tail -n 5)
if [ -z "$RESULT" ]; then
  echo "Nothing to show for now." >> "$REPORT"
else
  echo "$RESULT" >> "$REPORT"
fi
echo "" >> "$REPORT"

# Block 6 - Log file integrity
echo "Log file integrity check:" >> "$REPORT"
echo "SHA256: $(sha256sum $LOGFILE | awk '{print $1}')" >> "$REPORT"
echo "Last modified: $(stat -c %y $LOGFILE)" >> "$REPORT"
echo "Permissions: $(stat -c %A $LOGFILE)" >> "$REPORT"
echo "" >> "$REPORT"

# Block 7 - Append-only attribute check (root only)
if [[ $EUID -eq 0 ]]; then
  echo "Append-only attribute (security check):" >> "$REPORT"
  lsattr $LOGFILE >> "$REPORT"
else
  echo "Append-only attribute check unavailable (not root)" >> "$REPORT"
fi
echo "" >> "$REPORT"

# Block 8 - Terminal summary preview
echo "===================================="
echo "  🔒 Security Alert – Logs & Users  "
echo "  Date: $NOW | Host: $USER_MACHINE"
echo "  Report file: $REPORT"
echo "===================================="
tail -n 10 "$REPORT"
echo "===================================="

# Block 9 - Email alert logic
if [[ ! -s "$REPORT" ]]; then
  echo "Empty or missing report no alert sent"
  exit 1
fi

if [[ -f "$LOCK" && $(find "$LOCK" -mmin -30) ]]; then
  echo "Alert already sent recently skipping"
  exit 0
fi

ALERT=$(tail -n 30 "$REPORT" | grep -Ei "Failed password|authentication failure|0[0-5]:[0-9]{2}")

if [ -n "$ALERT" ]; then
  NOW=$(date '+%Y-%m-%d %H:%M:%S')
  SUBJECT="Security Alert – Suspicious Activity Detected at $NOW"

  echo "Sending email to $EMAIL..."
  mail -s "$SUBJECT" "$EMAIL" < "$REPORT"

  echo "$(date): ALERT sent to $EMAIL" >> /var/log/alert_mail.log
  touch "$LOCK"
else
  echo " No suspicious activity detected. No mail sent."
fi

chmod 600 "$REPORT"