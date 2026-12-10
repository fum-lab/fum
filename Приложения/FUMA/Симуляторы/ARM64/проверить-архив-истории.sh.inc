page_image=vz-history-archive
assemble "$page_image" "${page_args[@]}" -DFUMA_VZ_PAGE_PAGING -DFUMA_TEST_LAZY_PAGE \
    "-DFUMA_PAGE_FRAMES=$frames" "$bank_code" -DFUMA_PAGE_HISTORY -DFUMA_PAGE_HISTORY_DISK -DFUMA_PAGE_ARCHIVE
[[ $(wc -c < "$output/$page_image.Image") -le 65536 ]] || exit 1
for variant in raw archive bad-stream bad-bytes; do
    cp "$temp/seed" "$temp/archive-$variant.raw"
    truncate -s $((112 * 512)) "$temp/archive-$variant.raw"
    pack_page_history "$temp/views-after-append" "$temp/archive-$variant.raw" "$variant"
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
        raw|archive) [[ $status == 0 && ! -s "$temp/archive.stderr" ]] || exit 1
            cmp <(printf 'FUMA:VZ:PSCI:OFF\n') "$temp/archive.stdout" ;;
        *) [[ $status == 4 && ! -s "$temp/archive.stdout" ]] || exit 1
            cmp <(printf 'FUMA:VZ:TIMEOUT\n') "$temp/archive.stderr" ;;
    esac
    cmp "$disk" "$expected"
    printf 'Apple VM: %s — код %s\n' "$check" "$status"
done
printf 'Apple VM: прежние адреса прочитаны из компактной истории; повреждённые поток и исходные байты отклонены\n'
