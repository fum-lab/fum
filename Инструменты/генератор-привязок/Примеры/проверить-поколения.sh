#!/usr/bin/env bash
set -euo pipefail

root=$(cd "$(dirname "$0")/../../.." && pwd -P)
if [[ $# != 1 || $1 != /* || -e $1 ]]; then
    echo 'Укажите абсолютный путь нового каталога результатов' >&2
    exit 2
fi
result=$1
mkdir "$result"
cd "$root"
graph='Инструменты/генератор-привязок/Примеры/ОбновлениеSDK/после/Sample/Sample.symbols.json'
{
    git rev-parse HEAD
    xcodebuild -version
    swift --version 2>&1
    xcrun --sdk macosx --show-sdk-version
} > "$result/среда.txt"

cat > "$result/выборка.md" <<'CARD'
# Выборка Sample

```json
{"модуль":"Sample","сигнатуры":["Sample.size()","Sample.added()"]}
```
CARD
cat > "$result/неизвестная.md" <<'CARD'
# Неизвестная сигнатура Sample

```json
{"модуль":"Sample","сигнатуры":["Sample.missing()"]}
```
CARD
cat > "$result/Sample.swift" <<'SWIFT'
public func size() -> Double { 12.5 }
public func added() -> Int { 42 }
SWIFT
cat > "$result/Исполнение.swift" <<'SWIFT'
@MainActor
struct КаталогAPI {
    enum Отказ: Error { case неизвестнаяСигнатура }
    private var вызовы: [String: () -> String] = [:]

    mutating func добавить<Значение>(
        _ ключ: String, _ тип: String, _ выражение: String, _ функция: @escaping @Sendable () -> Значение
    ) {
        вызовы[ключ] = { тип + "=" + String(describing: функция()) }
    }

    func выполнить(_ ключ: String) throws -> String {
        guard let функция = вызовы[ключ] else { throw Отказ.неизвестнаяСигнатура }
        return функция()
    }
}

@main
struct Проверка {
    @MainActor static func main() throws {
        var каталог = КаталогAPI()
        каталог.заполнить()
        print(try каталог.выполнить("Sample.added()"))
        print(try каталог.выполнить("Sample.size()"))
        do { _ = try каталог.выполнить("Sample.missing()") }
        catch КаталогAPI.Отказ.неизвестнаяСигнатура { print("неизвестная-сигнатура") }
    }
}
SWIFT
printf '%s\n' 'Int=42' 'Double=12.5' 'неизвестная-сигнатура' > "$result/ожидание.txt"

flags=(-swift-version 6 -strict-concurrency=complete -warnings-as-errors -target arm64-apple-macos27.3)
xcrun swiftc "${flags[@]}" -emit-library -emit-module -module-name Sample \
    "$result/Sample.swift" -o "$result/libSample.dylib"

for generation in B1 B2; do
    build="$result/сборка-$generation"
    /usr/bin/time -lp swift build --scratch-path "$build" --jobs 3 --product фум-привязки \
        > "$result/сборка-$generation.stdout" 2> "$result/сборка-$generation.время"
    bin="$(swift build --scratch-path "$build" --show-bin-path)/фум-привязки"
    shasum -a 256 "$bin" > "$result/генератор-$generation.sha256"
    : > "$result/выпуск-$generation.время"
    for repetition in 1 2 3; do
        /usr/bin/time -lp "$bin" --цель arm64-apple-macos27.3 "$result/выборка.md" "$graph" \
            > "$result/$generation.$repetition.swift" 2>> "$result/выпуск-$generation.время"
        cmp "$result/$generation.1.swift" "$result/$generation.$repetition.swift"
    done
    cp "$result/$generation.1.swift" "$result/$generation.swift"
    if "$bin" --цель arm64-apple-macos27.3 "$result/неизвестная.md" "$graph" \
        > "$result/отказ-$generation.stdout" 2> "$result/отказ-$generation.stderr"; then
        echo 'Неизвестная сигнатура принята' >&2
        exit 1
    fi
    test ! -s "$result/отказ-$generation.stdout"
    grep -F 'Sample.missing()' "$result/отказ-$generation.stderr" >/dev/null
    xcrun swiftc "${flags[@]}" -I "$result" -L "$result" -lSample -Xlinker -rpath -Xlinker "$result" \
        "$result/Исполнение.swift" "$result/$generation.swift" -o "$result/исполнить-$generation"
    "$result/исполнить-$generation" > "$result/$generation.stdout"
    cmp "$result/ожидание.txt" "$result/$generation.stdout"
done
cmp "$result/B1.swift" "$result/B2.swift"
cmp "$result/отказ-B1.stderr" "$result/отказ-B2.stderr"
shasum -a 256 "$graph" "$result/выборка.md" "$result/B1.swift" "$result/B2.swift" \
    "$result/B1.stdout" "$result/отказ-B1.stderr"
