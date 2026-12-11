# Общий рантайм FUMA на Android

Команда 1 карточки `sdk-android-01`. Исходное дерево `f6e2e8b5459cd51a8daf2cfa530ad29118ea42ae`. Проверен текущий пакет `Прототипы/память-структурирующих-операторов` с продуктом `FUMStructuringOperatorMemoryProbe`.

## Сборка

Скопируйте пакет и `Приложения/FUMA/Packages/МодельГлифа` в отдельный каталог, сохранив относительные пути. Добавьте в его `Зависимости` локальные копии `swift-crypto` на `da9d28d69ebe3894b18376c8f2395c2f37b8448f` и `swift-asn1` на `9f542610331815e29cc3821d3b6f488db8715517`. Проверьте OID и отсутствие локальных изменений перед использованием. Испытание использовало копии, ранее закреплённые в ветке `codex/android-runtime-01a0a633` на `43cdecd4014704dc5238dbedaafb4eec401ce444`.

Внутри отдельного каталога примените `порт-Bionic.patch`, где `overlay` — его абсолютный путь. Для Android задайте абсолютные пути `android_swift` к Swift 6.4.0-RELEASE и `android_ndk` к NDK r30 30.0.16248370. Установленный Swift SDK имеет имя `swift-6.4.0-RELEASE_android`.

```bash
git apply --check "$overlay"
git apply "$overlay"
package=Прототипы/память-структурирующих-операторов
SWIFTCI_USE_LOCAL_DEPS=1 ANDROID_NDK_HOME="$android_ndk" "$android_swift" build \
  --package-path "$package" --scratch-path "$PWD/build-android" \
  --swift-sdk aarch64-unknown-linux-android23 --product FUMStructuringOperatorMemoryProbe
SWIFTCI_USE_LOCAL_DEPS=1 /usr/bin/swift build \
  --package-path "$package" --scratch-path "$PWD/build-macos" \
  --product FUMStructuringOperatorMemoryProbe
```

Две цели SwiftPM подключают продукт Crypto только для Android. На Darwin шесть мест импорта по-прежнему используют CryptoKit. Явный импорт Android в коде файловой пробы открывает Bionic POSIX API. Оба вызова `open` получают C-строку и сохраняют прежние флаги, включая `O_NOFOLLOW` и `O_CLOEXEC`. Обе сборки прошли. Сборка Android выдала ELF64 AArch64 PIE с загрузчиком `/system/bin/linker64`.

## Контроль исполнения

Запустите выделенный AVD `fuma_android_01a0a633` с образом API 36 ARM64 в режиме `-read-only -no-snapshot` и проверьте `ro.build.version.sdk=36` и `ro.product.cpu.abi=arm64-v8a`. Передайте в закрытый каталог пробы Android-бинарник, граф `fuma/packages/строки-fumos/определение.json`, библиотеки из `swift-resources/usr/lib/swift-aarch64/android/*.so` установленного Swift SDK и `libc++_shared.so` из NDK `sysroot/usr/lib/aarch64-linux-android`. Выполните бинарник через `adb shell -T` с `LD_LIBRARY_PATH`, указывающим на этот каталог.

Оба бинарника получали одинаковый вход `jq -c '.[0]["вход"]' fuma/packages/строки-fumos/случаи.json` через stdin и аргументы `исполнить --определение <путь-к-графу> --вход текст`. Результат — одна строка наблюдения `fum.наблюдение-оператора.2`, 969 операций и пустая строка FUMOS с пустыми массивами байтов и скаляров. `cmp` подтвердил побайтовое равенство с macOS.

| Предмет | SHA-256 |
| --- | --- |
| Граф | `8599295f23c605e57c1fb5d6bc65addab0b75c6f15b6af68660eb438b0119816` |
| Вход | `51cd079dea57d82f2c22ac96dee48380ad5f2a01458d235baa829688d92f389a` |
| Наблюдение Android и macOS | `0adaeff7b244b6e971d6181dbdcf5cc0ced252dcaed94df6a4a3c93419812bb1` |

## Привязки

Для NDK извлечён граф `unistd.h` командой ниже. `ndk_bin` и `sysroot` указывают на каталоги `bin` и `sysroot` одного LLVM toolchain NDK r30.

```bash
"$ndk_bin/clang" --target=aarch64-linux-android23 --sysroot="$sysroot" \
  -extract-api -x c-header --product-name=Android "$sysroot/usr/include/unistd.h" \
  -o Android.symbols.json
фум-привязки --точка-подключения подключитьAndroid Android.md Android.symbols.json
```

Карточка `Android.md` содержит блок JSON `{"модуль":"Android","сигнатуры":["Android.getpagesize()"]}`. Граф содержит 104 символа. Генератор вывел `Android.getpagesize() -> Int32` и выражение `Android.getpagesize as @Sendable () -> Int32`. Полученный Swift собран для Android с минимальным испытательным каталогом. В отчёте охвата `getpid` принят как `Int32`, `getuid` отклонён с причиной `тип-результата`.

## Специализация Swift

Профиль специализации принимает граф модуля `Swift` с архитектурой `aarch64`, системой `linux` и точным окружением `android23`. Подстановка и отбор операции учитывают доступность для Swift 6.4 и Android API 23. Граф `linux-gnu` по-прежнему получает отказ в команде `--специализация-функции`. Регрессии дополнительно проверяют чужой модуль, другую архитектуру, некорректное окружение, прежний профиль охвата GNU/Linux и Apple-специализацию.

Во временном каталоге задайте абсолютные пути `extractor` к `swift-symbolgraph-extract` из того же toolchain, `bundle` к каталогу `swift-android` внутри установленного Swift SDK и `generator` к собранному из текущего дерева продукту `фум-привязки`. Извлеките граф и запросите конкретную специализацию.

```bash
mkdir Swift
"$extractor" -target aarch64-unknown-linux-android23 \
  -resource-dir "$bundle/swift-resources/usr/lib/swift-aarch64" \
  -sdk "$sysroot" -module-name Swift -minimum-access-level public -output-dir "$PWD/Swift"
"$generator" --специализация-функции Swift/Swift.symbols.json 'min(_:_:)' Int
```

Граф содержит 14 841 символ. Запись кандидата указывает объявление `func min<T>(_ x: T, _ y: T) -> T where T : Comparable`, ключ `Swift.min<Int>(Int,Int)` и результат `Int`. Для выпуска проверяемого Swift положите в `Swift-Android.md` этот блок.

```json
{
  "модуль": "Swift",
  "специализация": {
    "функция": "min(_:_:)",
    "аргументы": ["Int"]
  },
  "сигнатуры": ["Swift.min<Int>(Int,Int)"]
}
```

В том же каталоге создайте `Package.swift` с исполняемой целью `Probe` и сгенерируйте регистрацию.

```swift
// swift-tools-version: 6.0
import PackageDescription

let package = Package(name: "Probe", targets: [.executableTarget(name: "Probe")])
```

```bash
mkdir -p Sources/Probe
"$generator" --точка-подключения подключитьSwiftAndroid \
  Swift-Android.md Swift/Swift.symbols.json > Sources/Probe/Swift-Android.swift
```

В `Sources/Probe/main.swift` вызовите функцию, зарегистрированную генератором.

```swift
struct КаталогAPI {
  var вызов: (@Sendable (Int, Int) -> Int)?

  mutating func добавить(
    _ ключ: String, _ выход: String, _ перевод: String,
    _ функция: @escaping @Sendable (Int, Int) -> Int
  ) {
    precondition(ключ == "Swift.min<Int>(Int,Int)" && выход == "Int")
    вызов = функция
  }
}

var каталог = КаталогAPI()
каталог.подключитьSwiftAndroid()
guard let вызов = каталог.вызов else { fatalError("Нет регистрации Swift.min") }
let ответ = вызов(19, -7)
precondition(ответ == -7)
print(ответ)
```

Соберите цель `Probe` для `aarch64-unknown-linux-android23` той же командой SwiftPM и запустите в AVD как в разделе «Контроль исполнения», без аргументов и stdin. В генерируемом коде получено выражение `{ Swift.min($0, $1) } as @Sendable (Int, Int) -> Int`. SHA-256 исходника выпуска `15722b75b434e5371950529abb2e22c98a1a0bedcdb9728801f3d0dde6b49398`. На эмуляторе API 36 ARM64 сравнение с ожидаемой строкой `-7` прошло, SHA-256 stdout `71f24bf62be4ee171b9cf3b871966bb02bab0739dc01597afab02242a8378c03`.

## Парный прогон JSONL

[Проверка потока](проверить-поток-API.sh) собирает штатные `КаталогAPI`, `ПотокНативныхВызовов` и `ПамятьAPI` симулятора в отдельном каталоге. Без [патча потока](порт-потока-API.patch) кросс-сборка останавливалась на импорте Darwin. Патч в каталоге пробы выбирает Bionic для чтения потока, исключает Apple-мосты `CFDictionary` из памяти на Android и добавляет импорт Android в переведённый Swift. Регистрации `Swift.min<Int>(Int,Int)` и `Android.getpagesize()` выпускаются из графов SDK. На macOS под тестовым ключом `Android.getpagesize()` вызывается системный аналог `Darwin.getpagesize()` с тем же результатом `Int32`.

Запустите выделенный AVD API 36 ARM64 с `-read-only -no-snapshot` и дождитесь завершения загрузки. Из корня FUM задайте абсолютные пути к `adb`, Swift, каталогу `swift-android` и NDK из предыдущих разделов. Передайте действующий serial эмулятора и новый абсолютный каталог проверки вне checkout.

```bash
export ANDROID_ADB="$adb" ANDROID_SWIFT="$android_swift"
export ANDROID_SWIFT_BUNDLE="$bundle" ANDROID_NDK_HOME="$android_ndk"
bash Приложения/FUMA/Android/проверить-поток-API.sh \
  "$generator" "$swift_graph" "$ndk_graph" "$serial" "$output"
```

`swift_graph` и `ndk_graph` указывают на абсолютные пути к `Swift.symbols.json` и `Android.symbols.json`. [Один входной поток](вход-API.jsonl) передаётся в оба рантайма и в обе скомпилированные программы, которые каждый рантайм перевёл из него. [Эталон](ожидание-API.jsonl) задаёт порядок и полное содержание 11 ответов. Он покрывает сохранение и чтение ссылки, повторное имя, несовместимость `Int32` и `Int`, неверный аргумент, освобождение и отсутствующую ссылку. На Android системный размер страницы 4 096 байт подтверждён через отдельный вызов `sysconf(_SC_PAGESIZE)`, на macOS 16 384 байта подтверждены `getconf PAGESIZE`. Сверка заменяет размер меткой `PAGE` только после проверки фактического значения и удаляет поле процесса только после проверки его единства в потоке. Четыре нормализованных массива должны совпасть побайтно. Дополнительный неизвестный ключ получает `неизвестная-операция` в рантайме и код 2 с пустым stdout в переводчике. Подменённый минимум отклоняется эталоном.

Java/Kotlin API требует отдельного JNI-профиля с дескрипторами методов и правилами владения JNI-ссылками. Для доступов приложения нужны отдельно проверенные декларации в манифесте и, где применимо, запрос разрешения при исполнении. В этом испытании `adb shell` запускал CLI с нативными библиотеками. APK, JNI и разрешения приложения остаются открытыми.

SHA-256 проверенного входа `3f48928ed24aec7074792b2b95ae4fe8b2dab573fa3d0958c42d2e6d852f87cf`, каждого из четырёх нормализованных массивов `afc1212e3dbc6bb6aa10fec00f51f48915d4ac0eaa6f4a37c7a48d66b634d191`.

## Проверка выпуска

Команда 2 карточки `sdk-android-01` фиксирует выпуск на исходном коммите `34aab4b089e3eebaf339503a029b7e4892de447d`. [Сценарий выпуска](проверить-выпуск-API.sh) делает адресный `git archive` генератора, исходников общего потока, патча и двух JSONL-фикстур. Из архива заново собирается генератор с проверкой строгой конкурентности Swift 6. Рантаймы и переводы собираются с оптимизацией, с пустыми каталогами сборки.

Два независимых извлечения графов SDK дали разные порядки записей. Сценарий сортирует массивы `symbols` и `relationships` и ключи JSON-объектов. В графе NDK абсолютный префикс пути к заголовкам преобразуется в `ndk://sysroot/usr/include/`, имя заголовка и координаты сохраняются. Оба извлечения дали одинаковые канонические графы. Проверка с подставленным путём установки NDK сохранила хэш, а удаление символа `getpagesize` привело к отказу до сборки. Охват Swift содержит 14 848 строк для 14 841 исходного символа и 2 410 кандидатов. Охват Android NDK содержит 104 строки и 28 кандидатов. Для `getpagesize` сохранён `Int32`, для `getuid` сохранён отказ `тип-результата`. Подстановка окружения `gnu` в выборку функции `min` отклоняется до генерации Swift.

Понадобятся переменные инструментов и запущенный AVD из раздела «Парный прогон JSONL». Для `swift_graph` и `ndk_graph` можно заново извлечь графы командами из разделов «Привязки» и «Специализация Swift».

```bash
bash Приложения/FUMA/Android/проверить-выпуск-API.sh \
  34aab4b089e3eebaf339503a029b7e4892de447d \
  "$swift_graph" "$ndk_graph" "$serial" "$output"
```

[Манифест SHA-256](выпуск-API.sha256) связывает исходный OID, чистые графы, проверяющий поток, специализацию, охват, регистрации и переводы Swift, вход, нормализованные ответы и адресные диагностики. В новом каталоге `выпуск` сохранены все файлы манифеста. Повторная сверка там выполняется командой `shasum -a 256 --check <абсолютный путь к выпуск-API.sha256>`. Модифицированный исходник регистрации должен получить отказ манифеста. Отдельный [профиль JNI](JNI/README.md) фиксирует проверенную границу Java и Kotlin. Испытания APK и физического устройства остаются открыты.

<!-- FUM-MD-RECENCY:BEGIN -->
<!-- last-content-edit: 2026-12-11 22:01:25 MSK -->
<!-- content-sha256: sha256:4352541df4e20da24cb36344e2862a00b021f7166e732c9d06c80e969e6eb3c9 -->
<!-- FUM-MD-RECENCY:END -->
