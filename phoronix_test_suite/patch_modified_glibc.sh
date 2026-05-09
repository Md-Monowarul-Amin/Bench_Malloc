CUSTOM_LIB=$HOME/glibc-custom-64/lib
CUSTOM_LINKER=$HOME/glibc-custom-64/lib/ld-linux-x86-64.so.2
LIB_PATH="$CUSTOM_LIB:/usr/lib/x86_64-linux-gnu:/lib/x86_64-linux-gnu"

# ── redis ─────────────────────────────────────────────────────────────────
REDIS_BASE=$HOME/.phoronix-test-suite/installed-tests/pts/redis-1.5.1
REDIS_DIR=$REDIS_BASE/redis-8.6.0
cat > $REDIS_BASE/redis << SCRIPT
#!/bin/bash
cd $REDIS_DIR
echo "io-threads 8
io-threads-do-reads yes
tcp-keepalive 0" > redis.conf
$CUSTOM_LINKER --library-path $LIB_PATH ./src/redis-server redis.conf &
REDIS_SERVER_PID=\$!
sleep 6
THREADCOUNT=\$((\$NUM_CPU_CORES>128?128:\$NUM_CPU_CORES))
$CUSTOM_LINKER --library-path $LIB_PATH \
    ./src/redis-benchmark --threads \$THREADCOUNT \$@ > \$LOG_FILE
kill \$REDIS_SERVER_PID
sed "s/\"/ /g" -i \$LOG_FILE
SCRIPT
chmod +x $REDIS_BASE/redis
echo "✓ redis patched"

# ── nginx ─────────────────────────────────────────────────────────────────
NGINX_DIR=$HOME/.phoronix-test-suite/installed-tests/pts/nginx-3.1.0
cat > $NGINX_DIR/nginx << SCRIPT
#!/bin/sh
cd $NGINX_DIR
$CUSTOM_LINKER --library-path $LIB_PATH \
    ./nginx_/sbin/nginx \
    -c $NGINX_DIR/nginx_/conf/nginx.conf &
sleep 2
./wrk-4.2.0/wrk -t \$NUM_CPU_CORES \$@ > \$LOG_FILE 2>&1
$CUSTOM_LINKER --library-path $LIB_PATH \
    ./nginx_/sbin/nginx -s stop 2>/dev/null
echo \$? > ~/test-exit-status
SCRIPT
chmod +x $NGINX_DIR/nginx
echo "✓ nginx patched"

# ── sqlite ────────────────────────────────────────────────────────────────
SQLITE_DIR=$HOME/.phoronix-test-suite/installed-tests/pts/sqlite-2.3.0
SQLITE_BIN=$SQLITE_DIR/sqlite_/bin/sqlite3
cat > $SQLITE_DIR/sqlite << SCRIPT
#!/bin/bash
cd $SQLITE_DIR
thread_num=\$1
if ! [[ "\$thread_num" =~ ^[0-9]+$ ]]; then
    thread_num=1
fi
$CUSTOM_LINKER --library-path $LIB_PATH \
    $SQLITE_BIN \$@ > \$LOG_FILE 2>&1
echo \$? > ~/test-exit-status
SCRIPT
chmod +x $SQLITE_DIR/sqlite
echo "✓ sqlite patched"

# ── apache ────────────────────────────────────────────────────────────────
APACHE_DIR=$HOME/.phoronix-test-suite/installed-tests/pts/apache-3.0.0
cat > $APACHE_DIR/apache << SCRIPT
#!/bin/sh
cd $APACHE_DIR
$CUSTOM_LINKER --library-path $LIB_PATH \
    ./httpd_/bin/httpd \
    -k start -f $APACHE_DIR/httpd_/conf/httpd.conf
sleep 2
./wrk-4.2.0/wrk -t \$NUM_CPU_CORES \$@ > \$LOG_FILE 2>&1
$CUSTOM_LINKER --library-path $LIB_PATH \
    ./httpd_/bin/httpd \
    -k stop -f $APACHE_DIR/httpd_/conf/httpd.conf 2>/dev/null
echo \$? > ~/test-exit-status
SCRIPT
chmod +x $APACHE_DIR/apache
echo "✓ apache patched"

# ── hackbench ─────────────────────────────────────────────────────────────
HACK_DIR=$HOME/.phoronix-test-suite/installed-tests/pts/hackbench-1.0.0
cat > $HACK_DIR/hackbench << SCRIPT
#!/bin/sh
cd $HACK_DIR
$CUSTOM_LINKER --library-path $LIB_PATH \
    ./hackbench_bin_custom \$@ > \$LOG_FILE 2>&1
echo \$? > ~/test-exit-status
SCRIPT
chmod +x $HACK_DIR/hackbench
echo "✓ hackbench patched"

echo ""
echo "=== All scripts patched ==="
