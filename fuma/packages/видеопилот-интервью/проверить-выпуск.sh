#!/bin/bash
set -euo pipefail

[[ $# == 5 && $1 == /* && $2 == /* && $3 == /* && $4 == /* && $5 == /* &&
   -d $1 && -d $2 && -f $3 && -d $4 && -d $5 ]] || {
    echo 'Укажите абсолютные пути к источнику, прогону ASR, редактуре, сценарию и выпуску.' >&2
    exit 2
}
source_dir=$(cd -P "$1" && pwd)
asr_dir=$(cd -P "$2" && pwd)
edits=$3
scenario_dir=$(cd -P "$4" && pwd)
release=$(cd -P "$5" && pwd)
dir=$(cd -P "$(dirname "$0")" && pwd)

(cd "$source_dir" && shasum -a 256 -c источник.sha256 && shasum -a 256 -c звук.sha256) >&2
(cd "$asr_dir" && shasum -a 256 -c результаты.sha256) >&2
(cd "$scenario_dir" && shasum -a 256 -c сценарий.sha256) >&2
cd "$release"
shasum -a 256 -c выпуск.sha256 >&2
cmp "$scenario_dir/сценарий.json" сценарий.json
cmp "$dir/голос-пилота.json" голос.json

sha() { shasum -a 256 "$1" | cut -d ' ' -f1; }
source_hash=$(sha "$source_dir/источник.mkv")
hypothesis_hash=$(sha "$asr_dir/гипотеза.json")
edits_hash=$(sha "$edits")
pcm_bytes=$(wc -c < речь.pcm)
[[ $pcm_bytes -gt 0 && $((pcm_bytes % 2000)) == 0 ]]
samples=$((pcm_bytes / 2))
frames=$((samples / 1000))

jq -e --slurpfile scenario сценарий.json --slurpfile timeline шкала.json --slurpfile voice голос.json \
    --arg source "$source_hash" --arg original "$(sha "$source_dir/декодировано.pcm")" \
    --arg hypothesis "$hypothesis_hash" --arg edits "$edits_hash" --arg script "$(sha сценарий.json)" \
    --arg appearance "$(sha "$dir/Аватар.swift")" --arg graph "$(sha "$dir/уровни-рта.json")" --arg profile "$(sha голос.json)" \
    --arg timeline_hash "$(sha шкала.json)" --arg speech "$(sha речь.pcm)" \
    --arg master "$(sha мастер.mkv)" --arg preview "$(sha просмотр.mp4)" \
    --argjson samples "$samples" --argjson frames "$frames" '
    $scenario[0] as $plan | $timeline[0] as $cuts
    | .["синтетическаяРедактура"] == true and
      .["допуск"] == "локальная проверка" and $voice[0]["распространение"] == "не согласовано" and
      .["источникSHA256"] == $source and $plan["источникSHA256"] == $source and
      .["источникPCMSHA256"] == $original and $plan["источникPCMSHA256"] == $original and
      .["гипотезаSHA256"] == $hypothesis and $plan["гипотезаSHA256"] == $hypothesis and
      .["редактураSHA256"] == $edits and $plan["редактураSHA256"] == $edits and
      .["сценарийSHA256"] == $script and
      (if .["схема"] == "fum.выпуск-видеопилота.2"
       then .["внешностьSHA256"] == $appearance and .["графРтаSHA256"] == $graph
       else .["схема"] == "fum.выпуск-видеопилота.1" and (has("графРтаSHA256") | not) and
            .["внешностьSHA256"] == "ae6010bcbe888d3331e9ac58374c21125369d64bcfb2a12cac2b9e81b7df7dfe" end) and
      .["профильГолосаSHA256"] == $profile and .["шкалаSHA256"] == $timeline_hash and
      .["речьPCMSHA256"] == $speech and .["мастерSHA256"] == $master and .["копияПросмотраSHA256"] == $preview and
      .["отсчётовРечи"] == $samples and .["кадров"] == $frames and
      ($cuts|length) > 0 and
      ([$cuts[] | {"номер": .["номер"], "текст": .["текст"], "отсчётыИсточника": .["отсчётыИсточника"]}] ==
       [$plan["реплики"][] | {"номер": .["номер"], "текст": .["текст"], "отсчётыИсточника": .["отсчётыИсточника"]}]) and
      all(range(0; $cuts|length); . as $i |
        $cuts[$i] as $cut |
        $cut["номер"] == $i and
        ($cut["начало"] | type == "number" and . == floor and . >= 0) and
        ($cut["конец"] | type == "number" and . == floor and . > $cut["начало"] and . <= $samples) and
        (if $i == 0 then $cut["начало"] == 0 else $cut["начало"] == $cuts[$i - 1]["конец"] + 12000 end)) and
      ($samples - $cuts[-1]["конец"] >= 12000 and $samples - $cuts[-1]["конец"] < 13000)
' происхождение.json >/dev/null

while IFS=$'\t' read -r index start end; do
    dd if=речь.pcm bs=2 skip="$start" count="$((end - start))" 2>/dev/null | cmp "фраза-$index.pcm" -
    gap=12000
    if [[ $((end + 12000 + 999)) -ge $samples ]]; then gap=$((samples - end)); fi
    dd if=речь.pcm bs=2 skip="$end" count="$gap" 2>/dev/null | cmp - <(dd if=/dev/zero bs=2 count="$gap" 2>/dev/null)
done < <(jq -r '.[] | [.["номер"], .["начало"], .["конец"]] | @tsv' шкала.json)

ffmpeg -v error -i "$source_dir/источник.mkv" -map 0:a:0 -c:a pcm_s16le -f s16le pipe:1 |
    cmp "$source_dir/декодировано.pcm" -
ffmpeg -v error -i мастер.mkv -map 0:a:0 -c:a pcm_s16le -f s16le pipe:1 | cmp речь.pcm -

for file in мастер.mkv просмотр.mp4; do
    if [[ $file == мастер.mkv ]]; then video=ffv1; audio=flac; else video=h264; audio=aac; fi
    ffprobe -v error -count_frames \
        -show_entries stream=codec_type,codec_name,width,height,r_frame_rate,nb_read_frames,sample_rate,channels:format=duration \
        -of json "$file" | jq -e --arg v "$video" --arg a "$audio" --argjson frames "$frames" '
        (.streams | length) == 2 and
        any(.streams[]; .codec_type == "video" and .codec_name == $v and .width == 640 and .height == 360 and
            .r_frame_rate == "24/1" and (.nb_read_frames | tonumber) == $frames) and
        any(.streams[]; .codec_type == "audio" and .codec_name == $a and .sample_rate == "24000" and .channels == 1) and
        ((.format.duration | tonumber) - $frames / 24 | fabs) <= 0.001
    ' >/dev/null
done

jq '{ "проверка": "пройдена", "кадров": .["кадров"], "отсчётовРечи": .["отсчётовРечи"],
      "мастерSHA256": .["мастерSHA256"], "копияПросмотраSHA256": .["копияПросмотраSHA256"] }' происхождение.json
