#!/bin/bash
# Ярлык управляет только выделенным эмулятором FUMA.
set -euo pipefail
src=$(cd "$(dirname "$0")/../../Android/Листы" && pwd -P)
source "$src/../../мобильный-пакет.sh.inc"
dir=$(mobile_build Android)
apk="$dir/FUMA.apk"
package=org.fum.fumos.sheets
source "$src/эмулятор.sh.inc"
check_avd
if ! pid=$(emulator_pid); then
  "$sdk/emulator/emulator" -list-avds | grep -Fx "$avd" >/dev/null
  [[ -f $apk ]] || { echo "Нет пакета $apk" >&2; exit 1; }
  nohup "$sdk/emulator/emulator" -avd "$avd" -port "$port" -read-only -no-snapshot -no-audio -no-boot-anim -accel on </dev/null >"$HOME/Library/Logs/FUMA.Android.log" 2>&1 &
  child=$!
  for ((i=0;i<100;i++)); do
    if pid=$(emulator_pid); then break; fi
    kill -0 "$child" || exit 1
    sleep .1
  done
fi
# При холодном старте процесс QEMU появляется раньше регистрации окна в AppKit.
ready_avd
pid=$(emulator_pid)
[[ $pid =~ ^[0-9]+$ ]] || exit 1
osascript -l JavaScript -e 'ObjC.import("AppKit");function run(a){
  const app=$.NSRunningApplication.runningApplicationWithProcessIdentifier(Number(a[0]));
  if (!app.isNil() && !app.isTerminated) {
    $.NSApplication.sharedApplication.yieldActivationToApplication(app);
    app.unhide; app.activateWithOptions(3);
  }
}' "$pid"
verify_swipe "$apk" "$src"
expected=$(shasum -a 256 "$apk" | cut -d' ' -f1)
matches() {
  local installed
  installed=$("${adb[@]}" shell pm path "$package" | tr -d '\r' | sed -n '1s/^package://p') || return 1
  [[ -n $installed && $("${adb[@]}" shell sha256sum "$installed" | cut -d' ' -f1) == "$expected" ]]
}
if ! matches; then
  "${adb[@]}" install -r "$apk"
  matches || { echo "После установки $package отличается от сборки" >&2; exit 1; }
fi
"${adb[@]}" shell am start -W --activity-single-top -n "$package/org.fum.fuma.Sheets"
