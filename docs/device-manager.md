# VANTOR Device Manager

**VANTOR Device Manager 0.1.0** is the read-only companion to VANTOR Hardware.

Source: `core/hardware/vantor-devices`  
Installed command: `/usr/sbin/vantor-devices`

## What it reports

- PCI vendor/device/class IDs, bound driver and module candidates.
- USB vendor/product IDs, product/manufacturer labels, bound driver and module candidates.
- VirtIO device IDs, bound driver and module candidates.
- Network interface state and hardware address.
- Block-device sector count and removable flag.
- A compact hardware summary.

The command reads sysfs and may ask `modprobe -R` to resolve a device modalias. That lookup is informational only. It does **not** load modules or change driver bindings, network settings, storage, firmware, or device state.

## Commands

```sh
vantor-devices scan
vantor-devices pci
vantor-devices usb
vantor-devices virtio
vantor-devices network
vantor-devices block
vantor-devices summary
vantor-devices version
```

For isolated tests, `VANTOR_SYS_ROOT` and `VANTOR_PROC_ROOT` can point to fixture directories. Missing sysfs subsystems are reported without failing the scan.

## Scope

This is an inventory and compatibility-reporting foundation, not a full driver installer or hardware configuration manager. Automatic driver installation, firmware deployment, binding changes and hardware tuning are intentionally outside this version.
