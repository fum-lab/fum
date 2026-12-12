# Запускается штатным ARM64 стендом.
build_vz
lld=${FUMA_LLD:?Укажите абсолютный путь к ELF-линковщику lld}
[[ "$lld" == /* && -x "$lld" ]]
linker=("$lld")
[[ ${lld##*/} != lld ]] || linker+=(-flavor gnu)

scratch=$(mktemp -d "$output/ucd-journal.XXXXXXXX")
package="$repo/fuma/packages/разбор-ucd"
source_file="$source_dir/начальные-данные/ucd/UnicodeData.txt"
jq -n -f "$package/собрать-определение.jq" | cmp - "$package/определение-записи.json"
jq -cf "$package/свернуть-пакет.jq" "$package/определение-записи.json" | cmp - "$package/определение-свёртки.json"
bash "$source_dir/../подготовить-журнал-ucd.sh" "$scratch/journal.bin" "$scratch/queries.inc"
perl "$package/эталон.pl" rows "$source_file" > "$scratch/rows.jsonl"
perl "$package/эталон.pl" intervals "$source_file" > "$scratch/intervals.jsonl"
addressed=()
addressed_count=0
if [[ -f "$package/ошибки.json" ]]; then
    addressed=("$package/ошибки.json")
    addressed_count=$(jq -er 'arrays | length' "$package/ошибки.json")
fi
perl "$source_dir/эталоны-ucd-a64.pl" "$source_file"     "$scratch/rows.jsonl" "$scratch/intervals.jsonl" "$scratch/rows.bin" "$scratch/intervals.bin" \
    "$scratch/errors.bin" ${addressed[@]+"${addressed[@]}"}

node "$source_dir/выпустить-граф-json-a64.mjs" "$package/определение-свёртки.json" --поток-ucd > "$scratch/graph.c"
flags=(--target=aarch64-none-elf -mgeneral-regs-only -mstrict-align -ffreestanding -fno-builtin
    -fno-stack-protector -fpie -O2 -Wall -Wextra -Werror)
"$llvm_bin/clang" "${flags[@]}" -fno-jump-tables -I "$source_dir"     -c "$scratch/graph.c" -o "$scratch/graph.o"
node "$source_dir/выпустить-граф-json-a64.mjs" "$repo/fuma/packages/правила-unicode/свойства.json" \
    --свойства-ucd-гостя > "$scratch/properties.c"
"$llvm_bin/clang" "${flags[@]}" -fno-jump-tables -ffunction-sections -fdata-sections -I "$source_dir" \
    -c "$scratch/properties.c" -o "$scratch/properties.o"
"$llvm_bin/clang" "${flags[@]}" -ffunction-sections -fdata-sections     -c "$repo/fuma/packages/три-исполнителя/среда-гостя.c" -o "$scratch/bytes.o"

# Отдельный вход редактора должен линковаться без загрузчика журнала и MMIO.
editor_entry=fuma_editor_grapheme_bounds
"${linker[@]}" -m aarch64elf --gc-sections -T "$source_dir/размещение-интерпретатора-vz.ld" \
    -e "$editor_entry" "$scratch/properties.o" "$scratch/bytes.o" -o "$scratch/grapheme-edit.elf"
[[ -z $("$llvm_bin/llvm-nm" --undefined-only "$scratch/grapheme-edit.elf") ]]
editor_relocations=$("$llvm_bin/llvm-objdump" --reloc "$scratch/grapheme-edit.elf")
[[ "$editor_relocations" != *"RELOCATION RECORDS FOR"* ]]

cp "$scratch/journal.bin" "$scratch/changed.bin"
perl -e '
    open my $journal, "+<:raw", $ARGV[0] or die $!;
    read($journal, my $header, 16) == 16 or die "journal header";
    my ($magic, $count) = unpack("a8Q<", $header);
    die "journal magic" unless $magic eq "FUMJRN01";
    for (1 .. $count) {
        read($journal, my $record, 32) == 32 or die "journal record";
        my ($id, $release, $offset, $length) = unpack("Q<4", $record);
        next unless $id == 1 && $release == 0x110000 && $length == 2198209;
        seek($journal, $offset, 0) or die $!;
        read($journal, my $first_field, 6) == 6 or die "UnicodeData start";
        die "unexpected UnicodeData start" unless $first_field eq "0000;<";
        seek($journal, $offset + 5, 0) or die $!;
        print {$journal} "?" or die $!;
        close $journal or die $!;
        exit 0;
    }
    die "expected resource 1, release 0x110000";
' "$scratch/changed.bin"

for resource in 9 12; do
    suffix=gcb
    if [[ $resource == 12 ]]; then suffix=fce; fi
    perl -0777 -pe '
        BEGIN { $resource=shift @ARGV }
        my $journal = $_;
        my $count = unpack("Q<", substr($_,8,8));
        my @matches = grep { unpack("Q<", substr($journal,16+32*$_,8)) == $resource } 0..$count-1;
        die "expected resource $resource" unless @matches == 1;
        my $offset = unpack("Q<", substr($_,32+32*$matches[0],8));
        substr($_,$offset,1) = chr(ord(substr($_,$offset,1)) ^ 1);
    ' "$resource" "$scratch/journal.bin" > "$scratch/changed-$suffix.bin"
done
perl -0777 -pe '
    my $count = unpack("Q<", substr($_,8,8));
    my $journal = $_;
    my @matches = grep { unpack("Q<", substr($journal,16+32*$_,8)) == 1 } 0..$count-1;
    die "expected UnicodeData resource" unless @matches == 1;
    substr($_,16+32*$matches[0],8) = pack("Q<",0);
' "$scratch/journal.bin" > "$scratch/source-missing.bin"

# U+0300..U+036F, GCB Extend, Unicode 17.0.0.
perl -e 'print pack("V7",0x110000,3,0,1,0x0300,0x036f,9),"\0" x (4096-28)' > "$scratch/ucd-page.bin"
perl -0777 -pe 'substr($_, 24, 1) = chr(0)' "$scratch/ucd-page.bin" > "$scratch/ucd-page-corrupt.bin"
page_crc=$(perl -MCompress::Raw::Zlib=crc32 -0777 -ne 'print crc32($_)' "$scratch/ucd-page.bin")
# U+0300..U+036F, InCB Extend.
perl -e 'print pack("V7",0x110000,3,1,1,0x0300,0x036f,2),"\0" x (4096-28)' > "$scratch/ucd-page-incb.bin"
incb_crc=$(perl -MCompress::Raw::Zlib=crc32 -0777 -ne 'print crc32($_)' "$scratch/ucd-page-incb.bin")
cat "$scratch/ucd-page.bin" "$scratch/ucd-page-incb.bin" > "$scratch/disk-multi.bin"
perl -0777 -pe 'substr($_, 4096+24, 1) = chr(0)' "$scratch/disk-multi.bin" > "$scratch/disk-multi-corrupt.bin"
# Две пары, нужные для NFC A + U+030A + U+0301, в порядке ключей.
perl -ne '
    $crc{$1} = $2 if /^\s*\.quad (1|12), 1114112, [0-9]+, ([0-9]+)$/;
    END {
        die "missing composition sources" unless exists $crc{1} && exists $crc{12};
        my $page = pack("V*", 0x110000, 0, 4, 2, $crc{1}, $crc{12}, 1, 65, 778, 197, 197, 769, 506);
        print $page, "\0" x (4096-length($page));
    }
' "$scratch/queries.inc" > "$scratch/composition-page.bin"
composition_crc=$(perl -MCompress::Raw::Zlib=crc32 -0777 -ne 'print crc32($_)' "$scratch/composition-page.bin")
perl -ne '
    if (/^\s*\.quad 1, 1114112, [0-9]+, ([0-9]+)$/) {
        my $page = pack("V*", 0x110000, 1, 5, 3, $1, 0x01fa, 1, 65, 0, 0, 778, 230, 0, 769, 230, 0);
        print $page, "\0" x (4096-length($page));
        $found = 1;
    }
    END { die "missing expansion source" unless $found }
' "$scratch/queries.inc" > "$scratch/expansion-page.bin"
expansion_crc=$(perl -MCompress::Raw::Zlib=crc32 -0777 -ne 'print crc32($_)' "$scratch/expansion-page.bin")
ucd="$repo/Источники/URL/https/www.unicode.org/Public/17.0.0/ucd"
property_inputs=("$ucd/auxiliary/GraphemeBreakProperty.txt/response.body.txt"
    "$ucd/DerivedCoreProperties.txt/response.body.txt" "$ucd/emoji/emoji-data.txt/response.body.txt")
property_crc=()
for kind in 0 1 2; do
    perl -ne '
        BEGIN { $kind = shift @ARGV }
        if (/^\s*([0-9A-F]+)(?:\.\.([0-9A-F]+))?\s*;\s*(\w+)/) {
            my ($first,$last,$property) = (hex($1),hex($2 // $1),$3);
            die "nonempty request property block" if $first <= 511 && $last >= 256 &&
                ($kind == 0 || ($kind == 1 && $property eq "InCB") || ($kind == 2 && $property eq "Extended_Pictographic"));
        }
        END { print pack("V4", 0x110000, 1, $kind, 0), "\0" x (4096-16) }
    ' "$kind" "${property_inputs[$kind]}" > "$scratch/request-property-$kind.bin"
    property_crc+=("$(perl -MCompress::Raw::Zlib=crc32 -0777 -ne 'print crc32($_)' "$scratch/request-property-$kind.bin")")
done
request_property_flags=("-DFUMA_UCD_REQUEST_GCB_CRC=${property_crc[0]}"
    "-DFUMA_UCD_REQUEST_INCB_CRC=${property_crc[1]}" "-DFUMA_UCD_REQUEST_EMOJI_CRC=${property_crc[2]}")
for variant in journal changed changed-gcb changed-fce disk disk-corrupt disk-write disk-measure disk-multi disk-multi-corrupt disk-composition-write disk-composition-replay disk-composition-rebuild disk-expansion-rebuild disk-property-damaged disk-property-evicted disk-source-missing disk-source-corrupt; do
    stem="$scratch/$variant"
    journal="$stem.bin"
    disk_flags=()
    if [[ $variant == disk* ]]; then
        journal="$scratch/journal.bin"
        hits=0
        if [[ $variant == disk || $variant == disk-measure || $variant == disk-multi-corrupt ||
              $variant == disk-composition-replay || $variant == disk-composition-rebuild ||
              $variant == disk-expansion-rebuild || $variant == disk-property-* ]]; then hits=2; fi
        if [[ $variant == disk-multi ]]; then hits=4; fi
        disk_flags=(-DFUMA_A64_UCD_DISK "-DFUMA_UCD_DISK_CRC=$page_crc" "-DFUMA_UCD_DISK_HITS=$hits")
        if [[ $variant == disk-composition-write ]]; then
            disk_flags+=(-DFUMA_A64_UCD_DISK_WRITE -DFUMA_UCD_DISK_REQUESTS=5
                -DFUMA_UCD_NORMALIZATION_MODE=53 -DFUMA_UCD_REQUEST_IO=15 "-DFUMA_UCD_COMPOSITION_CRC=$composition_crc"
                "-DFUMA_UCD_EXPANSION_CRC=$expansion_crc" "${request_property_flags[@]}")
        elif [[ $variant == disk-composition-replay ]]; then
            disk_flags+=(-DFUMA_UCD_DISK_REQUESTS=1 -DFUMA_UCD_NORMALIZATION_MODE=10 -DFUMA_UCD_REQUEST_IO=5
                "-DFUMA_UCD_COMPOSITION_CRC=$composition_crc" "-DFUMA_UCD_EXPANSION_CRC=$expansion_crc"
                "${request_property_flags[@]}")
        elif [[ $variant == disk-composition-rebuild ]]; then
            disk_flags+=(-DFUMA_A64_UCD_DISK_WRITE -DFUMA_UCD_DISK_REQUESTS=3
                -DFUMA_UCD_NORMALIZATION_MODE=9 -DFUMA_UCD_REQUEST_IO=7 "-DFUMA_UCD_COMPOSITION_CRC=$composition_crc"
                "-DFUMA_UCD_EXPANSION_CRC=$expansion_crc" "${request_property_flags[@]}")
        elif [[ $variant == disk-expansion-rebuild ]]; then
            disk_flags+=(-DFUMA_A64_UCD_DISK_WRITE -DFUMA_UCD_DISK_REQUESTS=3
                -DFUMA_UCD_NORMALIZATION_MODE=6 -DFUMA_UCD_REQUEST_IO=7 "-DFUMA_UCD_COMPOSITION_CRC=$composition_crc"
                "-DFUMA_UCD_EXPANSION_CRC=$expansion_crc" "${request_property_flags[@]}")
        elif [[ $variant == disk-property-* ]]; then
            mode=26
            requests=7
            if [[ $variant == disk-property-evicted ]]; then mode=58; requests=11; fi
            disk_flags+=(-DFUMA_A64_UCD_DISK_WRITE -DFUMA_UCD_DISK_REQUESTS=3
                "-DFUMA_UCD_NORMALIZATION_MODE=$mode" "-DFUMA_UCD_REQUEST_IO=$requests"
                "-DFUMA_UCD_COMPOSITION_CRC=$composition_crc"
                "-DFUMA_UCD_EXPANSION_CRC=$expansion_crc" "${request_property_flags[@]}")
        elif [[ $variant == disk-source-* ]]; then
            journal="$scratch/changed.bin"
            if [[ $variant == disk-source-missing ]]; then journal="$scratch/source-missing.bin"; fi
            disk_flags+=(-DFUMA_A64_UCD_DISK_WRITE -DFUMA_UCD_DISK_REQUESTS=3
                -DFUMA_UCD_NORMALIZATION_MODE=10 "-DFUMA_UCD_COMPOSITION_CRC=$composition_crc"
                "-DFUMA_UCD_EXPANSION_CRC=$expansion_crc")
        elif [[ $variant == disk-write ]]; then
            disk_flags+=(-DFUMA_A64_UCD_DISK_WRITE -DFUMA_UCD_DISK_REQUESTS=5)
        elif [[ $variant == disk-measure ]]; then
            disk_flags+=(-DFUMA_A64_UCD_DISK_WRITE -DFUMA_UCD_DISK_REQUESTS=3)
        elif [[ $variant == disk-multi* ]]; then
            disk_flags+=("-DFUMA_UCD_DISK_SECOND_CRC=$incb_crc" -DFUMA_UCD_DISK_REQUESTS=2)
        else
            disk_flags+=(-DFUMA_UCD_DISK_REQUESTS=1)
        fi
    fi
    "$llvm_bin/clang" --target=aarch64-none-elf -I "$source_dir" -DFUMA_A64_UCD_JOURNAL ${disk_flags[@]+"${disk_flags[@]}"} \
        "-DFUMA_INITIAL_JOURNAL=\"$journal\"" "-DFUMA_INITIAL_QUERIES=\"$scratch/queries.inc\""         "-DFUMA_UCD_ROWS=\"$scratch/rows.bin\"" "-DFUMA_UCD_INTERVALS=\"$scratch/intervals.bin\""         "-DFUMA_UCD_ERRORS=\"$scratch/errors.bin\"" \
        -c "$source_dir/загрузка-графа-json-a64.S" -o "$stem.o"
    "${linker[@]}" -m aarch64elf --gc-sections -T "$source_dir/размещение-интерпретатора-vz.ld" \
        "$stem.o" "$scratch/graph.o" "$scratch/properties.o" "$scratch/bytes.o" -o "$stem.elf"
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
for variant in changed changed-gcb changed-fce; do
    status=0
    bounded "$output/vz" --проверить-arm64 "$scratch/$variant.Image" \
        > "$scratch/$variant.stdout" 2> "$scratch/$variant.stderr" || status=$?
    [[ "$status" == 4 && ! -s "$scratch/$variant.stdout" ]]
    printf 'FUMA:VZ:TIMEOUT\n' | cmp - "$scratch/$variant.stderr"
done
bounded "$output/vz" --проверить-arm64 "$scratch/disk.Image" "$scratch/ucd-page.bin" > "$scratch/disk.stdout"
bounded "$output/vz" --проверить-arm64 "$scratch/disk-corrupt.Image" "$scratch/ucd-page-corrupt.bin" > "$scratch/disk-corrupt.stdout"
for variant in disk disk-corrupt; do
    printf 'FUMA:VZ:PSCI:OFF\n' | cmp - "$scratch/$variant.stdout"
done
for variant in disk-multi disk-multi-corrupt; do
    bounded "$output/vz" --проверить-arm64 "$scratch/$variant.Image" "$scratch/$variant.bin" > "$scratch/$variant.stdout"
    printf 'FUMA:VZ:PSCI:OFF\n' | cmp - "$scratch/$variant.stdout"
done
printf 'Apple VM: два адресных чтения GCB и InCB; повреждение InCB сохранило попадания GCB\n'
compare_normalization_disk() {
    local disk=$1
    dd if="$disk" bs=512 count=8 2>/dev/null | cmp "$scratch/ucd-page.bin" -
    dd if="$disk" bs=512 skip=16 count=8 2>/dev/null | cmp "$scratch/composition-page.bin" -
    dd if="$disk" bs=512 skip=24 count=8 2>/dev/null | cmp "$scratch/expansion-page.bin" -
    for kind in 0 1 2; do
        dd if="$disk" bs=512 skip=$((32 + 8 * kind)) count=8 2>/dev/null | cmp "$scratch/request-property-$kind.bin" -
    done
}
dd if=/dev/zero of="$scratch/composition-written.bin" bs=512 count=56 2>/dev/null
bounded "$output/vz" --проверить-arm64 "$scratch/disk-composition-write.Image" \
    "$scratch/composition-written.bin" --запись > "$scratch/composition-write.stdout"
printf 'FUMA:VZ:PSCI:OFF\n' | cmp - "$scratch/composition-write.stdout"
compare_normalization_disk "$scratch/composition-written.bin"
bounded "$output/vz" --проверить-arm64 "$scratch/disk-composition-replay.Image" \
    "$scratch/composition-written.bin" > "$scratch/composition-replay.stdout"
printf 'FUMA:VZ:PSCI:OFF\n' | cmp - "$scratch/composition-replay.stdout"
compare_normalization_disk "$scratch/composition-written.bin"
for page in composition expansion; do
    sector=16
    if [[ $page == expansion ]]; then sector=24; fi
    perl -0777 -pe 'BEGIN { $sector=shift @ARGV } substr($_, $sector*512+36, 1) ^= "\x01"' \
        "$sector" "$scratch/composition-written.bin" > "$scratch/$page-damaged.bin"
    perl -0777 -pe 'BEGIN { $sector=shift @ARGV } substr($_, $sector*512, 4096) = "\0" x 4096' \
        "$sector" "$scratch/composition-written.bin" > "$scratch/$page-evicted.bin"
    for variant in damaged evicted; do
        bounded "$output/vz" --проверить-arm64 "$scratch/disk-$page-rebuild.Image" \
            "$scratch/$page-$variant.bin" --запись > "$scratch/$page-$variant.stdout"
        printf 'FUMA:VZ:PSCI:OFF\n' | cmp - "$scratch/$page-$variant.stdout"
        compare_normalization_disk "$scratch/$page-$variant.bin"
    done
done
perl -0777 -pe 'substr($_, 32*512+12, 1) ^= "\x01"' "$scratch/composition-written.bin" > "$scratch/property-damaged.bin"
perl -0777 -pe 'substr($_, 32*512, 3*4096) = "\0" x (3*4096)' "$scratch/composition-written.bin" > "$scratch/property-evicted.bin"
for variant in damaged evicted; do
    bounded "$output/vz" --проверить-arm64 "$scratch/disk-property-$variant.Image" \
        "$scratch/property-$variant.bin" --запись > "$scratch/property-$variant.stdout"
    printf 'FUMA:VZ:PSCI:OFF\n' | cmp - "$scratch/property-$variant.stdout"
    compare_normalization_disk "$scratch/property-$variant.bin"
done
printf 'Apple VM: пары NFC, раскрытие и CCC прочитаны после перезапуска и восстановлены побайтно после независимых подмен и вытеснений\n'
for variant in missing corrupt; do
    disk="$scratch/source-$variant-disk.bin"
    cp "$scratch/composition-written.bin" "$disk"
    status=0
    bounded "$output/vz" --проверить-arm64 "$scratch/disk-source-$variant.Image" "$disk" --запись \
        > "$scratch/source-$variant.stdout" 2> "$scratch/source-$variant.stderr" || status=$?
    [[ "$status" == 4 && ! -s "$scratch/source-$variant.stdout" ]]
    printf 'FUMA:VZ:TIMEOUT\n' | cmp - "$scratch/source-$variant.stderr"
    cmp "$scratch/composition-written.bin" "$disk"
done
printf 'Apple VM: отсутствие или подмена UnicodeData отклонены, при записи на диск не изменился ни один байт\n'
# Первый гость каждой пары начинает с пустой копии, второй получает её результат.
for repetition in 1 2 3 4 5; do
    sample="$scratch/замер-$repetition"
    mkdir "$sample"
    dd if=/dev/zero of="$sample/ucd-page-written.bin" bs=512 count=9 2>/dev/null
    bounded "$output/vz" --проверить-arm64 "$scratch/disk-write.Image" "$sample/ucd-page-written.bin" --запись > "$sample/disk-write.stdout"
    printf 'FUMA:VZ:PSCI:OFF\n' | cmp - "$sample/disk-write.stdout"
    dd if="$sample/ucd-page-written.bin" bs=512 count=8 2>/dev/null | cmp "$scratch/ucd-page.bin" -
    bounded "$output/vz" --проверить-arm64 "$scratch/disk.Image" "$sample/ucd-page-written.bin" > "$sample/disk-replay.stdout"
    printf 'FUMA:VZ:PSCI:OFF\n' | cmp - "$sample/disk-replay.stdout"
    dd if="$sample/ucd-page-written.bin" bs=512 count=8 2>/dev/null | cmp "$scratch/ucd-page.bin" -
    cp "$sample/ucd-page-written.bin" "$sample/ucd-page-measured.bin"
    bounded "$output/vz" --проверить-arm64 "$scratch/disk-measure.Image" "$sample/ucd-page-measured.bin" --запись > "$sample/disk-measure.stdout"
    printf 'FUMA:VZ:PSCI:OFF\n' | cmp - "$sample/disk-measure.stdout"
    dd if="$sample/ucd-page-measured.bin" bs=512 count=8 2>/dev/null | cmp "$scratch/ucd-page.bin" -
    for scenario in written measured; do
        dd if="$sample/ucd-page-$scenario.bin" bs=512 skip=8 count=1 2>/dev/null |
        perl -0777 -ne '
            die "UCD receipt size or magic" unless length($_)==512 && substr($_,0,8) eq "FUCUDM01";
            my ($frequency,@values)=unpack("Q<31",substr($_,8));
            die "invalid timer" unless $frequency > 0;
            print "режим\tфаза\tнс\tбайты-источников\tблоки\tновые-кадры\tкадры-из-кэша\n";
            my $ready = $ARGV[0] eq "measured";
            @ARGV = ();
            for my $mode ("записи","страницы") {
                for my $phase (0..2) {
                    my ($ticks,$bytes,$blocks,$frames,$hits)=splice(@values,0,5);
                    die "invalid UCD measurement" unless $ticks > 0 &&
                        ($phase==1 ? !$bytes && !$blocks && !$frames && !$hits :
                        $bytes>0 && $blocks==2 && ($mode eq "записи" ? !$frames && !$hits :
                        $frames==6-$ready && $hits==$ready));
                    printf "%s\t%d\t%.0f\t%d\t%d\t%d\t%d\n",
                        $mode,$phase,$ticks*1e9/$frequency,$bytes,$blocks,$frames,$hits;
                }
            }
        ' -- - "$scenario" > "$sample/фазы-ucd-$scenario.tsv"
    done
done
perl -e '
    my %samples;
    for my $path (@ARGV) {
        my ($scenario) = $path =~ /-(written|measured)\.tsv$/;
        die "unknown scenario" unless defined $scenario;
        open my $input, "<", $path or die $!;
        scalar <$input>;
        while (<$input>) {
            chomp;
            my ($mode,$phase,$ns) = split /\t/;
            push @{$samples{"$scenario\t$mode\t$phase"}}, $ns;
        }
    }
    print "сценарий\tрежим\tфаза\tзамеров\tмин-нс\tмедиана-нс\tмакс-нс\n";
    for my $key (sort keys %samples) {
        my @sorted = sort {$a <=> $b} @{$samples{$key}};
        die "incomplete sample series" unless @sorted == 5;
        print join("\t", $key, scalar @sorted, $sorted[0], $sorted[2], $sorted[4]), "\n";
    }
    die "missing phase" unless keys(%samples)==12;
' "$scratch"/замер-*/фазы-ucd-*.tsv | tee "$scratch/фазы-ucd-сводка.tsv"
printf 'Apple VM: гость записал и подтвердил FLUSH кадра GCB, новый гость использовал дисковую копию\n'
printf 'Apple VM: кадр GCB прочитан с диска и использован дважды, повреждённый кадр пересчитан\n'
printf 'Apple VM: графемы UCD: холодный запрос, попадание и сброс кэша, ZWJ и индийская конъюнкта совпали\n'
printf 'Apple VM: NFC/NFD из UnicodeData и исключений FCE, подмена FCE отклонена\n'
printf 'Apple VM: ресурс UCD, 40575 записей, 40555 интервалов, 20 пар через границы порций, 7+%s адресных отказов; подмена байта отклонена — %s\n' "$addressed_count" "$scratch"
