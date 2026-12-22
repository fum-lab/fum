#!/bin/bash
# Общее окно Apple VM для FUMOS и процесса FUMA в Linux ARM64.
set -euo pipefail
export PATH="/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin"
cd "$(dirname "$0")/../../../.."
arm=Приложения/FUMA/Симуляторы/ARM64
identify=0
if [[ ${1:-} == --идентификатор ]]; then identify=1; shift; fi
if [[ $# == 2 && $1 == --fumos ]]; then
  kernel=$2
  [[ $kernel == /*/Contents/Resources/FUMOS.Image && -s $kernel ]] || exit 66
  guest=fumos
elif [[ $# == 0 ]]; then
  source "$arm/выпуск-linux.sh"
  dir="$PWD/.fum-sdk/linux-$release-kvm"
  kernel="$dir/Image"
  guest=linux
else
  exit 64
fi
session_name=fum-$guest
window_script=Приложения/FUMA/macOS/script/окно-linux.tcl
inputs=("$window_script" "$kernel")
cache="$HOME/Library/Application Support/FUMA/Builds/Linux"
if [[ $guest == linux && -s "$cache/session.sha256" && ${FUMA_CHECK_LINUX:-0} != 1 ]]; then
  cache=$(cd "$cache" && pwd -P)
  (cd "$cache" && shasum -a 256 сеанс.cpio.gz | cmp -s - session.sha256) || {
    echo "Образ сеанса Linux отличается от проверенного" >&2
    exit 66
  }
  inputs+=("$cache/session.sha256")
fi
reuse=0
if [[ ${FUMA_CHECK_LINUX:-0} != 1 && -s $kernel && ( $guest == fumos || ${#inputs[@]} == 3 ) ]]; then
  # Один и тот же путь может указывать на новый обработчик, ядро или образ листов.
  digest=$(shasum -a 256 "${inputs[@]}" | cut -d' ' -f1 | shasum -a 256 | cut -d' ' -f1)
  [[ $digest =~ ^[0-9a-f]{64}$ ]]
  session_name+="-$digest"
  reuse=1
fi
if ((identify)); then
  ((reuse)) || exit 66
  echo "$session_name"
  exit 0
fi
if ((reuse)); then
  # Повторный запуск из Dock возвращает текущий лист без перезапуска гостя.
  while IFS= read -r pid; do
    [[ $pid =~ ^[0-9]+$ ]] || continue
    # В локали C у applet команда ps экранирует кириллицу в пути.
    args=$(LC_ALL=en_US.UTF-8 ps -ww -p "$pid" -o args=) || continue
    prefix="wish $window_script $kernel "
    [[ $args == "$prefix"* ]] || continue
    session=${args#"$prefix"}
    session=${session%/сеанс.cpio.gz}
    [[ $session == "${TMPDIR:-/tmp}/$session_name".???????? && -O $session && ! -L $session ]] || continue
    if [[ -p "$session/activate" ]]; then
      timeout 2 /bin/bash -c 'echo show > "$1"' bash "$session/activate"
    fi
    osascript -l JavaScript -e 'ObjC.import("AppKit");function run(a){
      const app=$.NSRunningApplication.runningApplicationWithProcessIdentifier(Number(a[0]));
      if (!app || app.isTerminated) throw Error("Окно Apple VM закрыто");
      const sender=$.NSApplication.sharedApplication;
      sender.yieldActivationToApplication(app);
      app.unhide; app.activateWithOptions(3);
      for (let i=0;i<20;i++) {
        if ($.NSWorkspace.sharedWorkspace.frontmostApplication.processIdentifier===Number(a[0])) return;
        $.NSRunLoop.currentRunLoop.runUntilDate($.NSDate.dateWithTimeIntervalSinceNow(0.05));
      }
      throw Error("Окно Apple VM не получило фокус");
    }' "$pid"
    exit 0
  done < <(LC_ALL=en_US.UTF-8 pgrep -u "$(id -u)" -f '^wish Приложения/FUMA/macOS/script/окно-linux[.]tcl ' | sort -rn || true)
fi
prepare_linux() {
  if [[ ! -e "$dir/Image" ]]; then
    seed="$dir/самосборка/Image"
    [[ -f $seed ]] || { echo "Для первой сборки нужен сохранённый образ FUM Linux $release ARM64." >&2; exit 1; }
    (cd "$dir/самосборка" && shasum -a 256 -c Image.sha256 >&2)
    FUMA_LINUX_BOOTSTRAP="$seed" bash "$arm/собрать-linux-virtio.sh" --kvm >&2
  fi
  check_image "$dir/Image"
  if [[ ${#inputs[@]} == 3 ]]; then
    cp "$cache/сеанс.cpio.gz" "$out/"
    return
  fi
  linker=${FUMA_LLD:-"$HOME/Library/Android/sdk/build-tools/36.0.0/lld"}
  [[ -x $linker ]] || { echo "Не найден компоновщик lld" >&2; exit 1; }
  export FUMA_LINUX_INITRAMFS="$out"
  if [[ ${FUMA_CHECK_LINUX:-0} == 1 ]]; then export FUMA_LINUX_FRAMES="$out"; fi
  bash "$arm/проверить-кадр-бустрофедона.sh" --linux-process "$linker" >&2
}
out=$(mktemp -d "${TMPDIR:-/tmp}/$session_name.XXXXXXXX")
trap 'rm -f "$out/листы.cpio.gz" "$out/сеанс.cpio.gz" "$out/листы.ppm" "$out/checked"; rmdir "$out"' EXIT
command -v vfkit >/dev/null && command -v wish >/dev/null || { echo "Нужны vfkit и tcl-tk" >&2; exit 1; }
if [[ $guest == fumos ]]; then
  # Обязательный аргумент vfkit, гостю FUMOS файловая система не нужна.
  printf '\0' > "$out/сеанс.cpio.gz"
  if [[ ${FUMA_CHECK_LINUX:-0} == 1 ]]; then cp "$FUMA_REFERENCE" "$out/листы.ppm"; fi
else
  prepare_linux
fi
window=(wish "$window_script" "$kernel" "$out/сеанс.cpio.gz")
if [[ ${FUMA_CHECK_LINUX:-0} == 1 ]]; then
  "${window[@]}"
  grep -qx 4 "$out/checked"
  echo "PASS $guest Apple VM, четыре кадра через двустороннюю консоль"
else
  mkfifo "$out/activate"
  # Освобождаем applet для следующего клика, когда окно подтвердило первый кадр.
  (
    trap 'rm -f "$out/activate" "$out/ready" "$out/листы.cpio.gz" "$out/сеанс.cpio.gz"; rmdir "$out"' EXIT
    trap '' HUP
    "${window[@]}"
  ) </dev/null >/dev/null 2>&1 &
  worker=$!
  trap - EXIT
  for ((i=0;i<150;i++)); do
    [[ -f "$out/ready" ]] && exit 0
    kill -0 "$worker" 2>/dev/null || break
    sleep 0.1
  done
  echo 'Окно Apple VM не подтвердило первый кадр' >&2
  exit 1
fi
