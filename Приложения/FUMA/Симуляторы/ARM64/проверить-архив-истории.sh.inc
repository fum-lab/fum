page_image=vz-history-archive
assemble "$page_image" "${page_args[@]}" -DFUMA_VZ_PAGE_PAGING -DFUMA_TEST_LAZY_PAGE \
    "-DFUMA_PAGE_FRAMES=$frames" "$bank_code" -DFUMA_PAGE_HISTORY -DFUMA_PAGE_HISTORY_DISK -DFUMA_PAGE_ARCHIVE
[[ $(wc -c < "$output/$page_image.Image") -le 65536 ]]
for variant in raw archive bad-stream bad-bytes; do
    cp "$temp/seed" "$temp/archive-$variant.raw"
    truncate -s $((112 * 512)) "$temp/archive-$variant.raw"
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
        print {$disk} ($mode eq "raw" ? $raw : $encoded) or die $!;
        seek($disk,82*512,0) or die $!;
        print {$disk} $record,pack("V",crc32($record)) or die $!;
        close($disk) or die $!;
        printf "История: %u байт; архив: %u байт\n",$length,$packed_length if $mode eq "archive";
    ' -- "$temp/views-after-append" "$temp/archive-$variant.raw" "$variant"
done
for check in raw:first raw:view-b archive:first archive:view-b bad-stream:first bad-bytes:first; do
    variant=${check%:*}
    address=${check#*:}
    cp "$temp/archive-$variant.raw" "$disk"
    /usr/bin/perl -e '
        open(my $fp,"<:raw",$ARGV[0]) or die $!;
        read($fp,my $address,8)==8 or die "address";
        print pack("V4 Q<2",0,1,1,0,0x123456789000,0),$address,"\0"x472;
    ' -- "$temp/$address" > "$temp/archive-command"
    dd if="$temp/archive-command" of="$disk" bs=512 count=1 conv=notrunc 2>/dev/null
    cp "$disk" "$expected"
    status=0
    guest_pages > "$temp/archive.stdout" 2> "$temp/archive.stderr" || status=$?
    case "$variant" in
        raw|archive) [[ $status == 0 && ! -s "$temp/archive.stderr" ]]
            cmp <(printf 'FUMA:VZ:PSCI:OFF\n') "$temp/archive.stdout" ;;
        *) [[ $status == 4 && ! -s "$temp/archive.stdout" ]]
            cmp <(printf 'FUMA:VZ:TIMEOUT\n') "$temp/archive.stderr" ;;
    esac
    cmp "$disk" "$expected"
    printf 'Apple VM: %s — код %s\n' "$check" "$status"
done
printf 'Apple VM: прежние адреса прочитаны из компактной истории; повреждённые поток и исходные байты отклонены\n'
