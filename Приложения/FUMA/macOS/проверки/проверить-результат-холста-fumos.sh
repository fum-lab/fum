#!/bin/bash
set -euo pipefail

[[ $# == 2 && $1 == /*.app && $2 == /* && ! -e $2 ]] || exit 2
editor="$1/Contents/MacOS/fum-text-window"
[[ -x $editor ]] || exit 2
/usr/bin/codesign --verify --deep --strict "$1"
mkdir -p "$2/history"

offer() {
    local base=$1 request=$2 format=$3 text=$4 address=${5:-}
    if [[ -z $address ]]; then
        address="sha256:$(printf '%s' "$text" | shasum -a 256 | cut -d' ' -f1)"
    fi
    jq -cn --argjson base "$base" --argjson request "$request" --arg format "$format" \
      --arg text "$text" --arg address "$address" '
       {
        "предложение":{"основание":$base,"запрос":$request,"ресурс":{"адрес":$address,"формат":$format}},
        "текст":$text}'
}
offer_png() {
    local payload=$1 hash
    hash=$(printf '%s' "$payload" | /usr/bin/base64 -D | shasum -a 256 | cut -d' ' -f1)
    jq -cn --arg payload "$payload" --arg address "sha256:$hash" '
      {"предложение":{"основание":1,"запрос":21,"ресурс":{"адрес":$address,"формат":"image/png"}},
       "байты":$payload}'
}

# Тот же рисунок 2×2 с текстовым блоком, превышающим предел JSONL.
printf '%s' 'iVBORw0KGgoAAAANSUhEUgAAAAIAAAACCAIAAAD91JpzAAAAEklEQVR4nGP4z8DAAMIM/4EAAB/uBfsL2WiLAAAAAElFTkSuQmCC' |
    /usr/bin/base64 -D | /usr/bin/perl -MCompress::Raw::Zlib=crc32 -0777 -pe '
        my $data = "tEXtComment\0" . ("x" x 9000);
        substr($_, -12, 0) = pack("N", length($data) - 4) . $data . pack("N", crc32($data));
    ' > "$2/ресурс.png"
[[ $(wc -c < "$2/ресурс.png") -gt 8192 ]]
import_resource() {
    "$editor" --импортировать-ресурс-холста-fumos-unix "$2" --история "$1"
}
import_resource "$2/history" "$2/ресурс.png" > "$2/адрес-1" &
first=$!
import_resource "$2/history" "$2/ресурс.png" > "$2/адрес-2" &
second=$!
wait "$first"
wait "$second"
cmp "$2/адрес-1" "$2/адрес-2"
address=$(cat "$2/адрес-1")
[[ "$address" == "sha256:$(shasum -a 256 < "$2/ресурс.png" | cut -d' ' -f1)" ]]

ffmpeg -v error -f lavfi -i 'color=c=red:s=16x16:r=4:d=1' \
    -f lavfi -i 'color=c=blue:s=16x16:r=4:d=1' \
    -filter_complex '[0:v][1:v]concat=n=2:v=1:a=0' -threads 1 -c:v libx264 \
    -pix_fmt yuv420p -movflags +faststart "$2/ресурс.mp4"
video_address=$(import_resource "$2/history" "$2/ресурс.mp4")
ffmpeg -v error -f lavfi -i 'sine=frequency=440:sample_rate=44100:duration=1' \
    -threads 1 -c:a flac "$2/ресурс.flac"
audio_address=$(import_resource "$2/history" "$2/ресурс.flac")
cat > "$2/ресурс.obj" <<'OBJ'
v -1 -1 -1
v 1 -1 -1
v 1 1 -1
v -1 1 -1
v -1 -1 1
v 1 -1 1
v 1 1 1
v -1 1 1
f 1 2 3
f 1 3 4
f 5 7 6
f 5 8 7
f 1 5 6
f 1 6 2
f 2 6 7
f 2 7 3
f 3 7 8
f 3 8 4
f -5 -1 -4
f -5 -4 -8
OBJ
model_address=$(import_resource "$2/history" "$2/ресурс.obj")
printf 'v 0 0 0\nf 1 2 3\n' > "$2/неверная.obj"
invalid_model_address=$(import_resource "$2/history" "$2/неверная.obj")
first_text=$'Первый результат 🙂.\nСледующая строка содержит табуляцию:\tтекст.\nЗдесь ответ продолжается обычными словами, чтобы проверить перенос и восстановление исходных байтов.'
{
    offer 0 21 text/plain "$first_text"
    offer 1 20 text/plain 'Запоздалый результат'
    offer 0 21 text/plain 'Результат со старым основанием'
    offer 1 21 model/gltf-binary 'Ресурс модели'
    offer 1 21 text/plain 'Ошибка адреса' sha256:0000
    offer_png 'eA=='
    jq -cn --arg address "$address" '
      {"предложение":{"основание":1,"запрос":21,"ресурс":{"адрес":$address,"формат":"image/png"}}}'
    jq -cn --arg address "$video_address" '
      {"предложение":{"основание":2,"запрос":21,"ресурс":{"адрес":$address,"формат":"video/mp4"}}}'
    jq -cn --arg address "$audio_address" '
      {"предложение":{"основание":3,"запрос":21,"ресурс":{"адрес":$address,"формат":"audio/flac"}}}'
    for obj_address in "$invalid_model_address" "$model_address"; do
        jq -cn --arg address "$obj_address" '
          {"предложение":{"основание":4,"запрос":21,"ресурс":{"адрес":$address,"формат":"model/obj"}}}'
    done
    offer 5 21 text/plain $'Исправленный результат\n'
} > "$2/предложения.jsonl"

"$editor" --проверить-результат-fumos-unix --история "$2/history" \
    < "$2/предложения.jsonl" > "$2/квитанции.jsonl"
jq -se '. == [
    {"редакция":1},
    {"отказ":"устаревший-запрос"},
    {"отказ":"расхождение-редакции-холста"},
    {"отказ":"формат-не-предъявляется"},
    {"отказ":"расхождение-адреса-ресурса"},
    {"отказ":"отказ-кадра-metal"},
    {"редакция":2},
    {"редакция":3},
    {"редакция":4},
    {"отказ":"отказ-кадра-metal"},
    {"редакция":5},
    {"редакция":6}
]' "$2/квитанции.jsonl" >/dev/null
"$editor" --сверить-историю-fumos-unix --история "$2/history" |
    cmp <(printf 'FUMA:UNIX:INPUT:HISTORY:OK 21\n') -
"$editor" --сверить-историю-fumos-unix --история "$2/history" --записи 4 5 |
    cmp <(printf 'FUMA:UNIX:INPUT:HISTORY:OK 4 5\n') -
record3="$2/history/ввод-00000000000000000003.fum"
record4="$2/history/ввод-00000000000000000004.fum"
record5="$2/history/ввод-00000000000000000005.fum"
receipt="$2/квитанция-ввода.json"
"$editor" --сверить-историю-fumos-unix --история "$2/history" --записи 4 5 --квитанция > "$receipt"
jq -e --arg base "$(tail -c 512 "$record3" | shasum -a 256 | cut -d' ' -f1)" \
    --arg records "$(cat "$record4" "$record5" | shasum -a 256 | cut -d' ' -f1)" \
    --arg snapshot "$(tail -c 512 "$record5" | shasum -a 256 | cut -d' ' -f1)" '
    . == {"схема":"fumos-unix.сверка-ввода.1","основание":3,"последняяЗапись":5,
        "sha256Основания":$base,"sha256Записей":$records,"sha256Снимка":$snapshot}
' "$receipt" >/dev/null
"$editor" --скопировать-историю-fumos-unix "$2/history" "$2/повреждённый-ввод"
printf 'x' | dd of="$2/повреждённый-ввод/ввод-00000000000000000002.fum" bs=1 seek=1023 conv=notrunc 2>/dev/null
"$editor" --сверить-историю-fumos-unix --история "$2/повреждённый-ввод" --записи 4 5 |
    cmp <(printf 'FUMA:UNIX:INPUT:HISTORY:OK 4 5\n') -
"$editor" --сверить-историю-fumos-unix --история "$2/повреждённый-ввод" --записи 4 5 --квитанция |
    cmp "$receipt" -
outcome=0
"$editor" --сверить-историю-fumos-unix --история "$2/повреждённый-ввод" --записи 2 5 --квитанция \
    > "$2/повреждённый-ввод.stdout" 2> "$2/повреждённый-ввод.stderr" || outcome=$?
[[ $outcome == 2 && ! -s $2/повреждённый-ввод.stdout ]]
grep -Fx 'История FUMOS: запись 2, неверныйОтвет' "$2/повреждённый-ввод.stderr" >/dev/null
"$editor" --проверить-восстановление-холста-fumos-unix --история "$2/history" |
    cmp <(printf 'FUMA:UNIX:CANVAS:RESTORE:OK\n') -
shopt -s nullglob
revisions=("$2/history"/холст-*.json)
graphs=("$2/history"/граф-холста-*.json)
[[ ${#revisions[@]} == 6 && ${#graphs[@]} == 1 ]] || exit 1
jq -e --arg text "$first_text" '.["пакет"]["текст"] == $text' "${revisions[0]}" >/dev/null
cp -R "$2/history" "$2/first-text-history"
mkdir "$2/после-первого"
for entry in "${revisions[@]:1}"; do
    mv "$2/first-text-history/$(basename "$entry")" "$2/после-первого/"
done
"$editor" --проверить-восстановление-fumos-unix --история "$2/first-text-history" |
    cmp <(printf 'FUMA:UNIX:INPUT:RESTORE:OK\n') -
cp -R "$2/history" "$2/model-history"
mv "$2/model-history/$(basename "${revisions[5]}")" "$2/после-модели.json"
"$editor" --проверить-восстановление-модели-fumos-unix --история "$2/model-history" |
    cmp <(printf 'FUMA:UNIX:CANVAS:OBJ:RESTORE:OK\n') -
cp -R "$2/model-history" "$2/audio-history"
mv "$2/audio-history/$(basename "${revisions[4]}")" "$2/после-аудио.json"
"$editor" --проверить-восстановление-аудио-fumos-unix --история "$2/audio-history" |
    cmp <(printf 'FUMA:UNIX:CANVAS:FLAC:RESTORE:OK\n') -
cp -R "$2/audio-history" "$2/video-history"
mv "$2/video-history/$(basename "${revisions[3]}")" "$2/после-видео.json"
"$editor" --проверить-восстановление-видео-fumos-unix --история "$2/video-history" |
    cmp <(printf 'FUMA:UNIX:CANVAS:VIDEO:RESTORE:OK\n') -
cp -R "$2/video-history" "$2/png-history"
mv "$2/png-history/$(basename "${revisions[2]}")" "$2/после-png.json"
"$editor" --проверить-восстановление-изображения-fumos-unix --история "$2/png-history" |
    cmp <(printf 'FUMA:UNIX:CANVAS:PNG:RESTORE:OK\n') -
cp -R "$2/history" "$2/подмена"
entry="$2/подмена/$(basename "${revisions[0]}")"
jq '.["пакет"]["текст"] = "Подмена"' "$entry" > "$2/подмена.json"
mv "$2/подмена.json" "$entry"
outcome=0
"$editor" --проверить-восстановление-холста-fumos-unix --история "$2/подмена" \
    > "$2/подмена.stdout" 2> "$2/подмена.stderr" || outcome=$?
[[ $outcome == 2 && ! -s "$2/подмена.stdout" ]]
blob="$2/png-history/ресурс-холста-${address#sha256:}"
cmp "$blob" "$2/ресурс.png"
printf 'x' | dd of="$blob" bs=1 count=1 conv=notrunc 2>/dev/null
outcome=0
"$editor" --проверить-восстановление-изображения-fumos-unix --история "$2/png-history" \
    > "$2/подмена-ресурса.stdout" 2> "$2/подмена-ресурса.stderr" || outcome=$?
[[ $outcome == 2 && ! -s "$2/подмена-ресурса.stdout" ]]
outcome=0
import_resource "$2/png-history" "$2/ресурс.png" \
    > "$2/повтор-импорта.stdout" 2> "$2/повтор-импорта.stderr" || outcome=$?
[[ $outcome == 2 && ! -s "$2/повтор-импорта.stdout" ]]
printf 'FUMA:UNIX:CANVAS:RESULT:OK\n'
