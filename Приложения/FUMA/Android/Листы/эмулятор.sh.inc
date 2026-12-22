# Одна цель для сборки и запуска. Физические устройства в отбор не входят.
sdk=${ANDROID_SDK_ROOT:-${ANDROID_HOME:-"$HOME/Library/Android/sdk"}}
port=5584
serial="emulator-$port"
adb=("$sdk/platform-tools/adb" -s "$serial")
avd=${FUMA_AVD:-$("$sdk/emulator/emulator" -list-avds | grep '^fuma_android_' || true)}
emulator_pid() {
  pgrep -u "$(id -u)" -f "qemu-system-[^ ]+ -avd $avd -port $port( |$)" | head -1
}
check_avd() {
  [[ $avd =~ ^[A-Za-z0-9_-]+$ && -x $sdk/platform-tools/adb && -x $sdk/emulator/emulator ]] ||
    { echo "Не удалось однозначно выбрать Android Emulator FUMA" >&2; return 1; }
}
ready_avd() {
  timeout 90 "${adb[@]}" wait-for-device
  [[ $(timeout 10 "${adb[@]}" emu avd name | tr -d '\r' | sed -n '1p') == "$avd" ]] ||
    { echo "На порту $port запущен другой эмулятор" >&2; return 1; }
  timeout 120 "${adb[@]}" shell 'until [ "$(getprop sys.boot_completed)" = 1 ]; do sleep 1; done'
}
verify_swipe() {
  local apk=$1 src=$2 stamp="$1.swipe" digest
  digest=$(shasum -a 256 "$apk" "$src/SwipeTest.java" "$src/проверить-свайп.sh" |
    cut -d' ' -f1 | shasum -a 256 | cut -d' ' -f1)
  [[ $digest =~ ^[0-9a-f]{64}$ ]]
  if [[ -f $stamp && $(cat "$stamp") == "$digest" ]]; then return 0; fi
  ANDROID_SDK_ROOT="$sdk" bash "$src/проверить-свайп.sh" "$serial" "$apk" || return 1
  printf '%s\n' "$digest" > "$stamp.$$"
  mv -f "$stamp.$$" "$stamp"
}
