# Общая страница и начальный каталог берутся из штатного стенда VirtIO.
# Эталон результата вычисляется интерпретатором FUMA до запуска гостя.
page_recipes=${FUMA_PAGE_PROFILE:-"$source_dir/рецепты-страницы.json"}
page_graph_sha=$(shasum -a 256 < "$graph" | cut -d' ' -f1)
jq -e --arg graph "${graph#"$repo/"}" --arg sha "$page_graph_sha" '
    ."схема" == "fum.эталон-восстановления-страницы.1"
    and ."виртуальнаяСтраница" == "0x0000123456789000" and ."размерСтраницы" == 4096
    and (."рецепты" | length == 2 and all(."граф" == $graph and ."графSHA256" == $sha))
' "$page_recipes" >/dev/null
jq -er '."рецепты"[] | [."адресРезультата", ."вход", ."смещение", ."начало", ."страницаSHA256"] | @tsv' "$page_recipes" > "$temp/рецепты"
history_recipes=()
while IFS=$'\t' read -r address input bias start sha; do
    history_recipes+=("$address" "$input" "$bias" "$start" "$sha")
    for ((sector=0; sector<8; ++sector)); do
        printf '[%s,%s,%s]' "$input" "$bias" "$((start+sector))" |
            "$probe" исполнить --определение "$graph" --вход текст |
            jq -er '."результат"."значение" | tostring | select(test("^-?[0-9]+$"))'
    done
done < "$temp/рецепты" > "$temp/результаты"
history_values=()
while IFS= read -r value; do history_values+=("$value"); done < "$temp/результаты"
[[ ${#history_values[@]} == 16 ]]
/usr/bin/perl -MDigest::SHA=sha256_hex -MCompress::Raw::Zlib=crc32 -e '
    my ($dir, $first_address, $first_input, $first_bias, $first_start, $first_sha,
        $second_address, $second_input, $second_bias, $second_start, $second_sha, @values) = @ARGV;
    sub save {
        my ($name, $bytes) = @_;
        open(my $file, ">:raw", "$dir/$name") or die $!;
        print {$file} $bytes or die $!;
        close($file) or die $!;
    }
    sub append_result {
        my ($history, $bias, $start, $input, @answers) = @_;
        my $base = length($history);
        my $result = $base + 24;
        my $page = join("", map { pack("q<", $answers[$_]) . chr(0x20+$_) x 504 } 0..7);
        return ($history . pack("Q<3", $bias, $start, $input) . $page .
                "FUMRES01" . pack("Q<4", 0x123456789000, $base, $base+16, $result),
                $result + 4096);
    }
    my ($early, $first) = append_result("",$first_bias,$first_start,$first_input,@values[0..7]);
    my ($history, $second) = append_result($early,$second_bias,$second_start,$second_input,@values[8..15]);
    die "result address" unless $first == $first_address && $second == $second_address;
    die "page SHA-256" unless sha256_hex(substr($early,$first-4096,4096)) eq $first_sha
        && sha256_hex(substr($history,$second-4096,4096)) eq $second_sha;
    save("early", $early);
    save("history", $history);
    my $bad = $history;
    substr($bad,$first+24,8) = pack("Q<",$first+56);
    save("forward", $bad);
    $bad = $history;
    substr($bad,24+160,1) = chr(ord(substr($bad,24+160,1)) ^ 1);
    save("mismatch", $bad);
    save("first",pack("Q<",$first));
    save("second",pack("Q<",$second));

    sub view {
        my ($source, $bytes, @ranges) = @_;
        my $expected = join("", map { substr($bytes,$_->[0],$_->[1]) } @ranges);
        die "view size" unless length($expected)==4096;
        return "FUMVIE01" . pack("Q< V2",0x123456789000,scalar(@ranges),crc32($expected)) .
            join("",map { pack("Q<3",$source,@$_) } @ranges);
    }
    my $page = substr($early,24,4096);
    my $view_a = view($first,$page,[512,1536],[0,512],[2048,2048]);
    my $view_b = view($first,$page,[2048,2048],[512,1536],[0,512]);
    die "view records" unless length($view_a)==96 && length($view_b)==96;
    my $views = $early . $view_a . $view_b;
    my $address_a = length($early);
    my $address_b = $address_a + length($view_a);
    my ($views_late) = append_result($views,5,6,3,@values[8..15]);
    save("views",$views);
    save("views-after-append",$views_late);
    save("view-a",pack("Q<",$address_a));
    save("view-b",pack("Q<",$address_b));
    $bad = $views;
    substr($bad,$address_a+40,8) = pack("Q<",4097);
    save("view-range",$bad);
    $bad = $views;
    substr($bad,$address_a+24,8) = pack("Q<",$address_b);
    save("view-forward",$bad);
    $bad = $views;
    substr($bad,$address_a+20,1) = chr(ord(substr($bad,$address_a+20,1)) ^ 1);
    save("view-checksum",$bad);
' -- "$temp" "${history_recipes[@]}" "${history_values[@]}"
cmp "$temp/early" <(head -c "$(wc -c < "$temp/early" | tr -d '[:space:]')" "$temp/history")
pack_page_history() {
    /usr/bin/perl -MCompress::Raw::Zlib=crc32 -e '
        my ($source,$target,$mode)=@ARGV;
        open(my $history,"<:raw",$source) or die $!;
        local $/;
        my $data=<$history>;
        my $length=length($data);
        die "history size" if $length>12288;
        my $raw=$data . "\0" x (12288-$length);
        my @crc=map { crc32(substr($raw,4096*$_,4096)) } 0..2;
        my $encoded="";
        while ($data =~ /((.)\2{0,254})/gs) { $encoded .= pack("CC",length($1),ord($2)); }
        die "archive size" unless length($encoded)>0 && length($encoded)<=4096;
        my $expanded="";
        while ($encoded =~ /(.)(.)/gs) { $expanded .= $2 x ord($1); }
        die "archive bytes" unless $expanded eq substr($raw,0,$length);
        my $packed_length=length($encoded);
        substr($encoded,0,1)="\0" if $mode eq "bad-stream";
        substr($encoded,1,1)=chr(ord(substr($encoded,1,1))^1) if $mode eq "bad-bytes";
        $encoded .= "\0" x (4096-$packed_length);
        my $record = ($mode eq "raw" ? "FUMHIS01" : "FUMHIS02") . pack("Q< V3",$length,@crc) .
            "\0" x 4 . pack("Q< V",$packed_length,crc32($encoded)) . "\0"x464;
        die "header size" unless length($record)==508;
        open(my $disk,"+<:raw",$target) or die $!;
        seek($disk,56*512,0) or die $!;
        print {$disk} ($mode eq "raw" ? $raw : $encoded . ("\0"x8192)) or die $!;
        seek($disk,82*512,0) or die $!;
        print {$disk} $record,pack("V",crc32($record)) or die $!;
        close($disk) or die $!;
        printf "История: %u байт; архив: %u байт\n",$length,$packed_length if $mode eq "archive";
    ' -- "$1" "$2" "$3"
}
if [[ $1 == --vz-архив-истории ]]; then
    source "$source_dir/проверить-архив-истории.sh.inc"
    return
fi
if [[ $1 == --vz-подкачка-или-пересчёт ]]; then
    source "$source_dir/проверить-кэш-страницы.sh.inc"
    return
fi
if [[ $1 == --vz-учёт-кадров ]]; then
    source "$source_dir/проверить-время-жизни-кадра.sh.inc"
    return
fi
disk_history=0
history_flags=()
if [[ $1 == --vz-история-страницы-на-диске || $1 == --vz-возврат-к-адресу || $1 == --vz-расход-адресов ]]; then
    disk_history=1
fi
if [[ $1 == --vz-возврат-к-адресу ]]; then history_flags=(-DFUMA_PAGE_REUSE); fi
if [[ $1 == --vz-расход-адресов ]]; then history_flags=(-DFUMA_PAGE_ADDRESS_TIMING); fi
if [[ $disk_history == 1 ]]; then
    assemble vz-history-disk "${page_args[@]}" -DFUMA_VZ_PAGE_PAGING -DFUMA_TEST_LAZY_PAGE \
        "-DFUMA_PAGE_FRAMES=$frames" "$bank_code" -DFUMA_PAGE_HISTORY -DFUMA_PAGE_HISTORY_DISK "${history_flags[@]+"${history_flags[@]}"}"
    [[ $(wc -c < "$output/vz-history-disk.Image") -le 65536 ]]
else
    for history in early history forward mismatch; do
        assemble "vz-history-$history" "${page_args[@]}" -DFUMA_VZ_PAGE_PAGING -DFUMA_TEST_LAZY_PAGE \
            "-DFUMA_PAGE_FRAMES=$frames" "$bank_code" "-DFUMA_PAGE_HISTORY=\"$temp/$history\""
        [[ $(wc -c < "$output/vz-history-$history.Image") -le 65536 ]]
    done
fi
history_checks=(early:first history:first history:second history:first early:second forward:first mismatch:first)
if [[ $1 == --vz-история-страницы-на-диске ]]; then
    history_checks+=(bad-crc:first bad-publication:first no-publication:first
        views:view-a views:view-b views-after-append:view-a views-after-append:view-b
        view-range:view-a view-forward:view-a view-checksum:view-a)
    cmp "$temp/views" <(head -c "$(wc -c < "$temp/views" | tr -d '[:space:]')" "$temp/views-after-append")
fi
if [[ $1 == --vz-возврат-к-адресу ]]; then
    history_checks=(history:first reuse-missing:first exhaust:first)
fi
if [[ $1 == --vz-расход-адресов ]]; then history_checks=(history:first); fi
for check in "${history_checks[@]}"; do
    history=${check%:*}
    address=${check#*:}
    cp "$temp/seed" "$disk"
    /usr/bin/perl -e 'print pack("V4 Q<", 0,1,1,0,0x123456789000), "\0"x488' > "$temp/command"
    dd if="$temp/$address" of="$temp/command" bs=1 seek=32 conv=notrunc 2>/dev/null
    if [[ $1 == --vz-возврат-к-адресу ]]; then
        dd if="$temp/second" of="$temp/command" bs=1 seek=48 conv=notrunc 2>/dev/null
        dd if="$temp/first" of="$temp/command" bs=1 seek=56 conv=notrunc 2>/dev/null
        if [[ $history == exhaust ]]; then
            printf '\001' | dd of="$temp/command" bs=1 seek=40 conv=notrunc 2>/dev/null
        fi
    fi
    page_image="vz-history-$history"
    if [[ $disk_history == 1 ]]; then
        page_image=vz-history-disk
        source_history="$temp/$history"
        case "$history" in
            bad-crc|bad-publication|no-publication|exhaust) source_history="$temp/history" ;;
            reuse-missing) source_history="$temp/early" ;;
        esac
        /usr/bin/perl -MCompress::Raw::Zlib=crc32 -e '
            open(my $file, "<:raw", $ARGV[0]) or die $!;
            local $/;
            my $data = <$file>;
            my $length = length($data);
            die "history size" if $length > 12288;
            $data .= "\0" x (12288 - $length);
            my @crc = map { crc32(substr($data,4096*$_,4096)) } 0..2;
            $crc[0] ^= 1 if $ARGV[1] eq "bad-crc";
            open(my $content, ">:raw", $ARGV[2]) or die $!;
            print {$content} $data or die $!;
            close($content) or die $!;
            my $record = "FUMHIS01" . pack("Q< V3", $length, @crc) . "\0" x 480;
            my $checksum = crc32($record);
            $checksum ^= 1 if $ARGV[1] eq "bad-publication";
            if ($ARGV[1] eq "no-publication") { print "\0" x 512; }
            else { print $record, pack("V", $checksum); }
        ' -- "$source_history" "$history" "$temp/disk-history" > "$temp/history-header"
        dd if="$temp/history-header" of="$disk" bs=512 seek=82 conv=notrunc 2>/dev/null
        truncate -s $((112 * 512)) "$disk"

        dd if="$temp/disk-history" of="$disk" bs=512 seek=56 conv=notrunc 2>/dev/null
    fi
    dd if="$temp/command" of="$disk" bs=512 count=1 conv=notrunc 2>/dev/null
    dd if=/dev/zero of="$disk" bs=512 count=8 seek=8 conv=notrunc 2>/dev/null
    cp "$disk" "$expected"
    status=0
    guest_pages > "$temp/history.stdout" 2> "$temp/history.stderr" || status=$?
    case "$check" in
        early:first|history:*|views:*|views-after-append:*) [[ $status == 0 && ! -s "$temp/history.stderr" ]]
            cmp <(printf 'FUMA:VZ:PSCI:OFF\n') "$temp/history.stdout" ;;
        *) [[ $status == 4 && ! -s "$temp/history.stdout" ]]
            cmp <(printf 'FUMA:VZ:TIMEOUT\n') "$temp/history.stderr" ;;
    esac
    if [[ $history != mismatch || $1 != --vz-история-страницы-на-диске ]]; then
        cmp "$disk" "$expected"
        if [[ $history == exhaust ]]; then
            printf '\000' | dd of="$disk" bs=1 seek=40 conv=notrunc 2>/dev/null
            cp "$disk" "$expected"
            guest_pages | cmp <(printf 'FUMA:VZ:PSCI:OFF\n') -
            cmp "$disk" "$expected"
        fi
        continue
    fi

    /usr/bin/perl -MCompress::Raw::Zlib=crc32 -e '
        sub load { open(my $f, "<:raw", shift) or die $!; local $/; return <$f>; }
        my ($good,$bad,$address) = map { load($_) } @ARGV;
        my $offset = 160;
        my $actual = substr($good,24,4096);
        my $expected = substr($bad,24,4096);
        my $receipt = "FUMMIS01" . $address . pack("Q<4 V2", 0x123456789000, $offset,
                       ord(substr($actual,$offset,1)),ord(substr($expected,$offset,1)),
                       crc32($actual),crc32($expected)) . "\0" x 452;
        print $receipt, pack("V", crc32($receipt));
    ' -- "$temp/history" "$temp/mismatch" "$temp/$address" > "$temp/mismatch-receipt"
    dd if="$temp/mismatch-receipt" of="$expected" bs=512 seek=80 conv=notrunc 2>/dev/null
    cmp "$disk" "$expected"
    status=0
    guest_pages > "$temp/history.stdout" 2> "$temp/history.stderr" || status=$?
    [[ $status == 4 && ! -s "$temp/history.stdout" ]]
    cmp <(printf 'FUMA:VZ:TIMEOUT
') "$temp/history.stderr"
    dd if="$temp/mismatch-receipt" of="$expected" bs=512 seek=81 conv=notrunc 2>/dev/null
    cmp "$disk" "$expected"

    # Полный журнал и неполная запись с нулевой сигнатурой.
    for control in full torn; do
        if [[ $control == torn ]]; then
            dd if=/dev/zero of="$disk" bs=512 seek=80 count=2 conv=notrunc 2>/dev/null
            printf '\001' | dd of="$disk" bs=1 seek=$((80 * 512 + 77)) conv=notrunc 2>/dev/null
            cp "$disk" "$expected"
        fi
        status=0
        guest_pages > "$temp/history.stdout" 2> "$temp/history.stderr" || status=$?
        [[ $status == 4 && ! -s "$temp/history.stdout" ]]
        cmp <(printf 'FUMA:VZ:TIMEOUT
') "$temp/history.stderr"
        cmp "$disk" "$expected"
    done
    printf 'Apple VM: две квитанции дописаны; полный журнал и неполная запись сохранены побайтно
'
done
if [[ $1 == --vz-возврат-к-адресу ]]; then
    printf 'Apple VM: ранний → поздний → ранний результат в одном кадре; отсутствующий адрес отклонён; переполнение истории сохранило прежние записи\n'
    return
fi
if [[ $1 != --vz-расход-адресов ]]; then
    printf 'Apple VM: четыре исторических повтора по адресу записи; отсутствие, ссылка вперёд и расхождение отклонены\n'
fi
if [[ $1 == --vz-история-страницы-на-диске ]]; then
    printf 'Apple VM: один образ прочитал историю через VirtIO Block; подмена CRC истории или публикации и отсутствие публикации отклонены\n'
    printf 'Apple VM: два представления по 96 байт читают одну страницу до и после дописывания; неверные диапазон, источник и CRC отклонены\n'
fi

if [[ $disk_history == 1 ]]; then
    # Независимый эталон двух публикаций из результатов интерпретатора.
    for history in early history; do
        /usr/bin/perl -MCompress::Raw::Zlib=crc32 -e '
            open(my $input, "<:raw", $ARGV[0]) or die $!;
            local $/;
            my $data = <$input>;
            my $length = length($data);
            die "history size" if $length > 12288;
            $data .= "\0" x (12288 - $length);
            my @crc = map { crc32(substr($data,4096*$_,4096)) } 0..2;
            open(my $content, ">:raw", $ARGV[1]) or die $!;
            print {$content} $data or die $!;
            close($content) or die $!;
            my $record = "FUMHIS01" . pack("Q< V3", $length, @crc) . "\0" x 480;
            print $record, pack("V", crc32($record));
        ' -- "$temp/$history" "$temp/$history-bank" > "$temp/$history-publication"
    done
    cp "$temp/seed" "$disk"
    truncate -s $((112 * 512)) "$disk"
    dd if="$temp/early-bank" of="$disk" bs=512 seek=56 conv=notrunc 2>/dev/null
    dd if="$temp/early-publication" of="$disk" bs=512 seek=82 conv=notrunc 2>/dev/null
    page_image=vz-history-disk
    history_command() {
        /usr/bin/perl -e '
            open(my $address, "<:raw", $ARGV[0]) or die $!;
            read($address,my $record,8)==8 or die "address";
            print pack("V4 Q<2",0,1,1,0,0x123456789000,0), $record,
                pack("Q<6",$ARGV[1],3,5,6,0,$ARGV[2]), "\0"x424;
        ' -- "$temp/$1" "$2" "${3:-0}" > "$temp/command"
        dd if="$temp/command" of="$disk" bs=512 count=1 conv=notrunc 2>/dev/null
    }
    run_history_publication() {
        local status=0
        guest_pages > "$temp/history.stdout" 2> "$temp/history.stderr" || status=$?
        if [[ $1 == 0 ]]; then
            [[ $status == 0 && ! -s "$temp/history.stderr" ]]
            cmp <(printf 'FUMA:VZ:PSCI:OFF\n') "$temp/history.stdout"
        else
            [[ $status == 4 && ! -s "$temp/history.stdout" ]]
            cmp <(printf 'FUMA:VZ:TIMEOUT\n') "$temp/history.stderr"
        fi
    }
    check_published_history() {
        history_command "$1" "$2"
        cp "$disk" "$expected"
        run_history_publication "$3"
        cmp "$disk" "$expected"
    }
    if [[ $1 == --vz-расход-адресов ]]; then
        source "$source_dir/проверить-расход-адресов.sh.inc"
        return
    fi
    history_command first 2
    cp "$disk" "$expected"
    dd if="$temp/history-bank" of="$expected" bs=512 seek=88 conv=notrunc 2>/dev/null
    run_history_publication 0
    cmp "$disk" "$expected"
    check_published_history first 0 0
    check_published_history second 0 4

    history_command first 1
    cp "$disk" "$expected"
    dd if="$temp/history-publication" of="$expected" bs=512 seek=83 conv=notrunc 2>/dev/null
    run_history_publication 0
    cmp "$disk" "$expected"
    check_published_history first 0 0
    check_published_history second 0 0
    check_published_history first 1 4

    cp "$disk" "$temp/published-before-damage"
    # Публикация цела, повреждены данные новой истории.
    printf '\377' | dd of="$disk" bs=1 seek=$((88*512)) conv=notrunc 2>/dev/null
    check_published_history first 0 0
    check_published_history second 0 4
    printf '\377' | dd of="$disk" bs=1 seek=$((56*512)) conv=notrunc 2>/dev/null
    check_published_history first 0 4
    cp "$temp/published-before-damage" "$disk"

    # Повреждение записи публикации возвращает видимость прежней истории.
    printf '\000' | dd of="$disk" bs=1 seek=$((83*512)) conv=notrunc 2>/dev/null
    check_published_history first 0 0
    check_published_history second 0 4
    printf 'Apple VM: гость дописал и опубликовал историю; остановка до публикации и повреждение записи сохранили прежний результат\n'
fi
