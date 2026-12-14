import Foundation
import Virtualization

// Запускает образ приложения без окна на отдельном диске стенда.
@main @MainActor
struct ПроверкаСнимков {
    enum Сбой: Error { case загрузка, снимок, повтор }
    static func main() async {
        do { try await проверить() }
        catch { print(error); exit(1) }
    }
    static func проверить() async throws {
        let каталог = URL(fileURLWithPath: CommandLine.arguments[1])
        let ресурсы = URL(fileURLWithPath: CommandLine.arguments[2])
        let диск = каталог.appendingPathComponent("live.raw")
        let обрыв = каталог.appendingPathComponent("обрыв.raw")
        var повреждение = try Data(contentsOf: диск)
        повреждение[4095] = 1
        try повреждение.write(to: обрыв, options: .withoutOverwriting)
        do {
            _ = try ДискРедактора(обрыв)
            throw Сбой.снимок
        } catch CocoaError.fileReadCorruptFile {}
        guard try Data(contentsOf: обрыв) == повреждение else { throw Сбой.снимок }
        var прошлыйКадр: Data?
        let ввод = 16
        for шаг in 0...ввод {
            // VZ освобождает дескриптор предыдущей машины асинхронно.
            if шаг > 0 { try await Task.sleep(for: .milliseconds(100)) }
            let до = try Data(contentsOf: диск)
            let настройки = VZVirtualMachineConfiguration()
            настройки.bootLoader = VZLinuxBootLoader(kernelURL: ресурсы.appendingPathComponent("Resources/FUMOS.Image"))
            настройки.cpuCount = 1
            настройки.memorySize = 256 * 1024 * 1024
            let файл = try ДискРедактора(диск)
            defer { withExtendedLifetime(файл) {} }
            настройки.storageDevices = [файл.устройство]
            let экран = VZVirtioGraphicsDeviceConfiguration()
            экран.scanouts = [VZVirtioGraphicsScanoutConfiguration(widthInPixels: 640, heightInPixels: 480)]
            настройки.graphicsDevices = [экран]
            let имя = каталог.appendingPathComponent(String(шаг)).path
            var первый: Data?
            var последний: Data?
            let устройство = ПробаVirtIO.медиа([ресурсы.appendingPathComponent("MacOS/import").path,
                                                  имя + ".mp4", имя + ".raw"]) { _, _, текст in
                var ответ = Data(repeating: 0, count: 512)
                if первый == nil {
                    первый = текст
                    if шаг < ввод {
                        ответ[0] = 1
                        ответ[1] = 2
                        ответ[9] = UInt8(65 + шаг)
                    }
                } else { последний = текст }
                return ответ
            }
            настройки.customVirtioDevices = [устройство.подключить()]
            try настройки.validate()
            let гость = VZVirtualMachine(configuration: настройки)
            defer { withExtendedLifetime(устройство) {} }
            try await гость.start()
            let срок = ContinuousClock.now.advanced(by: .seconds(5))
            while гость.state == .running && ContinuousClock.now < срок {
                try await Task.sleep(for: .milliseconds(10))
            }
            guard гость.state == .stopped, let первый else {
                if гость.canStop { try await гость.stop() }
                throw Сбой.загрузка
            }
            if let прошлыйКадр, прошлыйКадр != первый { throw Сбой.повтор }
            let после = try Data(contentsOf: диск)
            guard после.count == 4096 * (1 + (шаг + 2) / 8) else { throw Сбой.снимок }
            if шаг < ввод {
                let смещение = (2 + шаг) * 512
                guard let последний, последний != первый, после.count >= смещение + 512,
                      после[512..<смещение] == до[512..<смещение],
                      после[смещение + 8] == 1,
                      после[(смещение + 512)...].allSatisfy({ $0 == 0 }) else { throw Сбой.снимок }
                прошлыйКадр = последний
            } else if до != после { throw Сбой.снимок }
            print("FUMOS", шаг, после.count)
        }
    }
}
