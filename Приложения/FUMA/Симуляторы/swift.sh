set -eu
p=swift-6.2.4-RELEASE-ubuntu24.04-aarch64
url=https://download.swift.org/swift-6.2.4-release/ubuntu2404-aarch64/swift-6.2.4-RELEASE
curl -q -fLsS --max-time 600 "$url/$p.tar.gz" -o "$p.tar.gz"
curl -q -fLsS --max-time 30 "$url/$p.tar.gz.sig" -o "$p.tar.gz.sig"
curl -q -fLsS --max-time 30 https://www.swift.org/keys/all-keys.asc -o swift-keys.asc
gpg --dearmor < swift-keys.asc > swift-keys.gpg
gpgv --keyring "$PWD/swift-keys.gpg" "$p.tar.gz.sig" "$p.tar.gz"
echo "420bcde2ee4b2a36e49524b15373d0cb24eb4b679103f8cc8349af8a768832b7  $p.tar.gz" | sha256sum -c -
tar --exclude='*.py' -xf "$p.tar.gz"
"$p/usr/bin/swiftc" --version
