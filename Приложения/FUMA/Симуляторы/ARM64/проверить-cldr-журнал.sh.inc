# Запускается штатным ARM64 стендом.
build_vz
lld=${FUMA_LLD:?Укажите абсолютный путь к ELF-линковщику lld}
[[ "$lld" == /* && -x "$lld" ]]
linker=("$lld")
[[ ${lld##*/} != lld ]] || linker+=(-flavor gnu)

scratch=$(mktemp -d "$output/cldr-journal.XXXXXXXX")
raw="$source_dir/начальные-данные/cldr/common"
perl "$source_dir/собрать-начальный-журнал.pl" "$scratch/journal.bin" "$scratch/queries.inc"
if [[ $1 == --vz-cldr-журнал ]]; then
node --input-type=module - "$raw" > "$scratch/эталоны-потока-ldml.inc" <<'JS'
import {readFileSync} from 'node:fs';
import {join} from 'node:path';

const [, , raw] = process.argv;
const batch = 48;
const decoder = new TextDecoder('utf-8', {fatal: true, ignoreBOM: true});
console.log(`_Static_assert(LDML_BATCH_SIZE == ${batch}, "Размер порции LDML");`);
console.log('static const ExpectedLdml ldml_expected[] = {');
for (const file of ['main/root.xml', 'main/ru.xml', 'supplemental/plurals.xml']) {
    const bytes = readFileSync(join(raw, file));
    let lines = 0, hash = 2166136261;
    const feed = byte => { hash = Math.imul(hash ^ byte, 16777619) >>> 0; };
    for (const byte of bytes) feed(byte);
    const rawHash = hash;
    hash = 2166136261;
    for (const [index, rawLine] of decoder.decode(bytes).split(/\r?\n/).entries()) {
        const line = rawLine.replace(/^[\t ]+|[\t ]+$/g, '');
        if (!line) continue;
        ++lines;
        const number = Buffer.alloc(4);
        number.writeUInt32LE(index + 1);
        for (const byte of number) feed(byte);
        for (const byte of Buffer.from(line)) feed(byte);
        feed(10);
    }
    console.log(`    {${bytes.length}, ${lines}, ${Math.ceil(lines / batch)}, UINT32_C(${rawHash}), UINT32_C(${hash})}, /* ${file} */`);
}
console.log('};');
JS
fi

cp "$scratch/journal.bin" "$scratch/changed.bin"
perl -e '
    open my $journal, "+<:raw", $ARGV[0] or die $!;
    read($journal, my $header, 16) == 16 or die "journal header";
    my ($magic, $count) = unpack("a8Q<", $header);
    die "journal magic" unless $magic eq "FUMJRN01";
    for (1 .. $count) {
        read($journal, my $record, 32) == 32 or die "journal record";
        my ($id, $release, $offset) = unpack("Q<3", $record);
        next unless $id == 6 && $release == 0x300200;
        seek($journal, $offset, 0) or die $!;
        read($journal, my $start, 1) == 1 or die "ru.xml start";
        die "unexpected ru.xml start" unless $start eq "<";
        seek($journal, $offset, 0) or die $!;
        print {$journal} "?" or die $!;
        close $journal or die $!;
        exit 0;
    }
    die "expected resource 6, release 48.2.0";
' "$scratch/changed.bin"

rejection=-DFUMA_A64_CLDR_REJECTION=86
flags=(--target=aarch64-none-elf -mgeneral-regs-only -mstrict-align -ffreestanding -fno-builtin
    -fno-stack-protector -fno-jump-tables -fpie -O2 -Wall -Wextra -Werror)
objects=("$scratch/stream.o")
unit="$source_dir/проверка-потока-ldml-a64.c"
if [[ $1 == --vz-cldr-графы ]]; then
    # Точный контракт лингвистического среза. В дереве гостя его файлы не меняются.
    token_source=679710d76a5a3a6928a8b9cb4bf9ae09d89ad567
    graphs="$scratch/graphs"
    mkdir "$graphs"
    for name in лексика выбор разрешить определение подпись источники вложение числа; do
        git -C "$repo" show "$token_source:fuma/packages/ограниченный-ldml/$name.json" > "$graphs/$name.json"
    done
    jq -e '."байтов-в-окне" == 2048 and ."токенов-в-порции" == 32' "$graphs/источники.json" >/dev/null
    jq -en --slurpfile sources "$graphs/источники.json" --slurpfile cases "$graphs/числа.json" \
        --slurpfile negatives "$graphs/вложение.json" '
        {"система":"latn","шаблон":"#,##0.###","группировка":"1",
         "псевдоним":"latn","десятичный":",","разделитель":" ",
         "единицы":{"one":"{0} час","few":"{0} часа","many":"{0} часов","other":"{0} часа"}} as $index |
        {"поля":$sources[0]."поля",
         "числа":($cases[0] | map(."ожидание" |= (if type == "array" then
           {"индекс":$index,"категория":.[0],"число":.[1],"подпись":.[2]} else . end)) +
           [{"целое":1,"десятая":null,"подмена-правила":true,"ожидание":{"отказ":"профиль-LDML"}}]),
         "отказы":($negatives[0] | map(."xml" = ((" " * (."байтов-префикса" // 0)) + ."xml")))}
    ' > "$scratch/fixtures.json"
    unit="$scratch/graph.c"
    node "$source_dir/выпустить-граф-json-a64.mjs" "$graphs" --поток-ldml "$scratch/fixtures.json" > "$unit"
    objects+=("$scratch/bytes.o")
    "$llvm_bin/clang" "${flags[@]}" -ffunction-sections -fdata-sections \
        -c "$repo/fuma/packages/три-исполнителя/среда-гостя.c" -o "$scratch/bytes.o"
fi
"$llvm_bin/clang" "${flags[@]}" "$rejection" -I "$scratch" -I "$source_dir" -c "$unit" -o "$scratch/stream.o"
for variant in journal changed; do
    stem="$scratch/$variant"
    extra=()
    if [[ $variant == changed ]]; then extra=(-DFUMA_A64_CLDR_EXPECT_REJECTION); fi
    "$llvm_bin/clang" --target=aarch64-none-elf -I "$source_dir" -DFUMA_A64_CLDR_JOURNAL \
        "$rejection" ${extra[@]+"${extra[@]}"} \
        "-DFUMA_INITIAL_JOURNAL=\"$stem.bin\"" "-DFUMA_INITIAL_QUERIES=\"$scratch/queries.inc\"" \
        -c "$source_dir/загрузка-графа-json-a64.S" -o "$stem.o"
    "${linker[@]}" -m aarch64elf --gc-sections -T "$source_dir/размещение-интерпретатора-vz.ld" \
        "$stem.o" "${objects[@]}" -o "$stem.elf"
    [[ -z $("$llvm_bin/llvm-nm" --undefined-only "$stem.elf") ]]
    relocations=$("$llvm_bin/llvm-objdump" --reloc "$stem.elf")
    [[ "$relocations" != *"RELOCATION RECORDS FOR"* ]]
    "$llvm_bin/llvm-objcopy" -O binary "$stem.elf" "$stem.Image"
    image_size=$(od -An -tu8 -j16 -N8 "$stem.Image" | tr -d '[:space:]')
    [[ "$image_size" =~ ^[0-9]+$ && "$image_size" -ge $(wc -c < "$stem.Image") ]]
    truncate -s "$image_size" "$stem.Image"
done
bounded "$output/vz" --проверить-arm64 "$scratch/journal.Image" > "$scratch/journal.stdout"
printf 'FUMA:VZ:PSCI:OFF\n' | cmp - "$scratch/journal.stdout"
bounded "$output/vz" --проверить-arm64 "$scratch/changed.Image" \
    > "$scratch/changed.stdout" 2> "$scratch/changed.stderr"
printf 'FUMA:VZ:PSCI:OFF\n' | cmp - "$scratch/changed.stdout"
[[ ! -s "$scratch/changed.stderr" ]]
if [[ $1 == --vz-cldr-графы ]]; then
    printf 'Apple VM: CLDR из ресурсов 5–7, 20 полей, 14 числовых случаев, четыре адресных отказа; подмена байта отклонена — %s\n' "$scratch"
    return
fi
cat "$scratch/эталоны-потока-ldml.inc"
printf 'Apple VM: ресурсы 5–7 CLDR 48.2.0 прочитаны и поделены на порции; подмена байта отклонена — %s\n' "$scratch"
