#!/bin/sh
set -eu
ROOT=$(CDPATH= cd -- "$(dirname "$0")/.." && pwd)
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT HUP INT TERM
SYS="$TMP/sys"
mkdir -p "$SYS/bus/pci/devices/0000:00:02.0" "$SYS/bus/usb/devices/1-1" \
    "$SYS/bus/virtio/devices/virtio0" "$SYS/class/net/eth0" "$SYS/block/vda"
printf '0x1af4\n' > "$SYS/bus/pci/devices/0000:00:02.0/vendor"
printf '0x1000\n' > "$SYS/bus/pci/devices/0000:00:02.0/device"
printf '0x020000\n' > "$SYS/bus/pci/devices/0000:00:02.0/class"
printf '1234\n' > "$SYS/bus/usb/devices/1-1/idVendor"
printf 'abcd\n' > "$SYS/bus/usb/devices/1-1/idProduct"
printf 'Test USB\n' > "$SYS/bus/usb/devices/1-1/product"
printf 'Test maker\n' > "$SYS/bus/usb/devices/1-1/manufacturer"
printf '0x1af4\n' > "$SYS/bus/virtio/devices/virtio0/vendor"
printf '0x1000\n' > "$SYS/bus/virtio/devices/virtio0/device"
printf 'up\n' > "$SYS/class/net/eth0/operstate"
printf '02:00:00:00:00:01\n' > "$SYS/class/net/eth0/address"
printf '4096\n' > "$SYS/block/vda/size"
printf '0\n' > "$SYS/block/vda/removable"
OUTPUT=$(VANTOR_SYS_ROOT="$SYS" sh "$ROOT/core/hardware/vantor-devices" scan)
for expected in 'PCI 0000:00:02.0' 'vendor=0x1af4' 'USB 1-1' 'Test maker' \
    'VirtIO virtio0' 'NET eth0 state=up' 'BLOCK vda sectors=4096'; do
    printf '%s\n' "$OUTPUT" | grep -Fq "$expected" || {
        echo "Missing expected output: $expected" >&2
        exit 1
    }
done
VANTOR_SYS_ROOT="$SYS" sh "$ROOT/core/hardware/vantor-devices" version | grep -Fxq '0.1.0'
echo '[OK] VANTOR Device Manager fixture test passed.'
