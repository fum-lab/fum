#!/bin/bash
set -euo pipefail

[[ $# == 3 && $1 == /* && $2 == /* && $3 == /* && ! -e $3 && ! -L $3 ]] || exit 2
fixture=$1
recipe_page=$2
out=$3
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

for variant in normal cycle missing short; do
    {
        leaf_row 4120 "$recipe_page"
        leaf_row 4280 "$catalog/$observation.bin"
        view_row 4400 "$view_a" normal
        view_row 4440 "$view_b" "$variant"
    } > "$out/$variant.table"
    "$llvm/clang" --target=riscv64-none-elf -march=rv64im -mabi=lp64 -c \
        "-DFUMA_NESTED_INPUT=\"$out/$variant.table\"" "$source_dir/собрать-вложенную-страницу.S" -o "$out/$variant.o"
    [[ -z $("$llvm/llvm-nm" --undefined-only "$out/$variant.o") ]]
    if "$llvm/llvm-objdump" --reloc "$out/$variant.o" | grep -q 'RELOCATION RECORDS'; then exit 1; fi
    "$llvm/llvm-objcopy" -O binary --only-section=.text "$out/$variant.o" "$out/$variant.bin"
    status=0
    /usr/bin/perl -e 'alarm 15; exec @ARGV or die $!' "$qemu" -no-user-config -nodefaults \
        -machine virt -cpu rv64 -smp 1 -m 128M -display none -monitor none -serial stdio \
        -bios none -kernel "$out/$variant.bin" > "$out/$variant.page" 2> "$out/$variant.stderr" || status=$?
    [[ ! -s "$out/$variant.stderr" ]]
    if [[ $variant == normal ]]; then
        [[ $status == 0 ]]
        cmp "$out/$variant.page" "$fixture/vz-page-4440.bin"
    else
        [[ $status == 1 && ! -s "$out/$variant.page" ]]
    fi
    printf '%s: %s\n' "$variant" "$status"
done
printf 'RV64: 4440 побайтно совпал с Apple VM, SHA-256 %s\n' "$expected"
