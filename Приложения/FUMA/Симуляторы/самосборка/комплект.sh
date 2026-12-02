#!/bin/bash
# Однократная подготовка в сборочной Ubuntu ARM64. Никаких домашних папок в пакете.
set -euo pipefail
test "$(uname -sm)" = "Linux aarch64"
test "$(gcc -dumpfullversion)" = 13.3.0
root=инструменты
mkdir "$root"
mkdir -p "$root"/{dev,proc,tmp,usr/bin,usr/lib/aarch64-linux-gnu,usr/libexec,usr/share}
ln -s usr/bin "$root/bin"
ln -s usr/lib "$root/lib"
cp -a /usr/include "$root/usr/"
cp -a /usr/lib/gcc "$root/usr/lib/"
cp -a /usr/libexec/gcc "$root/usr/libexec/"
cp -a /usr/share/bison "$root/usr/share/"
cp -a /usr/lib/aarch64-linux-gnu/perl-base "$root/usr/lib/aarch64-linux-gnu/"
for n in bash dash sh gcc cc ar as nm ld ld.bfd ranlib objcopy objdump readelf strip size strings \
    make bc bison flex m4 perl awk sed grep egrep fgrep diff cmp tar gzip xz find xargs \
    basename base64 cat chmod cp cut date dd dirname echo env expr false head id ln ls mkdir mktemp \
    mknod mv paste printf pwd readlink realpath rm rmdir seq sha256sum sleep sort stat tail tee test \
    touch tr true uname uniq wc whoami yes od install split truncate nproc; do
    cp -L "/usr/bin/$n" "$root/usr/bin/$n"
done
for f in /usr/lib/aarch64-linux-gnu/{*crt*.o,libc.so,libc.a,libc_nonshared.a,libgcc_s.so.1,libm.so*,libmvec.so*,libdl.a,libpthread.a,libelf.so*,libcrypto.so*,libssl.so*,libz.so*};do
    test ! -f "$f" || cp -L "$f" "$root/usr/lib/aarch64-linux-gnu/"
done
find "$root/usr/bin" "$root/usr/libexec/gcc" "$root/usr/lib/gcc" "$root/usr/lib/aarch64-linux-gnu" -type f -print0 |
    xargs -0 -n1 sh -c 'ldd "$1" 2>/dev/null || :' _ |
    awk '$2=="=>" && $3~/^\//{print $3} $1~/^\// {print $1}' | sort -u > библиотеки
while IFS= read -r f;do
    mkdir -p "$root$(dirname "$f")"
    cp -L "$f" "$root$f"
done < библиотеки
gcc -static -nostdlib init.S -o "$root/init"
(cd "$root"; find . -print0 | LC_ALL=C sort -z | cpio --null -o -H newc --owner=0:0 | gzip -1) > комплект.cpio.gz
