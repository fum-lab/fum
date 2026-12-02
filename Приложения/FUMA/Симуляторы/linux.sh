#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/../../.."
dir=.fum-sdk/linux
b=Приложения/FUMA/Симуляторы
backend=${1:-linux}
case "$backend" in linux|qemu) ;; *) exit 2;;esac
image="$dir/Image"
case "${2:-}" in
  --самосборка) image=.fum-sdk/linux-build/Image; cmp "$dir/Image" "$image";;
  --7.3.7) image=.fum-sdk/linux-7.3.7/Image
           echo "b43d5ee4d367ba13c1b9344eb07da8a0c9a3d3c7e9fe59c76bb4ebca6bedf85d  $image" | shasum -a256 -c -;;
  "") ;;
  *) exit 2;;
esac
for exe in fum перевод;do
  flag=''
  if test "$exe" = fum;then flag=--поток-нативных-вызовов;fi
  log="$(dirname "$image")/$backend-$exe.log"
  if test "$backend" = linux;then
    .fum-sdk/bin/fum-linux "$image" "$dir/$exe.cpio.gz" "$flag"
  else
    /usr/bin/perl -e 'alarm 60; exec @ARGV or die $!' /opt/homebrew/bin/qemu-system-aarch64 -no-user-config -nodefaults -machine virt -cpu cortex-a72 -accel tcg -smp 1 -m 256M -display none -monitor none -serial stdio -nic none -no-reboot -kernel "$image" -initrd "$dir/$exe.cpio.gz" -append "console=ttyAMA0 quiet panic=1 rdinit=/init -- $flag" </dev/null
  fi | tr -d '\r' >"$log"
  test "$(grep -xc FUMA:OK "$log")" = 1
  grep -vE '^(FUMA:OK|reboot: Power down)$' "$log" | jq -csS '
    if (map(.["процесс"])|unique|length)!=1 or .[0]["процесс"]<=1 then error("PID") else .[] end |
    if .id=="getpid" then
      if .["результат"]==(.["процесс"]|tostring) then .["результат"]="PID" else error("getpid") end
    else . end | del(.["процесс"])' | cmp "$b/linux-эталон" -
done
echo "$backend OK"
