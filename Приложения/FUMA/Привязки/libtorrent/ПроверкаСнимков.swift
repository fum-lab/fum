import Foundation
import Virtualization

// Запускает образ приложения без окна на отдельном диске стенда.
@main @MainActor
struct ПроверкаСнимков {
    enum Сбой: Error { case загрузка, снимок, повтор, контраст }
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
        let ввод = 17
        var задержки = [UInt64]()
        var записано = 0
        for шаг in 0...ввод {
            // VZ освобождает дескриптор предыдущей машины асинхронно.
            if шаг > 0 { try await Task.sleep(for: .milliseconds(100)) }
            let до = Data(try Data(contentsOf: диск, options: .alwaysMapped).prefix(32768))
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
            let прервать = [0, 6, 14, 16].contains(шаг)
            let порция = шаг == 16 ? 40 : (шаг < ввод ? 1 : 0)
            var началоВвода: UInt64?
            var отправлено = 0
            let готов = DispatchSemaphore(value: 0)
            var первый: Data?
            var последний: Data?
            let устройство = ПробаVirtIO.медиа([ресурсы.appendingPathComponent("MacOS/import").path,
                                                  имя + ".mp4", имя + ".raw"]) { _, _, текст in
                var ответ = Data(repeating: 0, count: 512)
                if let начало = началоВвода {
                    задержки.append(DispatchTime.now().uptimeNanoseconds - начало)
                    началоВвода = nil
                }
                if первый == nil { первый = текст }
                if отправлено < порция {
                    ответ[0] = 1
                    ответ[1] = 2
                    ответ[9] = UInt8(65 + шаг)
                    отправлено += 1
                    началоВвода = DispatchTime.now().uptimeNanoseconds
                } else if порция > 0 {
                    if последний == nil {
                        последний = текст
                        if прервать { готов.signal() }
                    }
                    if прервать { ответ[0] = 255 }
                }
                return ответ
            }
            настройки.customVirtioDevices = [устройство.подключить()]
            try настройки.validate()
            let гость = VZVirtualMachine(configuration: настройки)
            defer { withExtendedLifetime(устройство) {} }
            try await гость.start()
            let срок = ContinuousClock.now.advanced(by: .seconds(5))
            var остановлен = false
            while гость.state == .running && ContinuousClock.now < срок {
                if прервать && готов.wait(timeout: .now()) == .success {
                    try await гость.stop()
                    остановлен = true
                    break
                }
                try await Task.sleep(for: .milliseconds(10))
            }
            guard гость.state == .stopped, остановлен == прервать, let первый else {
                if гость.canStop { try await гость.stop() }
                throw Сбой.загрузка
            }
            if let прошлыйКадр, прошлыйКадр != первый { throw Сбой.повтор }
            let после = try Data(contentsOf: диск, options: .alwaysMapped)
            guard после.count == 4096 + 64 * 1024 * 1024 else { throw Сбой.снимок }
            if шаг < ввод {
                let начало = (2 + записано) * 512
                guard let последний, последний != первый,
                      после[..<начало] == до[..<начало] else { throw Сбой.снимок }
                for _ in 0..<порция {
                    let позиция = (2 + записано) * 512
                    записано += 1
                    guard после[позиция + 8] == 1, после[позиция + 24] == записано,
                          после[позиция + 24 + записано] == UInt8(65 + шаг) else { throw Сбой.снимок }
                }
                guard после[((2 + записано) * 512)..<32768].allSatisfy({ $0 == 0 }) else { throw Сбой.снимок }
                if шаг == 0 {
                    // Первая ячейка A без каретки, которая сама даёт непрозрачные пиксели.
                    guard последний.count == 1600 * 240 else { throw Сбой.контраст }
                    let буква = stride(from: 180, to: последний.count, by: 1600).flatMap {
                        последний[$0..<($0 + 20)]
                    }
                    guard буква.contains(255), буква.contains(0),
                          буква.contains(where: { $0 > 0 && $0 < 255 }) else { throw Сбой.контраст }
                }
                прошлыйКадр = последний
            } else if до != после.prefix(32768) { throw Сбой.снимок }
            print("FUMOS", шаг, записано, остановлен, после.count)
        }
        guard задержки.count == записано else { throw Сбой.повтор }
        задержки.sort()
        print("Ввод → маска, нс", записано, "p50", задержки[(записано - 1) / 2],
              "p95", задержки[(95 * записано - 1) / 100], "max", задержки[записано - 1])
    }
}
