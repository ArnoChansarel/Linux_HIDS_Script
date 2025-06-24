# Logs & User Activity Monitoring  
Research by Tommy

## 🎯 Purpose

Monitor user logins, detect suspicious activity, verify log file integrity, and send alerts when anomalies are found.
---

## Research Methodology

- **Consulted official Linux man pages** (`man grep`, `man tail`, `man chattr`, etc.) to understand commands and flags.
- **Referenced Linux security blogs and cybersecurity tutorials** to learn best practices for log monitoring and alerting.
- **Tested commands in a Kali Linux environment** to verify output and behavior.
- **Used GitHub repositories of open-source monitoring tools** as examples.
- **Read official documentation for tools** like mailutils, msmtp, and system logging mechanisms.
- **Cross-checked information on sites** such as StackOverflow, LinuxQuestions.org, and security forums.
- **Applied knowledge from the BeCode cybersecurity course material and instructor guidance.**

## 🔗 References

- `man grep`, `man tail`, `man chattr`, `man mail`
- Linux Log Monitoring Best Practices - SANS
- Linux Audit Daemon Documentation
- Mailutils User Guide
- GitHub - log monitoring scripts
- BeCode Cybersecurity Course Notes, 2025

---

## 🔐 Critical Log Files

- **`/var/log/auth.log`**: Main authentication log (Debian-based systems).
  - Tracks SSH logins, `sudo` attempts, and PAM authentication events.
- **`/var/log/syslog`**: General system messages. Can contain login-related info.
- **`/var/log/secure`**: Same purpose as `auth.log` on Red Hat-based systems.

---

## 👥 User Activity Monitoring Toolsb

### `who`, `w`, and `last`

| Command | Description |
|--------|-------------|
| `who`  | Shows users currently logged in (terminal sessions). |
| `w`    | Shows active users with their process and uptime info. |
| `last` | Displays the login history of users (read from `/var/log/wtmp`). |

**Why use them?**
- Identify unauthorized or unexpected users logged in.
- See login durations and idle times (via `w`).
- Correlate login attempts with known attack windows (midnight to 6am).

---

## ❌ Failed Login Attempts

### `grep` Authentication Failures

```bash
grep -i "Failed password" /var/log/auth.log | tail -n 10


** Reveals failed SSH login attempts.**

**Can be used to detect brute-force attempts or enumeration.**

## 📦 Log File Integrity

### sha256sum and stat

```bash
# Calculate SHA256 hash of auth.log to detect tampering
sha256sum /var/log/auth.log

# Show file metadata like last modification date and permissions
stat /var/log/auth.log

# Make the log file append-only so even root cannot delete or modify existing content
sudo chattr +a /var/log/auth.log

# ⚠️ Alert System (Bash Implementation)

## Suspicious Pattern Detection

```bash
# Search the last 30 lines of the report for failed login or suspicious login times
ALERT=$(tail -n 30 "$REPORT" | grep -Ei "Failed password|authentication failure|0[0-5]:[0-9]{2}")

# Send an email with the suspicious activity report
mail -s "$SUBJECT" "$EMAIL" < "$REPORT"

# Prevent sending repeated alerts if one was sent less than 30 minutes ago
if [[ -f "$LOCK" && $(find "$LOCK" -mmin -30) ]]; then
    echo "Alert already sent recently"
    exit 0
fi

# Run grep every 30 seconds to watch for failed login attempts
watch -n 30 'grep "Failed password" /var/log/auth.log | tail -n 5'