#!/bin/bash
set -euo pipefail

[[ $# == 2 && $1 == /* && $2 == /* && -d $1 && ! -e $2 && ! -L $2 ]] || {
    echo 'Укажите абсолютные пути к каталогу сценария и новому каталогу выпуска.' >&2
    exit 2
}
dir=$(cd -P "$(dirname "$0")" && pwd)
scenario_dir=$(cd -P "$1" && pwd)
parent=$(cd -P "$(dirname "$2")" && pwd)
if git -C "$parent" rev-parse --git-dir >/dev/null 2>&1; then
    echo 'Каталог выпуска должен находиться вне Git.' >&2
    exit 2
fi
output="$parent/$(basename "$2")"
umask 077
(cd "$scenario_dir" && shasum -a 256 -c сценарий.sha256)
jq -e '.["схема"] == "fum.сценарий-интервью.1" and (.["реплики"] | length > 0) and
    all(.["реплики"][]; .["текст"] | type == "string" and length > 0 and length <= 70)' \
    "$scenario_dir/сценарий.json" >/dev/null
mkdir "$output"
cd "$output"

cp "$scenario_dir/сценарий.json" сценарий.json
cp "$dir/голос-пилота.json" голос.json
voice=$(jq -er '.["голос"]' голос.json)
rate=$(jq -er '.["темп"]' голос.json)
build_dir=$(mktemp -d)
trap 'rm -rf -- "$build_dir"' EXIT
build=(swift build --package-path "$dir" --scratch-path "$build_dir" --jobs 3)
"${build[@]}" --product fum-interview-avatar >&2
products=$("${build[@]}" --show-bin-path)
cp "$products/fum-interview-avatar" аватар

: > речь.pcm
: > шкала.jsonl
index=0
cursor=0
while IFS= read -r line; do
    text=$(jq -r '.["текст"]' <<< "$line")
    /usr/bin/say -v "$voice" -r "$rate" -o "фраза-$index.aiff" "$text"
    ffmpeg -v error -i "фраза-$index.aiff" -ar 24000 -ac 1 -c:a pcm_s16le -f s16le "фраза-$index.pcm"
    bytes=$(wc -c < "фраза-$index.pcm")
    [[ $bytes -gt 0 && $((bytes % 2)) == 0 ]]
    end=$((cursor + bytes / 2))
    jq -c --argjson start "$cursor" --argjson end "$end" \
        '{"номер": .["номер"], "начало": $start, "конец": $end, "текст": .["текст"],
         "отсчётыИсточника": .["отсчётыИсточника"]}' <<< "$line" >> шкала.jsonl
    cat "фраза-$index.pcm" >> речь.pcm
    dd if=/dev/zero bs=2000 count=12 2>/dev/null >> речь.pcm
    cursor=$((end + 12000))
    index=$((index + 1))
done < <(jq -c '.["реплики"][]' сценарий.json)
jq -s . шкала.jsonl > шкала.json
pad=$(((1000 - cursor % 1000) % 1000))
dd if=/dev/zero bs=2 count="$pad" 2>/dev/null >> речь.pcm
frames=$(((cursor + pad) / 1000))

# RGBA поступает из рисованного слоя напрямую. Мастер сохраняет PCM без потерь.
./аватар речь.pcm шкала.json "$dir/уровни-рта.json" | ffmpeg -v error \
    -f rawvideo -pixel_format rgba -video_size 640x360 -framerate 24 -i pipe:0 \
    -f s16le -ar 24000 -ac 1 -i речь.pcm \
    -map 0:v:0 -map 1:a:0 -map_metadata -1 -c:v ffv1 -pix_fmt bgra -threads 1 -c:a flac -fflags +bitexact мастер.mkv
ffmpeg -v error -i мастер.mkv -map 0:v:0 -map 0:a:0 -map_metadata -1 \
    -c:v libx264 -pix_fmt yuv420p -threads 1 -c:a aac -fflags +bitexact -movflags +faststart просмотр.mp4

for file in мастер.mkv просмотр.mp4; do
    [[ $(ffprobe -v error -select_streams v:0 -count_frames -show_entries stream=nb_read_frames \
        -of default=noprint_wrappers=1:nokey=1 "$file") == "$frames" ]]
    ffprobe -v error -show_entries stream=codec_type,codec_name,duration:format=duration -of json "$file" > "$file.json"
done
ffmpeg -v error -i мастер.mkv -map 0:a:0 -c:a pcm_s16le -f s16le pipe:1 | cmp речь.pcm -
sha() { shasum -a 256 "$1" | cut -d ' ' -f1; }
jq -S --arg scenario "$(sha сценарий.json)" --arg voice "$(sha голос.json)" \
    --arg avatar "$(sha "$dir/Аватар.swift")" --arg graph "$(sha "$dir/уровни-рта.json")" --arg timeline "$(sha шкала.json)" \
    --arg speech "$(sha речь.pcm)" --arg master "$(sha мастер.mkv)" --arg preview "$(sha просмотр.mp4)" \
    --argjson frames "$frames" --argjson samples "$((cursor + pad))" '
    {
        "схема": "fum.выпуск-видеопилота.2",
        "синтетическаяРедактура": true,
        "допуск": "локальная проверка",
        "источникSHA256": .["источникSHA256"],
        "источникPCMSHA256": .["источникPCMSHA256"],
        "гипотезаSHA256": .["гипотезаSHA256"],
        "редактураSHA256": .["редактураSHA256"],
        "сценарийSHA256": $scenario,
        "внешностьSHA256": $avatar,
        "графРтаSHA256": $graph,
        "профильГолосаSHA256": $voice,
        "шкалаSHA256": $timeline,
        "речьPCMSHA256": $speech,
        "отсчётовРечи": $samples,
        "кадров": $frames,
        "мастерSHA256": $master,
        "копияПросмотраSHA256": $preview
    }
' сценарий.json > происхождение.json
shasum -a 256 сценарий.json голос.json шкала.json происхождение.json речь.pcm фраза-*.pcm мастер.mkv просмотр.mp4 > выпуск.sha256
shasum -a 256 "$dir/Аватар.swift" "$dir/Package.swift" "$dir/уровни-рта.json" "$dir/собрать-выпуск.sh" > рецепт.sha256
/usr/bin/sw_vers > macos.txt
ffmpeg -version > ffmpeg.txt
printf 'Озвучено реплик: %s. Кадров: %s. PCM-отсчётов: %s.\n' "$index" "$frames" "$((cursor + pad))"
