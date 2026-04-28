cd ~/Desktop/Bench_Malloc/LMbench/lmbench-master
BINDIR=~/Desktop/Bench_Malloc/LMbench/lmbench-master/bin/x86_64-linux-gnu
RESULTS=~/Desktop/Bench_Malloc/LMbench/results
mkdir -p $RESULTS

echo "=== LMbench BASELINE ===" | tee $RESULTS/baseline.txt
echo "--- bw_mem read ---" | tee -a $RESULTS/baseline.txt
for size in 512 1k 4k 8k 16k 32k 64k 128k 256k 512k 1m 2m 4m; do
    echo -n "$size: " | tee -a $RESULTS/baseline.txt
    $BINDIR/bw_mem $size rd 2>&1 | tee -a $RESULTS/baseline.txt
done

echo "--- bw_mem write ---" | tee -a $RESULTS/baseline.txt
for size in 512 1k 4k 8k 16k 32k 64k 128k 256k 512k 1m 2m 4m; do
    echo -n "$size: " | tee -a $RESULTS/baseline.txt
    $BINDIR/bw_mem $size wr 2>&1 | tee -a $RESULTS/baseline.txt
done

echo "--- lat_mem_rd ---" | tee -a $RESULTS/baseline.txt
$BINDIR/lat_mem_rd 8m 128 2>&1 | tee -a $RESULTS/baseline.txt

echo "--- lat_ops ---" | tee -a $RESULTS/baseline.txt
$BINDIR/lat_ops 2>&1 | tee -a $RESULTS/baseline.txt

echo "--- stream ---" | tee -a $RESULTS/baseline.txt
$BINDIR/stream 2>&1 | tee -a $RESULTS/baseline.txt

echo "Baseline done. Results in $RESULTS/baseline.txt"
