#!/bin/bash
set -euo pipefail
umask 077

bundle=$(cd "$(dirname "$0")" && pwd -P)
case "$(uname -sm)" in
    "Darwin arm64") platform=macos-arm64 ;;
    "Linux aarch64")
        platform=linux-arm64
        : "${FUM_SWIFT_LIB_DIR:?Укажите абсолютный путь к usr/lib/swift/linux из проверенного Swift 6.4.3}"
        [[ $FUM_SWIFT_LIB_DIR == /* && -f $FUM_SWIFT_LIB_DIR/libswiftCore.so ]]
        export LD_LIBRARY_PATH="$FUM_SWIFT_LIB_DIR"
        ;;
    *) printf '%s\n' 'Нужна macOS ARM64 или Linux ARM64' >&2; exit 2 ;;
esac
required=(
    Ревизия проверить-комплект.sh Проверка.md
    bin/macos-arm64/fum-history bin/linux-arm64/fum-history
    архив/сегмент.fumobs ссылки.json ответы.json новый-вход.json новое-ожидание.json
)

manifest_error() {
    printf 'SHA256SUMS должен однозначно покрывать все файлы комплекта.\n' >&2
    exit 65
}

[[ -f $bundle/SHA256SUMS && ! -L $bundle/SHA256SUMS ]] || manifest_error
listed=$(LC_ALL=C awk '
    length($0) < 67 || substr($0, 1, 64) !~ /^[0-9a-f]+$/ || substr($0, 65, 2) != "  " { exit 1 }
    { print substr($0, 67) }
' "$bundle/SHA256SUMS" | LC_ALL=C sort) || manifest_error
[[ $listed == "$(printf '%s\n' "${required[@]}" | LC_ALL=C sort)" ]] || manifest_error
for directory in bin bin/macos-arm64 bin/linux-arm64 архив; do
    [[ -d $bundle/$directory && ! -L $bundle/$directory ]] || manifest_error
done
for name in "${required[@]}"; do
    [[ -f $bundle/$name && ! -L $bundle/$name ]] || manifest_error
done
(cd "$bundle" && shasum -a 256 -c SHA256SUMS >&2)
scratch=$(cd "$(mktemp -d)" && pwd -P)
printf 'Каталог проверки: %s\n' "$scratch" >&2
mkdir -m 700 "$scratch/архив" "$scratch/bin"
install -m 755 "$bundle/bin/$platform/fum-history" "$scratch/bin/fum-history"
install -m 600 "$bundle/архив/сегмент.fumobs" "$scratch/архив/сегмент.fumobs"
cli="$scratch/bin/fum-history"
archive="$scratch/архив/сегмент.fumobs"
before=$(shasum -a 256 "$archive" | cut -d ' ' -f1)

for index in 0 1; do
    jq -ce --argjson index "$index" '.[$index]' "$bundle/ссылки.json" > "$scratch/ссылка-$index.json"
    "$cli" --история-вызовов повторить "$scratch/архив" "$scratch/ссылка-$index.json" > "$scratch/ответ-$index.json"
done
jq -csS . "$scratch/ответ-0.json" "$scratch/ответ-1.json" > "$scratch/ответы.json"
cmp "$bundle/ответы.json" "$scratch/ответы.json"
cmp "$bundle/архив/сегмент.fumobs" "$archive"

# Новый вызов проверяется в копии архива после проверки неизменности чтения.
mkdir -m 700 "$scratch/продолжение"
install -m 600 "$archive" "$scratch/продолжение/сегмент.fumobs"
install -m 600 "$bundle/новый-вход.json" "$scratch/новый-вход.json"
"$cli" --история-вызовов вызвать "$scratch/продолжение" "$scratch/новый-вход.json" > "$scratch/новая-ссылка.json"
"$cli" --история-вызовов повторить "$scratch/продолжение" "$scratch/новая-ссылка.json" > "$scratch/новый-ответ.json"
jq -ceS '."результат"."значение" | fromjson' "$scratch/новый-ответ.json" |
    cmp "$bundle/новое-ожидание.json" -
jq -n --arg platform "$platform" --arg digest "$before" --arg version "$(cat "$bundle/Ревизия")" \
    '{"платформа":$platform,"ревизия":$version,"хэшСегмента":$digest,"совпалоПовторов":2,"новыйВызов":"принят"}'
