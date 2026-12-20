# A уже опубликована. Сектор 87 резервируется под правило, 88–95 под вывод опыта.
/usr/bin/perl -MCompress::Raw::Zlib=crc32 -0777 -ne '
    die "page size" unless length==4096;
    my $b=pack("Q<*",map { $_+1 } unpack("Q<*",$_));
    open(my $out,">:raw",$ARGV[0]) or die $!;
    print {$out} $b or die $!;
    close($out) or die $!;
    print "FUMADD01",pack("Q<3 V2",0x123456789000,0x12345678b000,4120,crc32($_),crc32($b)),"\0"x472;
    exit;
' "$temp/auto-verified-page" "$temp/extension-b" > "$temp/extension-rule"
cp "$disk" "$temp/extension-start"
for step in stop-before before missing-b stop-after cold-after publish-b cold-b duplicate-b corrupt-b cold-again recompute-a; do
    count=0
    reason=0
    case "$step" in
        before) action=1 ;;
        stop-before) action=4 ;;
        stop-after) action=5 ;;
        publish-b|duplicate-b) action=2 ;;
        *) action=3 ;;
    esac
    if [[ $step == publish-b ]]; then
        cp "$temp/extension-start" "$disk"
    elif [[ $step == corrupt-b ]]; then
        cp "$disk" "$temp/extension-valid"
        printf '\001' | dd of="$disk" bs=1 seek=$((87*512+16)) conv=notrunc 2>/dev/null
    elif [[ $step == cold-again ]]; then
        cp "$temp/extension-valid" "$disk"
    elif [[ $step == recompute-a ]]; then
        dd if=/dev/zero of="$disk" bs=512 count=8 seek=40 conv=notrunc 2>/dev/null
        dd if=/dev/zero of="$disk" bs=512 count=1 seek=86 conv=notrunc 2>/dev/null
        count=8
    fi
    # Новый процесс VZ не получает готовый результат от предыдущего запуска.
    dd if=/dev/zero of="$disk" bs=512 count=9 seek=88 conv=notrunc 2>/dev/null
    /usr/bin/perl -e 'print pack("V3",$ARGV[1],0,$ARGV[0])' "$action" "$count" |
        dd of="$disk" bs=1 seek=72 conv=notrunc 2>/dev/null
    cp "$disk" "$expected"
    if [[ $step == publish-b || $step == stop-after ]]; then
        dd if="$temp/extension-rule" of="$expected" bs=512 seek=87 conv=notrunc 2>/dev/null
    fi
    status=0
    guest_pages > "$temp/auto.stdout" 2> "$temp/auto.stderr" || status=$?
    [[ $status == 0 && ! -s "$temp/auto.stderr" ]] || exit 1
    cmp <(printf 'FUMA:VZ:PSCI:OFF\n') "$temp/auto.stdout"
    case "$step" in
        duplicate-b|corrupt-b|missing-b)
            reason=1
            if [[ $step != duplicate-b ]]; then reason=2; fi
            /usr/bin/perl -e 'print "FUMREJ02",pack("V",$ARGV[0])' "$reason" |
                dd of="$expected" bs=512 seek=96 conv=notrunc 2>/dev/null ;;
        before|stop-before|stop-after) ;;
        *) dd if="$temp/extension-b" of="$expected" bs=512 seek=88 conv=notrunc 2>/dev/null ;;
    esac
    cmp "$expected" "$disk" >&2 || exit 1
    record_cache_result "$step" "$status" "$count" "$reason"
done
