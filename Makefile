SHELL := /bin/bash
.DEFAULT_GOAL := help
.PHONY: help info check image desktop-files termux-files check-shell check-config check-sources check-python check-nyan check-workflows openrc-files sources-ready fetch-sources toolchain kernel kernel-legacy busybox busybox-legacy sudo sudo-legacy sudo-files initramfs initramfs-legacy openrc openrc-legacy openrc-files rootfs rootfs-legacy termux-rootfs boot-files iso iso-legacy image-legacy clean kernel-files initramfs-files

help:
	@printf '%s\n' 'VANTOR Linux — Genesis' '' \
	  'Targets:' '  make info          Show project configuration' \
	  '  make check         Run all repository checks and tests' '  make desktop-files Validate VANTOR Desktop Genesis files' \
	  '  make check-shell   Validate shell scripts' '  make check-config  Validate build configuration' \
	  '  make check-sources Validate source manifest structure' '  make check-python  Compile and test Python tools' '  make check-nyan    Validate Nyan package manager syntax' \
	  '  make sources-ready Require verified source checksums' '  make fetch-sources Download and verify pinned archives' \
	  '  make toolchain      Build Binutils and GCC pass 1' '  make kernel         Build VANTOR x86_64 Linux kernel and modules' '  make kernel-legacy  Build 486SX-compatible 32-bit legacy kernel' \
	  '  make busybox        Build static x86_64 BusyBox userspace' '  make busybox-legacy Build static i486 BusyBox userspace' '  make sudo           Build static x86_64 sudo privilege utility' '  make sudo-legacy    Build static i486 sudo privilege utility' '  make openrc         Build static x86_64 OpenRC init and services' '  make openrc-legacy  Build static i486 OpenRC init and services' '  make initramfs      Assemble x86_64 early userspace' '  make initramfs-legacy Assemble i486 early userspace' \
	  '  make rootfs         Assemble the x86_64 VANTOR rootfs skeleton' '  make rootfs-legacy  Assemble the i486 VANTOR rootfs skeleton' \
	  '  make boot-files     Check bootloader configuration and builder' \
	  '  make iso            Build the x86_64 GRUB ISO from existing artifacts' '  make image          Build kernel, userspace, initramfs and x86_64 ISO' '  make iso-legacy     Build the 486 BIOS GRUB ISO' '  make image-legacy   Build the complete i486 ISO pipeline' \
	  '  make termux-rootfs Build ARM64 Termux/PRoot userspace' '  make clean         Remove generated build output'

info:
	@set -a; source build/config/vantor.conf; set +a; \
	printf '%s %s (%s)\nTarget: %s\nKernel: Linux %s (%s)\n' \
	  "$$VANTOR_NAME" "$$VANTOR_VERSION" "$$VANTOR_CODENAME" "$$VANTOR_TARGET" "$$VANTOR_KERNEL_VERSION" "$$VANTOR_KERNEL_ARCH"

check: check-config termux-files check-shell check-sources check-python check-nyan check-workflows desktop-files openrc-files sudo-files core-files kernel-files initramfs-files boot-files
	@python3 -m json.tool assets/branding/theme.json > /dev/null
	@echo "[OK] VANTOR repository checks passed."

termux-files:
	@test -s docs/termux.md
	@test -s build/scripts/build-termux-rootfs.sh
	@test -s tools/termux/vantor
	@test -s tools/termux/install-vantor
	@test -s tools/termux/vantor-pd
	@test -s tests/test_termux.py
	@test -s .github/workflows/build-termux.yml
	@bash -n build/scripts/build-termux-rootfs.sh
	@sh -n tools/termux/vantor
	@sh -n tools/termux/install-vantor
	@sh -n tools/termux/vantor-pd
	@python3 -m unittest discover -s tests -p test_termux.py -v
	@grep -q 'aarch64' tools/prepare-rootfs.py
	@echo "[OK] VANTOR Termux ARM64 target files are present."

desktop-files:
	@test -x desktop/bin/vantor-session
	@test -s desktop/openbox/rc.xml
	@test -s desktop/openbox/menu.xml
	@test -s desktop/tint2/tint2rc
	@test -s desktop/themes/VANTOR/openbox-3/themerc
	@test -s desktop/README.md
	@test -s desktop/xsessions/vantor.desktop
	@test -s tests/test_desktop.py
	@sh -n desktop/bin/vantor-session
	@echo "[OK] VANTOR Desktop Genesis files are present."

check-config:
	@bash -n build/config/vantor.conf
	@set -a; source build/config/vantor.conf; set +a; \
	test "$$VANTOR_ARCH" = "x86_64"; test -n "$$VANTOR_VERSION"; test -n "$$VANTOR_TARGET"; \
	test "$$VANTOR_KERNEL_VERSION" = "6.18.65"; test "$$VANTOR_LEGACY_KERNEL_VERSION" = "6.1.193"; test "$$VANTOR_LEGACY_KERNEL_ARCH" = "i386"
	@echo "[OK] Build configuration is valid."

check-shell:
	@find build/scripts tools tests -type f -name '*.sh' -exec bash -n {} +
	@sh -n installer/vantor-install
	@echo "[OK] Shell syntax is valid."

check-sources:
	@python3 tools/validate-sources.py

check-python:
	@python3 -m compileall -q tools tests
	@python3 -m unittest discover -s tests -p 'test_*.py' -v

check-workflows:
	@python3 -m unittest tests.test_workflows tests.test_boot_pipeline
	@echo "[OK] GitHub Actions workflow YAML is valid."

sudo-files:
	@test -s build/scripts/build-sudo.sh
	@test -s docs/sudo.md
	@test -s tests/test_sudo.py
	@bash -n build/scripts/build-sudo.sh
	@grep -q '"name": "sudo"' build/sources/sources.json
	@echo "[OK] Sudo build and policy files are present."

core-files:
	@test -s docs/vantor-core.md
	@test -s docs/openrc.md
	@grep -q 'OpenRC is mandatory' README.md
	@grep -q 'openrc-init' docs/openrc.md
	@grep -q 'vantorctl service' docs/openrc.md
	@test -s installer/vantor-install
	@test -s docs/installer.md
	@test -s .github/workflows/build-nyan-minimal.yml
	@test -s .github/workflows/build-legacy-minimal.yml
	@test -s .github/workflows/build-legacy-image.yml
	@test -s .github/workflows/build-image.yml
	@test -s packages/repository/i486/Packages
	@test -s packages/profiles/minimal/PROFILE.txt
	@grep -q 'root:x:0:0:root' tools/prepare-rootfs.py
	@grep -q 'live:x:1000:1000' tools/prepare-rootfs.py
	@grep -q 'VANTOR Init' tools/prepare-rootfs.py
	@grep -q 'VANTOR Control' tools/prepare-rootfs.py
	@grep -q 'sbin/openrc-init' tools/prepare-rootfs.py
	@grep -q 'rc-service' tools/prepare-rootfs.py
	@grep -q 'vantor-live-session' tools/prepare-rootfs.py
	@grep -q 'udhcpc' tools/prepare-rootfs.py
	@grep -q 'vantor-service' tools/prepare-rootfs.py
	@grep -q 'vantor-storage' tools/prepare-rootfs.py
	@grep -q 'fstab-check)' tools/prepare-rootfs.py
	@grep -q 'umount|unmount)' tools/prepare-rootfs.py
	@grep -q 'exec mount -t' tools/prepare-rootfs.py
	@grep -q 'mount-removable)' tools/prepare-rootfs.py
	@grep -q 'umount-removable)' tools/prepare-rootfs.py
	@grep -q 'ro,nosuid,nodev,noexec' tools/prepare-rootfs.py
	@grep -q 'CONFIG_SU' build/scripts/build-busybox.sh
	@grep -q 'CONFIG_SU y' build/scripts/build-busybox-legacy.sh
	@grep -q 'grep -qx "$$applet"' build/scripts/build-busybox.sh
	@grep -q 'grep -qx "$$applet"' build/scripts/build-busybox-legacy.sh
	@grep -q 'CONFIG_START_STOP_DAEMON' build/scripts/build-busybox.sh
	@grep -q 'CONFIG_INIT y' build/scripts/build-busybox-legacy.sh
	@test -s tests/test_openrc.py
	@test -s tests/test_prepare_rootfs.py
	@test -s build/scripts/build-openrc.sh
	@test -s tools/validate-openrc-install.py
	@python3 -m py_compile tools/validate-openrc-install.py
	@test -s core/openrc/init.d/vantor-early
	@test -s core/openrc/init.d/vantor-modules
	@test -s core/openrc/init.d/vantor-network
	@test -s core/openrc/init.d/vantor-console
	@test -s core/hardware/vantor-hw
	@test -s core/hardware/vantor-devices
	@sh -n core/hardware/vantor-devices
	@test -s docs/device-manager.md
	@test -s tests/test_vantor_devices.py
	@test -s core/boot/vantor-fb-splash.c
	@grep -q 'VANTOR Hardware' core/hardware/vantor-hw
	@sh -n core/hardware/vantor-hw
	@echo "[OK] VANTOR Core bootstrap components are present."


openrc-files:
	@test -s build/scripts/build-openrc.sh
	@test -s core/openrc/init.d/vantor-early
	@test -s core/openrc/init.d/vantor-modules
	@test -s core/openrc/init.d/vantor-network
	@test -s core/openrc/init.d/vantor-console
	@test -s core/openrc/rc.conf
	@test -s core/openrc/conf.d/hostname
	@bash -n build/scripts/build-openrc.sh
	@for script in core/openrc/init.d/*; do sh -n "$$script"; done
	@grep -q 'openrc-init' build/scripts/build-openrc.sh
	@grep -q 'rc-service' tools/prepare-rootfs.py
	@echo "[OK] OpenRC integration files are valid."

kernel-files:
	@test -s build/scripts/build-kernel.sh
	@test -s .github/workflows/build-kernel.yml
	@test -s .github/workflows/build-image.yml
	@test -s kernel/configs/README.md
	@test -s docs/kernel.md
	@test -s build/scripts/build-kernel-legacy.sh
	@test -s build/scripts/build-busybox-legacy.sh
	@grep -q 'i486' build/scripts/build-busybox-legacy.sh
	@grep -q 'M486SX' build/scripts/build-kernel-legacy.sh
	@grep -q 'linux-legacy' build/sources/sources.json
	@test -s docs/hardware-compatibility.md
	@echo "[OK] VANTOR x86_64 and i486 kernel build files are present."


check-nyan:
	@sh -n packages/nyan/nyan
	@grep -q 'VANTOR-PACKAGES 1' packages/repository/x86_64/Packages
	@grep -q 'VANTOR-PACKAGES 1' packages/repository/i486/Packages
	@grep -q 'VANTOR-PACKAGES 1' packages/repository/aarch64/Packages
	@grep -q 'languages)' packages/nyan/nyan
	@grep -q 'install-profile)' packages/nyan/nyan
	@grep -q 'dependency cycle detected' packages/nyan/nyan
	@grep -q 'install-profile' packages/nyan/nyan
	@grep -q 'minimal' packages/nyan/nyan
	@grep -q 'catalog)' packages/nyan/nyan
	@test -s packages/catalog.tsv
	@test -s packages/profiles/development/PROFILE.txt
	@test -s .github/workflows/build-nyan-profiles.yml
	@test -s .github/workflows/build-nyan-minimal.yml
	@bash -n tools/publish-package.sh
	@grep -q 'dependency-first installation' docs/nyan.md
	@grep -q 'Lua 5.4.9' docs/nyan.md
	@test -s tests/test_nyan.py
	@grep -Fq 'archive-types-$$' packages/nyan/nyan
	@grep -q 'refusing to overwrite existing system path' packages/nyan/nyan
	@echo "[OK] Nyan client and repository index are valid."

sources-ready:
	@python3 tools/validate-sources.py --require-pinned

fetch-sources: sources-ready
	@python3 tools/fetch-sources.py

toolchain:
	@bash build/scripts/build-toolchain.sh

kernel:
	@bash build/scripts/build-kernel.sh

kernel-legacy:
	@bash build/scripts/build-kernel-legacy.sh

busybox:
	@bash build/scripts/build-busybox.sh

busybox-legacy:
	@bash build/scripts/build-busybox-legacy.sh

sudo:
	@bash build/scripts/build-sudo.sh

sudo-legacy:
	@VANTOR_SUDO_ARCH=i486 bash build/scripts/build-sudo.sh

openrc:
	@bash build/scripts/build-openrc.sh

openrc-legacy:
	@VANTOR_OPENRC_ARCH=i486 bash build/scripts/build-openrc.sh

initramfs:
	@bash build/scripts/build-initramfs.sh

initramfs-legacy: rootfs-legacy busybox-legacy sudo-legacy openrc-legacy
	@VANTOR_ROOTFS_DIR=build/work/rootfs-legacy VANTOR_INITRAMFS_DIR=build/work/initramfs-legacy VANTOR_INITRAMFS_NAME=vantor-legacy-initramfs.cpio.gz VANTOR_SKIP_KERNEL_MODULES=1 bash build/scripts/build-initramfs.sh

initramfs-files:
	@test -s build/scripts/build-busybox.sh
	@test -s build/scripts/build-initramfs.sh
	@test -s docs/initramfs.md
	@test -s tests/test_initramfs_build.py
	@test -s build/scripts/build-iso-legacy.sh
	@test -s boot/grub/grub-legacy.cfg
	@echo "[OK] BusyBox and initramfs build files are present."

rootfs:
	@python3 tools/prepare-rootfs.py --output build/work/rootfs --arch x86_64

rootfs-legacy:
	@python3 tools/prepare-rootfs.py --output build/work/rootfs-legacy --arch i486

termux-rootfs:
	@bash build/scripts/build-termux-rootfs.sh

boot-files:
	@test -s boot/grub/grub.cfg
	@test -s boot/grub/grub-legacy.cfg
	@test -s build/scripts/build-iso.sh
	@test -s build/scripts/build-iso-legacy.sh
	@test -s .github/workflows/test-image-qemu.yml
	@test -s tests/test_boot_pipeline.py
	@echo "[OK] GRUB configuration, ISO builders and QEMU boot validation are present."

iso:
	@bash build/scripts/build-iso.sh

# Complete, ordered x86_64 pipeline. Rootfs must precede BusyBox installation.
image:
	@$(MAKE) kernel
	@rm -rf -- build/work/rootfs build/work/busybox build/work/initramfs
	@$(MAKE) rootfs
	@$(MAKE) busybox
	@$(MAKE) sudo
	@$(MAKE) openrc
	@bash build/scripts/build-initramfs.sh
	@bash build/scripts/build-iso.sh

iso-legacy:
	@bash build/scripts/build-iso-legacy.sh

image-legacy:
	@$(MAKE) kernel-legacy
	@rm -rf -- build/work/rootfs-legacy build/work/busybox-legacy build/work/initramfs-legacy
	@$(MAKE) rootfs-legacy
	@$(MAKE) busybox-legacy
	@$(MAKE) sudo-legacy
	@$(MAKE) openrc-legacy
	@VANTOR_ROOTFS_DIR=build/work/rootfs-legacy VANTOR_INITRAMFS_DIR=build/work/initramfs-legacy VANTOR_INITRAMFS_NAME=vantor-legacy-initramfs.cpio.gz VANTOR_SKIP_KERNEL_MODULES=1 bash build/scripts/build-initramfs.sh
	@bash build/scripts/build-iso-legacy.sh

clean:
	rm -rf -- build/work build/distfiles output
