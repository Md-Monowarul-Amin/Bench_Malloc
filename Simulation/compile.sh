# against your modified glibc
for test in use_after_free_pattern double_free; do
    gcc ${test}.c -o ${test}_modified \
        -Wl,--rpath=$HOME/glibc-custom-64/lib \
        -Wl,--dynamic-linker=$HOME/glibc-custom-64/lib/ld-linux-x86-64.so.2 \
        -lpthread -O0 -g
    
    # against baseline
    gcc ${test}.c -o ${test}_baseline \
        -lpthread -O0 -g
done
