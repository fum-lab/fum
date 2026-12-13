#!/bin/bash
set -euo pipefail

[[ ( $# == 2 || ( $# == 3 && $3 == /* && -f $3 && -r $3 ) ) && $1 == /* && $2 == /* ]]
rv64=()
if [[ $# == 3 ]]; then rv64+=("$3"); fi
prepared=$1
output=$2
check="$(cd "$(dirname "$0")" && pwd -P)/проверить.sh"
(cd "$prepared" && shasum -a 256 window vz guest.Image seed.raw option-keyboard.json unix-replay | cmp - SHA256SUMS)
mkdir "$output"

expect_rejection() {
    local case_dir=$1 diagnostic=$2 status=0
    bash "$check" --vz-проверить-аккорд-сеанса "$case_dir" ${rv64[@]+"${rv64[@]}"} > "$case_dir/stdout" 2> "$case_dir/stderr" || status=$?
    [[ $status == 65 && ! -s $case_dir/stdout ]]
    printf '%s\n' "$diagnostic" | cmp - "$case_dir/stderr"
}

for order in 124 142 214 241 412 421 return; do
    case_dir="$output/$order"
    mkdir "$case_dir"
    cp "$prepared/seed.raw" "$case_dir/seed.raw"
    cp "$case_dir/seed.raw" "$case_dir/input.raw"
    /usr/bin/perl -e '
        my ($order) = @ARGV;
        my @reports;
        if ($order eq "return") {
            @reports = (pack("Q<C8", 0, 0, 0, 40, (0) x 5), "\0" x 16);
        } else {
            my @masks = (1, 3, 7);
            push @masks, ($masks[-1] ^ $_) for split //, $order;
            for my $mask (@masks) {
                my @keys = (($mask & 4 ? (13) : ()), ($mask & 1 ? (44) : ()));
                push @reports, pack("Q<C8", 0, $mask & 2 ? 8 : 0, 0, @keys, (0) x (6 - @keys));
            }
        }
        push @reports, pack("Q<2", 2, 0x78);
        print "FUMAINP2", pack("Q<", scalar @reports), @reports;
        print "\0" x (512 - 16 - 16 * @reports);
    ' "$order" | dd of="$case_dir/input.raw" bs=512 count=1 conv=notrunc 2>/dev/null
    cp "$case_dir/input.raw" "$case_dir/replay.raw"
    /usr/bin/perl -e 'alarm 20; exec @ARGV or die $!' "$prepared/vz" --проверить-arm64 \
        "$prepared/guest.Image" "$case_dir/replay.raw" --запись-и-графика |
        cmp <(printf 'FUMA:VZ:PSCI:OFF\n') -
    "$prepared/unix-replay" < "$case_dir/input.raw" > "$case_dir/unix.raw"
    cmp "$case_dir/replay.raw" "$case_dir/unix.raw"

    # Для синтетической проверки вход live берётся из результата Apple VM.
    cp "$case_dir/replay.raw" "$case_dir/live.raw"
    if [[ $order == return ]]; then
        cmp <(tail -c 3584 "$output/124/replay.raw") <(tail -c 3584 "$case_dir/replay.raw")
        expect_rejection "$case_dir" 'Ожидалось семь отчётов аккорда и контрольного символа'
    else
        {
            printf '7 '
            dd if="$case_dir/input.raw" bs=16 skip=1 count=7 2>/dev/null | shasum -a 256 | cut -d' ' -f1
        } > "$case_dir/live.raw.hid.sha256"
        bash "$check" --vz-проверить-аккорд-сеанса "$case_dir" ${rv64[@]+"${rv64[@]}"} |
            cmp <(printf 'FUMA:VZ:CHORD:OK\n') -
    fi
    printf 'FUMA:VZ:CHORD:SYNTHETIC:%s:OK\n' "$order"
done

# Сохраняем исходную последовательность HID, меняем x в снимке на y.
for fault in разошедшийся-диск неверный-снимок; do
    case_dir="$output/$fault"
    mkdir "$case_dir"
    for disk in seed live replay unix; do
        cp "$output/124/$disk.raw" "$case_dir/$disk.raw"
    done
    printf y | dd of="$case_dir/live.raw" bs=1 seek=1050 conv=notrunc 2>/dev/null
    if [[ $fault == неверный-снимок ]]; then
        cp "$case_dir/live.raw" "$case_dir/replay.raw"
        cp "$case_dir/live.raw" "$case_dir/unix.raw"
        expect_rejection "$case_dir" 'Снимок не совпадает с одним LF и символом x'
    else
        expect_rejection "$case_dir" 'Для проверки аккорда нужны три побайтно совпадающих диска.'
    fi
    printf 'FUMA:VZ:CHORD:SYNTHETIC:%s:OK\n' "$fault"
done

case_dir="$output/неверные-отчёты-окна"
mkdir "$case_dir"
for disk in seed live replay unix; do
    cp "$output/124/$disk.raw" "$case_dir/$disk.raw"
done
cp "$output/124/live.raw.hid.sha256" "$case_dir/live.raw.hid.sha256"
printf '6' | dd of="$case_dir/live.raw.hid.sha256" bs=1 count=1 conv=notrunc 2>/dev/null
expect_rejection "$case_dir" 'Отпечаток отчётов окна Apple VM не совпал с журналом гостя.'
printf 'FUMA:VZ:CHORD:SYNTHETIC:неверные-отчёты-окна:OK\n'
