#!/bin/bash
set -euo pipefail

[[ $# == 2 && $1 == /* && $2 == /* ]]
prepared=$1
output=$2
check="$(cd "$(dirname "$0")" && pwd -P)/проверить.sh"
(cd "$prepared" && shasum -a 256 window vz guest.Image seed.raw option-keyboard.json unix-replay | cmp - SHA256SUMS)
mkdir "$output"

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
        status=0
        bash "$check" --vz-проверить-аккорд-сеанса "$case_dir" > "$case_dir/stdout" 2> "$case_dir/stderr" || status=$?
        [[ $status == 65 && ! -s $case_dir/stdout ]]
        grep -Fx 'Ожидалось семь отчётов аккорда и контрольного символа' "$case_dir/stderr"
    else
        bash "$check" --vz-проверить-аккорд-сеанса "$case_dir" |
            cmp <(printf 'FUMA:VZ:CHORD:OK\n') -
    fi
    printf 'FUMA:VZ:CHORD:SYNTHETIC:%s:OK\n' "$order"
done
