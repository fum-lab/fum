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

`swift-symbolgraph-extract` для `aarch64-unknown-linux-android23` и модуля Swift вернул 14 841 символ и объявление `Swift.min<T>(_ x: T, _ y: T) -> T where T : Comparable`. Точка `--специализация-функции` вернула «Специализация Apple недоступна для графа Linux». Для этого пути остаётся расширить проверку платформы и сверить специализацию и перевод на Android. Вызов с образом Android и проверка одного графа служат основанием для отдельного сравнения общего набора JSONL.

Java/Kotlin API требует отдельного JNI-профиля с дескрипторами методов и правилами владения JNI-ссылками. Для доступов приложения нужны отдельно проверенные декларации в манифесте и, где применимо, запрос разрешения при исполнении. В этом испытании `adb shell` запускал CLI с нативными библиотеками. APK, JNI и разрешения приложения остаются открытыми.

<!-- FUM-MD-RECENCY:BEGIN -->
<!-- last-content-edit: 2026-12-07 09:47:12 MSK -->
<!-- content-sha256: sha256:1f91cdc527bcddc3e22827deb7bb7b614bc83043dadbccf68f24ef3d2d415f65 -->
<!-- FUM-MD-RECENCY:END -->
