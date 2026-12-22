#!/bin/bash
# Ярлык управляет только выделенным эмулятором FUMA.
set -euo pipefail
sdk="${ANDROID_HOME:-$HOME/Library/Android/sdk}"
avd=${FUMA_AVD:-$("$sdk/emulator/emulator" -list-avds | grep '^fuma_android_' || true)}
port=5584
adb=("$sdk/platform-tools/adb" -s "emulator-$port")
apk="$HOME/Library/Application Support/FUMA/Android/FUMA.apk"
emulator_pid() {
  pgrep -u "$(id -u)" -f "qemu-system-[^ ]+ -avd $avd -port $port( |$)" | head -1
}
[[ $avd =~ ^[A-Za-z0-9_-]+$ && -x $sdk/platform-tools/adb && -x $sdk/emulator/emulator ]]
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
[[ $pid =~ ^[0-9]+$ ]]
osascript -l JavaScript -e 'ObjC.import("AppKit");function run(a){
  const app=$.NSRunningApplication.runningApplicationWithProcessIdentifier(Number(a[0]));
  if (app && !app.isTerminated) {
    $.NSApplication.sharedApplication.yieldActivationToApplication(app);
    app.unhide; app.activateWithOptions(3);
  }
}' "$pid"
timeout 90 "${adb[@]}" wait-for-device
[[ $("${adb[@]}" emu avd name | tr -d '\r' | sed -n '1p') == "$avd" ]]
timeout 120 "${adb[@]}" shell 'until [ "$(getprop sys.boot_completed)" = 1 ]; do sleep 1; done'
if ! "${adb[@]}" shell pm path org.fum.fumos | grep -q '^package:'; then
  "${adb[@]}" install "$apk"
fi
"${adb[@]}" shell am start -W --activity-single-top -n org.fum.fumos/org.fum.fuma.Sheets
