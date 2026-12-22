#!/bin/bash
# Ярлык управляет только выделенным эмулятором FUMA.
set -euo pipefail
src=$(cd "$(dirname "$0")/../../Android/Листы" && pwd -P)
source "$src/эмулятор.sh.inc"
apk="$HOME/Library/Application Support/FUMA/Android/FUMA.apk"
package=org.fum.fumos
candidate="$HOME/Library/Application Support/FUMA/Builds/Android/FUMA.apk"
if [[ -s "$candidate" ]]; then
  apk="$(cd "$(dirname "$candidate")" && pwd -P)/FUMA.apk"
  package+=.sheets
fi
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
[[ $pid =~ ^[0-9]+$ ]]
osascript -l JavaScript -e 'ObjC.import("AppKit");function run(a){
  const app=$.NSRunningApplication.runningApplicationWithProcessIdentifier(Number(a[0]));
  if (app && !app.isTerminated) {
    $.NSApplication.sharedApplication.yieldActivationToApplication(app);
    app.unhide; app.activateWithOptions(3);
  }
}' "$pid"
ready_avd
if [[ $package == *.sheets ]]; then verify_swipe "$apk" "$src"; fi
installed=$("${adb[@]}" shell pm path "$package" | tr -d '\r' | sed -n '1s/^package://p')
if [[ -z $installed ]] || [[ $package == *.sheets && $("${adb[@]}" shell sha256sum "$installed" | cut -d' ' -f1) != "$(shasum -a 256 "$apk" | cut -d' ' -f1)" ]]; then
  "${adb[@]}" install -r "$apk"
fi
"${adb[@]}" shell am start -W --activity-single-top -n "$package/org.fum.fuma.Sheets"
