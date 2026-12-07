# Подготовка FUMA для Android

[Карточка сверки рантайма и перевода](Привязки/sozdatj-privyazki-dlya-android.json) продолжает работу ветки `codex/android-runtime-01a0a633`. Там описан опыт с интерпретатором и хранилищем на ARM64/API 36. Текущая проверка открытого Swift, Swift SDK, NDK и гостевого образа описана ниже.

Для сверки исходной инструкции из корня с доступной историей выполните

```sh
GIT_OPTIONAL_LOCKS=0 GIT_NO_LAZY_FETCH=1 GIT_NO_REPLACE_OBJECTS=1 git -C "$PWD" show 43cdecd4014704dc5238dbedaafb4eec401ce444:Приложения/FUMA/Android/README.md
```

Статус: подтверждены перекрёстная сборка и исполнение пробного Swift-бинарника на Android. Сквозная сверка нынешнего рантайма и выпуска Swift остаётся открытой. Основание — [поручение и ответы](../../Журнал/2026-09-15_20-33-17_MSK_принять-обновлённое-постоянное-планирование/запрос.md).

FUMA развивается на единой собственной кодовой базе в монорепозитории. Общие Swift-пакеты содержат интерпретатор структурирующих операторов, форматы наблюдений и переносимую логику. Платформенные адаптеры предоставляют хранение, ввод, жизненный цикл, графическую поверхность и системные возможности. Исключения доступности обозначаются явно; модули macOS не импортируются в общее ядро.

## Проверка среды Android arm64-v8a

Команда 0 карточки `sdk-android-01`, запуск `BE7B92E4-7C55-421C-922D-E83EBE45789A`. Сверены точный OID `43cdecd4014704dc5238dbedaafb4eec401ce444` и одноимённая вершина исходной ветки `codex/android-runtime-01a0a633`. На этой вершине есть исторический общий пакет `Приложения/FUMA/Package.swift`, Android README и сценарии подготовки и прогона. В проверяемом дереве `be30ee86a21e1babdceed52839acf04c1d4ef226` этот пакет и исторические сценарии не перенесены. Для следующей команды нужно связать нынешние интерпретатор и генератор с общим Android-продуктом, затем сравнить один и тот же JSONL.

| Компонент | Наблюдение |
| --- | --- |
| Хостовый Swift Xcode | Apple Swift 6.4.4, `swiftlang-6.4.4.3.6`, хост arm64 macOS 27.3. |
| Swift для перекрёстной сборки | Открытый `swift-6.4-RELEASE` из закреплённого пакета 6.4.0. |
| Swift SDK | `swift-6.4.0-RELEASE_android`, виден командой `swift sdk list`. |
| Android NDK | r30 `30.0.16248370` в отдельном кэше. ARM64-компилятор `aarch64-linux-android23-clang` и `libc++_shared.so` найдены в NDK. |
| Android SDK | Платформа `android-37.0`, ревизия 2. `cmdline-tools` 23.0, `platform-tools` 37.0.1, ADB 1.0.41. |
| Эмулятор и образ | Эмулятор 37.1.11, доступен Hypervisor.framework. `system-images;android-36;default;arm64-v8a`, ревизия 2. |

Три скачанных архива из кэша побайтно сверены по SHA-256 с `Приложения/FUMA/сценарии/версии-Android.json` на `43cdecd40`. Без внешних зависимостей собран новый пробный SwiftPM-продукт для `aarch64-unknown-linux-android23`. `llvm-readelf` подтвердил ELF64 AArch64, интерпретатор `/system/bin/linker64` и примечание Android. Отдельный экземпляр AVD запущен с `-read-only -no-snapshot`; после загрузки ADB подтвердил API 36 и ABI `arm64-v8a`. Бинарник со своей копией `libc++_shared.so` завершился с кодом 0 и вывел `FUMA_ANDROID_ARM64_OK`. Экземпляр эмулятора остановлен.

### Воспроизведение пробы среды

Задайте `FUMA_SWIFT`, `FUMA_NDK`, `FUMA_ADB` абсолютными путями к открытому Swift, NDK и ADB. Запустите собственный AVD с образом API 36 arm64-v8a и укажите его serial в `FUMA_DEVICE`. Используйте новый каталог сборки из `mktemp -d`.

```bash
export ANDROID_NDK_HOME="$FUMA_NDK"
probe=$(mktemp -d)
mkdir -p "$probe/Sources/Probe"
cat > "$probe/Package.swift" <<'SWIFT'
// swift-tools-version: 6.0
import PackageDescription
let package = Package(name: "Probe", targets: [.executableTarget(name: "Probe")])
SWIFT
printf '%s\n' 'print("FUMA_ANDROID_ARM64_OK")' > "$probe/Sources/Probe/main.swift"
args=(--package-path "$probe" --swift-sdk swift-6.4.0-RELEASE_android
      --triple aarch64-unknown-linux-android23 --static-swift-stdlib
      --product Probe -c release --jobs 2)
"$FUMA_SWIFT" build "${args[@]}"
bin=$("$FUMA_SWIFT" build "${args[@]}" --show-bin-path)/Probe
test "$("$FUMA_ADB" -s "$FUMA_DEVICE" shell getprop ro.build.version.sdk)" = 36
test "$("$FUMA_ADB" -s "$FUMA_DEVICE" shell getprop ro.product.cpu.abi)" = arm64-v8a
remote="/data/local/tmp/fuma-sdk-probe-$(uuidgen)"
"$FUMA_ADB" -s "$FUMA_DEVICE" shell mkdir -m 700 "$remote"
"$FUMA_ADB" -s "$FUMA_DEVICE" push "$bin" "$remote/probe"
lib=$(find "$FUMA_NDK/toolchains/llvm/prebuilt" -path '*/sysroot/usr/lib/aarch64-linux-android/libc++_shared.so')
"$FUMA_ADB" -s "$FUMA_DEVICE" push "$lib" "$remote/libc++_shared.so"
"$FUMA_ADB" -s "$FUMA_DEVICE" shell chmod 700 "$remote/probe"
test "$("$FUMA_ADB" -s "$FUMA_DEVICE" shell "LD_LIBRARY_PATH=$remote $remote/probe")" = FUMA_ANDROID_ARM64_OK
```

Эта проба подтверждает комплект для сборки и запуска Swift-кода на образе API 36. Запуск на самом API 23 и текущая сквозная сверка интерпретатора с выпущенным Swift остаются отдельными проверками.

## Первый ограниченный результат

1. Проверить уже существующие пакеты и зависимости, выделить минимальный переносимый срез без дублирования интерпретатора.
2. Подготовить воспроизводимую автоматизацию установки согласованных Swift toolchain, Swift SDK for Android и Android NDK; версии и хэши закрепить после фактической проверки. Учесть существующий план зеркал, лицензии и автономную поставку.
3. Собрать общий сценарий UTF-8 → Unicode-скаляры → UTF-32 и запись/повтор наблюдения для явного Android ABI и уровня API.
4. Выполнить сценарий на доступном эмуляторе либо устройстве через автоматизацию. Сохранить полный вход, ожидаемые и фактические байты, код процесса, платформу и происхождение. Компиляция отдельно от запуска.
5. Выполнить необходимые RED/GREEN, измерить время запуска, исполнения и перехода через платформенный мост, оценить оптимизации. Сборки и тесты macOS не повторять без затронутого контракта.

Минимальное Android-приложение может потребовать тонкой Java/Kotlin-оболочки и JNI. Предпочтение — общая логика на Swift; объём платформенного кода определяется реальными ограничениями SDK. Нет обещания единственного бинарника для всех ОС и отсутствия любого моста.

## Собственный интерфейс

Интерфейс по возможности полностью собственный. Общее описание сцены и поведения строится структурирующими операторами; платформенные исполнители выдают команды Metal или Vulkan. Для Android первым графическим путём планируется Vulkan. Системная поверхность, ввод, доступность и жизненный цикл требуют отдельных контрактов и проверки. Пиксельное совпадение разных GPU заранее не объявляется.

Первый runtime-срез не включает завершённый графический интерфейс. Следующий срез связывает общий граф сцены с Vulkan, проверяет событие ввода и один наблюдаемый кадр. Прежняя цель DirectX остаётся для применимых профилей; последнее уточнение не было её явной отменой.

## Источники и связи

- [Платформенное требование](../../Требования/🟡-запуск-FUMA-на-целевых-платформах.md).
- [Графическое требование](../../Требования/🟡-графические-интерфейсы-FUMA.md).
- [FUM-STEP-0182](../../Планирование/карточки-шагов/🟡-FUM-STEP-0182-определить-платформенные-сборки-и-первый-сценарий-FUMA.md).
- [Официальная сборка Swift для Android](../../Источники/URL/https/www.swift.org/documentation/articles/swift-sdk-for-android-getting-started.html/source-index.md).
- [Официальный выпуск SDK в Swift 6.3](../../Источники/URL/https/www.swift.org/blog/swift-6.3-released/source-index.md).

<!-- FUM-MD-RECENCY:BEGIN -->
<!-- last-content-edit: 2026-12-07 09:35:01 MSK -->
<!-- content-sha256: sha256:77b390efcb62ba5d6cd584c744368f1a39aad95493391fc03dc93cbb14a2005b -->
<!-- FUM-MD-RECENCY:END -->
