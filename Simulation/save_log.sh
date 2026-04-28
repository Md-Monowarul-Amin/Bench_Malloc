#!/bin/bash
set +e

LOG="simulation_$(date +%F_%H-%M-%S).log"

{
    ./run_and_compare.sh
} 2>&1 | tee "$LOG"
