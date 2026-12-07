# Первый срез Windows ARM64 в Apple Virtualization.framework

Карточка `windows-vz-01`, команда 0. Сверены исходные коммиты `88c546a2cab280499f9dcbeab2cf8f92aacfded7` и `38eeaab8df29860046ea162b1d9e4ca7f3b8bae7`. Основа проверки `be30ee86a21e1babdceed52839acf04c1d4ef226`. Оба источника доступны как точные объекты Git, но находятся вне истории этой основы. Извлечение для проверки выполнено отдельно, без слияния старых деревьев.

| Что перенесено в проверку | Фактический результат |
| --- | --- |
| Контракт сборочной оболочки из `88c546a2c` | Все семь автономных тестов прошли на macOS ARM64. Проверены различение ABI, отказ на Darwin и x64-эмуляции при запросе ARM64, остановка после ошибки, план без записи и обнаружение подмены выхода. |
| Нативный профиль из `38eeaab8d` | Windows 11 Pro 25H2 ARM64, PowerShell и NTFS внутри гостя остаются кандидатом. Версия фактического ISO, точная сборка гостя, Windows SDK, Swift и пригодность контейнера FUMA ещё не подтверждены. WSL и вложенная виртуализация относятся к отдельному профилю. |
| Путь запуска Windows | На macOS 27.3 (26C5056a) заведено временное EFI-хранилище, успешно зачислены штатные подписи и включён Secure Boot. Валидатор VZ принял общую конфигурацию EFI с двумя vCPU и 4 ГиБ памяти. Установочный носитель, устройства гостя и диск в эту пробу не входят. |
| TPM 2.0 | В 140 публичных заголовках проверенного SDK Virtualization.framework поиск по `tpm` и `trusted platform` совпадений не дал. Полный поддерживаемый профиль Windows 11 требует подтверждённого TPM 2.0. Отсутствие публичного интерфейса в этой поставке SDK ограничивает проверенный маршрут, без вывода о внутренних возможностях платформы. |

Холодный запуск Windows, гостевые драйверы и исполнение FUMA остаются открытыми. Существующие VM и их диски не использовались. Старый диагностический маршрут привязан к другой платформе виртуализации и не переносится. Из контракта FUMA полезны разделение сборки и запуска, точный OID, тройка `aarch64-unknown-windows-msvc` и независимое сравнение входа, результата и повторного чтения.

## Воспроизведение

Команды выполняются из корня FUM. Для автономной проверки извлеките прежние тесты в отдельный каталог. Тесты диагностики и запуск Windows-инструментов в эту команду не входят.

```bash
scratch=$(mktemp -d)
git archive 88c546a2cab280499f9dcbeab2cf8f92aacfded7 Приложения/FUMA/Windows |
  tar -xf - -C "$scratch"
python3 -B "$scratch/Приложения/FUMA/Windows/tests/test_сборка.py" -v
```

Отдельная проба хоста требует arm64 и SDK macOS 27. Временное хранилище принадлежит только этой пробе. Создание или запуск VM не вызываются.

```bash
scratch=$(mktemp -d)
cat > "$scratch/Probe.swift" <<'SWIFT'
import Foundation
import Virtualization

@main
struct Probe {
    @MainActor static func main() throws {
        let directory = URL(fileURLWithPath: CommandLine.arguments[1], isDirectory: true)
        let store = try VZEFIVariableStore(creatingVariableStoreAt: directory.appendingPathComponent("EFI"))
        try store.enrollDefaultSecureBootSignatures()
        try store.enableSecureBootUsingDefaultPlatformKey()
        let boot = VZEFIBootLoader()
        boot.variableStore = store
        let config = VZVirtualMachineConfiguration()
        config.platform = VZGenericPlatformConfiguration()
        config.bootLoader = boot
        config.cpuCount = 2
        config.memorySize = 4 * 1_024 * 1_024 * 1_024
        try config.validate()
        print("efi-default-signatures=ok; secure-boot-enable=ok; generic-config-validate=ok")
    }
}
SWIFT
xcrun swiftc -parse-as-library -swift-version 6 -strict-concurrency=complete \
  -warnings-as-errors "$scratch/Probe.swift" -o "$scratch/probe"
codesign --force --sign - --entitlements Приложения/FUMA/Симуляторы/vz.plist "$scratch/probe"
"$scratch/probe" "$scratch"
headers="$(xcrun --show-sdk-path)/System/Library/Frameworks/Virtualization.framework/Headers"
rg -ni 'tpm|trusted platform' "$headers" -g '*.h'
```

Последняя команда завершилась кодом 1 и без строк совпадения. Перед проверкой полной матрицы нужно закрепить независимый образ Windows ARM64 и способ предъявления TPM 2.0 под выбранным профилем. Успех проверки EFI относится только к конфигурации хоста.

[Требования Windows 11](https://support.microsoft.com/en-us/windows/experience/compatibility/windows-11-system-requirements) · [Microsoft о носителе ARM64](https://learn.microsoft.com/en-us/windows/arm/iso) · [Интерфейс EFI Apple](https://developer.apple.com/documentation/virtualization/vzefivariablestore)

<!-- FUM-MD-RECENCY:BEGIN -->
<!-- last-content-edit: 2026-12-07 09:34:01 MSK -->
<!-- content-sha256: sha256:422e66656010b043a4ce41adbc3039894ead7394d81f9fa8e0e5867bd663b1ca -->
<!-- FUM-MD-RECENCY:END -->
