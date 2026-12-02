#!/bin/bash
set -euC -o pipefail
umask 077
test "$(uname -sm)" = 'Linux x86_64'
(. /etc/os-release; test "$ID/$VERSION_ID" = ubuntu/26.04)
mkdir -p "$HOME/FUMA/Swift" "$HOME/.local/bin"
cd "$HOME/FUMA/Swift"
url=https://download.swift.org/swift-6.4.3-release/ubuntu2604/swift-6.4.3-RELEASE/swift-6.4.3-RELEASE-ubuntu26.04.tar.gz
pkg=${url##*/}
for src in "$url.sig" https://www.swift.org/keys/all-keys.asc "$url"; do
    if [[ ! -e ${src##*/} ]]; then wget --https-only --timeout=30 --tries=2 "$src"; fi
done
echo "0e408a922a6f00955cbc61ef7a1c40cee3bdbbecb7d50b98ad9aa3b943045613  $pkg" | sha256sum -c -
if [[ ! -e swift-keys.gpg ]]; then gpg --dearmor < all-keys.asc > swift-keys.gpg; fi
gpgv --keyring "$PWD/swift-keys.gpg" "$pkg.sig" "$pkg"
dir=${pkg%.tar.gz}
if [[ ! -e $dir ]]; then tar --exclude='*.py' -xf "$pkg"; fi
bin="$PWD/$dir/usr/bin"
"$bin/swiftc" --version | grep 'Swift version 6.4.3'
"$bin/swift" build --version | grep -F 'Swift 6.4.3'
old="$PWD/swift-6.2.4-RELEASE-ubuntu24.04/usr/bin"
for name in swift swiftc; do
    link="$HOME/.local/bin/$name"
    if [[ -L $link ]]; then
        target=$(readlink "$link")
        [[ $target == "$old/$name" || $target == "$bin/$name" ]] || exit 1
    elif [[ -e $link ]]; then
        echo "Команда $name занята" >&2
        exit 1
    fi
done
for name in swift swiftc; do
    link="$HOME/.local/bin/$name"
    if [[ -L $link && $(readlink "$link") == "$old/$name" ]]; then
        ln -sfT "$bin/$name" "$link"
    elif [[ ! -L $link ]]; then
        ln -sT "$bin/$name" "$link"
    fi
    test "$(readlink "$link")" = "$bin/$name"
done
"$HOME/.local/bin/swiftc" --version
"$HOME/.local/bin/swift" build --version
