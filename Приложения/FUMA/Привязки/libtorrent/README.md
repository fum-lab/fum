# Привязка libtorrent для FUMA

## Разбор magnet-ссылки

`libtorrent.infoHashes(String)` возвращает словарь с ключами `v1` и/или `v2`. Значения записаны строчными шестнадцатеричными цифрами. Для синтетических ссылок разрешены только точные темы `magnet:?xt=urn:btih:…` и `magnet:?xt=urn:btmh:1220…`. Гибридная ссылка соединяет разные темы через `&xt=`. Полный ввод ограничен 256 байтами. Параметры трекеров и выбора файлов, повтор темы, нулевой хэш и некорректные данные отклоняются. Сессия BitTorrent не создаётся.

[Определение FUMA](../../../../fuma/packages/привязки-libtorrent/определение.json) порождает функцию каталога и её выражение для перевода. [Мост C++](bridge.cpp) использует заголовки, параметры ABI и динамическую библиотеку одной сборки через импортированную цель CMake. Проверяются версии заголовков и загруженной библиотеки. Все объекты libtorrent уничтожаются до возврата в Swift. На сторону вызывающего передаются только 52 байта и маска наличия двух хэшей. Коды в домене FUMA.libtorrent обозначают неверный ввод (−1), несовпадение версии (−2) и исключение C++ (−3).

## Воспроизведение

Проверено на macOS 27.3 arm64. Нужны [исходники и вложенная зависимость](../../../../Зависимости/README.md#libtorrent), CMake, Boost 1.92, OpenSSL 3, jq, Xcode и зависимости приложения. Boost и OpenSSL взяты из установленных пакетов Homebrew. Компоновщик сообщил, что установленный OpenSSL требует macOS 27.0. Минимум 14.0 в параметрах сборки сам по себе не подтверждает совместимость с macOS 14.

В bash из корня после подготовки зависимостей выполните

```sh
set -euo pipefail
bash Зависимости/сверить-libtorrent.sh
cmake -S Зависимости/libtorrent -B .fum-sdk/build-lt -DCMAKE_INSTALL_PREFIX="$PWD/.fum-sdk/lt" -DCMAKE_OSX_DEPLOYMENT_TARGET=14.0 -DCMAKE_BUILD_TYPE=Release -DCMAKE_CXX_FLAGS_RELEASE="-O1 -DNDEBUG" -DCMAKE_PREFIX_PATH=/opt/homebrew/opt/boost -DOPENSSL_ROOT_DIR=/opt/homebrew/opt/openssl@3 -DBUILD_SHARED_LIBS=ON -Dgnutls=OFF -Dbuild_tests=OFF -Dbuild_examples=OFF -Dbuild_tools=OFF -Dpython-bindings=OFF
cmake --build .fum-sdk/build-lt --parallel 5
cmake --install .fum-sdk/build-lt
cmake -S Приложения/FUMA/Привязки/libtorrent -B .fum-sdk/bridge-lt -DCMAKE_INSTALL_PREFIX="$PWD/.fum-sdk/lt" -DCMAKE_PREFIX_PATH="$PWD/.fum-sdk/lt;/opt/homebrew/opt/boost" -DOPENSSL_ROOT_DIR=/opt/homebrew/opt/openssl@3 -DCMAKE_OSX_DEPLOYMENT_TARGET=14.0 -DCMAKE_BUILD_TYPE=Release
cmake --build .fum-sdk/bridge-lt
cmake --install .fum-sdk/bridge-lt
pkg=Прототипы/память-структурирующих-операторов
swift build --package-path "$pkg" --product FUMStructuringOperatorMemoryProbe
probe="$(swift build --package-path "$pkg" --show-bin-path)/FUMStructuringOperatorMemoryProbe"
dir=Приложения/FUMA/Привязки/libtorrent
app=Приложения/FUMA/macOS
flags=(-Xswiftc -DFUMA_LIBTORRENT -Xswiftc -I"$PWD/Приложения/FUMA/Привязки/libtorrent/CLT" -Xlinker -L"$PWD/.fum-sdk/lt/lib" -Xlinker -rpath -Xlinker "$PWD/.fum-sdk/lt/lib")
swift test --package-path "$app" "${flags[@]}" --filter ПроверкиНативныхВызовов
fum="$(swift build --package-path "$app" --show-bin-path)/fum"
bash "$dir/проверить.sh" "$fum" "$probe"
```

После правки определения пересоздайте файлы с метками. [Общий реестр](../libgit2/README.md#подключение-следующей-библиотеки) позволяет включить все три библиотеки вместе, объединив их массивы флагов.

```sh
echo '{}' | "$probe" исполнить --определение fuma/packages/привязки-libtorrent/определение.json --вход текст |
    jq -je '.["результат"]["значение"]|fromjson|.swift' > Приложения/FUMA/macOS/Sources/ИсполнениеОператора/ПривязкиTorrent.swift
swift build --package-path "$app" "${flags[@]}" --product fum
"$fum" --перевести-вызовы-в-swift < "$dir/проверка.jsonl" > "$dir/перевод.swift"
bash "$dir/проверить.sh" "$fum" "$probe"
```

Сценарий побайтно сверяет исходники, компилирует перевод и сравнивает ответы кроме PID. Проверяются явные ожидания для двенадцати запросов, включая Base32 и ошибки. Отдельная проверка C++ охватывает границы буфера и сохранность копии. Другие операции, платформы и доступ через MCP здесь не проверялись.

## Раздача по команде FUMA

[Программа выпуска](../../../../fuma/packages/машина/раздача-голоса.fuma) задаёт состав раздачи и решает, разрешено ли действие. [Консольная привязка](раздача.cpp) нужна хосту для доступа к файлам, API libtorrent и сокетам. У неё нет своего списка реплик, хэшей выпуска, трекеров или расширений. Через неё нельзя сделать вывод о наличии этой операции у гостя Apple VM.

После установки libtorrent 2.0.14 из предыдущего раздела выполните из корня FUM на macOS в zsh.

~~~sh
bridge=Приложения/FUMA/Привязки/libtorrent
build=$(mktemp -d)
cmake -S "$bridge" -B "$build" -DCMAKE_PREFIX_PATH="$PWD/.fum-sdk/lt;/opt/homebrew/opt/boost" -DOPENSSL_ROOT_DIR=/opt/homebrew/opt/openssl@3 -DCMAKE_BUILD_TYPE=Release -DBUILD_TESTING=ON
cmake --build "$build" --parallel 3
ctest --test-dir "$build" --output-on-failure
lt="$build/fum_lt_share"
~~~

В [примере вызова](../../../../fuma/packages/машина/README.md#как-фума-задаёт-раздачу) первый аргумент — каталог, содержащий каталог выпуска. Стандартный ввод принимает вывод доверенной программы FUMA, по одной строке на поле. Самостоятельно переданная команда имеет права запустившего её пользователя. Привязка не служит средством авторизации произвольных клиентов.

- `создать` принимает имя каталога, размер части в байтах, автора, адреса трекеров до пустой строки и перечень обычных файлов. Сканирования подкаталогов нет. Время создания опущено для повторяемости. Бинарные метаданные выдаются в стандартный вывод без обращения к сети.
- `раздать` принимает SHA-256 файла метаданных и magnet с точным адресом v1. Второй аргумент хоста задаёт сам файл. Привязка сверяет хэш тех же байтов, которые читает libtorrent, и сопоставляет адрес через `fum_lt_hashes`. Сначала библиотека проверяет все части без прослушивания сети и DHT. Только при наличии полного набора открываются сокеты. Запросы недостающих частей и автоматическое управление выключены. Процесс работает до остановки, сообщает порт, число пиров и переданный объём. Счётчик передачи может включать выравнивание.

Отказ по пустой команде, изменённому файлу метаданных или неполному набору проверяется до раздачи. Команду для проверки выдаёт FUMA. Вывод проверки комплекта и факт передачи другому пиру различаются.

<!-- FUM-MD-RECENCY:BEGIN -->
<!-- last-content-edit: 2026-12-30 01:55:11 MSK -->
<!-- content-sha256: sha256:1f5e7a81dac25038d95029ca2b45f996813df8b4f8e621f029928a87601d6a60 -->
<!-- FUM-MD-RECENCY:END -->
