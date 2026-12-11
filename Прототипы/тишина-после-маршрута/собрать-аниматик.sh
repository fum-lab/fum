#!/bin/bash
set -euo pipefail

source_dir=$(cd "$(dirname "$0")" && pwd -P)
if [[ $# != 1 || -e $1 ]]; then
    echo 'Укажите новый выходной каталог.' >&2
    exit 2
fi
mkdir "$1"
out=$(cd "$1" && pwd -P)

# Таймкоды монтажа берутся из сценария.
awk -F '|' '
function seconds(time, parts) {
    if (time !~ /^[0-9]+:[0-5][0-9]$/) exit 1
    split(time, parts, ":")
    return parts[1]*60 + parts[2]
}
/^\| [0-9][0-9] \|/ {
    number = $2 + 0
    gsub(/ /, "", $3)
    split($3, times, "–")
    start = seconds(times[1])
    end = seconds(times[2])
    if (number != ++count || start != previous || end <= start) exit 1
    printf "%02d %d\n", number, end-start
    previous = end
}
END { if (count != 16 || previous != 272) exit 1 }
' "$source_dir/сценарий.md" > "$out/длительности.txt"

swift -swift-version 6 -strict-concurrency=complete "$source_dir/Кадры.swift" "$out/кадры"
font=$(fc-match -f '%{file}' Verdana)
test -f "$font"
while read -r number duration; do
    magick -font "$font" "$out/кадры/$number.svg" "$out/кадры/$number.png"
    filters=format=yuv420p
    if [[ $number == 16 ]]; then
        filters+=,fade=t=out:st=5:d=3
    fi
    ffmpeg -nostdin -v error -loop 1 -framerate 24 -i "$out/кадры/$number.png" \
        -t "$duration" -vf "$filters" -c:v libx264 -preset ultrafast -crf 18 \
        "$out/кадры/$number.mp4"
    printf "file 'кадры/%s.mp4'\n" "$number"
done < "$out/длительности.txt" > "$out/монтаж.ffconcat"

# Детерминированный синтез. Компоненты имитируют ветер, электромотор,
# предупреждение и щелчки. Частоты заданы в герцах, отметки в секундах.
wind='0.025*sin(2*PI*57*t+8*sin(2*PI*0.19*t))*sin(2*PI*71*t+6*sin(2*PI*0.11*t))'
motor='0.06*(between(t,8,19)+between(t,43,51)+between(t,56,70)+between(t,156,169)+between(t,235,247))*sin(2*PI*(83*t+0.38*t*t))'
fan='0.018*between(t,67,156)*sin(2*PI*113*t+3*sin(2*PI*0.8*t))'
signal='0.14*(between(t,18,18.16)+between(t,18.3,18.46)+between(t,66,66.16)+between(t,66.3,66.46)+between(t,132,132.45)+between(t,151,151.16)+between(t,242,242.2))*sin(2*PI*660*t)'
click='0.17*(between(t,54,54.05)+between(t,101,101.05)+between(t,191,191.05)+between(t,204,204.05)+between(t,250,250.05))*sin(2*PI*1300*t)'
ffmpeg -nostdin -v error -f concat -safe 0 -i "$out/монтаж.ffconcat" \
    -f lavfi -i "aevalsrc='$wind+$motor+$fan+$signal+$click':s=48000:d=272" \
    -map 0:v:0 -map 1:a:0 -c:v copy -c:a aac -b:a 128k -movflags +faststart \
    "$out/Тишина-после-маршрута.mp4"

ffprobe -v error -show_entries stream=codec_type,duration,nb_frames \
    -of json "$out/Тишина-после-маршрута.mp4"
