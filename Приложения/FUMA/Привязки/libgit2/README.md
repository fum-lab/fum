# Две операции libgit2 в FUMA

`libgit2.version()` читает версию связанной библиотеки. `libgit2.blob([UInt8])` вычисляет SHA-1 объекта Git с заголовком blob. Репозиторий не открывается, файлы и объекты Git не записываются. Каждый расчёт балансирует инициализацию и освобождение библиотеки. Адрес буфера действует только внутри вызова. Модуль CGit2 проверяет размер git_oid и исключает экспериментальный ABI SHA-256.

[Определение FUMA](../../../../fuma/packages/привязки-libgit2/определение.json) собирает регистрацию из двух шаблонов Swift. Каждое выражение задано один раз. Каталог получает функцию и её текст для трансляции. Входные байты приходят при исполнении обеих программ. После изменения определения пересоздайте оба помеченных файла. Шаблоны и C-интерфейс поддерживаются вручную.

## Подключение следующей библиотеки

В [реестре](../библиотеки.json) укажите уникальные имя и суффикс функции. Для libgit2 это `libgit2` и `Git`. Из них выводятся флаг `FUMA_LIBGIT2`, вызов `подключитьGit()`, пути определения, привязки и перевода. Сами операции, сборку, лицензии, тестовые данные и независимые ожидания задайте для новой библиотеки. Генерация подключения поддержана в приложении macOS.

Из корня в bash пересоздайте общий файл. После сборки приложения и получения перевода запустите проверку реестра и меток.

```sh
set -e
code=$(swift -swift-version 6 Приложения/FUMA/macOS/проверки/метки.swift --библиотеки < Приложения/FUMA/Привязки/библиотеки.json)
printf '%s\n' "$code" > Приложения/FUMA/macOS/Sources/ИсполнениеОператора/Библиотеки.swift
bash Приложения/FUMA/macOS/проверки/библиотеки.sh
```

## Сборка и проверка

Проверено на macOS arm64. Нужны зависимости приложения, Xcode, CMake, jq и инициализированный подмодуль [fum-lab/libgit2](https://github.com/fum-lab/libgit2) v1.9.7. Лицензия библиотеки с исключением для связывания приведена в [COPYING](../../../../Зависимости/libgit2/COPYING). Сборка приложения без FUMA_LIBGIT2 пропускает эти операции. Доступ через MCP и сборки других платформ здесь не проверялись.

Из корня в bash выполните

```sh
set -euo pipefail
export GIT_OPTIONAL_LOCKS=0 GIT_NO_LAZY_FETCH=1 GIT_NO_REPLACE_OBJECTS=1
test "$(git -C "$PWD/Зависимости/libgit2" rev-parse HEAD)" = 49e408b3208bc3093757a1c2db938d3590f3f412
cmake -S Зависимости/libgit2 -B .fum-sdk/build-libgit2 -DCMAKE_INSTALL_PREFIX="$PWD/.fum-sdk/libgit2" -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DBUILD_TESTS=OFF -DBUILD_CLI=OFF -DUSE_SSH=OFF -DUSE_HTTPS=OFF -DUSE_NTLMCLIENT=OFF -DREGEX_BACKEND=regcomp -DEXPERIMENTAL_SHA256=OFF
cmake --build .fum-sdk/build-libgit2 --parallel 4
cmake --install .fum-sdk/build-libgit2
dir=Приложения/FUMA/Привязки/libgit2
pkg=Прототипы/память-структурирующих-операторов
swift build --package-path "$pkg" --product FUMStructuringOperatorMemoryProbe
probe="$(swift build --package-path "$pkg" --show-bin-path)/FUMStructuringOperatorMemoryProbe"
flags=(-Xswiftc -DFUMA_LIBGIT2 -Xswiftc -I"$PWD/Приложения/FUMA/Привязки/libgit2/CGit2" -Xcc -I"$PWD/.fum-sdk/libgit2/include" -Xlinker -L"$PWD/.fum-sdk/libgit2/lib" -Xlinker -rpath -Xlinker "$PWD/.fum-sdk/libgit2/lib")
app=Приложения/FUMA/macOS
swift test --package-path "$app" "${flags[@]}" --filter ПроверкиНативныхВызовов
fum="$(swift build --package-path "$app" --show-bin-path)/fum"
bash "$dir/проверить.sh" "$fum" "$probe"
```

Для обновления после правки определения используйте те же переменные

```sh
echo '{}' | "$probe" исполнить --определение fuma/packages/привязки-libgit2/определение.json --вход текст |
    jq -je '.["результат"]["значение"]|fromjson|.swift' > Приложения/FUMA/macOS/Sources/ИсполнениеОператора/ПривязкиGit.swift
swift build --package-path "$app" "${flags[@]}" --product fum
"$fum" --перевести-вызовы-в-swift < "$dir/проверка.jsonl" > "$dir/перевод.swift"
bash "$dir/проверить.sh" "$fum" "$probe"
```

Сценарий побайтно сверяет оба исходника с повторной генерацией, компилирует перевод один раз и подаёт два потока. Сверяются все ответы кроме PID, версия, четыре хэша по независимому Git и два отказа для −1 и 256. Проверены пустой ввод, ноль внутри UTF-8 и все значения байта в обоих порядках. Предел потока в 4096 байт относится ко всей строке JSONL. Поэтому доступный массив меньше внутреннего предела операции в 4096 элементов. Совпадение поведения на нарушениях формата самого потока не установлено.

<!-- FUM-MD-RECENCY:BEGIN -->
<!-- last-content-edit: 2026-12-02 18:02:56 MSK -->
<!-- content-sha256: sha256:18ef8f66cb4ac5278cc3b3efc800209b0c160fe41d648f3cca02fe2a4c6b2c41 -->
<!-- FUM-MD-RECENCY:END -->
