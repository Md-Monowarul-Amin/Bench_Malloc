CUSTOM_LINKER=$HOME/glibc-custom-64/lib/ld-linux-x86-64.so.2
CUSTOM_LIB=$HOME/glibc-custom-64/lib
LIB_PATH="$CUSTOM_LIB:/usr/lib/x86_64-linux-gnu:/lib/x86_64-linux-gnu"

echo "=== stream ==="
$CUSTOM_LINKER --library-path $LIB_PATH \
    ~/.phoronix-test-suite/installed-tests/pts/stream-1.3.4/stream-bin 2>&1 | head -3

echo "=== 7zip ==="
$CUSTOM_LINKER --library-path $LIB_PATH \
    ~/.phoronix-test-suite/installed-tests/pts/compress-7zip-1.13.0/CPP/7zip/Bundles/Alone2/_o/7zz \
    --version 2>&1 | head -3

echo "=== redis ==="
$CUSTOM_LINKER --library-path $LIB_PATH \
    ~/.phoronix-test-suite/installed-tests/pts/redis-1.5.1/redis-8.6.0/src/redis-server \
    --version 2>&1

echo "=== nginx ==="
$CUSTOM_LINKER --library-path $LIB_PATH \
    ~/.phoronix-test-suite/installed-tests/pts/nginx-3.1.0/nginx_/sbin/nginx \
    -v 2>&1

##
#echo "=== openssl ==="
#$CUSTOM_LINKER --library-path $LIB_PATH:~/.phoronix-test-suite/installed-tests/pts/openssl-4.0.0/openssl-4.0.0 \
#    ~/.phoronix-test-suite/installed-tests/pts/openssl-4.0.0/openssl-4.0.0/apps/openssl \
#    version 2>&1

echo "=== ramspeed ==="
$CUSTOM_LINKER --library-path $LIB_PATH \
    ~/.phoronix-test-suite/installed-tests/pts/ramspeed-1.4.3/ramsmp-3.5.0/ramsmp \
    2>&1 | head -3
