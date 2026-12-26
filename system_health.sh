#!/bin/bash

# System Health Monitoring Script

CPU_THRESHOLD=80
MEMORY_THRESHOLD=80
DISK_THRESHOLD=80

echo "======================================"
echo "       SYSTEM HEALTH MONITOR"
echo "======================================"

# 1. CPU USAGE
echo ""
echo "1. CPU USAGE"
echo "--------------------------------------"

read_cpu_stats() {
    awk '/^cpu / {
        idle = $5 + $6
        total = 0
        for (i = 2; i <= NF; i++) total += $i
        print total, idle
    }' /proc/stat
}

read -r CPU_TOTAL_1 CPU_IDLE_1 <<< "$(read_cpu_stats)"
sleep 1
read -r CPU_TOTAL_2 CPU_IDLE_2 <<< "$(read_cpu_stats)"

CPU_USAGE=$(awk \
    -v total1="$CPU_TOTAL_1" -v idle1="$CPU_IDLE_1" \
    -v total2="$CPU_TOTAL_2" -v idle2="$CPU_IDLE_2" \
    'BEGIN {
        total_diff = total2 - total1
        idle_diff = idle2 - idle1
        if (total_diff > 0)
            printf "%.2f", (total_diff - idle_diff) / total_diff * 100
        else
            print "0.00"
    }')

echo "CPU Usage: ${CPU_USAGE}%"

# 2. MEMORY USAGE
echo ""
echo "2. MEMORY USAGE"
echo "--------------------------------------"

read -r MEMORY_TOTAL MEMORY_USED MEMORY_AVAILABLE MEMORY_USAGE < <(
    free -m | awk '/Mem:/ {
        printf "%s %s %s %.2f\n", $2, $3, $7, ($3/$2)*100
    }'
)

echo "Total: ${MEMORY_TOTAL} MB"
echo "Used: ${MEMORY_USED} MB"
echo "Available: ${MEMORY_AVAILABLE} MB"
echo "Usage: ${MEMORY_USAGE}%"

# 3. DISK USAGE
echo ""
echo "3. DISK USAGE"
echo "--------------------------------------"

for path in / /mnt/c /mnt/d; do
    if [ -d "$path" ]; then
        df -hP "$path" | awk 'NR==2 {
            printf "%-12s Size: %-8s Used: %-8s Available: %-8s Usage: %s\n",
            $6, $2, $3, $4, $5
        }'
    fi
done

# 4. SYSTEM UPTIME AND LOAD
echo ""
echo "4. SYSTEM UPTIME"
echo "--------------------------------------"

uptime -p

echo ""
echo "System Load Average:"
uptime | awk -F'load average:' '{print $2}'

# 5. TOP RESOURCE-CONSUMING PROCESSES
echo ""
echo "5. TOP 5 CPU-CONSUMING PROCESSES"
echo "--------------------------------------"

ps -eo pid,comm,%cpu,%mem --sort=-%cpu | head -n 6

# 6. HEALTH ALERTS
echo ""
echo "6. HEALTH ALERTS"
echo "--------------------------------------"

if awk -v usage="$CPU_USAGE" -v limit="$CPU_THRESHOLD" \
    'BEGIN {exit !(usage >= limit)}'; then
    echo "WARNING: High CPU usage: ${CPU_USAGE}%"
else
    echo "OK: CPU usage is normal."
fi

if awk -v usage="$MEMORY_USAGE" -v limit="$MEMORY_THRESHOLD" \
    'BEGIN {exit !(usage >= limit)}'; then
    echo "WARNING: High memory usage: ${MEMORY_USAGE}%"
else
    echo "OK: Memory usage is normal."
fi

for path in / /mnt/c /mnt/d; do
    if [ -d "$path" ]; then
        DISK_USAGE=$(df -P "$path" | awk 'NR==2 {
            gsub("%","",$5)
            print $5
        }')

        if [ "$DISK_USAGE" -ge "$DISK_THRESHOLD" ]; then
            echo "WARNING: High disk usage on $path: ${DISK_USAGE}%"
        else
            echo "OK: Disk usage on $path is normal (${DISK_USAGE}%)."
        fi
    fi
done

echo ""
echo "======================================"
echo "       MONITORING COMPLETED"
echo "======================================"
