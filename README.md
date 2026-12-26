# System Health Monitoring Tool

## Project Overview
A Bash-based system monitoring tool that collects important Linux system metrics and generates alerts when resource usage exceeds predefined thresholds.

## Features
- CPU utilization monitoring using /proc/stat.
- Memory usage, total memory and available memory.
- Disk utilization for Linux root and Windows-mounted drives.
- System uptime and load average.
- Top 5 CPU-consuming processes.
- Threshold-based alerts for CPU, memory and disk usage.

## Technology Stack
- Bash Shell Scripting
- Linux /proc filesystem
- Ubuntu / WSL2
- awk, free, df, ps and uptime

## Project Structure
- system_health.sh
- README.md
- screenshots/01-system-health-monitor.png

## Requirements
- Linux or WSL Ubuntu
- Bash
- Standard Linux utilities: awk, free, df, ps and uptime

## Execution
Make the script executable:

    chmod +x system_health.sh

Run the monitoring script:

    ./system_health.sh

## Alert Thresholds

| Resource | Threshold |
|---|---:|
| CPU Usage | 80% |
| Memory Usage | 80% |
| Disk Usage | 80% |

Thresholds can be modified at the beginning of system_health.sh.

## Testing
Tested successfully on Ubuntu running under WSL2.

The script collected CPU, memory, disk, uptime and process metrics. It also generated a warning when Windows C: drive usage exceeded the configured threshold.

## Screenshot
![System Health Monitor Output](screenshots/01-system-health-monitor.png)

## Author
DevOps Trainee Assessment
