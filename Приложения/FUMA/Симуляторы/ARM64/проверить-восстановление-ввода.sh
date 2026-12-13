#!/bin/bash
set -euo pipefail
umask 077
[[ $# == 1 && $1 == /* ]] || exit 2
mkdir "$1"
export FUMA_A64_OUTPUT="$1"
own=$(cd "$(dirname "$0")" && pwd -P)
# Первый байт «ё» завершает сектор. Второй начинает следующий.
sample() {
    /usr/bin/perl -e '
        my ($profile, $caret) = @ARGV;
        my $body = $profile == 2 ? ("x" x 511) . "\xd1\x91" . ("y" x 4096) : "\xd1\x91";
        my $frame = pack("Q<3", 0, 1, 1) . ("\0" x 488);
        substr($frame, 470, 1) = chr($profile);
        if ($profile == 2) {
            substr($frame, 24, 8) = pack("Q<", $caret);
            print $frame, $body;
        } else {
            substr($frame, 24, 3) = chr(2) . $body;
            substr($frame, 468, 1) = chr($caret + 1);
            print $frame;
        }
    ' "$1" "$2" > "$FUMA_A64_OUTPUT/sample.raw"
    local status=0
    bash "$own/проверить.sh" --vz-восстановить-ввод "$FUMA_A64_OUTPUT/sample.raw" \
        > "$FUMA_A64_OUTPUT/$1-$2.log" 2>&1 || status=$?
    [[ $status == "$3" ]]
    grep -q '^FUMA:VZ:PSCI:OFF' "$FUMA_A64_OUTPUT/$1-$2.log"
    if [[ $3 == 1 ]]; then
        grep -q "^FUMA:VZ:INPUT:REJECTED $4$" "$FUMA_A64_OUTPUT/$1-$2.log"
    fi
}
sample 0 0 0
sample 1 2 0
sample 1 1 1 2
sample 2 511 0
sample 2 512 1 2
sample 2 513 0
sample 2 4609 0
sample 2 4610 1 2
sample 5 0 1 1
echo FUMA:VZ:INPUT:CARET:OK
