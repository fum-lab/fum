#!/bin/bash
set -euo pipefail

disk_mode=false
fault_mode=false
index_mode=false
apple_mode=false
if [[ ${1:-} == --общий-диск ]]; then
    apple_mode=true
    index_mode=true
    fault_mode=true
    disk_mode=true
    shift
elif [[ ${1:-} == --индекс ]]; then
    index_mode=true
    fault_mode=true
    disk_mode=true
    shift
elif [[ ${1:-} == --промах ]]; then
    fault_mode=true
    disk_mode=true
    shift
elif [[ ${1:-} == --с-диска ]]; then
    disk_mode=true
    shift
fi
[[ $# == 3 && $1 == /* && $2 == /* && $3 == /* && ! -e $3 && ! -L $3 ]] || exit 2
fixture=$1
recipe_page=$2
computed=false
if [[ -d $2 ]]; then
    computed=true
    rv_output=$2
    recipe_page="$rv_output/rv64-page-4120.bin"
fi
out=$3
if "$disk_mode" && ! "$computed"; then exit 2; fi
source_dir=$(cd "$(dirname "$0")" && pwd -P)
llvm=${FUMA_LLVM_BIN:-/opt/homebrew/opt/llvm/bin}
qemu=${FUMA_QEMU_RISCV64:-/opt/homebrew/bin/qemu-system-riscv64}
catalog="$fixture/каталог"
root="$catalog/опубликованный.json"
digest() { shasum -a 256 < "$1" | cut -d ' ' -f1; }
[[ $(digest "$root") == "$(cat "$fixture/корень.sha256")" ]]
node() {
    local address=$1 leaf profile
    leaf=$(jq -er --argjson address "$address" '."сегменты"[] | select(."начало"==$address and ."конец"==$address) | ."sha256"' "$root")
    [[ $leaf =~ ^[0-9a-f]{64}$ && $(digest "$catalog/$leaf.json") == "$leaf" ]]
    profile=$(jq -er --argjson address "$address" '."сегменты"[] | select(."начало"==$address and ."конец"==$address) | ."sha256"' "$catalog/$leaf.json")
    [[ $profile =~ ^[0-9a-f]{64}$ && $(digest "$catalog/$profile.json") == "$profile" ]]
    printf '%s\n' "$catalog/$profile.json"
}
expected_recipe=$(jq -er '."рецепты"[0]."страницаSHA256"' "$(node 4120)")
[[ $(digest "$recipe_page") == "$expected_recipe" ]]
observation=$(jq -er '."наблюдения"[0]."страницаSHA256"' "$(node 4280)")
[[ $observation =~ ^[0-9a-f]{64}$ && $(digest "$catalog/$observation.bin") == "$observation" ]]
view_a=$(node 4400)
view_b=$(node 4440)
expected=$(jq -er '."представления"[0]."страницаSHA256"' "$view_b")
[[ $(digest "$fixture/vz-page-4440.bin") == "$expected" ]]

mkdir "$out"
if "$apple_mode"; then
    [[ $(digest "$fixture/диск-4440.raw") == "$(cat "$fixture/диск-4440.sha256")" ]]
    [[ $(wc -c < "$fixture/диск-4440.raw") == 139264 ]]
elif "$index_mode"; then
    probe=${FUMA_A64_GRAPH_PROBE:-}
    [[ "$probe" == /* && -x "$probe" ]] || exit 2
    "$probe" полный-индекс-apple-vm "$root" "$(cat "$fixture/корень.sha256")" \
        2:4120 7:4200 8:4280 9:4320 10:4360 11:4400 12:4440 17:8280 "$out/индекс.raw"
    [[ $(wc -c < "$out/индекс.raw") == 116224 ]]
fi
leaf_row() {
    /usr/bin/perl -e '
        my ($address, $path) = @ARGV;
        open my $input, "<:raw", $path or die $!;
        local $/;
        my $page = <$input>;
        die "page size" unless length($page)==4096;
        print pack("Q<2",$address,0),$page;
    ' -- "$1" "$2"
}
view_row() {
    jq -ce --argjson address "$1" '
        ."представления"[] | select(."адресРезультата"==$address) |
        ."диапазоны" | map([."адрес", ."смещение", ."длина"])
    ' "$2" | /usr/bin/perl -MJSON::PP -0777 -ne '
        BEGIN { ($address,$variant)=splice(@ARGV,0,2); }
        my $ranges=decode_json($_);
        die "range count" unless @$ranges && @$ranges<=16;
        $ranges->[0][0]=$address if $variant eq "cycle";
        $ranges->[0][0]=1 if $variant eq "missing";
        $ranges->[0][2]-- if $variant eq "short";
        print pack("Q<2",$address,scalar @$ranges);
        for my $range (@$ranges) {
            die "range representation" unless @$range == 3 && !grep { !defined || !/\A[0-9]+\z/ || $_ > 4294967295 } @$range;
            print pack("Q<V2",@$range);
        }
        print "\0" x (4096-16*@$ranges);
    ' -- "$1" "$3"
}

variants=(normal cycle missing short)
if "$computed"; then
    variants+=(bad-recipe)
    recipe_dir="$rv_output/входы-страниц/4120"
    graph="$rv_output/входы-страниц/граф.S"
    recipe_crc=$(cut -f2 "$recipe_dir/рецепт.tsv")
    [[ $recipe_crc =~ ^0x[0-9a-f]{8}$ ]]
    page_crc=$(/usr/bin/perl -MCompress::Raw::Zlib=crc32 -0777 -ne 'printf "0x%08x",crc32($_)' "$recipe_page")
fi
if "$disk_mode"; then variants+=(bad-disk); fi
if "$index_mode"; then variants+=(wrong-bank bad-header-crc); fi
for variant in "${variants[@]}"; do
    flags=()
    if "$computed"; then
        recipe="$recipe_dir/journal.raw"
        if [[ $variant == bad-recipe ]]; then recipe="$recipe_dir/corrupt.raw"; fi
        flags=("-DFUMA_NESTED_RECIPE=\"$recipe\"" "-DFUMA_NESTED_GRAPH=\"$graph\""
               "-DFUMA_NESTED_RECIPE_CRC=$recipe_crc" "-DFUMA_NESTED_PAGE_CRC=$page_crc")
    fi
    if ! "$index_mode"; then
        {
            if "$computed"; then
                /usr/bin/perl -e 'print pack("Q<2",4120,17), "\0" x 4096'
            else
                leaf_row 4120 "$recipe_page"
            fi
            leaf_row 4280 "$catalog/$observation.bin"
            view_row 4400 "$view_a" normal
            view_row 4440 "$view_b" "$variant"
        } > "$out/$variant.table"
    fi
    disk_args=()
    if "$disk_mode"; then
        if "$index_mode"; then
            index="$out/индекс.raw"
            if "$apple_mode"; then index="$fixture/диск-4440.raw"; fi
            {
                /usr/bin/perl -MCompress::Raw::Zlib=crc32 -0777 -pe 'BEGIN { $variant=shift @ARGV }
                    my $header=226*512;
                    substr($_,$header+32,8)=pack("Q<",4440) if $variant eq "cycle";
                    substr($_,$header+32,8)=pack("Q<",1) if $variant eq "missing";
                    substr($_,$header+44,4)=pack("V",1023) if $variant eq "short";
                    substr($_,$header+48,8)=pack("Q<",8) if $variant eq "wrong-bank";
                    if ($variant eq "bad-recipe" && length($_)==272*512) {
                        substr($_,128*512,1)=chr(ord(substr($_,128*512,1))^1);
                    }
                    if ($variant eq "bad-header-crc") {
                        substr($_,$header+508,1)=chr(ord(substr($_,$header+508,1))^1);
                    } elsif ($variant =~ /^(cycle|missing|short|wrong-bank)$/) {
                        substr($_,$header+508,4)=pack("V",crc32(substr($_,$header,508)));
                    }
                ' -- "$variant" "$index"
                if ! "$apple_mode"; then
                    dd if=/dev/zero bs=512 count=45 2>/dev/null
                    dd if="$recipe" bs=4096 count=1 2>/dev/null
                fi
            } > "$out/$variant.raw"
            disk_bytes=143360
            flags+=("-DFUMA_NESTED_INDEX")
            if "$apple_mode"; then
                disk_bytes=139264
                flags+=("-DFUMA_NESTED_APPLE")
                if [[ $variant == normal ]]; then cmp "$out/$variant.raw" "$index"; fi
            fi
        else
            [[ $(wc -c < "$out/$variant.table") == 16448 ]]
            {
                cat "$out/$variant.table"
                dd if="$recipe" bs=4096 count=1 2>/dev/null
                dd if=/dev/zero bs=448 count=1 2>/dev/null
            } > "$out/$variant.raw"
            disk_bytes=20992
        fi
        [[ $(wc -c < "$out/$variant.raw") == "$disk_bytes" ]]
        disk_crc=$(/usr/bin/perl -MCompress::Raw::Zlib=crc32 -0777 -ne 'printf "0x%08x",crc32($_)' "$out/$variant.raw")
        flags+=("-DFUMA_NESTED_DISK_CRC=$disk_crc" "-DFUMA_NESTED_DISK_BYTES=$disk_bytes")
        if "$fault_mode"; then flags+=("-DFUMA_NESTED_FAULT"); fi
        if [[ $variant == bad-disk ]]; then
            printf Z | dd of="$out/$variant.raw" bs=1 seek=32 conv=notrunc 2>/dev/null
        fi
        disk_sha=$(digest "$out/$variant.raw")
        disk_args=(-global virtio-mmio.force-legacy=false
            -drive "file=$out/$variant.raw,format=raw,if=none,id=nested,readonly=on"
            -device virtio-blk-device,drive=nested)
    fi
    "$llvm/clang" --target=riscv64-none-elf -march=rv64im -mabi=lp64 -c \
        ${flags[@]+"${flags[@]}"} "-DFUMA_NESTED_INPUT=\"$out/$variant.table\"" "$source_dir/собрать-вложенную-страницу.S" -o "$out/$variant.o"
    [[ -z $("$llvm/llvm-nm" --undefined-only "$out/$variant.o") ]]
    if "$llvm/llvm-objdump" --reloc "$out/$variant.o" | grep -q 'RELOCATION RECORDS'; then exit 1; fi
    "$llvm/llvm-objcopy" -O binary --only-section=.text "$out/$variant.o" "$out/$variant.bin"
    status=0
    /usr/bin/perl -e 'alarm 15; exec @ARGV or die $!' "$qemu" -no-user-config -nodefaults \
        -machine virt -cpu rv64 -smp 1 -m 128M -display none -monitor none -serial stdio \
        -bios none -kernel "$out/$variant.bin" ${disk_args[@]+"${disk_args[@]}"} > "$out/$variant.page" 2> "$out/$variant.stderr" || status=$?
    [[ ! -s "$out/$variant.stderr" ]]
    if "$disk_mode"; then [[ $(digest "$out/$variant.raw") == "$disk_sha" ]]; fi
    if [[ $variant == normal ]]; then
        [[ $status == 0 ]]
        if "$computed"; then
            if "$fault_mode"; then
                [[ $(wc -c < "$out/$variant.page") == 4098 ]]
                [[ $(tail -c 2 "$out/$variant.page") == 81 ]]
            else
                [[ $(wc -c < "$out/$variant.page") == 4097 ]]
                [[ $(tail -c 1 "$out/$variant.page") == 8 ]]
            fi
            dd if="$out/$variant.page" of="$out/4440.bin" bs=4096 count=1 2>/dev/null
            cmp "$out/4440.bin" "$fixture/vz-page-4440.bin"
        else
            cmp "$out/$variant.page" "$fixture/vz-page-4440.bin"
        fi
    else
        [[ $status == 1 && ! -s "$out/$variant.page" ]]
    fi
    printf '%s: %s\n' "$variant" "$status"
done
printf 'RV64: 4440 побайтно совпал с Apple VM, SHA-256 %s\n' "$expected"
