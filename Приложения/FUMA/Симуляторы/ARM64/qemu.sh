#!/bin/bash
set -euo pipefail
root=$(cd "$(dirname "$0")/../../../.." && pwd -P)
cd "$root"
export GIT_OPTIONAL_LOCKS=0 GIT_NO_LAZY_FETCH=1 GIT_NO_REPLACE_OBJECTS=1
q=Зависимости/qemu
oid=$(git -C "$root" rev-parse ":$q")
src="$root/$q"
out="$root/.build/qemu-$oid"
bin="$out/qemu-system-aarch64"
state=$(git -C "$src" status --porcelain)
[[ $(git -C "$src" rev-parse HEAD) == "$oid" && -z $state ]] || exit 2
case ${1:-путь} in
    исходники) printf '%s\n' "$src" "$oid" "$bin"; exit ;;
    собрать)
        mkdir -p "$out"
        cd "$out"
        dtc=$(brew --prefix dtc)
        export PKG_CONFIG_PATH="$dtc/lib/pkgconfig"
        "$src/configure" --target-list=aarch64-softmmu --with-devices-aarch64=minimal \
          --without-default-features --enable-tcg --enable-fdt=system --disable-debug-info \
          --disable-werror --disable-docs --disable-tools --disable-guest-agent --enable-download \
          --extra-cflags="-Os -I$dtc/include" --extra-ldflags="-L$dtc/lib" >&2
        ninja -j 4 qemu-system-aarch64 >&2
        "$bin" --version >&2
        ;;
    путь) ;;
    *) exit 2 ;;
esac
[[ -x $bin ]] || { echo "Запустите bash $0 собрать" >&2; exit 2; }
printf '%s\n' "$bin"
