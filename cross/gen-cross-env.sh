#!/usr/bin/env bash
set -euo pipefail
SYSROOT="${1:?Usage: $0 <sysroot-aarch64> <out-dir>}"
OUTDIR="${2:?Usage: $0 <sysroot-aarch64> <out-dir>}"
CROSS_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
mkdir -p "$OUTDIR"

cat > "$OUTDIR/meson-aarch64.ini" <<INI
[binaries]
c = 'aarch64-linux-gnu-gcc'
cpp = 'aarch64-linux-gnu-g++'
ar = 'aarch64-linux-gnu-ar'
strip = 'aarch64-linux-gnu-strip'
pkg-config = '${CROSS_DIR}/aarch64-pkg-config'
pkgconfig = '${CROSS_DIR}/aarch64-pkg-config'
llvm-config = '${CROSS_DIR}/aarch64-llvm-config'
wayland-scanner = '/usr/bin/wayland-scanner'
glib-mkenums = '/usr/bin/glib-mkenums'
glib-genmarshal = '/usr/bin/glib-genmarshal'
gdbus-codegen = '/usr/bin/gdbus-codegen'
glib-compile-resources = '/usr/bin/glib-compile-resources'
glib-compile-schemas = '/usr/bin/glib-compile-schemas'

[built-in options]
c_args = ['--sysroot=${SYSROOT}', '-isystem', '${SYSROOT}/usr/include', '-O2', '-pipe']
cpp_args = ['--sysroot=${SYSROOT}', '-isystem', '${SYSROOT}/usr/include', '-O2', '-pipe']
c_link_args = ['--sysroot=${SYSROOT}', '-L${SYSROOT}/usr/lib', '-Wl,-rpath-link,${SYSROOT}/usr/lib']
cpp_link_args = ['--sysroot=${SYSROOT}', '-L${SYSROOT}/usr/lib', '-Wl,-rpath-link,${SYSROOT}/usr/lib']

[properties]
sys_root = '${SYSROOT}'
pkg_config_libdir = '${SYSROOT}/usr/lib/pkgconfig:${SYSROOT}/usr/share/pkgconfig'
needs_exe_wrapper = true

[host_machine]
system = 'linux'
cpu_family = 'aarch64'
cpu = 'armv8-a'
endian = 'little'
INI

cat > "$OUTDIR/toolchain-aarch64.cmake" <<CMAKE
set(CMAKE_SYSTEM_NAME Linux)
set(CMAKE_SYSTEM_PROCESSOR aarch64)
set(CMAKE_SYSROOT "${SYSROOT}")

set(CMAKE_C_COMPILER aarch64-linux-gnu-gcc)
set(CMAKE_CXX_COMPILER aarch64-linux-gnu-g++)
set(CMAKE_AR aarch64-linux-gnu-ar CACHE FILEPATH "" FORCE)
set(CMAKE_RANLIB aarch64-linux-gnu-ranlib CACHE FILEPATH "" FORCE)

set(CMAKE_FIND_ROOT_PATH "${SYSROOT}" "${SYSROOT}/usr")
set(CMAKE_FIND_ROOT_PATH_MODE_PROGRAM NEVER)
set(CMAKE_FIND_ROOT_PATH_MODE_LIBRARY ONLY)
set(CMAKE_FIND_ROOT_PATH_MODE_INCLUDE ONLY)
set(CMAKE_FIND_ROOT_PATH_MODE_PACKAGE ONLY)

set(QT_HOST_PATH "/usr" CACHE PATH "")
set(QT_HOST_PATH_CMAKE_DIR "/usr/lib/cmake" CACHE PATH "")
set(CMAKE_C_FLAGS_INIT "-isystem ${SYSROOT}/usr/include")
set(CMAKE_CXX_FLAGS_INIT "-isystem ${SYSROOT}/usr/include")
set(CMAKE_EXE_LINKER_FLAGS_INIT "-L${SYSROOT}/usr/lib -Wl,-rpath-link,${SYSROOT}/usr/lib")
set(CMAKE_SHARED_LINKER_FLAGS_INIT "-L${SYSROOT}/usr/lib -Wl,-rpath-link,${SYSROOT}/usr/lib")
set(CMAKE_MODULE_LINKER_FLAGS_INIT "-L${SYSROOT}/usr/lib -Wl,-rpath-link,${SYSROOT}/usr/lib")
set(PKG_CONFIG_EXECUTABLE "${CROSS_DIR}/aarch64-pkg-config" CACHE FILEPATH "" FORCE)
CMAKE

cat /etc/makepkg.conf > "$OUTDIR/makepkg-aarch64.conf"
cat >> "$OUTDIR/makepkg-aarch64.conf" <<MK
CARCH="aarch64"
CHOST="aarch64-unknown-linux-gnu"
CFLAGS="-march=armv8-a -O2 -pipe -fno-plt -fexceptions -Wp,-D_FORTIFY_SOURCE=2 -Wformat -Werror=format-security -fstack-clash-protection"
CXXFLAGS="\$CFLAGS -Wp,-D_GLIBCXX_ASSERTIONS"
LDFLAGS="-Wl,-O1,--sort-common,--as-needed,-z,relro,-z,now"
PACKAGER="moto-blanc-dev <hcgstd@proton.me>"
COMPRESSZST=(zstd -c -T0 --fast=3 -)
OPTIONS=(!strip !debug !lto docs !libtool !staticlibs emptydirs zipman purge)
MK
echo "Generated cross configs in $OUTDIR"
