set -eu
src=Приложения/FUMA/Привязки/arm64-apple-macos27.3/модуль-281.swift
dst=Приложения/FUMA/macOS/Sources/ИсполнениеОператора/ФайлыAPI.swift
{
 echo '// @generated файлы.sh | Правьте выпуск SDK или сценарий генерации.'
 echo 'import Foundation'
 echo 'extension КаталогAPI {'
 echo '    mutating func подключитьФайлы() {'
 grep -E 'добавить\("Foundation.FileManager\.(default\(\)|fileExists\(FileManager,String\)|contentsOfDirectory\(FileManager,String\) throws)"' "$src"
 echo '    }'
 echo '}'
} > "$dst"
test "$(grep -c 'добавить(' "$dst")" = 3
