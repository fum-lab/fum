#!/bin/bash
set -euo pipefail
if (($#)); then
    [[ $# == 3 && $1 == --смена-образа && $2 == /* && $3 == /* && -s $2 && -s $3 ]] || exit 64
    if cmp -s "$2" "$3"; then exit 64; fi
fi
cd "$(dirname "$0")/.."
adapter="$PWD/macOS/script"
work=$(mktemp -d)
trap 'find "$work" -depth -delete' EXIT
export HOME="$work" FUMA_CHECK_LINUX=0
script=Приложения/FUMA/macOS/script
arm=Приложения/FUMA/Симуляторы/ARM64
cache="$HOME/Library/Application Support/FUMA/Builds/Linux"
mkdir -p "$work/$script" "$work/$arm" "$cache" "$work/Contents/Resources"
cp macOS/script/запустить-linux.sh "$work/$script/"
cd "$work"
echo release=test > "$arm/выпуск-linux.sh"
mkdir -p .fum-sdk/linux-test-kvm
echo kernel > .fum-sdk/linux-test-kvm/Image
image="$work/Contents/Resources/FUMOS.Image"
echo guest > "$image"
window="$script/окно-linux.tcl"
echo window > "$window"
session() { bash "$script/запустить-linux.sh" --идентификатор "$@"; }
if (($#)); then
    export TMPDIR="$work"
    cp "$adapter/окно-linux.tcl" "$window"
    # Только тестовая копия завершает свои окна по сигналу из отдельного каталога.
    cat >> "$window" <<'TCL'
proc finishTest {} {
    if {[file exists [file join $::env(TMPDIR) finish]]} {stop; return}
    after 20 finishTest
    if {!$::ready || $::busy || $::closing || [llength $::queue]} return
    if {[info exists ::capture]} {
        lassign $::capture path previous source size
        if {$size ne "" && "[image width sheet]x[image height sheet]" ne $size} return
        if {$source eq "alternate" && !$::cached} return
        if {$::count <= $previous} return
        # Сравниваем область текста слева в широком окне и сверху в узком.
        set w [image width sheet]
        set h [image height sheet]
        if {$w > $h} {set w [expr {$w/2}]} else {set h [expr {$h/2}]}
        $source write $path.next -format ppm -from 0 0 $w $h
        file rename $path.next $path
        unset ::capture
    }
    set command [file join $::env(TMPDIR) [pid].request]
    if {![file exists $command]} return
    set f [open $command r]
    lassign [gets $f] name key
    close $f
    file delete $command
    set path [file join $::env(TMPDIR) $name.ppm]
    if {$key eq "blink"} {
        set ::capture [list $path -1 alternate]
        return
    }
    set ::capture [list $path $::count sheet]
    if {[regexp {^[0-9]+x[0-9]+$} $key]} {
        lappend ::capture $key
        wm geometry . $key
        return
    }
    if {$key eq "reverse"} {
        request [expr {32768+353}] [expr {32768+180}]
        return
    }
    if {$key ne "redraw"} {
        keyboard 0 $key 0 $key
        keyboard 1 $key 0 $key
    }
    request 0 0
}
after 60000 stop
finishTest
TCL
    stop_tests() {
        touch "$work/finish"
        for ((i=0;i<80;i++)); do
            if ! compgen -G "$work/fum-fumos-*" >/dev/null; then
                return
            fi
            sleep 0.1
        done
        echo "Не завершились тестовые сеансы $work" >&2
        return 1
    }
    cleanup() {
        stop_tests || exit 1
        find "$work" -depth -delete
    }
    trap cleanup EXIT
    launch() {
        local key front args terminal vm
        cp "$1" "$image.next"
        mv "$image.next" "$image"
        key=$(session --fumos "$image")
        bash "$script/запустить-linux.sh" --fumos "$image"
        front=$(osascript -l JavaScript -e 'ObjC.import("AppKit"); $.NSWorkspace.sharedWorkspace.frontmostApplication.processIdentifier')
        args=$(ps -ww -p "$front" -o args=)
        [[ $args == "wish $window $image $work/$key".????????/сеанс.cpio.gz ]]
        args=${args#"wish $window $image "}
        [[ -f ${args%/*}/ready ]] || return 1
        terminal=$(pgrep -P "$front" -x script)
        vm=$(pgrep -P "$terminal" -x vfkit)
        [[ $(ps -ww -p "$vm" -o args=) == *" -k $image -i $args -C fumos "* ]]
        selected="$front/$vm"
    }
    frame() {
        local target="$work/${selected%/*}.request"
        printf '%s %s\n' "$1" "$2" > "$target.next"
        mv "$target.next" "$target"
        for ((tick=0;tick<150;tick++)); do
            [[ ! -s $work/$1.ppm ]] || return 0
            sleep 0.02
        done
        echo "Нет свежего кадра $1" >&2
        return 1
    }
    check_blink() {
        frame "$1-off" blink
        # Ножка и загиб зеркальны на обратной строке.
        local status=0
        cmp -l "$work/$1.ppm" "$work/$1-off.ppm" > "$work/delta" || status=$?
        [[ $status == 1 ]] || return 1
        awk -v header="$(head -3 "$work/$1.ppm" | wc -c)" \
            -v width="$(awk 'NR==2 {print $1; exit}' "$work/$1.ppm")" \
            -v x="$2" -v top="${3:-0}" -v direction="${4:-1}" '
            function point(dx,dy,  offset,c) {
                offset=header+3*((top+dy)*width+x+direction*dx)
                for (c=1;c<=3;c++) expected[offset+c]=1
            }
            BEGIN {
                for (y=3;y<=36;y++) point(0,y)
                point(9,36)
                for (i=1;i<=9;i++) point(i,37)
            }
            {
                if (!($1 in expected) || $2!=0) bad=1
                delete expected[$1]
            }
            END {
                for (byte in expected) bad=1
                exit bad ? 1 : 0
            }' "$work/delta" || { echo "Искажена фаза курсора $1" >&2; return 1; }
        frame "$1-on" redraw
        cmp "$work/$1.ppm" "$work/$1-on.ppm"
    }
    check_folds() {
        # Независимый образец для четверостишия с добавленной a или b.
        # Сопоставляем цветные каналы исходного кадра и двух его развёрток.
        local size
        for size in 960x570 640x480 800x570; do
            tail -n +4 "$work/$1-$size.ppm" | od -An -v -tu1 > "$work/$size.rgb.txt"
        done
        awk -v b="$2" '
            function fold(line,start,end) {
                if (y==line && x>=start) {
                    col=end-(x-start)
                    row++
                }
            }
            function save(w) {
                col=x
                row=y
                if (w==320) {
                    if (y>0) row++
                    if (y>2) row++
                    # Отсчёт дробных продвижений начинается заново после сгиба.
                    # В «облака,» смещение на пиксель у «ла» и запятой
                    # после a, у «лака,» после b. В «мной.» оно у «но».
                    u=x-2*b
                    fold(0,230+2*b,218+3*b+(u>=262 && (b || u<=292 || u>=328)))
                    fold(2,239,225)
                    fold(3,294,280)
                } else fold(3,368,(x>=388 && x<=417 ? 355 : 354))
                expected[w,row*40+dy,col,c]=$i
            }
            FNR==1 { w=(++frame==1 ? 480 : frame==2 ? 320 : 400); n=0 }
            {
                for (i=1;i<=NF;i++) {
                    n++; if ($i==255) continue
                    p=int((n-1)/3); c=(n-1)%3; x=p%w; h=int(p/w); y=int(h/40); dy=h%40
                    if (w==480) {
                        seen[y]=1
                        save(320)
                        save(400)
                    } else {
                        if (!((w,h,x,c) in expected) || expected[w,h,x,c]!=$i) {
                            print "Расхождение при ширине",w,"в точке",x,h > "/dev/stderr"
                            exit 1
                        }
                        delete expected[w,h,x,c]
                    }
                }
            }
            END {
                for (k in expected) exit 1
                for (k=0;k<4;k++) if (!seen[k]) exit 1
            }' "$work/960x570.rgb.txt" "$work/640x480.rgb.txt" "$work/800x570.rgb.txt"
    }
    check_resize() {
        local size name
        for size in 640x480 400x640 960x570 800x570; do
            name="$1-$size"
            frame "$name" "$size"
            check_blink "$name" "$2"
        done
        cmp "$work/$1.ppm" "$work/$name.ppm"
        # У 800×570 и 400×640 одинаковая ширина текста. Сверяем
        # общие 320 рядов RGB без трёх строк заголовка Tk PPM.
        tail -n +4 "$work/$1.ppm" > "$work/wide.rgb"
        tail -n +4 "$work/$1-400x640.ppm" > "$work/tall.rgb"
        [[ $(wc -c < "$work/tall.rgb") -eq $((400*320*3)) ]] || return 1
        head -c $((400*320*3)) "$work/wide.rgb" | cmp - "$work/tall.rgb"
        check_folds "$1" "$3"
    }
    launch "$2"; first=$selected
    frame beforeA redraw
    check_blink beforeA 15
    frame typedA a
    check_blink typedA 30
    check_resize typedA 30 0
    if cmp -s "$work/beforeA.ppm" "$work/typedA.ppm"; then exit 1; fi
    launch "$3"; second=$selected
    [[ $first != "$second" ]]
    frame beforeB redraw
    check_blink beforeB 15
    frame typedB b
    check_blink typedB 32
    check_resize typedB 32 1
    if cmp -s "$work/beforeB.ppm" "$work/typedB.ppm"; then exit 1; fi
    if cmp -s "$work/typedA.ppm" "$work/typedB.ppm"; then exit 1; fi
    launch "$3"; [[ $selected == "$second" ]]
    frame repeatB redraw
    cmp "$work/typedB.ppm" "$work/repeatB.ppm"
    launch "$2"; [[ $selected == "$first" ]]
    frame resumedA redraw
    cmp "$work/typedA.ppm" "$work/resumedA.ppm"
    launch "$3"; [[ $selected == "$second" ]]
    frame resumedB redraw
    cmp "$work/typedB.ppm" "$work/resumedB.ppm"
    sessions=("$work"/fum-fumos-*)
    [[ ${#sessions[@]} == 2 ]]
    stop_tests
    for pair in "$first" "$second"; do
        if kill -0 "${pair%/*}" 2>/dev/null || kill -0 "${pair#*/}" 2>/dev/null; then exit 1; fi
    done
    unlink "$work/finish"
    cold_boot() {
        local version=$2 key=$3
        launch "$1"
        frame "cold$version" redraw
        if cmp -s "$work/typed$version.ppm" "$work/cold$version.ppm"; then
            echo "$version восстановил кадр без ввода"
        else
            cmp "$work/before$version.ppm" "$work/cold$version.ppm"
            frame "replay$version" "$key"
            cmp "$work/typed$version.ppm" "$work/replay$version.ppm"
            echo "$version воспроизвёл кадр только после повторного ввода"
        fi
        frame "beforeR$version" reverse
        check_blink "beforeR$version" 357 160 -1
        frame "typedR$version" a
        check_blink "typedR$version" 342 160 -1
    }
    cold_boot "$2" A a
    cold_boot "$3" B b
    echo "PASS контур каретки на прямой и обратной строках в обоих образах"
    echo "PASS смена размеров окна и возврат текстового кадра в обоих образах"
    echo "PASS смена образа FUMOS и возврат к обоим сеансам $first $second"
    echo "PASS раздельное сохранение текстовых кадров FUMOS"
    exit 0
fi
changed() {
    local old=$1 current
    shift
    current=$(session "$@")
    [[ -n $current && $current != "$old" ]]
}
pack() { (cd "$cache" && shasum -a 256 сеанс.cpio.gz > session.sha256); }
echo init > "$cache/сеанс.cpio.gz"
pack
linux=$(session)
guest=$(session --fumos "$image")
[[ $linux == fum-linux-* && $guest == fum-fumos-* ]]
[[ $(session) == "$linux" && $(session --fumos "$image") == "$guest" ]]
echo edit >> "$window"
changed "$linux"
changed "$guest" --fumos "$image"
echo window > "$window"
echo edit >> .fum-sdk/linux-test-kvm/Image
changed "$linux"
[[ $(session --fumos "$image") == "$guest" ]]
echo kernel > .fum-sdk/linux-test-kvm/Image
echo edit >> "$image"
[[ $(session) == "$linux" ]]
changed "$guest" --fumos "$image"
echo edit >> "$cache/сеанс.cpio.gz"
if session 2>/dev/null; then exit 1; fi
pack
changed "$linux"
echo "PASS идентификаторы сеансов Apple VM"

# Вместо гостя выдаём старое приветствие. Запрос кадра уже был бы ошибкой.
cat > "$work/vfkit" <<'GUEST'
#!/bin/bash
printf 'FUMA:READY\n'
IFS= read -r command
printf '%s\n' "$command" > "$HOME/first-command"
GUEST
chmod +x "$work/vfkit"
PATH="$work:$PATH" timeout 8 wish "$adapter/окно-linux.tcl" "$image" "$work/initrd" \
    --проверить-свайп "$work/result" 400x801 hidden || {
    rc=$?
    [[ $rc == 1 ]] || exit "$rc"
}
grep -Fxq 'FAIL Устаревший протокол FUMOS. Обновите образ через сборку macOS.' "$work/result"
grep -Fxq '0 0 0 0' "$work/first-command"
echo "PASS отказ до первого кадра FUMOS"
