# Запускается штатным ARM64 стендом с общими assemble, build_vz и bounded.
build_vz
journal="$output/initial-journal.bin"
queries="$output/initial-queries.inc"
image="$output/vz-initial-data.Image"
packer="$source_dir/собрать-начальный-журнал.pl"
perl "$packer" "$journal" "$queries"
initial_args=(-DFUMA_VZ -DFUMA_VZ_INITIAL_DATA -DFUMA_EXPECTED=0
    "-DFUMA_INITIAL_JOURNAL=\"$journal\"" "-DFUMA_INITIAL_QUERIES=\"$queries\"")
assemble vz-initial-data "${initial_args[@]}"
perl "$packer" "$journal.repeat" "$queries.repeat"
cmp "$journal" "$journal.repeat"
cmp "$queries" "$queries.repeat"
assemble vz-initial-data-repeat "${initial_args[@]}"
cmp "$image" "$output/vz-initial-data-repeat.Image"

offset_hex=$("$llvm_bin/llvm-nm" --format=posix "$output/vz-initial-data.o" |
    awk '$1 == "fum_initial_journal" && $2 == "T" {print $3}')
[[ $offset_hex =~ ^[0-9a-fA-F]+$ ]]
offset=$((16#$offset_hex))
size=$(wc -c < "$journal")
dd if="$image" bs=1 skip="$offset" count="$size" 2>/dev/null | cmp "$journal" -
bounded "$output/vz" --проверить-arm64 "$image" > "$output/vz-initial-data.stdout"
printf 'FUMA:VZ:PSCI:OFF\n' | cmp - "$output/vz-initial-data.stdout"

for control in payload release; do
    changed="$output/vz-initial-data-$control.Image"
    cp "$image" "$changed"
    byte=$((offset + size - 1))
    if [[ $control == release ]]; then byte=$((offset + 16 + 8)); fi
    perl -e '
        open my $image, "+<:raw", $ARGV[0] or die $!;
        my $offset = $ARGV[1];
        seek($image, $offset, 0) or die $!;
        read($image, my $old, 1) == 1 or die "missing byte";
        seek($image, $offset, 0) or die $!;
        print {$image} chr(ord($old) ^ 1) or die $!;
        close $image or die $!;
    ' "$changed" "$byte"
    rc=0
    bounded "$output/vz" --проверить-arm64 "$changed" \
        > "$output/vz-initial-data-$control.stdout" \
        2> "$output/vz-initial-data-$control.stderr" || rc=$?
    [[ "$rc" == 4 && ! -s "$output/vz-initial-data-$control.stdout" ]]
    printf 'FUMA:VZ:TIMEOUT\n' | cmp - "$output/vz-initial-data-$control.stderr"
done
shasum -a 256 "$journal" "$image"
printf 'Apple VM: начальный журнал прочитан; подмена байта и версии отклонена\n'
