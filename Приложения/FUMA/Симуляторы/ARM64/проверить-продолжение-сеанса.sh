# Подключается проверкой страницы сеанса с общим исполнителем графов.
compare_disk() {
    "$images/vz" --проверить-arm64 "$images/vz-paging-fumos-session.Image" "$disk" --запись |
        cmp <(printf 'FUMA:VZ:PSCI:OFF\n') -
    cmp "$disk" "$disk.expected"
}
expected_append() {
    perl -MCompress::Raw::Zlib=crc32 -0777 -pe '
        BEGIN { ($n,$prev,$lba,$phase,$codes)=splice @ARGV,0,5 }
        my $c=substr($_,$prev*512,512);
        my $length=unpack("V",substr($c,168,4));
        my $reserve=unpack("V",substr($c,172,4));
        my $i=$n-1-$reserve;
        if ($length==4097 && $reserve) {
            substr($c,188,4)=pack("V",0) if unpack("V",substr($_,40,4))==2;
            ++$i;
            substr($c,172,4)=pack("V",--$reserve);
            $length=1;
        }
        my $source=unpack("V",substr($c,192+4*($i-2),4));
        $source ||= 58+8*($i-2)+16*($n-2);
        my $p=$reserve ? substr($_,512*$source,4096) : substr($_,8192,4096);
        my $size=unpack("V",substr($_,52,4));
        my $suffix=substr($_,56,$size);
        if (length($codes)) {
            my $position=unpack("V",substr($c,184,4));
            $suffix=join("",map {pack("Q<Q<",++$position,$_)} split /,/,$codes);
            $size=length($suffix);
            substr($c,184,4)=pack("V",$position);
        }
        die unless $size && $size<=456 && $length && $length+$size<=4097;
        substr($p,$length-1,$size)=$suffix;
        substr($_,$lba*512,4096)=$p;
        substr($c,0,4)=pack("V",1+unpack("V",$c));
        substr($c,168,4)=pack("V",$length+$size);
        substr($c,180,4)=pack("V",$lba);
        substr($c,192+4*($i-2),4)=pack("V",$lba);
        substr($c,28+4*$i,4)=pack("V",crc32($p));
        my $parent=unpack("V",substr($c,508,4));
        substr($c,500,8)=pack("V2",$parent,4294967295-$parent);
        substr($c,508,4)=pack("V",crc32(substr($c,0,508)));
        substr($_,($lba+16)*512,512)=$c if $phase==3;
    ' "$n" "$previous" "$sector" "$phase" "${1:-}" "$disk" > "$disk.expected"
}
prepare_cold_read() {
    # Холодный запуск без команды и без прежнего ответа в секторе 16.
    perl -e '
        open my $f,"+<:raw",shift or die;
        seek($f,32,0) or die;
        print $f pack("V4",0,0,1,0);
        seek($f,52,0) or die;
        print $f "\0"x460;
        seek($f,8192,0) or die;
        print $f "\0"x4096;
        close $f or die;
    ' "$disk"
    cp "$disk" "$disk.expected"
}
# Первой попыткой служит исходная команда ввода без явного запроса.
verify_queue_grant() (
    local attempt grant=0
    for attempt in ввод запрос неполное лишнее устарела обрыв выдача; do
        phase=3
        if [[ $attempt == обрыв ]]; then phase=4; fi
        if [[ $attempt != ввод ]]; then
            perl -0777 -i -pe '
            BEGIN { ($crc,$mode,$phase)=splice @ARGV,0,3 }
            substr($_,32,4)=pack("V",$phase);
            substr($_,2048,512)="\0"x512;
            substr($_,40,4)=pack("V",1);
            substr($_,508,4)="\0"x4;
            if ($mode eq "запрос") {
                substr($_,52,4)="FUMQ";
            } else {
                my $bytes=$mode eq "неполное" ? 15 : $mode eq "лишнее" ? 464 : 16;
                substr($_,52,4)=pack("V",$bytes);
                die unless substr($_,56,16) eq pack("Q<Q<",2,1071);
                if ($mode =~ /^(устарела|обрыв|выдача)$/) {
                    substr($_,40,4)=pack("V",2);
                    substr($_,508,4)=pack("V",$crc ^ ($mode eq "устарела" ? 1 : 0));
                }
            }
            ' "$grant" "$attempt" "$phase" "$disk"
        fi
        case $attempt in
            запрос|ввод)
                perl -0777 -pe '
                    BEGIN { $offset=512*shift }
                    substr($_,2048,16)="FUMQRE01".pack("V",21).substr($_,$offset+508,4)
                ' "$previous" "$disk" > "$disk.expected" ;;
            обрыв|выдача)
                check_graph "$batch" '[128,1,1]' 1 "${FUMA_BATCH_SWIFT:-}" >/dev/null
                expected_append ;;
            *)
                cp "$disk" "$disk.expected"
                printf FUMADR01 | dd of="$disk.expected" bs=512 seek=4 conv=notrunc 2>/dev/null ;;
        esac
        compare_disk
        if [[ $attempt == ввод ]]; then
            grant=$(perl -0777 -ne '
                my ($tag,$index,$crc)=unpack("a8V2",substr($_,2048,16));
                die unless $tag eq "FUMQRE01" && $index==21;
                print $crc;
            ' "$disk")
        elif [[ $attempt == обрыв ]]; then
            prepare_cold_read
            compare_disk
            sector=$(check_graph "$graph" "[$n,$capacity,14]" "$((base+17*14))" "${FUMA_ALLOC_SWIFT:-}")
            # Внешний источник всё ещё хранит событие до подтверждения публикации.
            perl -0777 -i -pe 'substr($_,44,4)=pack("V",6); substr($_,56,16)=pack("Q<Q<",2,1071)' "$disk"
        fi
    done
    prepare_cold_read
    dd if="$disk" of="$disk.expected" bs=512 skip="$sector" seek=16 count=8 conv=notrunc 2>/dev/null
    compare_disk
    previous=$((sector+16))
    sector=$(check_graph "$graph" "[$n,$capacity,15]" "$((base+17*15))" "${FUMA_ALLOC_SWIFT:-}")
    perl -0777 -i -pe 'substr($_,32,24)=pack("V5",3,0,1,6,34)."FUME"' "$disk"
    expected_append 1071
    compare_disk
    prepare_cold_read
    dd if="$disk" of="$disk.expected" bs=512 skip="$sector" seek=16 count=8 conv=notrunc 2>/dev/null
    compare_disk
    perl -0777 -ne 'die unless substr($_,8192,32) eq pack("Q<4",2,1071,129,1071)' "$disk"
)
verify_editor_batches() (
    set -eo pipefail
    local images=$2 disk="$1/пакеты.raw" n=21 capacity=6 previous=3 start="$1/очередь-32.raw.3"
    local graph="$root/fuma/packages/обратная-связь/место-поколения.json"
    local base sector slot phase codes output used reserve position count sample pending
    local withheld=${4:-0}
    local batch="$root/fuma/packages/обратная-связь/пакет-ввода.json"
    local stream=( $(seq 1024 1120) 1071 )
    local sizes=(28 28 28 13 1)
    for sample in '[128,0,1]' '[129,1,1]' '[-1,1,1]' '[0,-1,1]' '[0,32,1]' '[0,0,0]' '[0,0,-1]'; do
        check_graph "$batch" "$sample" 0 "${FUMA_BATCH_SWIFT:-}" >/dev/null
    done
    if [[ $3 == 22 ]]; then
        n=22
        capacity=16
        disk="$1/переход-$withheld.raw"
        start="$1/старт-$withheld.raw"
    fi
    cp "$start" "$disk"
    base=$(($(wc -c < "$disk") / 512))
    dd if=/dev/zero bs=512 count=$((17*capacity)) >> "$disk" 2>/dev/null
    # В первом пакете 28 событий, последнее — е. Следующий начинается с диерезиса.
    for ((slot=0; slot<capacity-1; slot++)); do
        phase=3
        if (( slot < 5 )); then codes=776,128578; output=$codes; fi
        case $slot in
            0) output="" ;;
            1) phase=4 ;;
            3) codes=90; output="" ;;
            4) codes=90; output=90 ;;
        esac
        if (( slot >= 5 )); then
            # Выбираем следующий срез единого потока по опубликованному каталогу.
            if (( slot % 2 )); then
                read -r used reserve position pending < <(perl -e '
                    open my $f,"<:raw",$ARGV[0] or die;
                    seek($f,$ARGV[1]*512+168,0) or die;
                    read($f,my $c,24)==24 or die;
                    my ($len,$reserve,$position,$held)=unpack("V2x8V2",$c);
                    die unless $len && ($len-1)%32==0;
                    print join(" ",($len-1)/32,$reserve,$position,$held),"\n";
                ' "$disk" "$previous")
                [[ $pending == "$withheld" ]]
                count=$(check_graph "$batch" "[$used,$((reserve-pending)),$((31+${#stream[@]}-position))]" \
                    "$((slot == 13 && pending ? 0 : sizes[(slot-5)/2]))" "${FUMA_BATCH_SWIFT:-}")
                # При нулевой выдаче передаём одно ожидающее событие для запроса.
                if (( count == 0 )); then count=1; fi
                codes=$(IFS=,; echo "${stream[*]:position-31:count}")
                output=""
            else
                output=$codes
            fi
        fi
        sector=$(check_graph "$graph" "[$n,$capacity,$slot]" "$((base+17*slot))" "${FUMA_ALLOC_SWIFT:-}")
        perl -e '
            my ($file,$phase,$codes,$guest,$capacity)=@ARGV;
            my $events=join("",map {pack("Q<Q<",2,$_)} split /,/,$codes);
            open my $f,"+<:raw",$file or die;
            seek($f,4,0) or die;
            print $f pack("V3",15,0,$capacity);
            seek($f,32,0) or die;
            print $f pack("V5",$phase,0,1,6,34);
            print $f ($guest ? "FUME".("\0"x456) : pack("V",length($events)).$events);
            close $f or die;
        ' "$disk" "$phase" "$codes" "$output" "$capacity"
        if (( slot == 13 && withheld )); then
            verify_queue_grant
            return
        fi
        expected_append "$output"
        compare_disk
        if [[ $phase == 3 ]]; then previous=$((sector+16)); fi
        prepare_cold_read
        if (( n == 21 || slot >= 13 )); then
            dd if="$disk" of="$disk.expected" bs=512 skip=$((previous-16)) seek=16 count=8 conv=notrunc 2>/dev/null
        fi
        compare_disk
    done
    if [[ $n == 22 ]]; then
        # Независимо от срезов стенда читаем обе страницы по последнему каталогу.
        perl -0777 -ne '
            BEGIN { $sector=shift }
            my $c=substr($_,$sector*512,512);
            die unless unpack("V",substr($c,184,4))==129;
            my ($a,$b)=unpack("V2",substr($c,192+4*18,8));
            my $page=substr($_,$a*512,4096);
            my $pos=31;
            for my $length (28,28,28,13) {
                for my $j (1..$length) {
                    my $expected=pack("Q<Q<",$pos+$j,1023+$pos+$j-31);
                    die unless substr($page,32*$pos+16*($length+$j-1),16) eq $expected;
                }
                $pos+=$length;
            }
            die unless substr($_,$b*512,32) eq pack("Q<4",2,1071,129,1071);
        ' "$previous" "$disk"
    fi
    # Повтор без новых событий не должен создавать очередное поколение.
    perl -e '
        open my $f,"+<:raw",shift or die;
        seek($f,32,0) or die;
        print $f pack("V5",3,0,1,6,34)."FUME";
        close $f or die;
    ' "$disk"
    cp "$disk" "$disk.expected"
    printf FUMADR01 | dd of="$disk.expected" bs=512 seek=4 conv=notrunc 2>/dev/null
    compare_disk
)
verify_editor_retry() (
    set -eo pipefail
    local images=$2 disk="$1/повтор.raw" n=21 capacity=2 previous=3
    local graph="$root/fuma/packages/обратная-связь/место-поколения.json"
    local slot sector phase suffix base action
    base=$(($(wc -c < "$disk") / 512))
    dd if=/dev/zero bs=512 count=34 >> "$disk" 2>/dev/null
    for slot in 0 1; do
        suffix=$(editor_step "$disk" apply)
        [[ $suffix == "$3" ]]
        phase=4
        if [[ $slot == 1 ]]; then phase=3; fi
        sector=$(check_graph "$graph" "[$n,$capacity,$slot]" "$((base+17*slot))" "${FUMA_ALLOC_SWIFT:-}")
        perl -e '
            my ($file,$phase,$tail)=@ARGV;
            open my $f,"+<:raw",$file or die;
            seek($f,4,0) or die;
            print $f pack("V3",15,0,2);
            seek($f,32,0) or die;
            print $f pack("V6",$phase,0,1,6,34,length($tail)).$tail;
            close $f or die;
        ' "$disk" "$phase" "$suffix"
        expected_append
        compare_disk
        if [[ $slot == 0 ]]; then
            dd if="$disk" of="$disk.interrupted" bs=512 skip="$base" count=17 2>/dev/null
        fi
        prepare_cold_read
        if [[ $phase == 3 ]]; then
            dd if="$disk" of="$disk.expected" bs=512 skip="$sector" seek=16 count=8 conv=notrunc 2>/dev/null
        else
            dd if="$disk.cold" of="$disk.expected" bs=512 skip=16 seek=16 count=8 conv=notrunc 2>/dev/null
        fi
        compare_disk
    done
    dd if="$disk" bs=512 skip="$base" count=17 2>/dev/null | cmp "$disk.interrupted" -
    action=$(editor_step "$disk" skip)
    [[ $action == "$3" ]]
)
set_append_command() {
    perl -0777 -i -pe '
        BEGIN { ($phase,$tail)=splice @ARGV,0,2 }
        substr($_,4,4)=pack("V",15);
        substr($_,12,4)=pack("V",5);
        substr($_,32,16)=pack("V4",$phase,0,1,6);
        substr($_,52,9)=pack("V",5).$tail
    ' "$phase" "$suffix" "$disk"
}
# Две VM готовят разные продолжения от одного корня. Хост публикует
# неизменяемый образ через link, проигравший читает его в новой VM.
verify_session_writers() (
    set -euo pipefail
    local images=$2 n=$3 dir="$1/писатели-$3" capacity=5 phase=3
    local graph="$root/fuma/packages/обратная-связь/место-поколения.json"
    local outcome="$root/fuma/packages/обратная-связь/исход-публикации.json"
    local base pair first second a b status
    mkdir "$dir"
    cp "$1/третье-$n-split-3.raw" "$dir/start"
    base=$(($(wc -c < "$dir/start") / 512))
    dd if=/dev/zero bs=512 count=85 >> "$dir/start" 2>/dev/null
    expect_root() {
        perl -0777 -i -pe '
            BEGIN { ($root,$mismatch)=splice @ARGV,0,2 }
            my $p=$root*512;
            my $generation=unpack("V",substr($_,$p,4));
            my $crc=unpack("V",substr($_,$p+508,4));
            substr($_,4,8)=pack("V2",47,$generation ^ ($mismatch & 1));
            substr($_,36,4)=pack("V",$crc ^ ($mismatch >> 1))
        ' "$1" "$2" "$disk"
    }
    reject_stale_writer() (
        local disk="$pair/stale" suffix=$second mismatch
        local tag
        for mismatch in 1 2 3 stale full; do
            cp "$pair/4" "$disk"
            set_append_command
            tag=FUMOLD01
            if [[ $mismatch == full ]]; then
                expect_root "$((base+16))" 0
                perl -0777 -i -pe 'substr($_,12,4)=pack("V",1)' "$disk"
                tag=FUMFULL1
            elif [[ $mismatch == stale ]]; then
                expect_root 3 0
            else
                expect_root "$((base+16))" "$mismatch"
            fi
            perl -0777 -pe '
                BEGIN { $p=512*shift; $tag=shift }
                substr($_,2048,512)=$tag.substr($_,$p,4).substr($_,$p+508,4).("\0"x496)
            ' "$((base+16))" "$tag" "$disk" > "$disk.expected"
            compare_disk
        done
    )
    write_candidate() (
        local disk=$1 suffix=$2 slot=$3 previous=$4 sector
        sector=$(check_graph "$graph" "[$n,$capacity,$slot]" "$((base+17*slot))" "${FUMA_ALLOC_SWIFT:-}")
        set_append_command
        expect_root "$previous" 0
        expected_append
        compare_disk
    )
    publish_candidate() {
        local event
        event=$(perl -MIO::Handle -MErrno=EEXIST -e '
            my ($in,$out,$slot,$attempt)=@ARGV;
            open my $file,"+<:raw",$in or die $!;
            $file->sync or die $!;
            close $file or die $!;
            my $error=link($in,$out) ? 0 : 0+$!;
            printf "[%d,%d,1,%d,%d]",$slot,$attempt,$error,EEXIST
        ' "$1" "$2" "$3" "$4")
        local action
        action=$(check_graph "$outcome" "$event" "$5" "")
        if [[ $action == 2 ]]; then
            event=$(perl -MIO::Handle -MErrno=EEXIST -e '
                my ($dir,$slot,$attempt)=@ARGV;
                open my $folder,"<",$dir or die $!;
                my $error=$folder->sync ? 0 : 0+$!;
                close $folder or die $!;
                printf "[%d,%d,2,%d,%d]",$slot,$attempt,$error,EEXIST
            ' "$pair" "$3" "$4")
            check_graph "$outcome" "$event" 3 "" >/dev/null
        fi
    }
    verify_siblings() (
        local disk="$pair/branches" sector
        cp "$dir/start" "$disk"
        # Резервируем первое место, чтобы вторая VM записала соседнее.
        printf X | dd of="$disk" bs=512 seek="$base" conv=notrunc 2>/dev/null
        write_candidate "$disk" "$second" 1 3
        dd if="$pair/$first" of="$disk" bs=512 skip="$base" seek="$base" count=17 conv=notrunc 2>/dev/null
        cp "$disk" "$disk.joined"
        for sector in "$base" "$((base+17))" "$((base+34))"; do
            cp "$disk.joined" "$disk"
            prepare_cold_read
            perl -0777 -i -pe '
                BEGIN { $s=shift }
                substr($_,4,8)=pack("V2",79,4);
                substr($_,36,4)=pack("V",$s)
            ' "$sector" "$disk"
            cp "$disk" "$disk.expected"
            if [[ $sector == $((base+34)) ]]; then
                perl -0777 -i -pe '
                    substr($_,2048,512)="FUMMISS1".substr($_,1536,4).substr($_,2044,4).("\0"x496)
                ' "$disk.expected"
            else
                dd if="$disk" of="$disk.expected" bs=512 skip="$sector" seek=16 count=8 conv=notrunc 2>/dev/null
            fi
            compare_disk
        done
        # Одинаковая логическая ссылка при обоих размещениях.
        local branch flip
        for branch in alpha bravo; do
            sector=$base
            if [[ $branch != "$first" ]]; then sector=$((base+17)); fi
            for flip in 0 36 56 60; do
                cp "$disk.joined" "$disk"
                prepare_cold_read
                perl -0777 -i -pe '
                    BEGIN { ($n,$flip,$src,$base)=splice @ARGV,0,4 }
                    open my $f,"<:raw",$src or die $!;
                    my $c=substr(<$f>,($base+16)*512,512);
                    my $i=$n-1-unpack("V",substr($c,172,4));
                    substr($_,4,8)=pack("V2",143,4);
                    substr($_,36,4)=substr($c,28+4*$i,4);
                    substr($_,56,8)=pack("V",$i).substr($c,500,4);
                    substr($_,$flip,1)^="\x01" if $flip
                ' "$n" "$flip" "$pair/$branch" "$base" "$disk"
                cp "$disk" "$disk.expected"
                if (( flip )); then
                    perl -0777 -i -pe '
                        substr($_,2048,512)="FUMMISS1".substr($_,1536,4).substr($_,2044,4).("\0"x496)
                    ' "$disk.expected"
                else
                    dd if="$disk" of="$disk.expected" bs=512 skip="$sector" seek=16 count=8 conv=notrunc 2>/dev/null
                fi
                compare_disk
            done
        done
        # Одинаковое продолжение в двух разных записях. У выбора нет единственного адресата.
        cp "$dir/start" "$disk"
        printf X | dd of="$disk" bs=512 seek="$base" conv=notrunc 2>/dev/null
        write_candidate "$disk" "$first" 1 3
        dd if="$pair/$first" of="$disk" bs=512 skip="$base" seek="$base" count=17 conv=notrunc 2>/dev/null
        prepare_cold_read
        perl -0777 -i -pe '
            BEGIN { ($n,$base)=splice @ARGV,0,2 }
            my $c=substr($_,($base+16)*512,512);
            my $i=$n-1-unpack("V",substr($c,172,4));
            substr($_,4,8)=pack("V2",143,4);
            substr($_,36,4)=substr($c,28+4*$i,4);
            substr($_,56,8)=pack("V",$i).substr($c,500,4);
        ' "$n" "$base" "$disk"
        perl -0777 -pe '
            substr($_,2048,512)="FUMAMB01".substr($_,1536,4).substr($_,2044,4).("\0"x496)
        ' "$disk" > "$disk.expected"
        compare_disk
    )
    cold_copy() (
        local disk=$2
        cp "$1" "$disk"
        perl -0777 -i -pe 'substr($_,4,8)=pack("V2",15,0)' "$disk"
        prepare_cold_read
        dd if="$disk" of="$disk.expected" bs=512 skip="$3" seek=16 count=8 conv=notrunc 2>/dev/null
        compare_disk
    )
    for first in alpha bravo; do
        second=alpha
        if [[ $first == alpha ]]; then second=bravo; fi
        pair="$dir/$first"
        mkdir "$pair"
        cp "$dir/start" "$pair/alpha"
        cp "$dir/start" "$pair/bravo"
        write_candidate "$pair/alpha" alpha 0 3 & a=$!
        write_candidate "$pair/bravo" bravo 0 3 & b=$!
        status=0
        wait "$a" || status=1
        wait "$b" || status=1
        [[ $status == 0 ]] || exit 1
        publish_candidate "$pair/$first" "$pair/4" 0 1 2
        publish_candidate "$pair/$second" "$pair/4" 0 1 1
        cmp "$pair/4" "$pair/$first.expected"
        reject_stale_writer
        verify_siblings
        cold_copy "$pair/4" "$pair/retry" "$base"
        write_candidate "$pair/retry" "$second" 1 "$((base+16))"
        publish_candidate "$pair/retry" "$pair/5" 1 2 2
        cmp "$pair/5" "$pair/retry.expected"
        cold_copy "$pair/5" "$pair/read" "$((base+17))"
        perl -0777 -ne '
            BEGIN { ($first,$second)=splice @ARGV,0,2 }
            my $offset=unpack("V",substr($_,1536+168,4))-1;
            die unless substr($_,8192+$offset,10) eq $first.$second
        ' "$first" "$second" "$pair/read"
        cmp "$pair/4" "$pair/$first.expected"
    done
)
verify_session_tags() {
    # До включения MMU гость читает метки целым 64-битным словом.
    perl -0777 -ne '
        for my $tag (qw(FUMRAM01 FUMQRE01 FUMADR01 FUMCRC01 FUMPGC01 FUMGRT01 FUMCAT01 FUMAMB01 FUMMISS1 FUMOLD01 FUMFULL1 FUMREQ01)) {
            my $p=index($_,$tag);
            die "$tag offset=$p\n" if $p<0 || $p%8 || index($_,$tag,$p+1)>=0;
        }
    ' "$1/vz-paging-fumos-session.Image"
}
verify_log() (
    set -eo pipefail
    LLVM_BIN="${llvm_bin:-${LLVM_BIN:-}}" bash "$(dirname "${BASH_SOURCE[0]}")/проверить-метки-страниц.sh"
    verify_session_tags "$2"
    local dir=$1 images=$2 graph="$root/fuma/packages/обратная-связь/место-поколения.json"
    local capacity n base disk offset slot suffix phase previous sector data part
    check_receipt() {
        local fields
        fields=$(perl -MCompress::Raw::Zlib=crc32 -0777 -ne '
            BEGIN { ($expected,$offset,$parent,$prior)=splice @ARGV,0,4 }
            my ($tag,$ticket,$anchor,$old,$lba)=unpack("a8V4",substr($_,$offset,24));
            die unless $tag eq "FUMGRT01";
            my $size=$prior || unpack("V",substr($_,12,4));
            my $root=unpack("V",substr($_,$parent+508,4));
            my $stored=unpack("V",substr($_,$offset+508,4));
            my $actual=crc32(substr($_,$offset,508));
            print "[$size,$old,$ticket,$anchor,$root,$lba,$expected,$stored,$actual]"
        ' "$sector" "$((${2:-6}*512))" "$((${3:-3}*512))" "${4:-0}" "$disk")
        check_graph "$root/fuma/packages/обратная-связь/допуск-журнала.json" "$fields" "$1" "${FUMA_RECEIPT_SWIFT:-}" >/dev/null
    }
    # На одноразовом образе сектор 4 принадлежит гостю, сектор 5 — среде.
    exchange() {
        local mode=$1 live=$2 request pages capacity_now pid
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
        if [[ $request != "$3 $n $4" ]]; then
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
    }
    successive_grants() (
        local live="$disk.chain" receipt anchor last prior_ticket=0 ticket offered
        local chain="$root/fuma/packages/обратная-связь/место-квитанции.json"
        cp "$disk" "$live"
        disk=$live
        capacity=8
        dd if=/dev/zero bs=512 count=37 >> "$disk" 2>/dev/null
        last=$(check_graph "$graph" "[$n,8,7]" "$((base+17*7))" "${FUMA_ALLOC_SWIFT:-}")
        for data in "[$last,5,8,8,12347,12348]" "[$last,5,8,7,12346,12346]" "[$last,5,3501,5,0,1]"; do
            check_graph "$chain" "$data" 0 "${FUMA_CHAIN_SWIFT:-}" >/dev/null
        done
        for slot in 5 6 7; do
            sector=$(check_graph "$graph" "[$n,$capacity,$slot]" "$((base+17*slot))" "${FUMA_ALLOC_SWIFT:-}")
            receipt=$(check_graph "$chain" "[$last,5,8,$slot,$prior_ticket,$((12340+slot))]" \
                "$((base+17*capacity+slot-5))" "${FUMA_CHAIN_SWIFT:-}")
            prior_ticket=$((12340+slot))
            anchor=$((receipt-1))
            if [[ $slot == 5 ]]; then anchor=3; fi
            perl -0777 -i -pe '
                BEGIN { $slot=shift }
                substr($_,4,4)=pack("V",31);
                substr($_,12,4)=pack("v2",5,8);
                substr($_,32,16)=pack("V4",3,12340+$slot,1,6);
                substr($_,56,5)="step".$slot;
                substr($_,2048,1024)="\0"x1024
            ' "$slot" "$disk"
            expected_append
            perl -MCompress::Raw::Zlib=crc32 -0777 -i -pe '
                BEGIN { ($n,$slot,$lba,$receipt,$anchor)=splice @ARGV,0,5 }
                my $ticket=12340+$slot;
                substr($_,2048,20)=pack("a8V3","FUMREQ01",$ticket,$n,$slot);
                substr($_,2560,8)=pack("V2",$ticket,$lba);
                my $root=unpack("V",substr($_,$anchor*512+508,4));
                my $body=pack("a8V4","FUMGRT01",$ticket,$root,$slot,$lba).("\0"x484);
                substr($_,$receipt*512,512)=$body.pack("V",crc32($body))
            ' "$n" "$slot" "$sector" "$receipt" "$anchor" "$disk.expected"
            exchange granted "$disk" "$((12340+slot))" "$slot"
            check_receipt "$((slot+1))" "$receipt" "$anchor" "$slot"
            cmp "$disk" "$disk.expected"
            previous=$((sector+16))
            perl -0777 -i -pe 'substr($_,32,16)=pack("V4",0,0,1,0)' "$disk"
            perl -0777 -pe 'BEGIN {$lba=shift} substr($_,8192,4096)=substr($_,$lba*512,4096)' "$sector" "$disk" > "$disk.expected"
            compare_disk
        done
        # Ошибки цепочки с пересчитанной CRC последней квитанции.
        local fault
        for fault in gap anchor repeated capacity sector tag crc full; do
            disk="$live.$fault"
            perl -MCompress::Raw::Zlib=crc32 -0777 -pe '
                BEGIN { ($fault,$lba)=splice @ARGV,0,2 }
                my $pos=512*$lba;
                substr($_,2048,1024)="\0"x1024;
                substr($_,$pos-512,512)="\0"x512 if $fault eq "gap";
                substr($_,$pos,1)^="\x01" if $fault eq "tag";
                substr($_,$pos+20,1)^="\x01" if $fault eq "sector";
                substr($_,$pos+12,1)^="\x01" if $fault eq "anchor";
                substr($_,$pos+8,4)=pack("V",12346) if $fault eq "repeated";
                # Новый номер и верная ссылка, но повторно выдан уже занятый слот.
                if ($fault eq "capacity") {
                    substr($_,$pos+16,8)=substr($_,$pos-512+16,8);
                }
                substr($_,$pos+508,4)=pack("V",crc32(substr($_,$pos,508)));
                substr($_,$pos+508,1)^="\x01" if $fault eq "crc";
                substr($_,32,16)=pack("V4",3,12348,1,6) if $fault eq "full"
            ' "$fault" "$receipt" "$live" > "$disk"
            reject_disk
        done
    )
    live_grant() (
        local mode=$1 live="$disk.$1" ticket offered
        cp "$disk" "$live"
        perl -0777 -i -pe 'substr($_,36,4)=pack("V",12345); substr($_,12,4)=pack("V",5)' "$live"
        if [[ $mode == occupied-* ]]; then
            printf X | dd of="$live" bs=1 seek=$(((sector+${mode#occupied-})*512+511)) conv=notrunc 2>/dev/null
        fi
        if [[ $mode == delayed ]]; then
            # До текущего ответа виден старый номер с правильным адресом.
            perl -e 'print pack("V2",12344,$ARGV[0])' "$sector" |
                dd of="$live" bs=512 seek=5 conv=notrunc 2>/dev/null
        fi
        cp "$live" "$live.before"
        exchange "$mode" "$live" 12345 5
        if [[ $mode != granted && $mode != delayed ]]; then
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
        if [[ $mode == granted ]]; then
            # При готовом ответе учитывается ровно одно чтение сектора 5.
            cp "$live.before" "$live.ready"
            dd if="$live" of="$live.ready" bs=512 skip=5 seek=5 count=1 conv=notrunc 2>/dev/null
            "$images/vz" --проверить-arm64 "$images/vz-paging-fumos-session.Image" "$live.ready" --запись |
                cmp <(printf 'FUMA:VZ:PSCI:OFF\n') -
            cmp "$live.ready" "$live.expected"
        fi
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
        verify_session_writers "$dir" "$images" "$n"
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
            set_append_command
            if [[ $slot == 0 ]]; then
                (
                    # Даже один ненулевой байт за пустыми слотами сдвигает границу.
                    local mark part
                    for mark in 0 2; do
                        for part in 0 7 8 15 16; do
                            disk="$dir/след-$n-$mark-$part.raw"
                            cp "$dir/журнал-$n.raw" "$disk"
                            printf X | dd of="$disk" bs=1 seek=$(((base+17*mark+part)*512+511)) conv=notrunc 2>/dev/null
                            sector=$((base+17*(mark+1)))
                            expected_append
                            compare_disk
                        done
                    done
                )
            fi
            if [[ $slot == 5 ]]; then
                reject_disk
                # Среда добавляет одну запись и очищает только квитанцию отказа.
                dd if=/dev/zero bs=512 count=17 >> "$disk" 2>/dev/null
                dd if=/dev/zero of="$disk" bs=8 seek=256 count=1 conv=notrunc 2>/dev/null
                capacity=6
                printf '\006' | dd of="$disk" bs=1 seek=12 conv=notrunc 2>/dev/null
            fi
            sector=$(check_graph "$graph" "[$n,$capacity,$slot]" "$((base+17*slot))" "${FUMA_ALLOC_SWIFT:-}")
            expected_append
            if [[ $slot == 5 ]]; then
                live_grant wrong
                live_grant denied
                live_grant stale
                live_grant delayed
                for part in 0 7 8 15 16; do live_grant "occupied-$part"; done
                live_grant granted
                successive_grants
            fi
            compare_disk
            # После обрыва в слоте 1 допустима задержка поколения, но не опережение.
            if [[ $slot == 0 || $slot == 2 ]]; then
                (
                    disk="$dir/невозможное-поколение-$n.raw"
                    cp "$dir/журнал-$n.raw" "$disk"
                    local invalid=(0 3 "$((slot+5))" 4294967295)
                    # После незавершённой записи допустимо только 5. Повтор 4 и скачок к 6
                    # проходят проверку верхней границы, но нарушают порядок публикации.
                    if [[ $slot == 2 ]]; then invalid+=(4 6); fi
                    for generation in "${invalid[@]}"; do
                        prepare_cold_read
                        perl -MCompress::Raw::Zlib=crc32 -0777 -i -pe '
                            BEGIN { ($position,$generation)=splice @ARGV,0,2 }
                            substr($_,$position,4)=pack("V",$generation);
                            substr($_,$position+508,4)=pack("V",crc32(substr($_,$position,508)))
                        ' "$(((sector+16)*512))" "$generation" "$disk"
                        cp "$disk" "$disk.expected"
                        if [[ $slot == 0 ]]; then
                            dd if="$dir/третье-$n-split-3.raw" of="$disk.expected" bs=4096 skip=2 seek=2 count=1 conv=notrunc 2>/dev/null
                        else
                            dd if="$disk" of="$disk.expected" bs=512 skip="$base" seek=16 count=8 conv=notrunc 2>/dev/null
                        fi
                        compare_disk
                    done
                    if [[ $slot == 2 ]]; then
                        # Меняем четвёртый каталог с сохранением номера и верной CRC.
                        # Старый префикс читается, возврат к нему после связанной записи запрещён.
                        local variant
                        for variant in parent downgrade complement legacy upgrade; do
                            cp "$dir/журнал-$n.raw" "$disk"
                            prepare_cold_read
                            perl -MCompress::Raw::Zlib=crc32 -0777 -i -pe '
                                BEGIN { ($mode,$a,$b)=splice @ARGV,0,3 }
                                substr($_,$a+496,1)^="\x01" if $mode eq "parent";
                                substr($_,$a+500,8)="\0"x8 if $mode eq "legacy" || $mode eq "upgrade";
                                substr($_,$b+500,8)="\0"x8 if $mode eq "downgrade" || $mode eq "legacy";
                                substr($_,$b+504,1)^="\x01" if $mode eq "complement";
                                if ($mode eq "upgrade") {
                                    my $crc=crc32(substr($_,$a,508));
                                    substr($_,$b+500,8)=pack("V2",$crc,4294967295-$crc)
                                }
                                for my $p ($a,$b) {
                                    substr($_,$p+508,4)=pack("V",crc32(substr($_,$p,508)))
                                }
                            ' "$variant" "$(((base+16)*512))" "$(((sector+16)*512))" "$disk"
                            cp "$disk" "$disk.expected"
                            local source=$base
                            if [[ $variant == legacy || $variant == upgrade ]]; then source=$sector; fi
                            dd if="$disk" of="$disk.expected" bs=512 skip="$source" seek=16 count=8 conv=notrunc 2>/dev/null
                            compare_disk
                        done
                        # Адрес выровнен, но кадр принадлежит оборванной записи.
                        cp "$dir/журнал-$n.raw" "$disk"
                        prepare_cold_read
                        perl -MCompress::Raw::Zlib=crc32 -0777 -i -pe '
                            BEGIN { ($pos,$lba)=splice @ARGV,0,2 }
                            substr($_,$pos+192,4)=pack("V",$lba);
                            substr($_,$pos+508,4)=pack("V",crc32(substr($_,$pos,508)))
                        ' "$(((sector+16)*512))" "$((base+17))" "$disk"
                        cp "$disk" "$disk.expected"
                        dd if="$disk" of="$disk.expected" bs=512 skip="$base" seek=16 count=8 conv=notrunc 2>/dev/null
                        compare_disk
                        # Пятое поколение исправно, но четвёртое потеряно.
                        cp "$dir/журнал-$n.raw" "$disk"
                        prepare_cold_read
                        perl -0777 -i -pe 'BEGIN {$pos=shift} substr($_,$pos,1)^="\x01"' "$(((base+16)*512+508))" "$disk"
                        cp "$disk" "$disk.expected"
                        dd if="$dir/третье-$n-split-3.raw" of="$disk.expected" bs=4096 skip=2 seek=2 count=1 conv=notrunc 2>/dev/null
                        compare_disk
                    fi
                )
            fi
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
