#!/bin/bash
# Только локальный закрытый архив экземпляра Lima. Оригинал не изменяется.
set -euo pipefail
umask 077
test "$#" -eq 2
base=$1
dest=$2
[[ "$base" = /* && "$dest" = /* ]]
test "$(LIMA_HOME="$base" limactl list --format '{{.Name}} {{.Status}}' | grep '^fuma-kernel ')" = "fuma-kernel Stopped"
test -d "$base/fuma-kernel"
test ! -L "$base/fuma-kernel"
test -f "$base/fuma-kernel/disk"
test -z "$(find "$base/fuma-kernel" -type s -print)"
mkdir -m 700 "$dest"
cd "$dest"
archive=fuma-kernel.tar.zst
COPYFILE_DISABLE=1 tar -C "$base" -cf - fuma-kernel | zstd -T3 -3 -q -o "$archive"
zstd -tq "$archive"
zstd -dc "$archive" | tar -tf - | grep -x 'fuma-kernel/disk' >/dev/null
a=$(zstd -dc "$archive" | tar -xOf - fuma-kernel/disk | openssl dgst -sha256 -r | cut -d ' ' -f1)
b=$(openssl dgst -sha256 -r "$base/fuma-kernel/disk" | cut -d ' ' -f1)
test "$a" = "$b"
test "$(LIMA_HOME="$base" limactl list --format '{{.Name}} {{.Status}}' | grep '^fuma-kernel ')" = "fuma-kernel Stopped"
printf '%s  fuma-kernel/disk\n' "$a" > DISK-SHA256
openssl dgst -sha256 -r "$archive" > SHA256SUMS
echo 'Архив и образ диска проверены'
