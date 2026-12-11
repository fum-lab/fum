page_image=vz-history-timing
assemble "$page_image" "${page_args[@]}" -DFUMA_VZ_PAGE_PAGING -DFUMA_TEST_LAZY_PAGE \
    "-DFUMA_PAGE_FRAMES=$frames" "$bank_code" -DFUMA_PAGE_HISTORY -DFUMA_PAGE_HISTORY_DISK -DFUMA_PAGE_TIMING
[[ $(wc -c < "$output/$page_image.Image") -le 65536 ]]
cp "$temp/seed" "$disk"
truncate -s $((112 * 512)) "$disk"
/usr/bin/perl -MCompress::Raw::Zlib=crc32 -e '
    open(my $history,"<:raw",$ARGV[0]) or die $!;
    local $/;
    my $data=<$history>;
    my $length=length($data);
    die "history size" if $length>12288;
    $data .= "\0" x (12288-$length);
    open(my $bank,">:raw",$ARGV[1]) or die $!;
    print {$bank} $data or die $!;
    close($bank) or die $!;
    my $record = "FUMHIS01" . pack("Q< V3",$length,map {crc32(substr($data,4096*$_,4096))} 0..2) . "\0" x 480;
    print $record,pack("V",crc32($record));
' -- "$temp/early" "$temp/timing-bank" > "$temp/timing-publication"
dd if="$temp/timing-bank" of="$disk" bs=512 seek=56 conv=notrunc 2>/dev/null
dd if="$temp/timing-publication" of="$disk" bs=512 seek=82 conv=notrunc 2>/dev/null
timing_receipts="$temp/timing-receipts.jsonl"
: > "$timing_receipts"
for slot in 0 1 0; do
    epoch=$((101+slot))
    /usr/bin/perl -e '
        open(my $file,"<:raw",$ARGV[0]) or die $!;
        read($file,my $address,8)==8 or die "address";
        print pack("V4 Q<2",0,1,1,0,0x123456789000,0),$address,
            "\0"x32,pack("Q<2",$ARGV[1],$ARGV[2]),"\0"x424;
    ' -- "$temp/first" "$slot" "$epoch" > "$temp/command"
    dd if="$temp/command" of="$disk" bs=512 count=1 conv=notrunc 2>/dev/null
    cp "$disk" "$expected"
    status=0
    guest_pages > "$temp/timing.stdout" 2> "$temp/timing.stderr" || status=$?
    if [[ -e "$temp/timing-complete" ]]; then
        [[ $status == 4 && ! -s "$temp/timing.stdout" ]]
        cmp <(printf 'FUMA:VZ:TIMEOUT\n') "$temp/timing.stderr"
    else
        [[ $status == 0 && ! -s "$temp/timing.stderr" ]]
        cmp <(printf 'FUMA:VZ:PSCI:OFF\n') "$temp/timing.stdout"
        /usr/bin/perl -MCompress::Raw::Zlib=crc32 -MJSON::PP -e '
            open(my $disk,"<:raw",$ARGV[0]) or die $!;
            seek($disk,(84+$ARGV[1])*512,0) or die $!;
            read($disk,my $receipt,512)==512 or die "length";
            my ($magic,$epoch,$frequency,$start,$end,$virtual,$physical,$bytes,$address) = unpack("a8 Q<8",$receipt);
            die "receipt" unless $magic eq "FUMMET01" && $epoch == $ARGV[2] &&
                $frequency > 0 && $end > $start && $virtual == 0x123456789000 &&
                $physical == $ARGV[3] && $bytes == 4096 && $address == 4120 &&
                crc32(substr($receipt,0,508)) == unpack("V",substr($receipt,508,4));
            open(my $out, ">:raw", $ARGV[4]) or die $!;
            print {$out} $receipt or die $!;
            close($out) or die $!;
            if ($ARGV[5] eq "true") {
                open(my $samples, ">>:raw", $ARGV[6]) or die $!;
                print {$samples} JSON::PP->new->canonical->utf8->encode({
                    "epoch"=>$epoch,"frequencyHz"=>$frequency,"startTicks"=>$start,"endTicks"=>$end,
                    "bytes"=>$bytes,"resultAddress"=>$address
                }),"\n";
                close($samples) or die $!;
            } else {
                printf "Эпоха %u: время доступа %.9f с, снято отображение %u байт\n",$epoch,($end-$start)/$frequency,$bytes;
            }
        ' -- "$disk" "$slot" "$epoch" "$frames" "$temp/timing-receipt" "$page_timing_receipt" "$timing_receipts"
        dd if="$temp/timing-receipt" of="$expected" bs=512 seek=$((84+slot)) conv=notrunc 2>/dev/null
        if [[ $slot == 1 ]]; then touch "$temp/timing-complete"; fi
    fi
    cmp "$disk" "$expected"
done
if "$page_timing_receipt"; then
    jq -es --arg imageSHA256 "$(shasum -a 256 < "$output/$page_image.Image" | cut -d' ' -f1)" '
        select(length == 2) | {"схема":"fum.a64-vz-page-timing.1","образSHA256":$imageSHA256,"замеры":.}
    ' "$timing_receipts"
else
    printf 'Apple VM: записи двух загрузок сохранены; занятый сектор не перезаписан\n'
fi
