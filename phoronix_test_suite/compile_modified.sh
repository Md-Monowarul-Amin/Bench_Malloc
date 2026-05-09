# Step 1 — set everything in current shell
export CUSTOM_LIB=$HOME/glibc-custom-64/lib
export CUSTOM_LINKER=$HOME/glibc-custom-64/lib/ld-linux-x86-64.so.2
export LD_LIBRARY_PATH=$CUSTOM_LIB:$LD_LIBRARY_PATH
export LD_PRELOAD=$CUSTOM_LIB/libc.so.6
export LDFLAGS="-Wl,--rpath=$CUSTOM_LIB \
    -Wl,--dynamic-linker=$CUSTOM_LINKER"
export CC="gcc $LDFLAGS"
export CXX="g++ $LDFLAGS"

# Step 2 — verify environment is set
echo "CUSTOM_LIB = $CUSTOM_LIB"
echo "LD_PRELOAD = $LD_PRELOAD"
echo "CC = $CC"

# Step 3 — delete old compiled tests
# so phoronix recompiles with your CC and LDFLAGS
rm -rf ~/.phoronix-test-suite/installed-tests/

# Step 4 — install ALL tests fresh
phoronix-test-suite install pts/compress-7zip
phoronix-test-suite install pts/openssl
phoronix-test-suite install pts/sqlite
phoronix-test-suite install pts/hackbench
phoronix-test-suite install pts/nginx
phoronix-test-suite install pts/apache

# Step 5 — verify ALL compiled binaries use your glibc
echo "=== Verifying all PTS binaries ==="
for test in compress-7zip openssl sqlite hackbench nginx apache; do
    binary=$(find ~/.phoronix-test-suite/installed-tests/pts/$test* \
        -type f -executable 2>/dev/null | head -1)
    if [ -n "$binary" ]; then
        result=$(ldd "$binary" 2>/dev/null | grep "libc.so" | awk '{print $3}')
        echo "$test: $result"
    else
        echo "$test: binary not found"
    fi
done
