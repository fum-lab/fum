#!/bin/bash
set -euo pipefail
umask 077
here=$(cd "$(dirname "$0")" && pwd -P)
qemu=$(bash "$here/qemu.sh" путь)
graph="$here/../../../../fuma/packages/внимание/сверить-повтор.fuma"
llvm=${FUMA_LLVM:-/opt/homebrew/opt/llvm/bin}
ld=${FUMA_LLD:?Укажите абсолютный путь к ld.lld или lld}
[[ "$ld" = /* && -x "$ld" ]] || exit 2
link=("$ld")
if [[ ${ld##*/} == lld ]]; then link+=(-flavor gnu); fi
work=$(mktemp -d "${TMPDIR:-/tmp}/fuma-replay.XXXXXXXX")
trap 'rm -rf -- "$work"' EXIT
cd "$work"
jq -e 'if length == 13 and .[0]."ожидание" == 1 then . else error("Нет положительного примера") end' "$here/повтор-памяти.json" > ok.json
jq '.[0]."ожидание" = 0' ok.json > changed.json
jq -e 'if length == 5 then . else error("Неполный снимок") end' "$here/снимок-повтора.json" > snapshot.json
jq '.[0]."вход" = [3,2]' snapshot.json > altered.json
jq '[.[0], (.[4] | ."адрес"=[0,9] | ."эталон"[0][0]=[0,9])]' snapshot.json > pages.json
for variant in swipe swipeSave swipeResume swipeFault turn ok changed snapshot altered occupied mismatch capture restore corrupt alias tail header second duplicate missing short; do
    memory=()
    defines=()
    case "$variant" in
        swipe) cp "$here/перелистнуть.json" swipe.json ;;
        swipeSave)
            jq '.[5:6]' swipe.json > swipeSave.json
            memory=(-object memory-backend-file,id=ram,size=128M,mem-path=gesture.ram,share=on -machine memory-backend=ram)
            ;;
        swipeResume|swipeFault)
            jq '.[6:7]' swipe.json > "$variant.json"
            cp gesture.bin gesture-input.bin
            if [[ $variant == swipeFault ]]; then
                printf '\025' | dd of=gesture-input.bin bs=1 seek=24 conv=notrunc 2>/dev/null
            fi
            memory=(-device loader,file=gesture-input.bin,addr=0x45000000,force-raw=on)
            ;;
        turn) cp "$here/поворот-строки.json" turn.json ;;
        occupied|mismatch|capture)
            memory=(-object memory-backend-file,id=ram,size=128M,mem-path=ram.bin,share=on -machine memory-backend=ram)
            if [[ $variant == occupied ]]; then
                printf '\001' > busy.bin
                memory+=(-device loader,file=busy.bin,addr=0x45001fff,force-raw=on)
            fi
            defines=(-DFUMA_CAPTURE_PAGE)
            ;;
        restore|corrupt|alias|tail|header|second|duplicate|missing|short)
            cp page.bin input.bin
            if [[ $variant == corrupt ]]; then
                printf '\001' | dd of=input.bin bs=1 seek=8 conv=notrunc 2>/dev/null
            fi
            case "$variant" in
                alias) printf '\004' | dd of=input.bin bs=1 seek=4 conv=notrunc 2>/dev/null ;;
                tail) printf '\001' | dd of=input.bin bs=1 seek=4095 conv=notrunc 2>/dev/null ;;
                header) printf '\000' | dd of=input.bin bs=1 seek=0 conv=notrunc 2>/dev/null ;;
                second) printf '\000' | dd of=input.bin bs=1 seek=4104 conv=notrunc 2>/dev/null ;;
                duplicate) head -c 4096 page.bin | dd of=input.bin bs=4096 seek=1 conv=notrunc 2>/dev/null ;;
                missing) head -c 4096 page.bin > input.bin ;;
                short) head -c 11 page.bin > input.bin ;;
            esac
            if [[ $(wc -c < input.bin) -ne 8192 ]]; then
                [[ $variant == short || $variant == missing ]] || exit 1
                echo "FUMOS $variant rejected before boot PASS"
                continue
            fi
            [[ $variant != short && $variant != missing ]] || exit 1
            memory=(-device loader,file=input.bin,addr=0x45000000,force-raw=on
                    -device loader,file=page.bin,addr=0x45100000,force-raw=on)
            defines=(-DFUMA_REPLAY_PAGE)
            ;;
    esac
    if [[ ${#defines[@]} -gt 0 ]]; then cp pages.json "$variant.json"; fi
    if [[ $variant == mismatch ]]; then
        jq '.[1]."вход" = .[0]."вход"' pages.json > mismatch.json
    fi
    mode=()
    if [[ $variant == snapshot || $variant == altered ]]; then mode=(--повтор-памяти); fi
    if [[ ${#defines[@]} -gt 0 ]]; then mode=(--страница-повтора); fi
    program=$graph
    if [[ $variant == swipeSave ]]; then mode=(--сохранить-поток); fi
    if [[ $variant == swipeResume || $variant == swipeFault ]]; then mode=(--продолжить-поток); fi
    if [[ $variant == swipe* ]]; then program="$here/../../../../fuma/packages/текстовый-буфер/перелистнуть.fuma"; fi
    if [[ $variant == turn ]]; then program="$here/../../../../fuma/packages/текстовый-буфер/поворот-строки.json"; fi
    node "$here/выпустить-граф-json-a64.mjs" "$program" "${variant}.json" ${mode[@]+"${mode[@]}"} > graph.c
    "$llvm/clang" --target=aarch64-none-elf -mgeneral-regs-only -ffreestanding -fno-builtin \
        -fno-stack-protector -fno-jump-tables -fpie -O2 -Wall -Wextra -Werror -I "$here" ${defines[@]+"${defines[@]}"} -c graph.c -o graph.o
    rejection=()
    if [[ $variant == changed || $variant == altered || $variant == corrupt ]]; then rejection=(-DFUMA_GRAPH_REJECTION=1); fi
    if [[ $variant == second || $variant == mismatch ]]; then rejection=(-DFUMA_GRAPH_REJECTION=1); fi
    if [[ $variant == occupied || $variant == header || $variant == duplicate ]]; then rejection=(-DFUMA_GRAPH_REJECTION=2); fi
    if [[ $variant == swipeFault || $variant == alias || $variant == tail ]]; then rejection=(-DFUMA_GRAPH_REJECTION=3); fi
    "$llvm/clang" --target=aarch64-none-elf ${rejection[@]+"${rejection[@]}"} -c "$here/загрузка-графа-json-a64.S" -o boot.o
    "${link[@]}" -m aarch64elf -T "$here/размещение-интерпретатора-vz.ld" boot.o graph.o -o graph.elf
    "$llvm/llvm-objcopy" -O binary graph.elf graph.Image
    timeout -s KILL 12 "$qemu" -machine virt -cpu cortex-a72 \
        -accel tcg -m 128M -nodefaults -display none -nic none -monitor none -serial none -kernel graph.Image ${memory[@]+"${memory[@]}"}
    if [[ $variant == swipeSave ]]; then
        dd if=gesture.ram of=gesture.bin bs=4096 skip=20480 count=1 2>/dev/null
        unlink gesture.ram
        printf '\001\000\000\000\000\000\000\000\003' | cmp -n 9 - gesture.bin
    fi
    if [[ $variant == occupied || $variant == mismatch ]]; then
        dd if=/dev/zero of=expected.bin bs=4096 count=2 2>/dev/null
        if [[ $variant == occupied ]]; then
            dd if=busy.bin of=expected.bin bs=1 seek=8191 conv=notrunc 2>/dev/null
        fi
        dd if=ram.bin bs=4096 skip=20480 count=2 2>/dev/null | cmp expected.bin -
        rm ram.bin
    fi
    if [[ $variant == capture ]]; then
        dd if=ram.bin of=page.bin bs=4096 skip=20480 count=2 2>/dev/null
        printf 'FUM1\003\003\000\007\000\001\001' | cmp -n 11 - page.bin
        tail -c 4096 page.bin | head -c 11 > second.bin
        printf 'FUM1\003\002\000\011\001\001\001' | cmp - second.bin
    fi
    echo "FUMOS ARM64 $variant PASS"
done
