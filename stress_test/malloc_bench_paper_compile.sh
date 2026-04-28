# Modified (64-bit)
gcc -O2 -pthread malloc_benchmark_paper.c -o malloc_benchmark_paper_modified \
  -lm \
  -Wl,--dynamic-linker=$HOME/glibc-custom-64/lib/ld-linux-x86-64.so.2 \
  -L$HOME/glibc-custom-64/lib \
  -Wl,-rpath=$HOME/glibc-custom-64/lib

# Baseline (system glibc)
gcc -O2 -pthread malloc_benchmark_paper.c -o malloc_benchmark_paper_baseline -lm

# Run both 3 times each
echo "=== BASELINE ===" 
for i in 1 2 3; do ./malloc_benchmark_paper_baseline; echo "---"; done

echo "=== MODIFIED ===" 
for i in 1 2 3; do ./malloc_benchmark_paper_modified; echo "---"; done

