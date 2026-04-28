#!/usr/bin/env bash
set -euo pipefail

###############################################################################
# NGINX BASELINE vs MODIFIED GLIBC BENCHMARK SCRIPT
# For your trie-based malloc evaluation
#
# What it does:
# 1. Installs apachebench if missing
# 2. Creates 10MB static file
# 3. Starts baseline nginx
# 4. Runs ab benchmark
# 5. Stops nginx
# 6. Starts modified nginx
# 7. Runs ab benchmark
# 8. Stops nginx
# 9. Prints summary logs location
###############################################################################

########################
# CONFIGURE THESE PATHS
########################

BASELINE_DIR="/opt/nginx-baseline"
MODIFIED_DIR="/opt/nginx-modified"

BASELINE_NGINX="$BASELINE_DIR/sbin/nginx"
MODIFIED_NGINX="$MODIFIED_DIR/sbin/nginx"

BASELINE_HTML="$BASELINE_DIR/html"
MODIFIED_HTML="$MODIFIED_DIR/html"

BASELINE_PORT=8080
MODIFIED_PORT=8081

REQUESTS=100000
CONCURRENCY=100


sudo chown -R $USER:$USER /opt/nginx-baseline /opt/nginx-modified

########################
# HELPERS
########################

need_cmd() {
    command -v "$1" >/dev/null 2>&1 || {
        echo "[+] Installing missing package for: $1"
        sudo apt update
        sudo apt install -y apache2-utils
    }
}

stop_nginx() {
    pkill -f "$BASELINE_NGINX" 2>/dev/null || true
    pkill -f "$MODIFIED_NGINX" 2>/dev/null || true
    sleep 1
}

########################
# CHECK DEPENDENCIES
########################

need_cmd ab
need_cmd dd

########################
# PREPARE TEST FILES
########################

mkdir -p "$BASELINE_HTML"
mkdir -p "$MODIFIED_HTML"

if [ ! -f "$BASELINE_HTML/test.bin" ]; then
    echo "[+] Creating 10MB test file for baseline..."
    dd if=/dev/zero of="$BASELINE_HTML/test.bin" bs=1M count=10 status=none
fi

cp "$BASELINE_HTML/test.bin" "$MODIFIED_HTML/test.bin"

########################
# CLEAN OLD INSTANCES
########################

stop_nginx

########################
# START BASELINE NGINX
########################

echo "[+] Starting baseline nginx..."

"$BASELINE_NGINX" \
    -p "$BASELINE_DIR/" \
    -c conf/nginx.conf

sleep 2

echo "[+] Running ApacheBench on baseline..."

ab -n "$REQUESTS" -c "$CONCURRENCY" \
"http://127.0.0.1/test.bin" \
| tee nginx_baseline_static.log

stop_nginx

########################
# START MODIFIED NGINX
########################

echo "[+] Starting modified nginx..."

LD_LIBRARY_PATH=/home/saraj/glibc-custom-64/lib:/lib/x86_64-linux-gnu:/usr/lib/x86_64-linux-gnu \
"$MODIFIED_NGINX" \
    -p "$MODIFIED_DIR/" \
    -c conf/nginx.conf

sleep 2

echo "[+] Running ApacheBench on modified..."

ab -n "$REQUESTS" -c "$CONCURRENCY" \
"http://127.0.0.1/test.bin" \
| tee nginx_modified_static.log

stop_nginx

########################
# DONE
########################

echo
echo "======================================="
echo "Benchmark complete."
echo "Logs:"
echo "  nginx_baseline_static.log"
echo "  nginx_modified_static.log"
echo "======================================="
