#!/bin/bash
# wish на macOS может вернуть ноль даже после ошибки. Требуем ответ после FUMA:OK.
set -euo pipefail
size=400x801
mode=hidden
case ${1:-} in
    --visible) mode=visible; size=800x570; shift ;;
    --hidden-desktop) size=800x570; shift ;;
    --wide) size=1728x1084; shift ;;
esac
[[ ${1:-} != --* ]] || exit 2
[[ $# == 1 || $# == 2 ]] || exit 2
dir=$(cd "$(dirname "$0")" && pwd -P)
work=$(mktemp -d)
cleanup() {
    # При аварийном выходе wish процесс за псевдотерминалом может пережить окно.
    # Отличаем свою VM по отдельному initrd даже для одного и того же ядра.
    local pid args
    while read -r pid; do
        args=$(ps -ww -p "$pid" -o args=) || continue
        if [[ $args == *" -i $work/initrd -C "* ]]; then
            kill -TERM "$pid" 2>/dev/null || true
        fi
    done < <(pgrep -u "$(id -u)" -x vfkit || true)
    find "$work" -depth -delete
}
trap cleanup EXIT
if [[ $# == 2 ]]; then cp "$2" "$work/initrd"; else printf '\0' > "$work/initrd"; fi
FUMA_CHECK_LINUX=0 timeout 25 wish "$dir/окно-linux.tcl" "$1" "$work/initrd" --проверить-свайп "$work/result" "$size" "$mode"
if [[ ! -s $work/result || $(cat "$work/result") != PASS ]]; then
    echo "Не подтверждена проверка жестов и ввода в Apple VM" >&2
    if [[ -s $work/result ]]; then cat "$work/result" >&2; fi
    exit 1
fi
if ! grep -Eq "^${size}"' n=20 median=[0-9]+\.[0-9]{3}ms p95=[0-9]+\.[0-9]{3}ms max=[0-9]+\.[0-9]{3}ms$' "$work/result.motion"; then
    echo "Нет замера серии кадров Apple VM" >&2
    exit 1
fi
guest=FUMOS
if ! grep -Eq "^$mode "'initial=[0-9]+\.[0-9]{3}ms$' "$work/result.motion"; then
    echo "Нет замера первого кадра сдвига Apple VM" >&2
    exit 1
fi
if ! grep -Eq '^mean first=[0-9]+\.[0-9]{3}ms stream=[0-9]+\.[0-9]{3}ms tk=[0-9]+\.[0-9]{3}ms rest=[0-9]+\.[0-9]{3}ms$' "$work/result.motion"; then
    echo "Нет разбивки времени сдвига Apple VM" >&2
    exit 1
fi
if [[ $# == 2 ]]; then guest=Linux; fi
grep -Eq '^probe readback=[0-9]+\.[0-9]{3}ms$' "$work/result.motion" || {
    echo "Нет замера контрольного чтения кадра Tk" >&2
    exit 1
}
echo "$guest motion $(cat "$work/result.motion")"
if [[ $mode == visible ]]; then
    grep -Fxq 'arrows=8' "$work/result.motion" || { echo "Не подтверждена очередь стрелок Tk" >&2; exit 1; }
    echo "PASS очередь Tk, отсев автоповтора и возврат курсора за восемь кадров"
    grep -Fxq 'shift=4' "$work/result.motion" || { echo "Не подтверждены оба Shift через окно Tk" >&2; exit 1; }
    echo "PASS оба Shift через окно Tk, четыре кадра и возврат исходного слоя"
fi
if [[ $size != 400x801 ]]; then exit 0; fi
echo "PASS события трекпада Apple VM, сдвиг на 25 пикселей, переход, возврат, аккорд и поиск после отмены, отмена свайпа и перетаскивания при изменении размера"
echo "PASS Apple VM, экранная и физическая клавиатуры, заливка и удаление на прямой и обратной строках"
echo "PASS четыре экранные стрелки, перемещение курсора, прокрутка и отпускание клавиш"
