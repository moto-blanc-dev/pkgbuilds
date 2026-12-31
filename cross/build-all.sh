#!/usr/bin/env bash
set -euo pipefail

SYSROOT="${1:?Usage: $0 <sysroot-aarch64> <out-dir> [pkg1 pkg2 ...]}"
OUTDIR="${2:?Usage: $0 <sysroot-aarch64> <out-dir> [pkg1 pkg2 ...]}"
shift 2

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
WORK_DIR="${BLANC_CROSS_WORK:-${TMPDIR:-/tmp}/blanc-cross-work}"
CROSS_ENV="$WORK_DIR/cross-env"
SRCDEST="${SRCDEST:-$WORK_DIR/srcdest}"
HOST_BIN="${BLANC_HOST_BIN:-$WORK_DIR/host-bin}"

mkdir -p "$OUTDIR" "$SRCDEST" "$CROSS_ENV"
"$SCRIPT_DIR/gen-cross-env.sh" "$SYSROOT" "$CROSS_ENV"

export PATH="${HOST_BIN}:${PATH}"
export BLANC_CROSS_SYSROOT="$SYSROOT"
export BLANC_MESON_CROSS="$CROSS_ENV/meson-aarch64.ini"
export BLANC_CMAKE_TOOLCHAIN="$CROSS_ENV/toolchain-aarch64.cmake"
export PKGDEST="$OUTDIR"
export SRCDEST="$SRCDEST"

if [ $# -gt 0 ]; then
  TARGETS=("$@")
else
  TARGETS=(
    moto-blanc-config
    android-apns-conf
    81voltd
    hexagonrpc-moto-blanc
    modemmanager-qmap
    libfprint-moto-blanc
    robot-shell
    robot-shell-images
    moto-blanc-installer
    mesa-adreno8
    linux-moto-blanc
  )
fi

for pkg in "${TARGETS[@]}"; do
  echo "================================================================"
  echo "==> Cross-building package: $pkg"
  echo "================================================================"
  BUILD_STAGE="$WORK_DIR/pkgbuild-stage/$pkg"
  rm -rf "$BUILD_STAGE"
  mkdir -p "$BUILD_STAGE"
  cp -a "$REPO_ROOT/$pkg/." "$BUILD_STAGE/"
  (
    cd "$BUILD_STAGE"
    CARCH=aarch64 makepkg --config "$CROSS_ENV/makepkg-aarch64.conf" -f --nodeps --skipinteg --noconfirm
  )
done
echo "=== ALL REQUESTED PACKAGES BUILT INTO $OUTDIR ==="
ls -lh "$OUTDIR"/*.pkg.tar.zst
