# Текстовые операции TDLib в FUMA

Обе операции принимают строку и возвращают строку JSON, скопированную до следующего вызова TDLib на этом потоке. Поля результата TDLib, включая ошибку разбора HTML, сохраняются. Ошибка типа входа возвращается самим каталогом. Поиск сущностей `TDLib.getTextEntities(String)` использует getTextEntities. Разбор `TDLib.parseHTML(String)` вызывает parseTextEntities с textParseModeHTML. Смещения и длины измеряются в кодовых единицах UTF-16.

[Одно определение FUMA](../../../../fuma/packages/привязки-tdlib/определение.json) формирует выражения для прямого исполнения и перевода. Тип запроса фиксирован. Текст сериализуется как поле JSON. Синхронные операции не требуют пользователя Telegram, сетевого соединения или запуска клиента. Другие методы TDLib этим подключением не открываются.

## Воспроизведение на macOS 27.3 arm64

По умолчанию TDLib выводила текст HTML в журнал. [Параметр компиляции](текст.cmake) отключает подробные сообщения SynchronousRequests.cpp без глобальной перенастройки библиотеки. Проверка требует пустого stderr для обоих исполнений на тестовых строках. Это свойство проверено для указанной сборки и этих входов.

Компоновщик предупредил, что библиотека собрана для macOS 27.3, хотя приложение объявляет минимум 14.0. Работоспособность такой сборки на более ранних системах не подтверждена.

Нужны [подмодуль TDLib](../../../../Зависимости/README.md#tdlib), зависимости приложения, CMake, gperf, OpenSSL 3 и jq. Сборка использует системные инструменты и существующий OpenSSL Homebrew. Из корня в bash выполните

```sh
set -euo pipefail
export GIT_OPTIONAL_LOCKS=0 GIT_NO_LAZY_FETCH=1 GIT_NO_REPLACE_OBJECTS=1
test "$(git -C "$PWD/Зависимости/TDLib" rev-parse HEAD)" = d1085f9cebc5a62379991ae1652673954f229c1f
cmake -S Зависимости/TDLib -B .fum-sdk/build-td -DCMAKE_INSTALL_PREFIX="$PWD/.fum-sdk/td" -DCMAKE_BUILD_TYPE=Release -DCMAKE_CXX_FLAGS_RELEASE="-O1 -DNDEBUG" -DOPENSSL_ROOT_DIR=/opt/homebrew/opt/openssl@3 -DCMAKE_PROJECT_TDLib_INCLUDE="$PWD/Приложения/FUMA/Привязки/tdlib/текст.cmake" -DTD_INSTALL_STATIC_LIBRARIES=OFF
cmake --build .fum-sdk/build-td --target tdjson --parallel 5
cmake --install .fum-sdk/build-td
pkg=Прототипы/память-структурирующих-операторов
swift build --package-path "$pkg" --product FUMStructuringOperatorMemoryProbe
probe="$(swift build --package-path "$pkg" --show-bin-path)/FUMStructuringOperatorMemoryProbe"
dir=Приложения/FUMA/Привязки/tdlib
app=Приложения/FUMA/macOS
flags=(-Xswiftc -DFUMA_TDLIB -Xswiftc -I"$PWD/Приложения/FUMA/Привязки/tdlib/CTDJson" -Xcc -I"$PWD/.fum-sdk/td/include" -Xlinker -L"$PWD/.fum-sdk/td/lib" -Xlinker -rpath -Xlinker "$PWD/.fum-sdk/td/lib")
swift test --package-path "$app" "${flags[@]}" --filter ПроверкиНативныхВызовов
fum="$(swift build --package-path "$app" --show-bin-path)/fum"
bash "$dir/проверить.sh" "$fum" "$probe"
```

После изменения определения пересоздайте привязки и перевод. Для изменения списка библиотек воспользуйтесь [процедурой реестра](../libgit2/README.md#подключение-следующей-библиотеки).

```sh
echo '{}' | "$probe" исполнить --определение fuma/packages/привязки-tdlib/определение.json --вход текст |
    jq -je '.["результат"]["значение"]|fromjson|.swift' > Приложения/FUMA/macOS/Sources/ИсполнениеОператора/ПривязкиTD.swift
swift build --package-path "$app" "${flags[@]}" --product fum
"$fum" --перевести-вызовы-в-swift < "$dir/проверка.jsonl" > "$dir/перевод.swift"
bash "$dir/проверить.sh" "$fum" "$probe"
```

Сценарий повторяет генерацию, сверяет оба исходника, собирает перевод и сравнивает полные ответы за исключением PID. Последние три запроса проверяют сохранность строки после следующего обращения к TDLib. Доступ через MCP и другие платформы отдельно не проверены.

<!-- FUM-MD-RECENCY:BEGIN -->
<!-- last-content-edit: 2026-12-02 18:18:46 MSK -->
<!-- content-sha256: sha256:a73d0a94e6f595506b3f5050db87ae6e4f8ad314c978f58f386dfb3cdf941374 -->
<!-- FUM-MD-RECENCY:END -->
