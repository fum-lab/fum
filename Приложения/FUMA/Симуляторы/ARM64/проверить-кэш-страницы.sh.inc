page_image=vz-history-auto
assemble "$page_image" "${page_args[@]}" -DFUMA_VZ_PAGE_PAGING -DFUMA_TEST_LAZY_PAGE \
    "-DFUMA_PAGE_FRAMES=$frames" "$bank_code" -DFUMA_PAGE_HISTORY -DFUMA_PAGE_HISTORY_DISK -DFUMA_PAGE_AUTO
[[ $(wc -c < "$output/$page_image.Image") -le 65536 ]]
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
' -- "$temp/early" "$temp/auto-seed"
for variant in hit absent wrong-key corrupt wrong-bytes false-hit; do
    cp "$temp/auto-seed" "$disk"
    /usr/bin/perl -MCompress::Raw::Zlib=crc32 -e '
        my ($history,$file,$variant)=@ARGV;
        open(my $input,"<:raw",$history) or die $!;
        local $/;
        my $page=substr(<$input>,24,4096);
        my $candidate=$page;
        substr($candidate,160,1)=chr(ord(substr($candidate,160,1))^1)
            if $variant eq "corrupt" || $variant eq "wrong-bytes";
        my $key=4120 + ($variant eq "wrong-key" ? 8 : 0);
        my $crc=crc32($variant eq "corrupt" ? $page : $candidate);
        my $record="FUMPGC02" . pack("Q<2 V",0x123456789000,$key,$crc) . "\0"x480;
        my $count=$variant eq "hit" || $variant eq "false-hit" ? 0 : 8;
        open(my $disk,"+<:raw",$file) or die $!;
        print {$disk} pack("V4 Q<3",0,1,1,0,0x123456789000,0,4120),
            "\0"x32,pack("V",$count),"\0"x436 or die $!;
        seek($disk,40*512,0) or die $!;
        print {$disk} $candidate or die $!;
        if ($variant ne "absent" && $variant ne "false-hit") {
            seek($disk,86*512,0) or die $!;
            print {$disk} $record,pack("V",crc32($record)) or die $!;
        }
        close($disk) or die $!;
    ' -- "$temp/early" "$disk" "$variant"
    cp "$disk" "$expected"
    status=0
    guest_pages > "$temp/auto.stdout" 2> "$temp/auto.stderr" || status=$?
    if [[ $variant == false-hit ]]; then
        [[ $status == 4 && ! -s "$temp/auto.stdout" ]]
        cmp <(printf 'FUMA:VZ:TIMEOUT\n') "$temp/auto.stderr"
    else
        [[ $status == 0 && ! -s "$temp/auto.stderr" ]]
        cmp <(printf 'FUMA:VZ:PSCI:OFF\n') "$temp/auto.stdout"
    fi
    cmp "$disk" "$expected"
    printf "Apple VM: %s — код %s\n" "$variant" "$status"
done
printf 'Apple VM: попадание без вычисления; отсутствие, чужой адрес и два повреждения привели к восьми вычислениям; ложное попадание отклонено\n'
