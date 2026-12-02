set -eu
src=Приложения/FUMA/Привязки/arm64-apple-macos27.3
dst=Приложения/FUMA/macOS/Sources/ИсполнениеОператора/ФайлыAPI.swift
tool=${1:-.build/release/фум-привязки}
if test -f "$src/библиотека.tsv"; then
    code=$("$tool" --проверить-библиотеку-sdk "$src" модуль-281.swift)
else
    code=$(cat "$src/модуль-281.swift")
fi
result=$(
 echo '// @generated файлы.sh | Правьте выпуск SDK или сценарий генерации.'
 echo 'import Foundation'
 echo 'extension КаталогAPI {'
 echo '    mutating func подключитьФайлы() {'
 printf '%s\n' "$code" | grep -E 'добавить\("Foundation.FileManager\.(default\(\)|fileExists\(FileManager,String\)|contentsOfDirectory\(FileManager,String\) throws)"'
 echo '    }'
 echo '}'
)
test "$(printf '%s\n' "$result" | grep -c 'добавить(')" = 3
if test -e "$dst"; then
    printf '%s\n' "$result" | cmp "$dst" -
else
    (set -C; printf '%s\n' "$result" >"$dst")
fi
