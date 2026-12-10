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
/usr/bin/perl -MCompress::Raw::Zlib=crc32 -e '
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
    my $seconds=($end-$start)/$frequency;
    printf "Эпоха %u: логический рост %u байт (%u полезных, %u резерва, %u выравнивания); запись банка %u байт; подготовка %.9f с; %.0f логических байт/с\n",
        $epoch,$new-$old,$useful,$reserved,$alignment,$physical,$seconds,($new-$old)/$seconds;
' -- "$disk" "$epoch" "$temp/history-publication" "$temp/history-measured"
dd if="$temp/history-measured" of="$expected" bs=512 seek=83 conv=notrunc 2>/dev/null
cmp "$disk" "$expected"
check_published_history first 0 0
check_published_history second 0 0
printf 'Apple VM: счётчики опубликованы вместе с границей; оба адреса читаются после перезапуска\n'
