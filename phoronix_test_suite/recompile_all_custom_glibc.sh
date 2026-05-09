#!/bin/bash

CUSTOM_LIB=$HOME/glibc-custom-64/lib
CUSTOM_LINKER=$HOME/glibc-custom-64/lib/ld-linux-x86-64.so.2
RPATH="-Wl,--rpath=$CUSTOM_LIB"
DYNLINK="-Wl,--dynamic-linker=$CUSTOM_LINKER"
CUSTOM_FLAGS="$RPATH $DYNLINK"

echo "=== Recompiling all PTS benchmarks with custom glibc ==="
echo "Custom lib: $CUSTOM_LIB"
echo "Custom linker: $CUSTOM_LINKER"
echo ""

# ── compress-7zip ─────────────────────────────────────────────────────────
echo "--- [1/6] Recompiling compress-7zip ---"
ZIP_DIR=$HOME/.phoronix-test-suite/installed-tests/pts/compress-7zip-1.13.0
cd $ZIP_DIR

make -C CPP/7zip/Bundles/Alone2 \
    -f ../../cmpl_gcc.mak \
    LDFLAGS="$CUSTOM_FLAGS" \
    CC="gcc" \
    CXX="g++" \
    LOCAL_LINK_FLAGS="$CUSTOM_FLAGS" \
    -j$(nproc) 2>&1 | tail -5

echo -n "7zz links to: "
ldd $ZIP_DIR/CPP/7zip/Bundles/Alone2/_o/7zz 2>/dev/null \
    | grep "libc.so" | awk '{print $3}'

# ── redis ─────────────────────────────────────────────────────────────────
echo ""
echo "--- [2/6] Recompiling redis ---"
REDIS_DIR=$HOME/.phoronix-test-suite/installed-tests/pts/redis-1.5.1/redis-8.6.0
cd $REDIS_DIR

make distclean 2>/dev/null
make -j$(nproc) \
    MALLOC=libc \
    LDFLAGS="$CUSTOM_FLAGS" 2>&1 | tail -5

echo -n "redis-server links to: "
ldd $REDIS_DIR/src/redis-server 2>/dev/null \
    | grep "libc.so" | awk '{print $3}'

# ── nginx ─────────────────────────────────────────────────────────────────
echo ""
echo "--- [3/6] Recompiling nginx ---"
NGINX_BASE=$HOME/.phoronix-test-suite/installed-tests/pts/nginx-3.1.0
NGINX_SRC=$NGINX_BASE/nginx-1.30.0
NGINX_INSTALL=$NGINX_BASE/nginx_

cd $NGINX_SRC

./configure \
    --prefix=$NGINX_INSTALL \
    --with-ld-opt="$CUSTOM_FLAGS" 2>&1 | tail -3

make -j$(nproc) 2>&1 | tail -3
make install 2>&1 | tail -3

echo -n "nginx links to: "
ldd $NGINX_INSTALL/sbin/nginx 2>/dev/null \
    | grep "libc.so" | awk '{print $3}'

# ── sqlite ────────────────────────────────────────────────────────────────
echo ""
echo "--- [4/6] Recompiling sqlite ---"
SQLITE_BASE=$HOME/.phoronix-test-suite/installed-tests/pts/sqlite-2.3.0
SQLITE_SRC=$(find $SQLITE_BASE -maxdepth 1 -type d \
    -name "sqlite-autoconf*" | head -1)

cd $SQLITE_BASE

# check what sqlite-benchmark is
file sqlite-benchmark
ls sqlite_/

# recompile from autoconf source
if [ -n "$SQLITE_SRC" ]; then
    cd $SQLITE_SRC
    ./configure \
        --prefix=$SQLITE_BASE/sqlite_ \
        LDFLAGS="$CUSTOM_FLAGS"
    make -j$(nproc) 2>&1 | tail -3
    make install 2>&1 | tail -3
fi

# recompile sqlite-benchmark directly
cd $SQLITE_BASE
if [ -f "sqlite-benchmark" ]; then
    # find source
    SRC=$(find . -name "*.c" | grep -i bench | head -1)
    if [ -n "$SRC" ]; then
        gcc $SRC \
            $CUSTOM_FLAGS \
            -lpthread -ldl -lm -O2 \
            -o sqlite-benchmark-custom
        echo -n "sqlite-benchmark links to: "
        ldd sqlite-benchmark-custom | grep "libc.so" | awk '{print $3}'
    fi
fi

echo -n "sqlite_ binary links to: "
find $SQLITE_BASE/sqlite_ -type f -executable | head -1 | \
    xargs ldd 2>/dev/null | grep "libc.so" | awk '{print $3}'

# ── apache ────────────────────────────────────────────────────────────────
echo ""
echo "--- [5/6] Recompiling apache ---"
APACHE_BASE=$HOME/.phoronix-test-suite/installed-tests/pts/apache-*
APACHE_BASE=$(echo $APACHE_BASE | awk '{print $1}')
APACHE_INSTALL=$APACHE_BASE/httpd_

cd $APACHE_BASE

# extract and compile apr first
APR_SRC=$APACHE_BASE/apr-1.7.2
if [ ! -d "$APR_SRC" ]; then
    tar -xjf apr-1.7.2.tar.bz2
fi

APR_UTIL_SRC=$APACHE_BASE/apr-util-1.6.3
if [ ! -d "$APR_UTIL_SRC" ]; then
    tar -xjf apr-util-1.6.3.tar.bz2
fi

# compile apr
cd $APR_SRC
./configure --prefix=$APACHE_BASE/apr_ \
    LDFLAGS="$CUSTOM_FLAGS"
make -j$(nproc) 2>&1 | tail -3
make install 2>&1 | tail -3

# compile apr-util
cd $APR_UTIL_SRC
./configure --prefix=$APACHE_BASE/apr-util_ \
    --with-apr=$APACHE_BASE/apr_ \
    LDFLAGS="$CUSTOM_FLAGS"
make -j$(nproc) 2>&1 | tail -3
make install 2>&1 | tail -3

# extract and compile httpd
HTTPD_SRC=$APACHE_BASE/httpd-2.4.56
if [ ! -d "$HTTPD_SRC" ]; then
    tar -xjf httpd-2.4.56.tar.bz2
fi

cd $HTTPD_SRC
./configure \
    --prefix=$APACHE_INSTALL \
    --with-apr=$APACHE_BASE/apr_ \
    --with-apr-util=$APACHE_BASE/apr-util_ \
    LDFLAGS="$CUSTOM_FLAGS" 2>&1 | tail -3

make -j$(nproc) 2>&1 | tail -5
make install 2>&1 | tail -3

echo -n "httpd links to: "
ldd $APACHE_INSTALL/bin/httpd 2>/dev/null \
    | grep "libc.so" | awk '{print $3}'

# ── hackbench ─────────────────────────────────────────────────────────────
echo ""
echo "--- [6/6] Recompiling hackbench ---"
HACK_DIR=$HOME/.phoronix-test-suite/installed-tests/pts/hackbench-1.0.0
cd $HACK_DIR

# recompile from source
gcc hackbench.c \
    $CUSTOM_FLAGS \
    -lpthread -O2 \
    -o hackbench_bin_custom

echo -n "hackbench links to: "
ldd $HACK_DIR/hackbench_bin_custom 2>/dev/null \
    | grep "libc.so" | awk '{print $3}'

# ── Final Verification ────────────────────────────────────────────────────
echo ""
echo "=== Final Verification ==="
echo -n "compress-7zip: "
ldd $HOME/.phoronix-test-suite/installed-tests/pts/compress-7zip-1.13.0/CPP/7zip/Bundles/Alone2/_o/7zz \
    2>/dev/null | grep "libc.so" | awk '{print $3}'

echo -n "redis:         "
ldd $HOME/.phoronix-test-suite/installed-tests/pts/redis-1.5.1/redis-8.6.0/src/redis-server \
    2>/dev/null | grep "libc.so" | awk '{print $3}'

echo -n "nginx:         "
ldd $HOME/.phoronix-test-suite/installed-tests/pts/nginx-3.1.0/nginx_/sbin/nginx \
    2>/dev/null | grep "libc.so" | awk '{print $3}'

echo -n "sqlite:        "
find $HOME/.phoronix-test-suite/installed-tests/pts/sqlite-2.3.0/sqlite_ \
    -type f -executable 2>/dev/null | head -1 | \
    xargs ldd 2>/dev/null | grep "libc.so" | awk '{print $3}'

echo -n "apache:        "
ldd $HOME/.phoronix-test-suite/installed-tests/pts/apache-*/httpd_/bin/httpd \
    2>/dev/null | grep "libc.so" | awk '{print $3}'

echo -n "hackbench:     "
ldd $HOME/.phoronix-test-suite/installed-tests/pts/hackbench-1.0.0/hackbench_bin_custom \
    2>/dev/null | grep "libc.so" | awk '{print $3}'

echo ""
echo "Expected for all: $CUSTOM_LIB/libc.so.6"

