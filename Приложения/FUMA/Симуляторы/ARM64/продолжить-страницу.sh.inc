# Эталон выводится из A и номера шага независимо от промежуточных страниц гостя.
extension_reference() {
    /usr/bin/perl -MCompress::Raw::Zlib=crc32 -0777 -ne '
    die "page size" unless length==4096;
    my $n=$ARGV[1];
    my @a=unpack("Q<*",$_);
    my $previous=pack("Q<*",map { $_+($n-1) } @a);
    my $b=pack("Q<*",map { $_+$n } @a);
    my $base=0x123456789000;
    open(my $out,">:raw",$ARGV[0]) or die $!;
    print {$out} $b or die $!;
    close($out) or die $!;
    print "FUMADD01",pack("Q<3 V2",($n==1 ? $base : $base+4096*$n),$base+4096*($n+1),4120,crc32($previous),crc32($b)),"\0"x472;
    exit;
' "$temp/auto-verified-page" "$temp/extension-b" "$1" > "$temp/extension-rule"
}

extension_operation_reference() {
    cp "$temp/extension-b" "$temp/operation-parent"
    /usr/bin/perl -MCompress::Raw::Zlib=crc32 -0777 -ne '
        my ($out,$n,$op,$arg)=@ARGV;
        my @words=unpack("Q<*",$_);
        die "reference" unless @words==512 && ($op==1 || $op==2);
        my $next=pack("Q<*",map { $op==1 ? $_+$arg : $_^$arg } @words);
        my $va=0x123456789000+4096*$n;
        my $prefix=($op==1 ? "FUM+" : "FUM^").pack("VQ<2",$arg,$va,$va+4096);
        print $prefix,pack("V4",4120,crc32($prefix),crc32($_),crc32($next)),"\0"x472;
        open(my $file,">:raw",$out) or die $!;
        print {$file} $next or die $!;
        close($file) or die $!;
        exit;
    ' "$temp/extension-b" "$temp/extension-next" "$@" > "$temp/extension-rule"
    mv "$temp/extension-next" "$temp/extension-b"
}

extension_witness() {
    /usr/bin/perl -0777 -i -pe '
        BEGIN { $depth=shift @ARGV }
        substr($_,6*512,512)="FUMEND02".pack("V",$depth).substr($_,4*512+1020,4).("\0"x496);
    ' "$2" "$1"
}

extension_check() {
    local step=$1 action=$2 count=$3 depth=$4 sector=$5 reason=0 status
    # Новый процесс VZ не получает готовый результат от предыдущего запуска.
    local answer=88
    if [[ $step == *compact* ]]; then answer=8; fi
    dd if=/dev/zero of="$disk" bs=512 count=9 seek="$answer" conv=notrunc 2>/dev/null
    /usr/bin/perl -e 'print pack("V5",$ARGV[1],0,$ARGV[0],$ARGV[2],$ARGV[3])' "$action" "$count" "$depth" "${6:-0}" |
        dd of="$disk" bs=1 seek=72 conv=notrunc 2>/dev/null
    if [[ $action == 6 || $action == 7 ]]; then
        /usr/bin/perl -e 'print pack("Q<V3",@ARGV)' "$7" "$8" "${9:-0}" "${10:-0}" |
            dd of="$disk" bs=1 seek=96 conv=notrunc 2>/dev/null
    fi
    cp "$disk" "$expected"
    if [[ $step == publish-b || $step == stop-after || $step == compact-stop-after || $step == compact-witness-interrupt || $step == append-* ]]; then
        dd if="$temp/extension-rule" of="$expected" bs=512 seek="$sector" conv=notrunc 2>/dev/null
        if [[ $step == append-compact-witness-* ]]; then
            extension_witness "$expected" "$((page_chain_length+sector-16))"
        fi
    fi
    if [[ $step == compact-witness-interrupt || $step == compact-pending-before ]]; then
        printf 'FUMPEN02' | dd of="$expected" bs=1 seek=3072 conv=notrunc 2>/dev/null
        dd if="$temp/extension-rule" of="$expected" bs=1 count=40 seek=3088 conv=notrunc 2>/dev/null
    elif [[ $step == compact-recover-* ]]; then
        extension_witness "$expected" "$((page_chain_length+sector-16))"
    fi
    status=0
    guest_pages > "$temp/auto.stdout" 2> "$temp/auto.stderr" || status=$?
    [[ $status == 0 && ! -s "$temp/auto.stderr" ]] || exit 1
    cmp <(printf 'FUMA:VZ:PSCI:OFF\n') "$temp/auto.stdout"
    case "$step" in
        duplicate-*|corrupt-*|missing-b|invalid-compact-*|gap-compact-*|full-compact-*|lost-compact-*|key-compact-*)
            reason=1
            if [[ $step != duplicate-* ]]; then reason=2; fi
            if [[ $step == invalid-compact-* ]]; then reason=3; fi
            if [[ $step == gap-compact-* ]]; then reason=4; fi
            if [[ $step == full-compact-* ]]; then reason=5; fi
            if [[ $step == lost-compact-* ]]; then reason=6; fi
            if [[ $step == key-compact-* ]]; then reason=7; fi
            /usr/bin/perl -e 'print "FUMREJ02",pack("V",$ARGV[0])' "$reason" |
                dd of="$expected" bs=512 seek=$((answer+8)) conv=notrunc 2>/dev/null ;;
        before|stop-before|stop-after|compact-stop-before|compact-stop-after|compact-witness-interrupt|compact-pending-before) ;;
        *) dd if="$temp/extension-b" of="$expected" bs=512 seek="$answer" conv=notrunc 2>/dev/null ;;
    esac
    cmp "$expected" "$disk" >&2 || { printf 'Ошибка сверки диска: %s\n' "$step" >&2; exit 1; }
    if [[ ${6:-0} != 0 ]]; then count=$((2*count)); fi
    if [[ $answer == 8 ]]; then
        [[ $(wc -c < "$disk") -eq 16384 ]] || exit 1
    fi
    record_cache_result "$step" "$status" "$count" "$reason"
}

extension_reference 1
cp "$disk" "$temp/extension-start"
for step in stop-before before missing-b stop-after cold-after publish-b cold-b duplicate-b corrupt-b cold-again recompute-a; do
    count=0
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
    extension_check "$step" "$action" "$count" 0 87
done

if ((page_chain_length > 1)); then
    cp "$temp/extension-valid" "$disk"
    for ((n=2; n<=page_chain_length; n++)); do
        extension_reference "$n"
        extension_check "append-$n" 2 0 "$n" "$((95+n))"
    done
    extension_check "cold-$page_chain_length" 3 0 "$page_chain_length" 0
    extension_check "duplicate-$page_chain_length" 2 0 "$page_chain_length" 0
    middle=$(((page_chain_length+1)/2))
    if ((page_chain_length>=4)); then
        extension_reference "$middle"
        extension_check "fault-$middle" 3 0 "$page_chain_length" 0 "$middle"
        cp "$disk" "$temp/chain-cached"
        /usr/bin/perl -0777 -i -pe 'substr($_,40*512+100,1) ^= "\x01"' "$disk"
        extension_check "fault-damaged-$middle" 3 8 "$page_chain_length" 0 "$middle"
        dd if=/dev/zero of="$disk" bs=512 count=8 seek=40 conv=notrunc 2>/dev/null
        dd if=/dev/zero of="$disk" bs=512 count=1 seek=86 conv=notrunc 2>/dev/null
        extension_check "fault-recompute-$middle" 3 8 "$page_chain_length" 0 "$middle"
        # Убираем также исходный результат из истории, сохраняя адрес записи.
        /usr/bin/perl -MCompress::Raw::Zlib=crc32 -0777 -i -pe '
            my $bank=56*512;
            my $header=82*512;
            my $result=$bank+4120;
            substr($_,8*512,4096)="\0"x4096;
            die "unexpected offset" unless unpack("Q<",substr($_,$result+32,8))==24;
            substr($_,$result+32,8)="\xff"x8;
            substr($_,$bank+24,4096)="\0"x4096;
            my $data=$_;
            substr($_,$header+16,12)=pack("V3",map {crc32(substr($data,$bank+4096*$_,4096))} 0..2);
            substr($_,$header+508,4)=pack("V",crc32(substr($_,$header,508)));
        ' "$disk"
        /usr/bin/perl -0777 -e '
            my $page=<>;
            die "bad reference" unless length($page)==4096;
            while (<>) { my $pos=index($_,$page); die "page still present at $pos in $ARGV" if $pos>=0 }
        ' "$temp/auto-verified-page" "$disk" "$output/$page_image.Image"
        extension_check "fault-recipe-$middle" 3 8 "$page_chain_length" 0 "$middle"
        cp "$disk" "$temp/chain-unpacked"
        /usr/bin/perl -MCompress::Raw::Zlib=crc32 -0777 -ne '
            my $n=$ARGV[0];
            my $body=substr($_,56*512,24).substr($_,56*512+4120,40);
            for my $i (1..$n) {
                my $sector=$i==1 ? 87 : 95+$i;
                my $rule=substr($_,$sector*512,512);
                die "rule" unless substr($rule,0,8) eq "FUMADD01" && substr($rule,40) eq "\0"x472;
                $body.=substr($rule,0,40);
            }
            my $packed="FUMCHN01".pack("V2",$n,0).$body;
            $packed.="\0"x(1020-length($packed));
            $packed.=pack("V",crc32($packed));
            my $disk=substr($_,0,2048).$packed.("\0"x(18*512)).substr($_,24*512,4096);
            substr($disk,92,4)=pack("V",1);
            die "size" unless length($disk)==32*512;
            print $disk;
            exit;
        ' "$temp/chain-unpacked" "$page_chain_length" > "$disk"
        cp "$disk" "$output/chain-compact.raw"
        extension_check "compact-fault-$middle" 3 8 "$page_chain_length" 0 "$middle"
        extension_check invalid-compact-depth 3 0 "$((page_chain_length+8))" 0
        /usr/bin/perl -0777 -i -pe 'substr($_,4*512+80,1) ^= "\x01"' "$disk"
        extension_check invalid-compact-crc 3 0 "$page_chain_length" 0
        cp "$output/chain-compact.raw" "$disk"
        extension_check invalid-compact-prefix 2 0 "$page_chain_length" 0
        extension_check corrupt-compact-gap 2 8 "$((page_chain_length+2))" 0
        depth=$((page_chain_length+1))
        extension_reference "$depth"
        extension_check compact-stop-before 4 8 "$depth" 17
        extension_check corrupt-compact-unpublished 3 8 "$depth" 0
        extension_check compact-stop-after 5 8 "$depth" 17
        extension_check compact-cold-after 3 8 "$depth" 0
        cp "$output/chain-compact.raw" "$disk"
        for ((n=1; n<=7; n++)); do
            depth=$((page_chain_length+n))
            extension_reference "$depth"
            extension_check "append-compact-$depth" 2 8 "$depth" "$((16+n))"
        done
        extension_check duplicate-compact 2 8 "$depth" 0
        extension_check cold-compact 3 8 "$depth" 0
        cp "$disk" "$output/chain-continued.raw"
        extension_check invalid-compact-full 2 0 "$((depth+1))" 0
        extension_reference "$((depth-3))"
        extension_check compact-revisit 3 8 "$depth" 0 "$((depth-3))"
        /usr/bin/perl -0777 -i -pe 'substr($_,18*512+36,1) ^= "\x01"' "$disk"
        extension_check corrupt-compact-tail 3 8 "$depth" 0
        extension_reference "$page_chain_length"
        extension_check compact-prefix 3 8 "$page_chain_length" 0
        # Номер шага остаётся только у независимого эталона хоста.
        cp "$output/chain-compact.raw" "$disk"
        extension_check compact-auto-base 3 8 0 0
        for ((n=1; n<=7; n++)); do
            extension_reference "$((page_chain_length+n))"
            extension_check "append-compact-auto-$n" 2 8 0 "$((16+n))"
            if ((n==2)); then cp "$disk" "$temp/auto-two.raw"; fi
        done
        extension_check full-compact-auto 2 0 0 0
        extension_check compact-auto-cold 3 8 0 0
        cmp <(dd if="$disk" bs=512 skip=17 count=7 2>/dev/null) \
            <(dd if="$output/chain-continued.raw" bs=512 skip=17 count=7 2>/dev/null)
        cp "$temp/auto-two.raw" "$disk"
        printf '\001' | dd of="$disk" bs=1 seek=$((23*512+511)) conv=notrunc 2>/dev/null
        extension_check gap-compact-auto 2 0 0 0
        extension_check gap-compact-read 3 0 0 0
        cp "$temp/auto-two.raw" "$disk"
        /usr/bin/perl -0777 -i -pe 'substr($_,18*512+36,1) ^= "\x01"' "$disk"
        extension_check corrupt-compact-auto 2 8 0 0
        extension_check corrupt-compact-read 3 8 0 0
        cp "$output/chain-compact.raw" "$disk"
        /usr/bin/perl -MCompress::Raw::Zlib=crc32 -0777 -i -pe '
            substr($_,4*512,8)="FUMCHN02";
            substr($_,4*512+1020,4)=pack("V",crc32(substr($_,4*512,1020)));
        ' "$disk"
        extension_witness "$disk" "$page_chain_length"
        cp "$disk" "$output/chain-witness.raw"
        extension_reference "$page_chain_length"
        extension_check compact-witness-base 3 8 0 0
        extension_reference "$((page_chain_length+1))"
        extension_check compact-witness-interrupt 5 8 0 17
        cp "$disk" "$temp/pending.raw"
        extension_check lost-compact-wrong-depth 2 0 "$((page_chain_length+2))" 0
        extension_check lost-compact-pending-read 3 0 0 0
        extension_check compact-recover-first 2 8 0 17
        extension_check compact-confirm-first 3 8 0 0
        extension_reference "$((page_chain_length+2))"
        extension_check append-compact-witness-next 2 8 0 18
        cp "$temp/pending.raw" "$disk"
        /usr/bin/perl -0777 -i -pe 'substr($_,17*512+36,1) ^= "\x01"' "$disk"
        extension_check corrupt-compact-pending 2 8 0 0
        cp "$temp/pending.raw" "$disk"
        /usr/bin/perl -0777 -i -pe 'substr($_,3088+36,1) ^= "\x01"' "$disk"
        extension_check corrupt-compact-intent 2 8 0 0
        cp "$output/chain-witness.raw" "$disk"
        extension_reference "$((page_chain_length+1))"
        extension_check compact-pending-before 4 8 0 0
        extension_check append-compact-witness-retry 2 8 0 17
        cp "$output/chain-witness.raw" "$disk"
        for n in 1 2; do
            extension_reference "$((page_chain_length+n))"
            extension_check "append-compact-witness-$n" 2 8 0 "$((16+n))"
        done
        extension_check compact-witness-cold 3 8 0 0
        cp "$disk" "$temp/witness-two.raw"
        dd if=/dev/zero of="$disk" bs=512 count=1 seek=18 conv=notrunc 2>/dev/null
        extension_check lost-compact-append 2 0 0 0
        extension_check lost-compact-read 3 0 0 0
        extension_check lost-compact-explicit 2 0 "$((page_chain_length+2))" 0
        dd if=/dev/zero of="$disk" bs=512 count=1 seek=17 conv=notrunc 2>/dev/null
        extension_check lost-compact-all 2 0 0 0
        cp "$temp/witness-two.raw" "$disk"
        extension_witness "$disk" "$((page_chain_length+1))"
        extension_check lost-compact-stale 2 0 0 0
        dd if=/dev/zero of="$disk" bs=512 count=1 seek=6 conv=notrunc 2>/dev/null
        extension_check lost-compact-witness 3 0 0 0
        extension_witness "$disk" "$((page_chain_length+2))"
        /usr/bin/perl -0777 -i -pe 'substr($_,6*512+12,1) ^= "\x01"' "$disk"
        extension_check lost-compact-binding 2 0 0 0
        cp "$output/chain-witness.raw" "$disk"
        parent_va=$((0x123456789000+(page_chain_length+1)*4096))
        binding=$(/usr/bin/perl -0777 -ne 'print unpack("V",substr($_,4*512+1020,4))' "$disk")
        extension_reference "$((page_chain_length+1))"
        extension_check append-compact-witness-key 6 8 0 17 0 "$parent_va" "$binding"
        cp "$disk" "$temp/key-confirmed.raw"
        # Каждый запуск очищает ответ. Тот же запрос должен вернуть прежние байты.
        extension_check compact-key-repeat 6 8 0 0 0 "$parent_va" "$binding"
        cmp "$disk" "$temp/key-confirmed.raw"
        extension_check key-compact-binding 6 0 0 0 0 "$parent_va" "$((binding^1))"
        extension_check key-compact-unaligned 6 0 0 0 0 "$((parent_va+1))" "$binding"
        extension_check key-compact-future 6 0 0 0 0 "$((parent_va+8192))" "$binding"
        extension_reference "$((page_chain_length+2))"
        extension_check append-compact-witness-next-key 6 8 0 18 0 "$((parent_va+4096))" "$binding"
        extension_reference "$((page_chain_length+1))"
        extension_check compact-key-late 6 8 0 0 0 "$parent_va" "$binding"
        cp "$temp/pending.raw" "$disk"
        extension_check key-compact-pending 6 0 0 0 0 "$((parent_va+4096))" "$binding"
        extension_check compact-recover-key 6 8 0 17 0 "$parent_va" "$binding"
        cmp "$disk" "$temp/key-confirmed.raw"
        cp "$output/chain-witness.raw" "$disk"
        extension_reference "$page_chain_length"
        operation_script="$repo/Приложения/FUMA/Симуляторы/ARM64/сверить-операцию-страницы.sh"
        bash "$operation_script" "${probe%/*}" "$temp/operation"
        compare_guest_operation() {
            dd if="$disk" bs=512 skip=8 count=8 of="$temp/operation-answer" 2>/dev/null
            bash "$operation_script" "${probe%/*}" "$temp/operation" "$1" "$2" "$temp/operation-parent" "$temp/operation-answer"
        }
        extension_operation_reference "$((page_chain_length+1))" 1 0
        extension_check append-compact-witness-add-zero 7 8 0 17 0 "$parent_va" "$binding" 1 0
        compare_guest_operation 1 0
        extension_check key-compact-same-result 7 8 0 0 0 "$parent_va" "$binding" 2 0
        extension_check key-compact-other-input 7 8 0 0 0 "$parent_va" "$binding" 1 1
        extension_check key-compact-unknown 7 0 0 0 0 "$parent_va" "$binding" 3 0
        extension_check compact-repeat-add 7 8 0 0 0 "$parent_va" "$binding" 1 0
        cp "$temp/extension-b" "$temp/first-operation"
        extension_operation_reference "$((page_chain_length+2))" 2 4294967295
        extension_check append-compact-witness-xor 7 8 0 18 0 "$((parent_va+4096))" "$binding" 2 4294967295
        compare_guest_operation 2 4294967295
        cp "$disk" "$temp/xor-confirmed.raw"
        # Воспроизводим границу после записи XOR до подтверждения длины.
        extension_witness "$disk" "$((page_chain_length+1))"
        printf 'FUMPEN02' | dd of="$disk" bs=1 seek=3072 conv=notrunc 2>/dev/null
        dd if="$temp/extension-rule" of="$disk" bs=1 count=40 seek=3088 conv=notrunc 2>/dev/null
        extension_check corrupt-compact-pending-argument 7 8 0 0 0 "$((parent_va+4096))" "$binding" 2 2147483647
        extension_check compact-recover-xor 7 8 0 18 0 "$((parent_va+4096))" "$binding" 2 4294967295
        cmp "$disk" "$temp/xor-confirmed.raw"
        compare_guest_operation 2 4294967295
        extension_operation_reference "$((page_chain_length+3))" 1 37
        extension_check append-compact-witness-add 7 8 0 19 0 "$((parent_va+8192))" "$binding" 1 37
        compare_guest_operation 1 37
        extension_check compact-mixed-cold 3 8 0 0
        compare_guest_operation 1 37
        extension_check key-compact-legacy-mixed 6 8 0 0 0 "$parent_va" "$binding"
        cp "$temp/first-operation" "$temp/extension-b"
        extension_check compact-mixed-late 7 8 0 0 0 "$parent_va" "$binding" 1 0
        extension_check compact-mixed-fault 3 8 0 0 "$((page_chain_length+1))"
        printf '^' | dd of="$disk" bs=1 seek=$((17*512+3)) conv=notrunc 2>/dev/null
        extension_check corrupt-compact-same-result 3 8 0 0
        cp "$temp/chain-unpacked" "$disk"
        # Подмена контрольной суммы A в первом правиле обязана прервать цепочку.
        /usr/bin/perl -0777 -i -pe 'substr($_,87*512+32,1) ^= "\x01"' "$disk"
        extension_check corrupt-recipe-parent 3 8 "$page_chain_length" 0
        cp "$temp/chain-cached" "$disk"
    fi
    cp "$disk" "$temp/chain-valid"
    sector=$((95+middle))
    if ((middle==1)); then sector=87; fi
    printf '\001' | dd of="$disk" bs=1 seek=$((sector*512+16)) conv=notrunc 2>/dev/null
    extension_check "corrupt-$middle" 3 0 "$page_chain_length" 0
    if ((middle > 1)); then
        extension_reference 1
        extension_check early-intact 3 0 1 0
    fi
    cp "$temp/chain-valid" "$disk"
    extension_reference "$middle"
    extension_check "return-$middle" 3 0 "$middle" 0
    if ((middle > 1)); then
        extension_reference 1
        extension_check return-1 3 0 1 0
    fi
fi
