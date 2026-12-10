#!/bin/bash
set -euo pipefail

own=$(cd "$(dirname "$0")" && pwd -P)
if [[ $# != 1 || $1 != /* || -e $1 ]]; then
    printf '%s\n' 'Нужен новый абсолютный каталог результата' >&2
    exit 2
fi
output=$1
source_commit=fa3ff5a9ce6f5ada4510bda0d8b891018a0be4b7
source_sha=1dc1b19053b4e55178ba28a80ac3ccf6dbacf6b7cefcec541f4f38a4c88f5413
source_url="https://codeload.github.com/fum-lab/linux/tar.gz/$source_commit"
for tool in riscv64-linux-gnu-gcc riscv64-linux-gnu-ld; do
    command -v "$tool" >/dev/null || { printf 'Нужна команда %s\n' "$tool" >&2; exit 2; }
done
mkdir "$output"
archive=${FUMA_RV64_SOURCE_ARCHIVE:-"$output/linux.tar.gz"}
if [[ -z ${FUMA_RV64_SOURCE_ARCHIVE:-} ]]; then
    curl -fLSs --retry 2 --max-time 600 "$source_url" -o "$archive"
fi
[[ $archive = /* && $(sha256sum < "$archive") == "$source_sha  -" ]]
(
    cd "$output"
    bash "$own/../ядро.sh" 6.12.120 riscv --архив-github < "$archive"
)
cp "$output/ядро/arch/riscv/boot/Image" "$output/Image"
cp "$output/ядро/.config" "$output/linux.config"
(
    cd "$output"
    sha256sum Image linux.config > SHA256SUMS
    {
        printf 'Linux source: %s\n' "$source_commit"
        printf 'Source SHA-256: %s\n' "$source_sha"
        riscv64-linux-gnu-gcc -dumpfullversion
        riscv64-linux-gnu-ld --version
        cat SHA256SUMS
    } > квитанция.log
)
