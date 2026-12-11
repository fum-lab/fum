#!/bin/bash
set -euo pipefail

[[ $# == 1 && $1 == /* && ! -e $1 && ! -L $1 ]] || {
    echo 'Укажите абсолютный путь к новому каталогу приёмки.' >&2
    exit 2
}
parent=$(cd -P "$(dirname "$1")" && pwd)
if git -C "$parent" rev-parse --git-dir >/dev/null 2>&1; then
    echo 'Каталог приёмки должен находиться вне Git.' >&2
    exit 2
fi
output="$parent/$(basename "$1")"
umask 077
mkdir "$output"
cd "$output"

sample_rate=24000
bytes_per_second=$((sample_rate * 2))
seconds=130
voice=Milena
starts=(2 62 122 130)
lines=(
    'В контрольном наборе девять измерений.'
    'Датчик не включён, а проба номер семь сохранена.'
    'Последняя реплика завершает проверку звукового тракта.'
)

dd if=/dev/zero of=эталон.pcm bs="$bytes_per_second" count="$seconds" 2>/dev/null
printf 'начало_отсчёта\tконец_отсчёта\tреплика\n' > интервалы.tsv
for i in "${!lines[@]}"; do
    /usr/bin/say -v "$voice" -r 145 -o "реплика-$i.aiff" "${lines[$i]}"
    ffmpeg -v error -i "реплика-$i.aiff" -ac 1 -ar "$sample_rate" -f s16le "реплика-$i.pcm"
    bytes=$(wc -c < "реплика-$i.pcm")
    start=${starts[$i]}
    limit=${starts[$((i + 1))]}
    [[ $bytes -gt 0 && $((bytes % 2)) == 0 && $bytes -le $(((limit - start) * bytes_per_second)) ]]
    dd if="реплика-$i.pcm" of=эталон.pcm bs="$bytes_per_second" seek="$start" conv=notrunc 2>/dev/null
    printf '%s\t%s\t%s\n' "$((start * sample_rate))" "$((start * sample_rate + bytes / 2))" "${lines[$i]}" >> интервалы.tsv
done

ffmpeg -v error -f lavfi -i "color=c=0x304050:s=320x180:r=2:d=$seconds" \
    -f s16le -ar "$sample_rate" -ac 1 -i эталон.pcm \
    -map 0:v:0 -map 1:a:0 -c:v ffv1 -c:a flac источник.mkv

shasum -a 256 источник.mkv > источник.sha256
ffmpeg -v error -i источник.mkv -map 0:a:0 -c:a pcm_s16le -f s16le декодировано.pcm
cmp эталон.pcm декодировано.pcm
[[ $(wc -c < декодировано.pcm) -eq $((bytes_per_second * seconds)) ]]
shasum -a 256 -c источник.sha256
shasum -a 256 эталон.pcm декодировано.pcm > звук.sha256
ffprobe -v error -show_entries stream=codec_type,codec_name,channels,sample_rate:format=duration -of json источник.mkv > потоки.json
ffmpeg -version > ffmpeg.txt
/usr/bin/sw_vers > macos.txt
printf 'PCM %s Гц, %s с, %s отсчётов. Декодирование побайтно совпало.\n' \
    "$sample_rate" "$seconds" "$((sample_rate * seconds))"
