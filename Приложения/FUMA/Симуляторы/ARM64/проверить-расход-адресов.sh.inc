epoch=301
history_command first 2 "$epoch"
cp "$disk" "$expected"
dd if="$temp/history-bank" of="$expected" bs=512 seek=88 conv=notrunc 2>/dev/null
run_history_publication 0
cmp "$disk" "$expected"
check_published_history first 0 0
check_published_history second 0 4

history_command first 1 "$epoch"
cp "$disk" "$expected"
run_history_publication 0
/usr/bin/perl -MCompress::Raw::Zlib=crc32 -MMath::BigInt -e '
    sub address_window {
        my ($old,$new,$frequency,$start,$end)=map { Math::BigInt->new("$_") } @_;
        my $limit=Math::BigInt->new(2)->bpow(64);
        die "invalid address window" if $old<0 || $new<$old || $new>=$limit ||
            $frequency<=0 || $start<0 || $end<$start;
        my $growth=$new-$old;
        my $ticks=$end-$start;
        die "growth without elapsed ticks" if !$ticks && $growth;
        my $remaining=$limit-$new;
        return ($remaining,undef) unless $growth;
        my $seconds=$remaining*$ticks;
        $seconds->bdiv($growth*$frequency);
        return ($remaining,$seconds);
    }
    my ($empty,$empty_estimate)=address_window(4160,4160,100,10,10);
    my ($idle,$idle_estimate)=address_window(4160,4160,100,10,110);
    die "empty window" unless "$empty" eq "18446744073709547456" && $idle==$empty &&
        !defined($empty_estimate) && !defined($idle_estimate);
    my ($last,$last_estimate)=address_window("18446744073709551614","18446744073709551615",1,0,1);
    die "address limit" unless $last==1 && $last_estimate==1;
    die "accepted overflowing frontier" if eval { address_window(0,"18446744073709551616",1,0,1); 1 };
    die "accepted zero-duration growth" if eval { address_window(0,1,1,0,0); 1 };
    open(my $disk,"<:raw",$ARGV[0]) or die $!;
    seek($disk,83*512,0) or die $!;
    read($disk,my $record,512)==512 or die "length";
    my $metrics=substr($record,64,88);
    my ($magic,$epoch,$frequency,$start,$end,$old,$new,$physical,$useful,$reserved,$alignment)=unpack("a8 Q<10",$metrics);
    die "address counters" unless $magic eq "FUMALC02" && $epoch == $ARGV[1] &&
        $frequency>0 && $end>$start && $old==4160 && $new==8320 && $physical==12288;
    die "allocation breakdown" unless
        $useful==3*8+8*8+5*8 && $reserved==8*(512-8) && $alignment==0 &&
        $new-$old==$useful+$reserved+$alignment;
    die "publication crc" unless crc32(substr($record,0,508))==unpack("V",substr($record,508,4));
    open(my $reference,"<:raw",$ARGV[2]) or die $!;
    read($reference,my $expected,508)==508 or die "reference";
    substr($expected,64,88)=$metrics;
    open(my $out,">:raw",$ARGV[3]) or die $!;
    print {$out} $expected,pack("V",crc32($expected)) or die $!;
    close($out) or die $!;
    my ($remaining,$estimate)=address_window($old,$new,$frequency,$start,$end);
    die "journal remaining" unless "$remaining" eq "18446744073709543296" && defined($estimate);
    printf "Запас адресов: %s байт; оценка при темпе окна: %s с (вниз до целых)\n", $remaining,$estimate;
    my $seconds=($end-$start)/$frequency;
    printf "Эпоха %u: логический рост %u байт (%u полезных, %u резерва, %u выравнивания); запись банка %u байт; подготовка %.9f с; %.0f логических байт/с\n",
        $epoch,$new-$old,$useful,$reserved,$alignment,$physical,$seconds,($new-$old)/$seconds;
    open(my $window, ">", $ARGV[4]) or die $!;
    printf {$window} "%u\t%u\t%u\t%u\n", $old, $new, $end-$start, $frequency or die $!;
    close($window) or die $!;
' -- "$disk" "$epoch" "$temp/history-publication" "$temp/history-measured" "$temp/address-window"
IFS=$'\t' read -r old_frontier new_frontier ticks frequency < "$temp/address-window"
lead_seconds=${FUMA_ADDRESS_LEAD_SECONDS:-31536000}
decision=$("$probe" оценить-расход-адресов "$old_frontier" "$new_frontier" "$ticks" "$frequency" "$lead_seconds")
printf 'Запас на подготовку %s с: %s\n' "$lead_seconds" "$decision"
dd if="$temp/history-measured" of="$expected" bs=512 seek=83 conv=notrunc 2>/dev/null
cmp "$disk" "$expected"
check_published_history first 0 0
check_published_history second 0 0
printf 'Apple VM: счётчики опубликованы вместе с границей; оба адреса читаются после перезапуска\n'
