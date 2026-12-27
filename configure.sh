#!/usr/bin/env bash
# configure.sh <x86_64|aarch64> <local version>
#
# Writes /linux/.config: Firecracker's guest config, then offbox.config.
set -euo pipefail
machine=$1 localversion=$2

case $machine in
  x86_64) export ARCH=x86 ;;
  aarch64) export ARCH=arm64 ;;
esac
export CROSS_COMPILE=$machine-linux-gnu-

cd /linux
firecracker=/firecracker/resources/guest_configs
awk 1 \
  "$firecracker/microvm-kernel-ci-$machine-6.18.config" \
  "$firecracker"/{ci,nvme,efi}.config \
  /build/offbox.config > .config
echo "CONFIG_LOCALVERSION=\"$localversion\"" >> .config
make -s olddefconfig

fail() { echo "$machine: $*" >&2; exit 1; }
# olddefconfig drops an option whose dependencies are not met.
dropped=$(grep '^CONFIG_' /build/offbox.config | grep -vxFf .config || true)
[[ -z $dropped ]] || fail "not in the final config: $dropped"
! grep '=m$' .config || fail "options built as modules"
# WireGuard discards its session keys when a snapshot is restored only if
# the kernel learns of it from the VM generation ID.
grep -qx CONFIG_VMGENID=y .config || fail "CONFIG_VMGENID is not set"
