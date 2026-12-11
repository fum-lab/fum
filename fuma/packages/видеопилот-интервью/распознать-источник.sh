#!/bin/bash
set -euo pipefail

[[ ( $# == 4 || $# == 5 ) && $1 == /* && $2 == /* && $3 == /* && $4 == /* &&
   -x $1 && -f $2 && -d $3 && ! -e $4 && ! -L $4 ]] || {
    echo 'Укажите абсолютные пути к whisper-cli, модели, источнику, новому каталогу результата и необязательной модели VAD.' >&2
    exit 2
}
engine=$1
model=$2
source_dir=$(cd -P "$3" && pwd)
parent=$(cd -P "$(dirname "$4")" && pwd)
if git -C "$parent" rev-parse --git-dir >/dev/null 2>&1; then
    echo 'Каталог результата должен находиться вне Git.' >&2
    exit 2
fi
model_hash=$(shasum -a 256 "$model" | cut -d ' ' -f1)
[[ $model_hash == 1be3a9b2063867b937e64e2ec7483364a79917e157fa98c5d94b5c1fffea987b ]] || {
    echo 'Контрольная сумма модели ggml-small.bin не совпадает.' >&2
    exit 2
}
inputs=("$engine" "$model")
vad_args=()
if [[ $# == 5 ]]; then
    vad=$5
    [[ $vad == /* && -f $vad ]]
    vad_hash=$(shasum -a 256 "$vad" | cut -d ' ' -f1)
    [[ $vad_hash == 29940d98d42b91fbd05ce489f3ecf7c72f0a42f027e4875919a28fb4c04ea2cf ]] || {
        echo 'Контрольная сумма Silero VAD v5.1.2 не совпадает.' >&2
        exit 2
    }
    inputs+=("$vad")
    vad_args=(--vad -vm "$vad")
fi
(cd "$source_dir" && shasum -a 256 -c источник.sha256)
output="$parent/$(basename "$4")"
umask 077
mkdir "$output"
cd "$output"

ffmpeg -v error -i "$source_dir/источник.mkv" -map 0:a:0 -ac 1 -ar 16000 -c:a pcm_s16le звук-asr.wav
[[ $(ffprobe -v error -select_streams a:0 -show_entries stream=duration_ts \
    -of default=noprint_wrappers=1:nokey=1 звук-asr.wav) == 2080000 ]]
shasum -a 256 "${inputs[@]}" "$source_dir/источник.mkv" звук-asr.wav > входы.sha256
cp "$source_dir/интервалы.tsv" эталон.tsv

# Сохраняем исходную гипотезу и stderr двигателя отдельно от сводки.
LC_ALL=C /usr/bin/time -p "$engine" -m "$model" -f звук-asr.wav -l ru -t 4 \
    ${vad_args[@]+"${vad_args[@]}"} -ojf -of гипотеза > гипотеза.log 2> движок.log

jq -e '.transcription | type == "array"' гипотеза.json >/dev/null
jq -r '.transcription[] | [.offsets.from, .offsets.to, .text] | @tsv' гипотеза.json > сегменты.tsv
jq -e '
    [.transcription[].offsets] as $segments
    | all($segments[]; (.from | type) == "number" and (.to | type) == "number"
        and 0 <= .from and .from <= .to and .to <= 130000)
    and all(range(1; $segments|length); $segments[. - 1].to <= $segments[.].from)
' гипотеза.json >/dev/null
jq -R -s 'split("\n")[1:] | map(select(length > 0) | split("\t") |
    {"отсчётНачала": (.[0]|tonumber), "отсчётКонца": (.[1]|tonumber), "реплика": .[2]})' эталон.tsv > эталон.json
jq --slurpfile reference эталон.json '
    $reference[0] as $expected
    | [.transcription[] | {from: .offsets.from, to: .offsets.to}] as $segments
    | {
        "покрытие": [$expected[] as $line | {
            "реплика": $line["реплика"],
            "совпавшиеИнтервалы": [$segments[] |
                select(.to * 24 > $line["отсчётНачала"] and .from * 24 < $line["отсчётКонца"]) |
                {"от": .from, "до": .to}]
        }],
        "сегментыВПаузах": [$segments[] as $segment |
            select(all($expected[]; $segment.to * 24 <= .["отсчётНачала"] or $segment.from * 24 >= .["отсчётКонца"])) |
            $segment | {"от": .from, "до": .to}]
    }
' гипотеза.json > сверка-интервалов.json
shasum -a 256 -c входы.sha256
shasum -a 256 гипотеза.json сегменты.tsv сверка-интервалов.json > результаты.sha256
