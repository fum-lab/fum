#!/bin/bash
set -euo pipefail

[[ $# == 4 && $1 == /* && $2 == /* && $3 == /* && $4 == /* &&
   -d $1 && -d $2 && -f $3 && ! -e $4 && ! -L $4 ]] || {
    echo 'Укажите абсолютные пути к источнику, прогону ASR, редактуре и новому каталогу.' >&2
    exit 2
}
source_dir=$(cd -P "$1" && pwd)
asr_dir=$(cd -P "$2" && pwd)
edits=$3
parent=$(cd -P "$(dirname "$4")" && pwd)
if git -C "$parent" rev-parse --git-dir >/dev/null 2>&1; then
    echo 'Каталог сценария должен находиться вне Git.' >&2
    exit 2
fi
output="$parent/$(basename "$4")"
umask 077

(cd "$source_dir" && shasum -a 256 -c источник.sha256 && shasum -a 256 -c звук.sha256)
(cd "$asr_dir" && shasum -a 256 -c результаты.sha256)
sha() { shasum -a 256 "$1" | cut -d ' ' -f1; }
source_hash=$(sha "$source_dir/источник.mkv")
pcm_hash=$(sha "$source_dir/декодировано.pcm")
hypothesis_hash=$(sha "$asr_dir/гипотеза.json")
edits_hash=$(sha "$edits")
pcm_bytes=$(wc -c < "$source_dir/декодировано.pcm")
[[ $pcm_bytes -gt 0 && $((pcm_bytes % 2)) == 0 ]]
pcm_samples=$((pcm_bytes / 2))
# Имя исходного файла в квитанции может измениться при переносе экземпляра.
awk -v hash="$source_hash" '$1 == hash { found = 1 } END { exit !found }' "$asr_dir/входы.sha256"

scenario=$(jq -e -S --slurpfile edits "$edits" --arg source "$source_hash" --arg pcm "$pcm_hash" \
    --arg hypothesis "$hypothesis_hash" --arg revision "$edits_hash" --argjson count "$pcm_samples" '
    def trim: gsub("^\\s+|\\s+$"; "");
    def clips_ok($items):
        ($items | type == "array" and length > 0) and
        all($items[];
            (.text | type == "string" and (trim | length > 0)) and
            (.["отсчётыИсточника"]["от"] == .offsets.from * 24) and
            (.["отсчётыИсточника"]["до"] == .offsets.to * 24) and
            (.offsets.from | type == "number" and . == floor) and
            (.offsets.to | type == "number" and . == floor) and
            (.["отсчётыИсточника"] | .["от"] >= 0 and .["от"] < .["до"] and .["до"] <= $count)) and
        all(range(1; $items | length); $items[. - 1]["отсчётыИсточника"]["до"] <= $items[.]["отсчётыИсточника"]["от"]);
    def edits_ok($changes; $items):
        ($changes | type == "array") and
        (($changes | map(.["номер"]) | unique | length) == ($changes | length)) and
        all($changes[]; . as $edit |
            (.["номер"] | type == "number" and . == floor and . >= 0 and . < ($items|length)) and
            ($items[$edit["номер"]] as $clip |
                .["отсчёты"] == $clip["отсчётыИсточника"] and
                .["до"] == ($clip.text | trim) and
                (.["после"] | type == "string" and (trim | length > 0)) and
                (.["основание"] | type == "string" and (trim | length > 0))));
    $edits[0] as $edition | .transcription as $items
    | if ($edits | length) == 1 and
         $edition["схема"] == "fum.редактура-интервью.1" and
         $edition["источникSHA256"] == $source and $edition["гипотезаSHA256"] == $hypothesis and
         clips_ok($items) and edits_ok($edition["поправки"]; $items)
      then {
          "схема": "fum.сценарий-интервью.1",
          "источникSHA256": $source, "источникPCMSHA256": $pcm,
          "гипотезаSHA256": $hypothesis, "редактураSHA256": $revision,
          "частотаИсточника": 24000,
          "реплики": [$items | to_entries[] as $item |
             (first($edition["поправки"][] | select(.["номер"] == $item.key)) // null) as $edit |
             {"номер": $item.key, "окно": $item.value["окно"],
              "отсчётыИсточника": $item.value["отсчётыИсточника"],
              "гипотеза": $item.value.text,
              "текст": ($edit["после"] // ($item.value.text | trim)),
              "основаниеРедактуры": $edit["основание"]}]
        }
      else error("Редактура, гипотеза или интервалы не совпадают с источником")
      end
' "$asr_dir/гипотеза.json")
mkdir "$output"
printf '%s\n' "$scenario" > "$output/сценарий.json"
(cd "$output" && shasum -a 256 сценарий.json > сценарий.sha256)
