#!/usr/bin/env bash
# build.sh <x86_64|aarch64|source> [output directory]
set -euo pipefail
cd "$(dirname "$0")"

what=${1:-} out=${2:-out}
case $what in
  x86_64 | aarch64) target=kernel ;;
  source) target=linux-source ;;
  *) echo "usage: build.sh <x86_64|aarch64|source> [output directory]" >&2; exit 2 ;;
esac
# shellcheck source=kernel.env
. ./kernel.env

docker buildx build --target "$target" --output "type=local,dest=$out" \
  --build-arg MACHINE="$what" \
  --build-arg LOCALVERSION="-offbox.$REVISION" \
  --build-arg LINUX_COMMIT="$LINUX_COMMIT" \
  --build-arg SOURCE_DATE_EPOCH="$SOURCE_DATE_EPOCH" \
  --build-arg FIRECRACKER_COMMIT="$FIRECRACKER_COMMIT" \
  --build-arg APT_SNAPSHOT="$APT_SNAPSHOT" \
  .
