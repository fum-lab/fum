# Запускается штатным ARM64 стендом.
build_vz
lld=${FUMA_LLD:?Укажите абсолютный путь к ELF-линковщику lld}
[[ "$lld" == /* && -x "$lld" ]]
linker=("$lld")
[[ ${lld##*/} != lld ]] || linker+=(-flavor gnu)

scratch=$(mktemp -d "$output/cldr-journal.XXXXXXXX")
package="$repo/fuma/packages/ограниченный-ldml"
raw="$source_dir/начальные-данные/cldr/common"
perl "$source_dir/собрать-начальный-журнал.pl" "$scratch/journal.bin" "$scratch/queries.inc"
node --input-type=module - "$package/источники.json" "$raw" > "$scratch/эталоны-потока-ldml.inc" <<'JS'
import {readFileSync} from 'node:fs';
import {join} from 'node:path';

const [, , map, raw] = process.argv;
const batch = JSON.parse(readFileSync(map, 'utf8'))['строк-в-порции'];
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

"$llvm_bin/clang" --target=aarch64-none-elf -mgeneral-regs-only -ffreestanding -fno-builtin \
    -fno-stack-protector -fpie -O2 -Wall -Wextra -Werror -I "$scratch" \
    -c "$source_dir/проверка-потока-ldml-a64.c" -o "$scratch/stream.o"
for variant in journal changed; do
    stem="$scratch/$variant"
    "$llvm_bin/clang" --target=aarch64-none-elf -I "$source_dir" -DFUMA_A64_CLDR_JOURNAL \
        "-DFUMA_INITIAL_JOURNAL=\"$stem.bin\"" "-DFUMA_INITIAL_QUERIES=\"$scratch/queries.inc\"" \
        -c "$source_dir/загрузка-графа-json-a64.S" -o "$stem.o"
    "${linker[@]}" -m aarch64elf -T "$source_dir/размещение-интерпретатора-vz.ld" \
        "$stem.o" "$scratch/stream.o" -o "$stem.elf"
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
status=0
bounded "$output/vz" --проверить-arm64 "$scratch/changed.Image" \
    > "$scratch/changed.stdout" 2> "$scratch/changed.stderr" || status=$?
[[ "$status" == 4 && ! -s "$scratch/changed.stdout" ]]
printf 'FUMA:VZ:TIMEOUT\n' | cmp - "$scratch/changed.stderr"
cat "$scratch/эталоны-потока-ldml.inc"
printf 'Apple VM: ресурсы 5–7 CLDR 48.2.0 прочитаны и поделены на порции; подмена байта отклонена — %s\n' "$scratch"
