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
    check_receipt() {
        local fields
        fields=$(perl -MCompress::Raw::Zlib=crc32 -0777 -ne '
            BEGIN { $expected=shift }
            my ($tag,$ticket,$anchor,$old,$lba)=unpack("a8V4",substr($_,3072,24));
            die unless $tag eq "FUMGRT01";
            my $size=unpack("V",substr($_,12,4));
            my $root=unpack("V",substr($_,2044,4));
            my $stored=unpack("V",substr($_,3580,4));
            my $actual=crc32(substr($_,3072,508));
            print "[$size,$old,$ticket,$anchor,$root,$lba,$expected,$stored,$actual]"
        ' "$sector" "$disk")
        check_graph "$root/fuma/packages/обратная-связь/допуск-журнала.json" "$fields" "$1" "${FUMA_RECEIPT_SWIFT:-}" >/dev/null
    }
    # На одноразовом образе сектор 4 принадлежит гостю, сектор 5 — среде.
    live_grant() (
        local mode=$1 live="$disk.$1" request capacity_now pages ticket offered pid
        cp "$disk" "$live"
        perl -0777 -i -pe 'substr($_,36,4)=pack("V",12345); substr($_,12,4)=pack("V",5)' "$live"
        if [[ $mode == occupied ]]; then
            printf X | dd of="$live" bs=1 seek=$(((sector+16)*512+511)) conv=notrunc 2>/dev/null
        fi
        cp "$live" "$live.before"
        "$images/vz" --проверить-arm64 "$images/vz-paging-fumos-session.Image" "$live" --запись > "$live.status" &
        pid=$!
        request=$(perl -e '
            open my $f,"<",$ARGV[0] or die;
            for (1..2000) {
                sysseek($f,2048,0) or die;
                sysread($f,my $buf,20)==20 or die;
                my ($tag,@args)=unpack("a8V3",$buf);
                if ($tag eq "FUMREQ01") { print "@args"; exit }
                select undef,undef,undef,0.001;
            }
        ' "$live")
        if [[ $request != "12345 $n 5" ]]; then
            wait "$pid" || true
            echo "Нет ожидаемого запроса VirtIO ($request)" >&2
            exit 1
        fi
        read -r ticket pages capacity_now <<< "$request"
        offered=$(check_graph "$graph" "[$pages,$capacity,$capacity_now]" "$sector" "${FUMA_ALLOC_SWIFT:-}")
        case $mode in
            wrong) offered=$((sector-17)) ;;
            denied) offered=0 ;;
            stale) ticket=$((ticket-1)) ;;
        esac
        perl -e 'print pack("V2",$ARGV[0],$ARGV[1])' "$ticket" "$offered" |
            dd of="$live" bs=512 seek=5 conv=notrunc 2>/dev/null
        wait "$pid"
        cmp <(printf 'FUMA:VZ:PSCI:OFF\n') "$live.status"
        if [[ $mode != granted ]]; then
            perl -0777 -pe '
                BEGIN { ($lba,$ticket)=splice @ARGV,0,2 }
                substr($_,2048,8)="FUMADR01";
                substr($_,2560,8)=pack("V2",$ticket,$lba)
            ' "$offered" "$ticket" "$live.before" > "$live.expected"
            cmp "$live" "$live.expected"
            exit 0
        fi
        perl -MCompress::Raw::Zlib=crc32 -0777 -pe '
            BEGIN { ($n,$lba)=splice @ARGV,0,2 }
            substr($_,36,4)=pack("V",12345);
            substr($_,12,4)=pack("V",5);
            substr($_,2048,20)=pack("a8V3","FUMREQ01",12345,$n,5);
            substr($_,2560,8)=pack("V2",12345,$lba);
            my $root=unpack("V",substr($_,2044,4));
            my $receipt=pack("a8V4","FUMGRT01",12345,$root,5,$lba).("\0"x484);
            substr($_,3072,512)=$receipt.pack("V",crc32($receipt))
        ' "$n" "$sector" "$disk.expected" > "$live.expected"
        cmp "$live" "$live.expected"
        # Холодный запуск получает прежнюю ёмкость без подсказки стенда.
        disk=$live
        perl -0777 -i -pe 'substr($_,32,16)=pack("V4",0,0,1,0)' "$disk"
        perl -0777 -pe 'BEGIN {$lba=shift} substr($_,8192,4096)=substr($_,$lba*512,4096)' "$sector" "$disk" > "$disk.expected"
        check_receipt 6
        compare_disk
        # После FLUSH квитанции до публикации остаётся видимым поколение 6.
        disk="$live.unpublished"
        cp "$live" "$disk"
        dd if=/dev/zero of="$disk" bs=512 seek="$sector" count=17 conv=notrunc 2>/dev/null
        dd if="$live.before" of="$disk" bs=512 skip=16 seek=16 count=8 conv=notrunc 2>/dev/null
        cp "$disk" "$disk.expected"
        compare_disk
        disk="$live.updated"
        perl -0777 -pe 'substr($_,12,4)=pack("V",6)' "$live" > "$disk"
        cp "$disk" "$disk.expected"
        check_receipt 6
        compare_disk
        local damage
        for damage in 508 12 20; do
            disk="$live.bad-$damage"
            perl -MCompress::Raw::Zlib=crc32 -0777 -pe '
                BEGIN { $pos=shift }
                substr($_,3072+$pos,1)^="\x01";
                substr($_,3580,4)=pack("V",crc32(substr($_,3072,508))) if $pos!=508;
                substr($_,2048,512)="\0"x512
            ' "$damage" "$live" > "$disk"
            check_receipt 0
            reject_disk
        done
    )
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
            if [[ $slot == 5 ]]; then
                live_grant wrong
                live_grant denied
                live_grant stale
                live_grant occupied
                live_grant granted
            fi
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
