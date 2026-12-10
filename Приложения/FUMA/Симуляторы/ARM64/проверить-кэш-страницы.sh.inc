page_image=vz-history-auto
assemble "$page_image" "${page_args[@]}" -DFUMA_VZ_PAGE_PAGING -DFUMA_TEST_LAZY_PAGE \
    "-DFUMA_PAGE_FRAMES=$frames" "$bank_code" -DFUMA_PAGE_HISTORY -DFUMA_PAGE_HISTORY_DISK -DFUMA_PAGE_AUTO
[[ $(wc -c < "$output/$page_image.Image") -le 65536 ]] || exit 1
cache_history="$temp/early"
if [[ $page_cache_address == "${history_recipes[5]}" ]]; then
    cache_history="$temp/history"
else
    [[ $page_cache_address == "${history_recipes[0]}" ]] || exit 2
fi
cp "$temp/seed" "$temp/auto-seed"
truncate -s $((112 * 512)) "$temp/auto-seed"
/usr/bin/perl -MCompress::Raw::Zlib=crc32 -e '
    open(my $history,"<:raw",$ARGV[0]) or die $!;
    local $/;
    my $data=<$history>;
    my $length=length($data);
    die "history size" if $length>12288;
    $data .= "\0" x (12288-$length);
    open(my $disk,"+<:raw",$ARGV[1]) or die $!;
    seek($disk,56*512,0) or die $!;
    print {$disk} $data or die $!;
    my $record = "FUMHIS01" . pack("Q< V3",$length,map {crc32(substr($data,4096*$_,4096))} 0..2) . "\0" x 480;
    seek($disk,82*512,0) or die $!;
    print {$disk} $record,pack("V",crc32($record)) or die $!;
    close($disk) or die $!;
' -- "$cache_history" "$temp/auto-seed"
cache_receipts="$temp/auto-receipts.jsonl"
: > "$cache_receipts"
record_cache_result() {
    local variant=$1 status=$2 count=$3
    if "$page_cache_receipt"; then
        jq -cn --arg variant "$variant" --argjson status "$status" --argjson count "$count" \
            --arg diskSHA256 "$(shasum -a 256 < "$disk" | cut -d' ' -f1)" '
            {"режим":$variant,"кодВыхода":$status,"дискSHA256":$diskSHA256}
            + (if $status == 0 then {"вычислений":$count} else {} end)' >> "$cache_receipts"
    fi
}
for variant in hit absent wrong-key corrupt wrong-bytes false-hit; do
    cp "$temp/auto-seed" "$disk"
    /usr/bin/perl -MCompress::Raw::Zlib=crc32 -e '
        my ($history,$file,$variant,$address,$first_address)=@ARGV;
        open(my $input,"<:raw",$history) or die $!;
        local $/;
        my $bytes=<$input>;
        my $page=substr($bytes,$address-4096,4096);
        my $candidate=$page;
        substr($candidate,160,1)=chr(ord(substr($candidate,160,1))^1)
            if $variant eq "corrupt" || $variant eq "wrong-bytes";
        my $key=$address + ($variant eq "wrong-key" ? 8 : 0);
        my $earlier_page = $address != $first_address
            && ($variant eq "wrong-key" || $variant eq "false-hit");
        if ($earlier_page) {
            $key=$first_address;
            $candidate=substr($bytes,$key-4096,4096);
            die "different result expected" if $candidate eq $page;
        }
        my $crc=crc32($variant eq "corrupt" ? $page : $candidate);
        my $record="FUMPGC02" . pack("Q<2 V",0x123456789000,$key,$crc) . "\0"x480;
        my $count=$variant eq "hit" || $variant eq "false-hit" ? 0 : 8;
        open(my $disk,"+<:raw",$file) or die $!;
        print {$disk} pack("V4 Q<3",0,1,1,0,0x123456789000,0,$address),
            "\0"x32,pack("V",$count),"\0"x436 or die $!;
        seek($disk,40*512,0) or die $!;
        print {$disk} $candidate or die $!;
        if ($earlier_page || ($variant ne "absent" && $variant ne "false-hit")) {
            seek($disk,86*512,0) or die $!;
            print {$disk} $record,pack("V",crc32($record)) or die $!;
        }
        close($disk) or die $!;
    ' -- "$cache_history" "$disk" "$variant" "$page_cache_address" "${history_recipes[0]}"
    cp "$disk" "$expected"
    status=0
    guest_pages > "$temp/auto.stdout" 2> "$temp/auto.stderr" || status=$?
    if [[ $variant == false-hit ]]; then
        [[ $status == 4 && ! -s "$temp/auto.stdout" ]] || exit 1
        cmp <(printf 'FUMA:VZ:TIMEOUT\n') "$temp/auto.stderr"
    else
        [[ $status == 0 && ! -s "$temp/auto.stderr" ]] || exit 1
        cmp <(printf 'FUMA:VZ:PSCI:OFF\n') "$temp/auto.stdout"
    fi
    cmp "$disk" "$expected"
    if "$page_cache_receipt"; then
        count=8
        if [[ $variant == hit ]]; then count=0; fi
        record_cache_result "$variant" "$status" "$count"
    else
    printf "Apple VM: %s — код %s\n" "$variant" "$status"
    fi
done
if ! "$page_cache_receipt"; then
    printf 'Apple VM: попадание без вычисления; отсутствие, чужой адрес и два повреждения привели к восьми вычислениям; ложное попадание отклонено\n'
fi

# Эталон полезной нагрузки и подтверждения от независимого читателя истории.
/usr/bin/perl -MCompress::Raw::Zlib=crc32 -e '
    open(my $history,"<:raw",$ARGV[0]) or die $!;
    local $/;
    my $address=$ARGV[2];
    my $page=substr(<$history>,$address-4096,4096);
    open(my $data,">:raw",$ARGV[1]) or die $!;
    print {$data} $page or die $!;
    close($data) or die $!;
    my $record="FUMPGC02" . pack("Q<2 V",0x123456789000,$address,crc32($page)) . "\0"x480;
    print $record,pack("V",crc32($record));
' -- "$cache_history" "$temp/auto-payload" "$page_cache_address" > "$temp/auto-publication"
cp "$temp/auto-seed" "$disk"
for operation in prepare cold publish cached reject; do
    case "$operation" in
        prepare) count=8; publish=2 ;;
        cold) count=8; publish=0 ;;
        publish) count=8; publish=1 ;;
        cached) count=0; publish=0 ;;
        reject) count=0; publish=1 ;;
    esac
    /usr/bin/perl -e '
        my ($address,$count,$publish)=@ARGV;
        print pack("V4 Q<3",0,1,1,0,0x123456789000,0,$address),
            "\0"x32,pack("V2",$count,$publish),"\0"x432;
    ' -- "$page_cache_address" "$count" "$publish" > "$temp/auto-command"
    dd if="$temp/auto-command" of="$disk" bs=512 count=1 conv=notrunc 2>/dev/null
    cp "$disk" "$expected"
    case "$operation" in
        prepare) dd if="$temp/auto-payload" of="$expected" bs=512 seek=40 conv=notrunc 2>/dev/null ;;
        publish) dd if="$temp/auto-publication" of="$expected" bs=512 seek=86 conv=notrunc 2>/dev/null ;;
    esac
    status=0
    guest_pages > "$temp/auto.stdout" 2> "$temp/auto.stderr" || status=$?
    if [[ $operation == reject ]]; then
        [[ $status == 4 && ! -s "$temp/auto.stdout" ]] || exit 1
        cmp <(printf 'FUMA:VZ:TIMEOUT\n') "$temp/auto.stderr"
    else
        [[ $status == 0 && ! -s "$temp/auto.stderr" ]] || exit 1
        cmp <(printf 'FUMA:VZ:PSCI:OFF\n') "$temp/auto.stdout"
    fi
    cmp "$disk" "$expected"
    record_cache_result "$operation" "$status" "$count"
done
# После контрольного отказа на диске должна остаться ранее опубликованная страница.
dd if="$disk" of="$temp/auto-verified-page" bs=512 skip=40 count=8 2>/dev/null
cmp "$temp/auto-verified-page" "$temp/auto-payload" || exit 1
cp "$temp/auto-verified-page" "$output/vz-page-$page_cache_address.bin"
if "$page_cache_receipt"; then
    jq -es --argjson address "$page_cache_address" --arg imageSHA256 "$(shasum -a 256 < "$output/$page_image.Image" | cut -d' ' -f1)" '
        {"схема":"fum.a64-vz-page-cache.1","адресСтраницы":"0x0000123456789000",
         "адресРезультата":$address,"образSHA256":$imageSHA256,"случаи":.}' "$cache_receipts"
else
    printf 'Apple VM: незавершённая публикация потребовала пересчёта; после подтверждения — подкачка без вычислений; повторная публикация отклонена\n'
fi
