
The results below summarize test observations and validation status for each functionality.

## CPU Load & Utilization Monitoring
What it does:
Collects CPU usage in real-time and compares it to threshold levels (75%, 90%). Also tracks system load averages over 1, 5, and 15 minutes, checking if they exceed available CPU cores.

Result:
✅ Detected increased CPU usage during stress test and flagged correctly.
✅ Correctly differentiated between warning levels using emoji indicators.
✅ Detected load average exceeding logical CPU count, producing advisory messages.

The script tells you if your machine is overheating (CPU-wise), and whether it’s too busy for its own capacity over time.

## Memory, Cache, and Swap Usage
What it does:
Reports on memory usage, swap usage, and cache. It provides contextual health ratings and warns about excessive use or absence of swap space. Includes logic to list top swap-consuming processes.

Result:
✅ Detected increased cache and swap usage under simulated memory pressure.
✅ Accurately listed processes with highest swap footprint.
✅ Issued swap alerts with recommendations to add RAM or investigate resource-hungry apps.

It checks if your system is running low on memory and whether it’s compensating using disk (swap), which slows things down. It even points out the culprits.

## Disk Space Usage Monitoring
What it does:
Checks usage on all mounted filesystems. Issues warnings if usage exceeds 80%. Provides a summary and, if needed, a detailed breakdown of disk space.

Result:
✅ Detected full disk scenario during simulated file bloating.
✅ Correctly flagged full partitions and printed actionable guidance.

It warns you when your storage is getting full and shows you what parts are the most crowded.

## Process Integrity via YARA Signature Scanning
What it does:
Iterates through all running processes. For each, it checks the underlying executable against a YARA rule set (here: RAT_PoisonIvy.yar). Matches trigger alerts with matched rule names and binary paths.

Result:
✅ Successfully matched a known (dummy) PoisonIvy sample placed in /tmp.
✅ Produced clear report entries, including rule names and executable paths.
✅ Ignored benign processes, and ran silently if no signatures matched.

This part scans every program currently running and compares it to a list of known malicious patterns. If it finds something shady, it immediately tells you what and where it is.

Security Insight:
This test validates that signature-based anomaly detection can be performed live and locally — especially valuable in scenarios where rootkits disguise themselves as normal processes.
✔️ The use of /proc/$pid/exe ensures actual binary paths are scanned (not just names).
✔️ The output is clean, minimal, and effective for quick triage.

## Process-Level Load Profiling
What it does:
Lists top CPU and memory consumers (excluding root and nobody), side-by-side, using a custom formatted output. Offers insights into user-space application pressure.

Result:
✅ Accurately highlighted browser and background processes under synthetic load.
✅ Display formatting was readable and valuable for quick visual triage.

It shows which apps are working your machine the hardest — both in terms of thinking power and memory space.

## System Uptime Tracker
What it does:
Calculates and formats how long the system has been continuously running since the last reboot.

Result:
✅ Reported accurate uptime (cross-verified against uptime -s).
✅ Formatted output aligned with the rest of the markdown-based report.

This just tells you how long your machine has been on without restarting — useful to detect unexpected reboots.