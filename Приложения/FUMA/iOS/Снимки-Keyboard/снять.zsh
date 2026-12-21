#!/bin/zsh
set -euo pipefail
out=${0:A:h}
sim=${1:?Укажите UUID работающего симулятора iPhone}
rev=7495174d91571f98e75db4e615da8a3799868f2e
k=$(mktemp -d "${TMPDIR:-/tmp}/keyboard.XXXXXXXX")
trap 'rm -rf "$k"' EXIT
cd "$k"
curl -fsSL "https://codeload.github.com/Roman-Kerimov/Keyboard/tar.gz/$rev" | tar -xz --strip-components=1 -f -
for package in Calculator LinguisticKit; do
    sha=$(jq -er --arg p "$package" '.object.pins[]|select(.package==$p).state.revision' Keyboard.xcodeproj/project.xcworkspace/xcshareddata/swiftpm/Package.resolved)
    mkdir "$package"
    curl -fsSL "https://codeload.github.com/Roman-Kerimov/$package/tar.gz/$sha" | tar -xz -C "$package" --strip-components=1 -f -
done
sed -i '' -E 's@.package\(url: "https://github.com/Roman-Kerimov/(LinguisticKit|Calculator).git", branch: "master"\)@.package(path: "../\1")@' {UnicodeData,KeyboardModule}/Package.swift
cp "$out/Frames.swift" .
cd "$k/KeyboardExtensionModule"; sdk=$(xcrun --sdk iphonesimulator --show-sdk-path); swift build -j 4 --sdk "$sdk" --triple arm64-apple-ios17.0-simulator > "$k/build.log" 2>&1 || { grep 'error:' "$k/build.log"|head -5; exit 1; }; tail -2 "$k/build.log"
cd "$k"
p="$k/KeyboardExtensionModule/.build/out/Products/Debug-iphonesimulator"
a="$k/Frames.app"
mkdir -p "$a"
cp -R "$p"/*.bundle "$a/"
cat > "$a/Info.plist" <<'EOF'
<plist version="1.0"><dict><key>CFBundleShortVersionString</key><string>1.0</string><key>CFBundleExecutable</key><string>Frames</string><key>CFBundleIdentifier</key><string>org.fum.KeyboardFrames</string><key>CFBundlePackageType</key><string>APPL</string><key>CFBundleVersion</key><string>1</string><key>UILaunchScreen</key><dict/></dict></plist>
EOF
xcrun swiftc -sdk "$(xcrun --sdk iphonesimulator --show-sdk-path)" -target arm64-apple-ios17.0-simulator -I "$p" "$p"/{KeyboardModule,LinguisticKit,Calculator,UnicodeData}.o KeyboardExtensionModule/Sources/**/*.swift Frames.swift -o "$a/Frames" > compile.log 2>&1 || { grep -E 'error:|undefined|Undefined' compile.log|head; exit 1; }
curl -fsSL https://www.unicode.org/license.txt -o "$a/unicode-license.txt"
codesign -s - --force "$a"
if old=$(xcrun simctl get_app_container "$sim" org.fum.KeyboardFrames data 2>/dev/null); then
    rm -f "$old/Documents/vertical.png" "$old/Documents/horizontal.png"
fi
xcrun simctl install "$sim" "$a"
xcrun simctl launch "$sim" org.fum.KeyboardFrames

data=$(xcrun simctl get_app_container "$sim" org.fum.KeyboardFrames data)
for i in {1..30}; do
    [[ -s "$data/Documents/horizontal.png" && -s "$data/Documents/vertical.png" ]] && break
    sleep 1
done
cd "$data/Documents"
test "$(sips -g pixelHeight vertical.png | awk '/pixelHeight/{print $2}')" -gt "$(sips -g pixelHeight horizontal.png | awk '/pixelHeight/{print $2}')"
cp vertical.png horizontal.png "$out/"
xcrun simctl terminate "$sim" org.fum.KeyboardFrames
