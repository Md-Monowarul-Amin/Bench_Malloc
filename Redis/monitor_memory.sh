#!/bin/bash
# monitors memory of redis-server during benchmark

PID=$1
OUTPUT=$2

echo "timestamp_sec,VmRSS_KB,VmPeak_KB,VmSize_KB,VmHWM_KB" > $OUTPUT

while kill -0 $PID 2>/dev/null; do
    TIMESTAMP=$(date +%s)
    if [ -f /proc/$PID/status ]; then
        VMRSS=$(grep VmRSS /proc/$PID/status | awk '{print $2}')
        VMPEAK=$(grep VmPeak /proc/$PID/status | awk '{print $2}')
        VMSIZE=$(grep VmSize /proc/$PID/status | awk '{print $2}')
        VMHWM=$(grep VmHWM /proc/$PID/status | awk '{print $2}')
        echo "$TIMESTAMP,$VMRSS,$VMPEAK,$VMSIZE,$VMHWM" >> $OUTPUT
    fi
    sleep 0.1
done

echo "Monitoring done. Results in $OUTPUT"
