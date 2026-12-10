#!/bin/bash
set -euo pipefail

semantic=false
if [[ ${1:-} == --машинная-форма ]]; then
    semantic=true
    shift
    [[ $# == 3 ]]
fi

[[ $# -ge 1 && $# -le 3 && $1 == /* && ! -e $1 ]]
output=$1
mkdir "$output"
own=$(cd "$(dirname "$0")" && pwd -P)
repo=$(cd "$own/../../../.." && pwd -P)
arm64="$repo/Приложения/FUMA/Симуляторы/ARM64"
llvm=${FUMA_LLVM_BIN:-/opt/homebrew/opt/llvm/bin}
qemu=${FUMA_QEMU_RISCV64:-/opt/homebrew/bin/qemu-system-riscv64}

fixture="$own/рецепт-слов-aarch64.json"
recipe="$fixture"
cpu_options=()
if [[ $# -ge 2 ]]; then
    forms=$2
    [[ -f $forms ]]
    pkg="$repo/Прототипы/память-структурирующих-операторов"
    swift build --package-path "$pkg" --scratch-path "$output/probe" --jobs 2 \
        --product FUMStructuringOperatorMemoryProbe >&2
    probe="$output/probe/debug/FUMStructuringOperatorMemoryProbe"
    graph="${3:-$own/../ARM64/произведение.json}"
    [[ -f $graph ]]
    "$probe" исполнить --определение "$own/../переводчик.json" --вход текст < "$graph" |
        jq -ce '."результат"."значение" | fromjson' > "$output/перевод.json"
    jq -ce '."arm64Инструкции" | arrays' "$output/перевод.json" > "$output/инструкции.json"
    jq -cer -L "$arm64" --argjson fieldRecipe true --slurpfile program "$output/инструкции.json" \
        -f "$arm64/собрать-граф-a64.jq" "$forms" > "$output/поля.jsonl"
    recipe="$output/рецепт-из-графа.json"
    jq -e --slurpfile words "$output/поля.jsonl" '."слова" = $words' "$fixture" > "$recipe"
    if "$semantic"; then
        ops='{"сложить":"add","вычесть":"sub","умножить":"mul","побитовое-и":"and","побитовое-или":"orr","побитовое-исключающее-или":"eor"}'
        jq -n --argjson ops "$ops" '$ops | to_entries |
            map({"операция":.value,"операнды":["x0","x0","x0"]})' > "$output/формы-операций.json"
        jq -er -L "$arm64" --slurpfile program "$output/формы-операций.json" \
            -f "$arm64/собрать-граф-a64.jq" "$forms" |
            /usr/bin/perl -ne 'chomp; print pack("V", hex($_))' > "$output/шаблоны.bin"
        [[ $(wc -c < "$output/шаблоны.bin") -eq 24 ]]
        cpu_options=("-DFUMA_AARCH64_TEMPLATES=\"$output/шаблоны.bin\"")
        jq -e --argjson ops "$ops" --slurpfile translation "$output/перевод.json" '
            ($ops | keys_unsorted) as $names |
            ($translation[0]."машиннаяФорма"."узлы" | if type == "array" and length >= 1 and length <= 5
                then map([(first as $name | $names | index($name)), .[1], .[2]])
                else error("Ожидалась нормализованная цепочка FUMA") end) as $nodes |
            ."слова" |= if length == 18 + ($nodes|length)
                then .[:12] + ($nodes | map({node:.})) + .[12+($nodes|length):]
                else error("Несовместимая оболочка функции AArch64") end' "$recipe" > "$output/рецепт-цепочки.json"
        recipe="$output/рецепт-цепочки.json"
    fi
fi
jq -e '."схема" == "fum.a64-рецепт-полей.1" and (."слова"|type)=="array"' "$recipe" >/dev/null
encode_recipe() {
    jq -c '."слова"' "$1" |
        /usr/bin/perl -MJSON::PP -0777 -ne '
            my $words = decode_json($_);
            print pack("V", scalar grep { ref($_) ne "HASH" || !exists $_->{label} } @$words);
            for my $word (@$words) {
                if (ref($word) eq "HASH" && exists $word->{label}) {
                    my $label = $word->{label};
                    die "invalid label" unless defined($label) && $label =~ /\A[0-9]+\z/ && $label <= 4294967295;
                    print pack("V2", 0, $label);
                    next;
                }
                if (ref($word) eq "HASH" && exists $word->{node}) {
                    my $node = $word->{node};
                    die "invalid node" unless ref($node) eq "ARRAY" && @$node == 3
                        && !grep { !defined || !/\A[0-9]+\z/ || $_ > 4294967295 } @$node;
                    print pack("V4", 1073741824, @$node);
                    next;
                }
                my $fields = $word;
                if (ref($word) eq "HASH") {
                    $fields = $word->{fields};
                    my $registers = $word->{registers};
                    die "invalid registers" unless ref($registers) eq "ARRAY" && @$registers >= 1 && @$registers <= 4
                        && !grep { !defined || !/\A[0-9]+\z/ || $_ > 4294967295 } @$registers;
                    print pack("V*", scalar(@$fields) + 2147483648, scalar(@$registers), @$registers);
                } else {
                    print pack("V", scalar @$fields);
                }
                for my $field (@$fields) {
                    die "invalid field" unless ref($field) eq "ARRAY" && @$field == 3
                        && !grep { !defined || !/\A[0-9]+\z/ || $_ > 4294967295 } @$field;
                    print pack("V3", @$field);
                }
            }
        '
}
encode_recipe "$recipe" > "$output/рецепт.bin"

assemble() {
    local target=$1 source=$2 name=$3
    shift 3
    "$llvm/clang" --target="$target" "$@" -c "$source" -o "$output/$name.o"
    [[ -z $("$llvm/llvm-nm" --undefined-only "$output/$name.o") ]]
    local relocations
    relocations=$("$llvm/llvm-readelf" --relocations "$output/$name.o")
    [[ "$relocations" == *"There are no relocations"* ]]
    "$llvm/llvm-objcopy" -O binary --only-section=.text "$output/$name.o" "$output/$name.bin"
}

guest_rv64() {
    /usr/bin/perl -e 'alarm 15; exec @ARGV or die $!' "$qemu" -no-user-config -nodefaults         -machine virt -cpu rv64 -smp 1 -m 128M -display none -monitor none -serial stdio         -bios none -kernel "$1" </dev/null
}

address=$(jq -er '."адрес" | numbers' "$recipe")
version=$(jq -er '."версия" | numbers' "$recipe")
recipe_crc() {
    /usr/bin/perl -MCompress::Raw::Zlib=crc32 -0777 -ne 'printf "0x%08x", crc32($_)' "$1"
}
journal() {
    /usr/bin/perl -e '
        my ($address, $version, $recipe) = @ARGV;
        open(my $file, "<:raw", $recipe) or die $!;
        local $/;
        my $data = <$file> // "";
        my $decoy = "DECOY" . "\0" x 3;
        my $count = length($data) ? 2 : 1;
        my $start = 16 + 32 * $count;
        print "FUMJRN01", pack("Q<", $count);
        print pack("Q<4", $address - 8, $version, $start, length($decoy));
        print pack("Q<4", $address, $version, $start + length($decoy), length($data)) if $count == 2;
        print $decoy, $data;
    ' -- "$address" "$version" "$1"
}
assemble_rv64() {
    local journal_path=$1 name=$2 query_address=$3 crc=$4
    assemble riscv64-none-elf "$own/сборка-слов-aarch64.S" "$name" -march=rv64im -mabi=lp64 \
        ${cpu_options[@]+"${cpu_options[@]}"} "-DFUMA_AARCH64_JOURNAL=\"$journal_path\"" "-DFUMA_AARCH64_ADDRESS=$query_address" \
        "-DFUMA_AARCH64_VERSION=$version" "-DFUMA_AARCH64_RECIPE_CRC=$crc"
}
trusted_crc=$(recipe_crc "$output/рецепт.bin")
journal "$output/рецепт.bin" > "$output/журнал.bin"
assemble_rv64 "$output/журнал.bin" rv64 "$address" "$trusted_crc"
guest_rv64 "$output/rv64.bin" > "$output/aarch64.bin"

if [[ $# -ge 2 ]]; then
    jq -er '.arm64 | strings' "$output/перевод.json" > "$output/эталон.S"
else
    cat > "$output/эталон.S" <<'ASSEMBLY'
.text
add x0, x0, x1
mul x0, x0, x2
ret
ASSEMBLY
fi
printf '\n.balign 4096, 0\n' >> "$output/эталон.S"
assemble aarch64-none-elf "$output/эталон.S" эталон
cmp "$output/aarch64.bin" "$output/эталон.bin"

# Структурный контроль проверяется с обновлённой CRC, а повреждение — со старой.
jq '."слова"[-1][-1][0] |= ((. + 1) % 32)' "$recipe" > "$output/пересечение.json"
encode_recipe "$output/пересечение.json" > "$output/подмена.bin"
journal "$output/подмена.bin" > "$output/журнал-подмена.bin"
: > "$output/отсутствующий-рецепт.bin"
journal "$output/отсутствующий-рецепт.bin" > "$output/журнал-без-рецепта.bin"
reject_journal() {
    local name=$1 status=0
    shift
    assemble_rv64 "$1" "$name" "$2" "$3"
    guest_rv64 "$output/$name.bin" > "$output/$name.stdout" || status=$?
    [[ $status == 1 && ! -s "$output/$name.stdout" ]]
}
reject_journal rv64-пересечение "$output/журнал-подмена.bin" "$address" "$(recipe_crc "$output/подмена.bin")"
# Меняем младший бит одного значения, сохраняя ширину поля.
jq '."слова"[0][0][2] |= (if . % 2 == 0 then . + 1 else . - 1 end)' "$recipe" > "$output/изменённое-поле.json"
encode_recipe "$output/изменённое-поле.json" > "$output/изменённое-поле.bin"
journal "$output/изменённое-поле.bin" > "$output/журнал-изменённое-поле.bin"
reject_journal rv64-контроль-crc "$output/журнал-изменённое-поле.bin" "$address" "$trusted_crc"
assemble_rv64 "$output/журнал-изменённое-поле.bin" rv64-другая-crc "$address" "$(recipe_crc "$output/изменённое-поле.bin")"
guest_rv64 "$output/rv64-другая-crc.bin" > "$output/другая-страница.bin"
[[ $(wc -c < "$output/другая-страница.bin") -eq 4096 ]]
if cmp -s "$output/aarch64.bin" "$output/другая-страница.bin"; then exit 1; fi
reject_journal rv64-без-рецепта "$output/журнал-без-рецепта.bin" "$address" "$trusted_crc"
reject_journal rv64-неизвестный-адрес "$output/журнал.bin" "$((address + 8))" "$trusted_crc"
if [[ $# -ge 2 ]]; then
    # Ссылка на незарегистрированную метку и повтор маркера должны отказать.
    jq -e '."слова" as $words |
        select(any($words[] | arrays | .[]; .[1] >= 2684354560)) |
        ."слова" |= map(if type == "array" then
          map(if .[1] >= 2684354560 then .[2] = 1024 else . end)
        else . end)' "$recipe" > "$output/неизвестная-метка.json"
    encode_recipe "$output/неизвестная-метка.json" > "$output/неизвестная-метка.bin"
    journal "$output/неизвестная-метка.bin" > "$output/журнал-неизвестная-метка.bin"
    reject_journal rv64-неизвестная-метка "$output/журнал-неизвестная-метка.bin" "$address" \
        "$(recipe_crc "$output/неизвестная-метка.bin")"
    jq -e 'first(."слова"[] | objects | select(has("label"))) as $label |
        ."слова" |= ([$label] + .)' "$recipe" > "$output/повтор-метки.json"
    encode_recipe "$output/повтор-метки.json" > "$output/повтор-метки.bin"
    journal "$output/повтор-метки.bin" > "$output/журнал-повтор-метки.bin"
    reject_journal rv64-повтор-метки "$output/журнал-повтор-метки.bin" "$address" \
        "$(recipe_crc "$output/повтор-метки.bin")"
    if "$semantic"; then
        for field in 0 1; do
            jq --argjson field "$field" '."слова" |= map(
                if type == "object" and has("node") then .node[$field] = 9 else . end)' \
                "$recipe" > "$output/неверный-узел.json"
            encode_recipe "$output/неверный-узел.json" > "$output/неверный-узел.bin"
            journal "$output/неверный-узел.bin" > "$output/журнал-неверный-узел.bin"
            reject_journal "rv64-неверный-узел-$field" "$output/журнал-неверный-узел.bin" "$address" \
                "$(recipe_crc "$output/неверный-узел.bin")"
        done
    fi
    jq -e 'select(any(."слова"[] | objects; has("registers"))) |
        ."слова" |= map(if type == "object" and has("registers") then .registers[0] = 31 else . end)' \
        "$recipe" > "$output/недопустимый-регистр.json"
    encode_recipe "$output/недопустимый-регистр.json" > "$output/недопустимый-регистр.bin"
    journal "$output/недопустимый-регистр.bin" > "$output/журнал-недопустимый-регистр.bin"
    reject_journal rv64-недопустимый-регистр "$output/журнал-недопустимый-регистр.bin" "$address" \
        "$(recipe_crc "$output/недопустимый-регистр.bin")"
fi

make_disk() {
    local journal_path=$1 disk=$2
    [[ $(wc -c < "$journal_path") -le 4096 ]]
    cp "$journal_path" "$disk"
    truncate -s 4096 "$disk"
}
guest_block() {
    local disk=$1
    /usr/bin/perl -e 'alarm 15; exec @ARGV or die $!' "$qemu" -no-user-config -nodefaults \
        -machine virt -cpu rv64 -smp 1 -m 128M -display none -monitor none -serial stdio \
        -global virtio-mmio.force-legacy=false \
        -drive "if=none,id=journal,format=raw,readonly=on,file=$disk" -device virtio-blk-device,drive=journal \
        -bios none -kernel "$output/rv64-с-диска.bin" </dev/null
}
assemble riscv64-none-elf "$own/сборка-слов-aarch64.S" rv64-с-диска \
    -march=rv64im -mabi=lp64 -DFUMA_RV64_JOURNAL_BLOCK ${cpu_options[@]+"${cpu_options[@]}"} "-DFUMA_AARCH64_ADDRESS=$address" \
    "-DFUMA_AARCH64_VERSION=$version" "-DFUMA_AARCH64_RECIPE_CRC=$trusted_crc"
make_disk "$output/журнал.bin" "$output/носитель.raw"
make_disk "$output/журнал-изменённое-поле.bin" "$output/носитель-подмена.raw"
make_disk "$output/журнал-без-рецепта.bin" "$output/носитель-без-рецепта.raw"
disks=("$output/носитель.raw" "$output/носитель-подмена.raw" "$output/носитель-без-рецепта.raw")
shasum -a 256 "${disks[@]}" > "$output/носители.sha256"
guest_block "$output/носитель.raw" > "$output/aarch64-с-диска.bin"
cmp "$output/aarch64-с-диска.bin" "$output/эталон.bin"
for variant in подмена без-рецепта; do
    status=0
    guest_block "$output/носитель-$variant.raw" > "$output/отказ-диск-$variant.stdout" || status=$?
    [[ $status == 1 && ! -s "$output/отказ-диск-$variant.stdout" ]]
done
status=0
guest_rv64 "$output/rv64-с-диска.bin" > "$output/отказ-без-устройства.stdout" || status=$?
[[ $status == 1 && ! -s "$output/отказ-без-устройства.stdout" ]]
shasum -a 256 -c "$output/носители.sha256" >&2

if [[ $# -ge 2 ]]; then
    {
        for input in '[2,3,4]' '[-7,2,8]' '[7,-7,99]'; do
            expected=$(printf '%s' "$input" | "$probe" исполнить --определение "$graph" --вход текст |
                jq -er '."результат"."значение" | tostring | select(test("^-?[0-9]+$"))')
            operands=${input:1:${#input}-2}
            printf '.quad %s,%s,1\n' "$operands" "$expected"
        done
        status=0
        printf '[1000001,0,0]' | "$probe" исполнить --определение "$graph" --вход текст \
            > "$output/граница.stdout" 2> "$output/граница.stderr" || status=$?
        [[ $status == 1 && ! -s "$output/граница.stdout" ]]
        jq -e '."код" == "диапазон-JSON"' "$output/граница.stderr" >/dev/null
        printf '.quad 1000001,0,0,0,0\n'
    } > "$output/входы.S"
else
    cat > "$output/входы.S" <<'ASSEMBLY'
.quad 2, 3, 4, 20, 3
.quad -7, 2, 8, -40, 2
.quad 7, -7, 99, 0, -7
ASSEMBLY
fi
assemble aarch64-none-elf "$arm64/загрузка.S" внешний-код     -I "$arm64" -DFUMA_VZ -DFUMA_EXPECTED=0 "-DFUMA_CASES=\"$output/входы.S\""     "-DFUMA_GRAPH_MACHINE=\"$output/aarch64-с-диска.bin\""
xcrun swiftc -parse-as-library -swift-version 6 -strict-concurrency=complete -warnings-as-errors     "$arm64/../VZ/Машина.swift" -o "$output/vz"
codesign --force --sign - --entitlements "$arm64/../vz.plist" "$output/vz"
"$output/vz" --проверить-arm64 "$output/внешний-код.bin" > "$output/исполнение.stdout"
cmp <(printf 'FUMA:VZ:PSCI:OFF\n') "$output/исполнение.stdout"
printf 'RV64 выпустил и AArch64 исполнил %s байт, SHA-256 %s\n' \
    "$(wc -c < "$output/aarch64.bin" | tr -d '[:space:]')" \
    "$(shasum -a 256 < "$output/aarch64.bin" | cut -d' ' -f1)"
