#!/bin/bash
set -euo pipefail
bash таблица.sh
swiftc=./swift-6.2.4-RELEASE-ubuntu24.04-aarch64/usr/bin/swiftc
flags=(-swift-version 6 -strict-concurrency=complete -warnings-as-errors -static-executable)
"$swiftc" "${flags[@]}" -D FUMA_LINUX main.swift ПривязкиAPI.swift Минимум.swift КаталогAPI.swift КортежиSwift.swift ПотокНативныхВызовов.swift ЯдроAPI.swift ФайлыAPI.swift -o fum
./fum --перевести-вызовы-в-swift <linux-вход >linux-перевод.swift
"$swiftc" "${flags[@]}" linux-перевод.swift -o перевод
gcc -static -nostdlib init.S -o init
mkdir -p fs/{dev,proc,empty}
cp init fs/init
cp linux-вход fs/input
for exe in fum перевод; do
  strip -o fs/program "$exe"
  (cd fs; printf '%s\n' dev proc empty init input program | cpio -o -H newc --owner=0:0 |gzip -1) > "$exe.cpio.gz"
done
