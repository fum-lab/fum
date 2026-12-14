# Подключается проверкой страницы сеанса с общим исполнителем графов.
verify_log() (
    set -eo pipefail
    local dir=$1 images=$2 graph="$root/fuma/packages/обратная-связь/место-поколения.json"
    local capacity n base disk offset slot suffix phase previous sector data
    compare_disk() {
        "$images/vz" --проверить-arm64 "$images/vz-paging-fumos-session.Image" "$disk" --запись |
            cmp <(printf 'FUMA:VZ:PSCI:OFF\n') -
        cmp "$disk" "$disk.expected"
    }
    reject_disk() {
        cp "$disk" "$disk.expected"
        printf FUMADR01 | dd of="$disk.expected" bs=512 seek=4 conv=notrunc 2>/dev/null
        compare_disk
    }
    for data in '[2,1,0]' '[35,1,0]' '[8,0,0]' '[8,3801,0]' '[8,1,-1]' '[8,5,5]'; do
        check_graph "$graph" "$data" 0 "${FUMA_ALLOC_SWIFT:-}" >/dev/null
    done
    check_graph "$graph" '[34,3800,3799]' 65409 "${FUMA_ALLOC_SWIFT:-}" >/dev/null
    for n in 8 34; do
        disk="$dir/журнал-$n.raw"
        for offset in 180 192; do
            perl -MCompress::Raw::Zlib=crc32 -0777 -pe '
                BEGIN { $off=shift }
                substr($_,1536+$off,4)=pack("V",58);
                substr($_,2044,4)=pack("V",crc32(substr($_,1536,508)))
            ' "$offset" "$dir/третье-$n-split-3.raw" > "$disk"
            reject_disk
        done
        cp "$dir/третье-$n-split-3.raw" "$disk"
        base=$(( $(wc -c < "$disk") / 512 ))
        dd if=/dev/zero bs=512 count=85 >> "$disk" 2>/dev/null
        previous=3
        slot=0
        capacity=5
        for suffix in four! lost! five! six!! seven extra; do
            phase=3
            if [[ $slot == 1 ]]; then phase=4; fi
            perl -0777 -i -pe '
                BEGIN { ($phase,$tail)=splice @ARGV,0,2 }
                substr($_,4,4)=pack("V",15);
                substr($_,12,4)=pack("V",5);
                substr($_,32,16)=pack("V4",$phase,0,1,6);
                substr($_,52,9)=pack("V",5).$tail
            ' "$phase" "$suffix" "$disk"
            if [[ $slot == 5 ]]; then
                reject_disk
                # Среда добавляет одну запись и очищает только квитанцию отказа.
                dd if=/dev/zero bs=512 count=17 >> "$disk" 2>/dev/null
                dd if=/dev/zero of="$disk" bs=8 seek=256 count=1 conv=notrunc 2>/dev/null
                capacity=6
                printf '\006' | dd of="$disk" bs=1 seek=12 conv=notrunc 2>/dev/null
            fi
            sector=$(check_graph "$graph" "[$n,$capacity,$slot]" "$((base+17*slot))" "${FUMA_ALLOC_SWIFT:-}")
            perl -MCompress::Raw::Zlib=crc32 -0777 -pe '
                BEGIN { ($n,$prev,$lba,$phase)=splice @ARGV,0,4 }
                my $c=substr($_,$prev*512,512);
                my $length=unpack("V",substr($c,168,4));
                my $p=substr($_,8192,4096);
                substr($p,$length-1,5)=substr($_,56,5);
                substr($_,$lba*512,4096)=$p;
                substr($c,0,4)=pack("V",1+unpack("V",$c));
                substr($c,168,4)=pack("V",$length+5);
                substr($c,180,4)=pack("V",$lba);
                substr($c,192+4*($n-3),4)=pack("V",$lba);
                substr($c,28+4*($n-1),4)=pack("V",crc32($p));
                substr($c,508,4)=pack("V",crc32(substr($c,0,508)));
                substr($_,($lba+16)*512,512)=$c if $phase==3;
            ' "$n" "$previous" "$sector" "$phase" "$disk" > "$disk.expected"
            compare_disk
            # Повреждённую публикацию пропускаем, как и данные без каталога.
            if [[ $slot == 3 ]]; then
                perl -0777 -i -pe 'BEGIN {$pos=shift} substr($_,$pos,1)^="\x01"' "$(((sector+16)*512+508))" "$disk"
            elif [[ $phase == 3 ]]; then
                previous=$((sector+16))
            fi
            perl -0777 -i -pe 'substr($_,32,16)=pack("V4",0,0,1,0)' "$disk"
            perl -0777 -pe 'BEGIN {$prev=shift} substr($_,8192,4096)=substr($_,($prev-16)*512,4096)' "$previous" "$disk" > "$disk.expected"
            compare_disk
            slot=$((slot+1))
        done
    done
    echo 'Apple VM: журнал 8 и 34 страниц, прерывание, повреждение, исчерпание, расширение и холодное чтение'
)
