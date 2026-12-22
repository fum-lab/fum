#!/bin/bash
# Процесс FUMA в Linux ARM64 под Apple Virtualization. Нужны vfkit и wish (Tcl/Tk).
set -euo pipefail
export PATH="/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin"
cd "$(dirname "$0")/../../../.."
arm=Приложения/FUMA/Симуляторы/ARM64
source "$arm/выпуск-linux.sh"
dir="$PWD/.fum-sdk/linux-$release-kvm"
if [[ ${FUMA_CHECK_LINUX:-0} != 1 ]]; then
  # Повторный запуск из Dock возвращает текущий лист без перезапуска гостя.
  while IFS= read -r pid; do
    [[ $pid =~ ^[0-9]+$ ]] || continue
    # В локали C у applet команда ps экранирует кириллицу в пути.
    args=$(LC_ALL=en_US.UTF-8 ps -ww -p "$pid" -o args=) || continue
    prefix="wish Приложения/FUMA/macOS/script/окно-linux.tcl $dir/Image "
    [[ $args == "$prefix"* ]] || continue
    session=${args#"$prefix"}
    session=${session%/сеанс.cpio.gz}
    [[ $session == "${TMPDIR:-/tmp}"/fum-linux.???????? && -O $session && ! -L $session ]] || continue
    if [[ -p "$session/activate" ]]; then
      timeout 2 /bin/bash -c 'echo show > "$1"' bash "$session/activate"
    fi
    osascript -l JavaScript -e 'ObjC.import("AppKit");function run(a){
      const app=$.NSRunningApplication.runningApplicationWithProcessIdentifier(Number(a[0]));
      if (!app || app.isTerminated) throw Error("Окно Linux закрыто");
      const sender=$.NSApplication.sharedApplication;
      sender.yieldActivationToApplication(app);
      app.unhide; app.activateWithOptions(3);
      for (let i=0;i<20;i++) {
        if ($.NSWorkspace.sharedWorkspace.frontmostApplication.processIdentifier===Number(a[0])) return;
        $.NSRunLoop.currentRunLoop.runUntilDate($.NSDate.dateWithTimeIntervalSinceNow(0.05));
      }
      throw Error("Окно Linux не получило фокус");
    }' "$pid"
    exit 0
  done < <(LC_ALL=en_US.UTF-8 pgrep -u "$(id -u)" -f '^wish Приложения/FUMA/macOS/script/окно-linux[.]tcl ' | sort -rn || true)
fi
if [[ ! -e "$dir/Image" ]]; then
  seed="$dir/самосборка/Image"
  [[ -f $seed ]] || { echo "Для первой сборки нужен сохранённый образ FUM Linux $release ARM64." >&2; exit 1; }
  (cd "$dir/самосборка" && shasum -a 256 -c Image.sha256 >&2)
  FUMA_LINUX_BOOTSTRAP="$seed" bash "$arm/собрать-linux-virtio.sh" --kvm >&2
fi
check_image "$dir/Image"
linker=${FUMA_LLD:-"$HOME/Library/Android/sdk/build-tools/36.0.0/lld"}
[[ -x $linker ]] || { echo "Не найден компоновщик lld" >&2; exit 1; }
out=$(mktemp -d "${TMPDIR:-/tmp}/fum-linux.XXXXXXXX")
trap 'rm -f "$out/листы.cpio.gz" "$out/сеанс.cpio.gz" "$out/листы.ppm" "$out/checked"; rmdir "$out"' EXIT
command -v vfkit >/dev/null && command -v wish >/dev/null || { echo "Нужны vfkit и tcl-tk" >&2; exit 1; }
export FUMA_LINUX_INITRAMFS="$out"
if [[ ${FUMA_CHECK_LINUX:-0} == 1 ]]; then export FUMA_LINUX_FRAMES="$out"; fi
bash "$arm/проверить-кадр-бустрофедона.sh" --linux-process "$linker" >&2
window=(wish Приложения/FUMA/macOS/script/окно-linux.tcl "$dir/Image" "$out/сеанс.cpio.gz")
if [[ ${FUMA_CHECK_LINUX:-0} == 1 ]]; then
  "${window[@]}"
  grep -qx 4 "$out/checked"
  echo "PASS Linux Apple VM, четыре кадра через двустороннюю консоль"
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
  echo 'Окно Linux не подтвердило первый кадр' >&2
  exit 1
fi
