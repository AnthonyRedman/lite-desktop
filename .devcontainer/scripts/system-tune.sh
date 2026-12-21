#!/usr/bin/env bash
# Root-level tuning. Every step is best-effort; failures are logged, never fatal.
D="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
. "$D/../config/defaults.env"
[ -f /workspaces/persistent-data/lite.env ] && . /workspaces/persistent-data/lite.env
if swapon --show 2>/dev/null | grep -q zram; then echo "[tune] zram already on"
else
  modprobe zram 2>/dev/null
  if [ -e /sys/block/zram0/disksize ]; then
    (echo lz4 > /sys/block/zram0/comp_algorithm || echo zstd > /sys/block/zram0/comp_algorithm) 2>/dev/null
    echo "$ZRAM_SIZE" > /sys/block/zram0/disksize && mkswap -q /dev/zram0 && swapon -p 100 /dev/zram0 \
      && echo "[tune] zram enabled ($ZRAM_SIZE)" || echo "[tune] zram setup failed"
  fi
fi
if ! swapon --show 2>/dev/null | grep -q .; then
  echo "[tune] zram unavailable, trying 2G swapfile fallback"
  fallocate -l 2G /var/lite.swap 2>/dev/null && chmod 600 /var/lite.swap && mkswap -q /var/lite.swap \
    && swapon -p 10 /var/lite.swap && echo "[tune] swapfile on" || { rm -f /var/lite.swap; echo "[tune] no swap available"; }
fi
sysctl -qw vm.swappiness=100 vm.page-cluster=0 vm.vfs_cache_pressure=100 2>/dev/null || true
