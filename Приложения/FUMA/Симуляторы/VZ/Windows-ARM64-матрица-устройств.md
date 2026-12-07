# Матрица устройств Windows 11 ARM64 в Apple Virtualization.framework

Команда 1 карточки `windows-vz-01`, назначение `A26705D5-CDF2-4B12-A604-5D21A646FCD3`, база `fa2478d84a5bac0183b83c90de178f982c75bfb0`. Профиль из [первого этапа](Windows-ARM64.md) — Windows 11 Pro 25H2 ARM64, семейство сборок 26200. Конкретный образ и накопительное обновление пока не выбраны. [Поддерживаемые выпуски Windows](https://learn.microsoft.com/en-us/windows/release-health/supported-versions-windows-client).

**Эксперимент остановлен перед созданием гостя.** Windows 11 требует TPM 2.0. В публичной конфигурации установленного Apple SDK 27.3 не найден способ предоставить TPM 2.0 гостю. Запуска, обхода требований и смены гипервизора не было. [Требования Windows 11](https://support.microsoft.com/en-us/windows/experience/compatibility/windows-11-system-requirements).

В SDK есть `VZCustomVirtioDeviceConfiguration` для собственных устройств VirtIO. Для неё не установлено, что она позволяет предоставить TPM 2.0, который Windows распознает штатным способом при установке и загрузке.

| Участок | Публичный механизм VZ | Граница проверки для Windows ARM64 |
| --- | --- | --- |
| EFI | `VZGenericPlatformConfiguration`, `VZEFIBootLoader`, `VZEFIVariableStore`. | Хостовая конфигурация с EFI прошла на первом этапе. Загрузчик Windows ARM64 и чтение установочного носителя прошивкой не проверены. |
| ACPI | В публичных конфигурациях платформы и виртуальной машины нет параметров для предоставления или подмены таблиц ACPI. | Windows получает RSDP из таблицы EFI и использует таблицы платформы, в том числе FADT, MADT, GTDT и DSDT. Состав и совместимость таблиц, предоставляемых гостю прошивкой Apple, не проверены. [Таблицы ACPI для Windows](https://learn.microsoft.com/en-us/windows-hardware/drivers/bringup/acpi-system-description-tables). |
| Secure Boot | Методы `enrollDefaultSecureBootSignatures()`, `enableSecureBootUsingDefaultPlatformKey()` и чтение статуса доступны. | Первый этап подтвердил включение и чтение статуса на хосте. Доверие к конкретному подписанному загрузчику Windows и его фактическая загрузка не проверены. |
| TPM 2.0 | В 140 публичных заголовках SDK и в свойствах конфигурации ВМ и универсальной платформы интерфейс TPM не обнаружен. | Обязательная возможность не подтверждена. Блокирует запуск по выбранному профилю. |
| Диск и установочный носитель | `VZNVMExpressControllerDeviceConfiguration`, `VZUSBMassStorageDeviceConfiguration`, `VZVirtioBlockDeviceConfiguration`. | Microsoft документирует встроенный StorNVMe. Обнаружение контроллера VZ драйвером выбранного Windows ARM64, поддержка носителя установщиком и наличие подписанного ARM64-драйвера для VirtIO Block остаются непроверенными. [StorNVMe](https://learn.microsoft.com/en-us/windows-hardware/drivers/storage/nvme-features-supported-by-stornvme). |
| Консоль | `VZVirtioConsoleDeviceSerialPortConfiguration` и `VZFileHandleSerialPortAttachment`. | Доступен хостовый канал VirtIO Console. Драйвер Windows ARM64 и пригодность канала для загрузочной диагностики не установлены. Windows выбирает транспорт KD по типу и подтипу из DBG2. [Таблица отладочных портов DBG2](https://learn.microsoft.com/en-us/windows-hardware/drivers/bringup/acpi-debug-port-table). |
| Графика | `VZVirtioGraphicsDeviceConfiguration`, `VZVirtioGraphicsScanoutConfiguration`, `VZVirtualMachineView`. | Можно описать вывод 1280×720. EFI-видеовывод, отображение установщика и наличие драйвера Windows ARM64 с DirectX 12 и WDDM 2.0 остаются непроверенными. |
| Ввод | `VZXHCIControllerConfiguration`, `VZUSBKeyboardConfiguration`, `VZUSBScreenCoordinatePointingDeviceConfiguration`. | Конфигурации публичны. Приём событий клавиатуры и указателя в прошивке, WinPE и установленной системе не проверен. |

## Повтор проверки SDK

На хосте ARM64 с macOS 27.3 (26C5056a), SDK 27.3 и Swift 6.4.4. Компилятор проверяет только типы и доступность API. Функция ниже не вызывается, образ диска и экземпляр виртуальной машины не создаются. Поиск по заголовкам дополняет просмотр объявлений двух конфигураций и ограничен установленным публичным SDK.

```bash
set -euo pipefail
probe=$(mktemp -d)
trap 'rm -rf "$probe"' EXIT
sdk=$(xcrun --show-sdk-path)
headers=$(cd "$sdk/System/Library/Frameworks/Virtualization.framework/Headers" && pwd -P)
sw_vers
xcrun --show-sdk-version
xcrun swiftc --version
rg --files "$headers" -g '*.h' | wc -l
rg '^@property' "$headers"/{VZGenericPlatformConfiguration,VZVirtualMachineConfiguration}.h
result=0
rg -ni '\b(TPM|ACPI|SPCR|DBG2|GOP|UART)\b|\btrusted platform module\b' "$headers" -g '*.h' || result=$?
case $result in
  0) echo 'Обнаружены совпадения, проверьте объявления вручную.'; exit 1 ;;
  1) echo 'Совпадений в публичных заголовках нет.' ;;
  *) exit "$result" ;;
esac
cat > "$probe/Устройства.swift" <<'SWIFT'
import Foundation
import Virtualization

@MainActor
func проверитьТипы(
    образ: VZDiskImageStorageDeviceAttachment,
    переменные: VZEFIVariableStore
) throws {
    let конфигурация = VZVirtualMachineConfiguration()
    конфигурация.platform = VZGenericPlatformConfiguration()
    let загрузчик = VZEFIBootLoader()
    try переменные.enrollDefaultSecureBootSignatures()
    try переменные.enableSecureBootUsingDefaultPlatformKey()
    загрузчик.variableStore = переменные
    конфигурация.bootLoader = загрузчик
    конфигурация.storageDevices = [
        VZNVMExpressControllerDeviceConfiguration(attachment: образ),
        VZUSBMassStorageDeviceConfiguration(attachment: образ),
        VZVirtioBlockDeviceConfiguration(attachment: образ),
    ]
    let консоль = VZVirtioConsoleDeviceSerialPortConfiguration()
    консоль.attachment = VZFileHandleSerialPortAttachment(
        fileHandleForReading: nil, fileHandleForWriting: nil)
    конфигурация.serialPorts = [консоль]
    let графика = VZVirtioGraphicsDeviceConfiguration()
    графика.scanouts = [
        VZVirtioGraphicsScanoutConfiguration(widthInPixels: 1280, heightInPixels: 720),
    ]
    конфигурация.graphicsDevices = [графика]
    конфигурация.usbControllers = [VZXHCIControllerConfiguration()]
    конфигурация.keyboards = [VZUSBKeyboardConfiguration()]
    конфигурация.pointingDevices = [VZUSBScreenCoordinatePointingDeviceConfiguration()]
    _ = VZVirtualMachineView()
}
SWIFT
xcrun swiftc -sdk "$sdk" -typecheck -swift-version 6 \
  -strict-concurrency=complete -warnings-as-errors "$probe/Устройства.swift"
echo 'Публичные типы и вызовы Swift проверены.'
```

<!-- FUM-MD-RECENCY:BEGIN -->
<!-- last-content-edit: 2026-12-07 09:40:50 MSK -->
<!-- content-sha256: sha256:8f06a619629382a892e52cc551717730ce627315c5377d4b9dd42acdb6fe0488 -->
<!-- FUM-MD-RECENCY:END -->
