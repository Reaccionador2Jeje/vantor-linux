# VANTOR Minimal Installer

`vantor-install` 0.5.0 is VANTOR's full-screen terminal installer.

## Interface (0.5.0)

- Opens a dedicated alternate terminal screen; it does not print a CLI-style numbered menu.
- Uses a highlighted selection bar with Up/Down arrows or j/k, Enter to select, and q/Esc to exit.
- Prompts and notices each occupy a full-screen view.
- Every action runs with its output captured; the installer returns to a bounded full-screen result view instead of flooding the terminal.
- Restores the original terminal mode and screen when leaving the interface.
- Does not require `dialog`, `whiptail`, Python, or an external TUI runtime; the UI is implemented in POSIX shell with BusyBox-compatible terminal utilities.
- The Live BusyBox builds explicitly include `dd`, `od`, `stty`, `tr`, `tail` and `mktemp`, which the interface uses. A terminal of at least 80 columns by 24 rows is required.
- Requires an interactive TTY. It deliberately refuses to fall back to a line-oriented pseudo-installer when no TTY is available.

## Minimal installation flow

1. Boot the VANTOR Live environment. Live startup attempts to mount the booted ISO read-only at /run/vantor-media.
2. Choose **Easy guided installation** or **Partition and format a disk**.
3. Run `vantor-install` as root.
4. Choose **Install VANTOR Minimal**.
5. Enter the mounted target path, hostname and standard username.
6. The installer refreshes Nyan and installs `vantor-profile-minimal`.
7. It ensures the root account, standard account, wheel group, sudoers policy and home directories exist.

For a simpler first-time installation, choose **Easy guided installation**. The installer:

1. Detects unmounted ext2, ext3 or ext4 partitions.
2. Uses `/mnt/vantor-target` automatically, so no target directory needs to be typed.
3. Automatically detects the partition filesystem and requires an exact partition confirmation.
4. Mounts an existing partition read-write, or asks before erasing a disk and creating a fresh root partition.
5. Asks only for hostname, user and normal system preferences.
6. Installs the Minimal profile and prepares kernel, initramfs, GRUB menu and fstab when the Live media provides them.

The destination must be an empty mounted filesystem (a `lost+found` directory is allowed). The installer refuses `/`, symbolic-link targets and mounted disks selected for destructive preparation.

## Safety boundaries in this version

- Disk changes require explicit selection and confirmation. Partitioning or formatting erases the selected whole disk; it does not resize disks.
- It does not edit the host's bootloader.
- It does not configure filesystems or generate `fstab`.
- The `live` account is retained in the installed system, including its existing password hash, `/home/live` directory and `wheel` membership, even when a different standard username is selected. Its documented initial password is `vantor`; change it with `passwd` after booting. The `live` sudo rule is retained and requires password authentication (no `NOPASSWD` rule).
- BusyBox `su` is enabled for both x86_64 and i486 and its `/bin/su` applet link is recreated during system initialization. It requires a usable target-account password; the initial installer leaves root and the standard user's passwords locked. The wheel sudoers policy and static `sudo` executable are included; sudo requires the account password.
- A bootloader and a complete post-install boot test are still required before calling the installed system production-ready.

## Non-interactive provisioning test

```sh
sh installer/vantor-install --configure /tmp/vantor-root vantor tester
```

This command only creates account and hostname configuration under the supplied target directory. It does not install packages or touch the running host.


## Installed-system boot preparation

The installer now supports a target-only boot-file preparation command:

    vantor-install --prepare-boot TARGET KERNEL INITRAMFS ARCH

- TARGET must be a mounted filesystem, not / or a symlink.
- KERNEL and INITRAMFS must be existing, non-empty files.
- The root block device and filesystem type are detected from the target mount entry in /proc/mounts; the command does not accept a user-supplied disk path.
- Supported root filesystems are ext2, ext3 and ext4.
- Copies the kernel and initramfs into /boot, writes a GRUB menu and creates a root entry in /etc/fstab.
- Does not partition, format, erase or install GRUB to a disk. GRUB installation remains a separate, explicit step.

The initramfs entry point recognizes root=/dev/... and rootfstype=..., mounts the installed root and uses BusyBox switch_root to hand off to the installed /sbin/init. Without a root device argument, it continues into the Live system as before.

This flow is the boot plumbing; it still requires the Live environment to expose the kernel/initramfs files and a separate GRUB installation step before a target disk can boot independently.


## Installer configuration additions

The interactive installer now includes these additional setup actions:

- **Network:** records DHCP or static IPv4 configuration (interface, address/prefix, gateway and DNS) under `/etc/vantor/network.conf`. VANTOR startup applies the saved static configuration with `ip`, or requests a DHCP lease. If no saved network configuration exists, startup falls back to DHCP on detected interfaces.
- **Nyan mirror:** accepts an HTTPS repository base URL and saves it in `/etc/nyan.conf`. The installation flow asks for the mirror before refreshing the package index.
- **Additional packages:** refreshes the selected Nyan index and accepts package names separated by spaces. Nyan verifies package checksums and dependency metadata as it installs.
- **System preferences:** saves hostname, locale (`/etc/locale.conf`) and timezone (`/etc/timezone`); copies the timezone file to `/etc/localtime` when it exists in the Live environment.

These options are also available from the installer menu after installation. Before any of these four target-modifying actions writes files or invokes Nyan, the selected target must already exist as a directory, must not be a symbolic link or `/`, and must be a mounted filesystem. The installer canonicalizes the path and checks the mount with `mountpoint` (or `/proc/mounts` when that utility is unavailable); it refuses missing or unmounted targets instead of creating them. Use the exact mount point of the installed system, as with the main installation flow. This guard does not change the installed Live-account policy. The current package selection prompt uses package names rather than a graphical catalog; package availability depends on the selected mirror and architecture. Static networking requires the BusyBox `ip` applet in the image.

The interactive network, Nyan mirror, additional-package and system-preference actions now share the same mounted-target safety requirement. Network configuration can still apply settings to the running Live session where applicable; the new check specifically prevents writing target configuration or running Nyan against the wrong root.


## Disk inspection and GRUB BIOS installation

## Partitioning and formatting

The installer menu provides **Partition and format a disk** and **Easy guided installation** can start this action when no existing target partition is found.

- Only whole disks under `/dev` are accepted.
- Mounted disks and mounted partitions are rejected.
- BIOS mode creates a GPT root partition. UEFI mode creates a 512 MiB FAT ESP and a GPT root partition.
- Supported root formats are ext2, ext3 and ext4 when the matching `mkfs` tools are present.
- Every destructive action requires typing `ERASE-DISK /dev/DISK` exactly.
- The selected disk is unmounted and never resized. Partitioning and formatting destroy existing data.

The installer menu now provides two additional actions:

- **Inspect disks and partitions** displays `lsblk` output when available, or falls back to `/proc/partitions` and optional `blkid`. This action is read-only.
- **Install GRUB bootloader** checks that the installed target is mounted and already has a generated `/boot/grub/grub.cfg`. It identifies the parent whole disk from sysfs, rejects partition paths, and requires the user to type the exact disk path before running `grub-install --target=i386-pc`.

Important: the current Live image does not yet bundle `grub-install` and its BIOS modules. The menu therefore reports that the feature is unavailable and makes no disk changes until those tools are included in a future image. This implementation is a guarded integration point, not proof of a working installed bootloader. The disk inventory is informational only; partitioning and formatting remain manual.


## BIOS and UEFI GRUB installation

The bootloader action now has separate guarded paths:

- **BIOS:** installs the `i386-pc` GRUB target to the detected whole disk. The user must type the exact disk path.
- **UEFI x86_64:** requires an existing EFI System Partition mounted as FAT at `TARGET/boot/efi`; it installs the `x86_64-efi` target using the removable-media fallback path and does not alter firmware NVRAM.
- Neither path partitions, formats or erases storage. A mismatch or missing ESP aborts before invoking GRUB.

This is installer-side support only. The Live ISO must still bundle `grub-install` and the matching BIOS/UEFI platform modules before either action is usable. The current ISO's host-side GRUB rescue tooling does not automatically provide those commands inside the Live environment.

## Standard mount points

The Minimal root filesystem creates `/mnt` and `/media` at image-build time, so the installer default `/mnt` exists. `/mnt` is only an empty mount point until an existing partition is mounted there; creating the directory does not mount or format a disk. The installer can also create a custom mount point such as `/mnt/vantor-target` before mounting an existing supported filesystem.

## Mounting an existing installation partition

The installer menu includes **Mount existing Linux partition**. It accepts an existing block device and an ext2, ext3, or ext4 filesystem, then mounts it at a user-selected absolute mount point (default `/mnt/vantor-target`). It refuses non-`/dev` paths, non-block devices, unsupported filesystem types, symbolic-link mount points, and mount points that are already in use. It does not create partitions, format filesystems, or erase data.

After mounting, choose **Install VANTOR Minimal** and enter that exact mount point. The installer now passes the selected target through to the hostname/locale/timezone and additional-package steps, avoiding accidental writes to a different default path.


## Nyan package catalog and batch installation

Installer 0.4.0 refreshes the selected architecture's Nyan index and displays every package published for that architecture. Enter one or more package names separated by spaces to install them in one Nyan invocation; enter `search:TERM` to search the catalog and then choose package names from the results. The installer uses the target root, repository mirror and architecture selected for that installation. Nyan validates each package name and resolves dependencies. During interactive terminal installs, Nyan displays a small animated Nyan Cat-style progress indicator for resolving, downloading, verifying and unpacking each package. Non-interactive output remains clean and machine-readable. The catalog only contains packages actually published for the selected architecture; it does not imply that every planned package exists yet.


## VANTOR Storage Manager

The installed base image includes `/usr/sbin/vantor-storage`:

- `scan` / `status`: lists block devices from sysfs and currently mounted filesystems.
- `filesystems`: displays filesystem drivers registered by the running kernel.
- `mount DEVICE TARGET FSTYPE`: mounts an existing block device at an absolute mount point. It accepts ext2/3/4, vfat, exfat, ntfs and iso9660, refuses non-block devices, symlink targets, an already-used mount point and `/`, and applies `nosuid,nodev`.
- `umount TARGET`: unmounts an exact mounted target, refusing `/` and targets not present in `/proc/mounts`.
- `fstab-check`: performs a basic structural check that each non-comment entry has at least four fields.
- `mount-all`: delegates to `mount -a` using the installed `/etc/fstab`.

Examples (run as root):

    vantorctl storage scan
    vantor-storage mount /dev/sdb1 /media/usb vfat
    vantor-storage umount /media/usb
    vantorctl storage fstab-check

These commands do not partition, format, repair or erase filesystems. Filesystem repair tools and automatic removable-media discovery are not included yet. The mount command is explicit: it never guesses a filesystem type or mounts a disk automatically.


## Removable storage

The base `vantor-storage` command can list devices the kernel marks as removable and mount a selected device explicitly:

    vantor-storage removable
    vantor-storage mount-removable /dev/sdb1 vfat
    vantor-storage umount-removable /dev/sdb1

Removable-media mounts are deliberately read-only and use `nosuid,nodev,noexec`. The tool verifies the device exists in sysfs and is marked removable before mounting it under `/media/DEVICE`. It does not automatically mount USB devices on insertion, infer filesystem types, or write to removable media. The filesystem type must be supplied explicitly. This avoids silently mounting unknown media with write access.
