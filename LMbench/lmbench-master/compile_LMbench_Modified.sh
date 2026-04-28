cd ~/Desktop/Bench_Malloc/LMbench/lmbench-master/src

CUSTOM_LIB=$HOME/glibc-custom-64/lib
CUSTOM_LINKER=$HOME/glibc-custom-64/lib/ld-linux-x86-64.so.2
OUTDIR=$HOME/Desktop/Bench_Malloc/LMbench/lmbench-master/bin/x86_64-linux-gnu
TIRPC_INC=/usr/include/tirpc

# bw_mem — compile only bw_mem.c, link with pre-built .o files
gcc -O2 bw_mem.c \
    $OUTDIR/getopt.o $OUTDIR/lib_mem.o $OUTDIR/lib_timing.o \
    $OUTDIR/lib_stats.o $OUTDIR/lib_debug.o $OUTDIR/lib_sched.o \
    -Wl,--rpath=$CUSTOM_LIB \
    -Wl,--dynamic-linker=$CUSTOM_LINKER \
    -I. -I$TIRPC_INC -lm -ltirpc \
    -o $OUTDIR/bw_mem_custom
echo "bw_mem_custom: $?"

# lat_mem_rd
gcc -O2 lat_mem_rd.c \
    $OUTDIR/getopt.o $OUTDIR/lib_mem.o $OUTDIR/lib_timing.o \
    $OUTDIR/lib_stats.o $OUTDIR/lib_debug.o $OUTDIR/lib_sched.o \
    -Wl,--rpath=$CUSTOM_LIB \
    -Wl,--dynamic-linker=$CUSTOM_LINKER \
    -I. -I$TIRPC_INC -lm -ltirpc \
    -o $OUTDIR/lat_mem_rd_custom
echo "lat_mem_rd_custom: $?"

# lat_ops
gcc -O2 lat_ops.c \
    $OUTDIR/getopt.o $OUTDIR/lib_timing.o \
    $OUTDIR/lib_stats.o $OUTDIR/lib_debug.o $OUTDIR/lib_sched.o \
    -Wl,--rpath=$CUSTOM_LIB \
    -Wl,--dynamic-linker=$CUSTOM_LINKER \
    -I. -I$TIRPC_INC -lm -ltirpc \
    -o $OUTDIR/lat_ops_custom
echo "lat_ops_custom: $?"

# stream
gcc -O2 stream.c \
    $OUTDIR/getopt.o $OUTDIR/lib_timing.o \
    $OUTDIR/lib_stats.o $OUTDIR/lib_debug.o $OUTDIR/lib_sched.o \
    -Wl,--rpath=$CUSTOM_LIB \
    -Wl,--dynamic-linker=$CUSTOM_LINKER \
    -I. -I$TIRPC_INC -lm -ltirpc \
    -o $OUTDIR/stream_custom
echo "stream_custom: $?"
