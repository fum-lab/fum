# Общая страница и начальный каталог берутся из штатного стенда VirtIO.
# Эталон результата вычисляется интерпретатором FUMA до запуска гостя.
for input in 2 3; do
    if [[ $input == 2 ]]; then bias=3 start=4; else bias=5 start=6; fi
    for ((sector=0; sector<8; ++sector)); do
        printf '[%s,%s,%s]' "$input" "$bias" "$((start+sector))" |
            "$probe" исполнить --определение "$graph" --вход текст |
            jq -er '."результат"."значение" | tostring | select(test("^-?[0-9]+$"))'
    done
done > "$temp/результаты"
history_values=()
while IFS= read -r value; do history_values+=("$value"); done < "$temp/результаты"
[[ ${#history_values[@]} == 16 ]]
/usr/bin/perl -e '
    my ($dir, @values) = @ARGV;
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
    my ($early, $first) = append_result("",3,4,2,@values[0..7]);
    my ($history, $second) = append_result($early,5,6,3,@values[8..15]);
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
' -- "$temp" "${history_values[@]}"
cmp "$temp/early" <(head -c "$(wc -c < "$temp/early" | tr -d '[:space:]')" "$temp/history")
for history in early history forward mismatch; do
    assemble "vz-history-$history" "${page_args[@]}" -DFUMA_VZ_PAGE_PAGING -DFUMA_TEST_LAZY_PAGE \
        "-DFUMA_PAGE_FRAMES=$frames" "$bank_code" "-DFUMA_PAGE_HISTORY=\"$temp/$history\""
    [[ $(wc -c < "$output/vz-history-$history.Image") -le 65536 ]]
done
for check in early:first history:first history:second history:first early:second forward:first mismatch:first; do
    history=${check%:*}
    address=${check#*:}
    cp "$temp/seed" "$disk"
    /usr/bin/perl -e 'print pack("V4 Q<", 0,1,1,0,0x123456789000), "\0"x488' > "$temp/command"
    dd if="$temp/$address" of="$temp/command" bs=1 seek=32 conv=notrunc 2>/dev/null
    dd if="$temp/command" of="$disk" bs=512 count=1 conv=notrunc 2>/dev/null
    dd if=/dev/zero of="$disk" bs=512 count=8 seek=8 conv=notrunc 2>/dev/null
    cp "$disk" "$expected"
    page_image="vz-history-$history"
    status=0
    guest_pages > "$temp/history.stdout" 2> "$temp/history.stderr" || status=$?
    case "$check" in
        early:first|history:*) [[ $status == 0 && ! -s "$temp/history.stderr" ]]
            cmp <(printf 'FUMA:VZ:PSCI:OFF\n') "$temp/history.stdout" ;;
        *) [[ $status == 4 && ! -s "$temp/history.stdout" ]]
            cmp <(printf 'FUMA:VZ:TIMEOUT\n') "$temp/history.stderr" ;;
    esac
    cmp "$disk" "$expected"
done
printf 'Apple VM: четыре исторических повтора по адресу записи; отсутствие, ссылка вперёд и расхождение отклонены\n'
