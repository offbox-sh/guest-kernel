#!/usr/bin/env bash
# compile.sh <x86_64|aarch64> <output directory>
set -euo pipefail
machine=$1 out=$2

# Firecracker boots an ELF image on x86_64 and a PE image on aarch64.
case $machine in
  x86_64) export ARCH=x86; target=vmlinux image=vmlinux ;;
  aarch64) export ARCH=arm64; target=Image image=arch/arm64/boot/Image ;;
esac
export CROSS_COMPILE=$machine-linux-gnu-
export KBUILD_BUILD_USER=offbox KBUILD_BUILD_HOST=offbox KBUILD_BUILD_VERSION=1
KBUILD_BUILD_TIMESTAMP=$(date -u -d "@$SOURCE_DATE_EPOCH")
export KBUILD_BUILD_TIMESTAMP

cd /linux
# An empty LOCALVERSION keeps the "+" of an untagged checkout out of the version.
make -s -j"$(nproc)" LOCALVERSION= "$target"
name=vmlinux-$(make -s LOCALVERSION= kernelrelease)-$machine
mkdir -p "$out"
cp "$image" "$out/$name"
cp .config "$out/$name.config"
