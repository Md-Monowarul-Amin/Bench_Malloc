#!/bin/bash

BINDIR=$HOME/Desktop/Bench_Malloc/LMbench/lmbench-master/bin/x86_64-linux-gnu
RESULTS=$HOME/Desktop/Bench_Malloc/LMbench/results

mkdir -p $RESULTS

echo "=== LMbench MODIFIED ===" | tee $RESULTS/modified.txt

echo "--- bw_mem read ---" | tee -a $RESULTS/modified.txt
for size in 512 1k 4k 8k 16k 32k 64k 128k 256k 512k 1m 2m 4m; do
    echo -n "$size: " | tee -a $RESULTS/modified.txt
    $BINDIR/bw_mem_custom $size rd 2>&1 | tee -a $RESULTS/modified.txt
done

echo "--- bw_mem write ---" | tee -a $RESULTS/modified.txt
for size in 512 1k 4k 8k 16k 32k 64k 128k 256k 512k 1m 2m 4m; do
    echo -n "$size: " | tee -a $RESULTS/modified.txt
    $BINDIR/bw_mem_custom $size wr 2>&1 | tee -a $RESULTS/modified.txt
done

echo "--- lat_mem_rd ---" | tee -a $RESULTS/modified.txt
$BINDIR/lat_mem_rd_custom 8m 128 2>&1 | tee -a $RESULTS/modified.txt

echo "--- lat_ops ---" | tee -a $RESULTS/modified.txt
$BINDIR/lat_ops_custom 2>&1 | tee -a $RESULTS/modified.txt

echo "--- stream ---" | tee -a $RESULTS/modified.txt
$BINDIR/stream_custom 2>&1 | tee -a $RESULTS/modified.txt

echo "Modified done. Results in $RESULTS/modified.txt"
