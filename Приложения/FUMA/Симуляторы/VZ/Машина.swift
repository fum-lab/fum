import CryptoKit
import Foundation
import Metal
import Virtualization
#if FUMA_VZ_TORRENT
import CLT
#endif

@available(macOS 27.0, *)
final class ПробаVirtIO: NSObject, VZCustomVirtioDeviceConfigurationDelegate, VZCustomVirtioDeviceDelegate {
    // Стенд подключает наблюдатель до создания устройства. Обе границы
    // измеряются на последовательной очереди того же устройства.
    var извлечьМетки: ((inout Data) -> Void)?
    var границаМаски: ((Bool) -> Void)?
    var черновик: (@Sendable (Data) -> Void)?
    private let очередь = DispatchQueue(label: "fum.vz.probe")
    private let расширениеИстории: Bool
    private let принятьВидео: ((Data) -> Data?)?
    private let вычислить: (UInt8) -> Data?

    init(расширениеИстории: Bool = false, принятьВидео: ((Data) -> Data?)? = nil, вычислить: @escaping (UInt8) -> Data?) {
        self.расширениеИстории = расширениеИстории
        self.принятьВидео = принятьВидео
        self.вычислить = вычислить
        super.init()
    }

    convenience init(_ устройство: any MTLDevice, исходник: String) throws {
        guard let команды = устройство.makeCommandQueue() else { throw Машина.Отказ.машина }
        let библиотека = try устройство.makeLibrary(source: исходник, options: nil)
        guard let функция = библиотека.makeFunction(name: "probe") else { throw Машина.Отказ.машина }
        let конвейер = try устройство.makeComputePipelineState(function: функция)
        self.init { вход in
            guard let буфер = устройство.makeBuffer(length: 512, options: .storageModeShared),
                  let команда = команды.makeCommandBuffer(),
                  let кодировщик = команда.makeComputeCommandEncoder() else { return nil }
            кодировщик.setComputePipelineState(конвейер)
            кодировщик.setBuffer(буфер, offset: 0, index: 0)
            var вход = вход
            кодировщик.setBytes(&вход, length: 1, index: 1)
            кодировщик.dispatchThreads(.init(width: 512, height: 1, depth: 1),
                                       threadsPerThreadgroup: .init(width: 32, height: 1, depth: 1))
            кодировщик.endEncoding()
            команда.commit()
            команда.waitUntilCompleted()
            guard команда.status == .completed, команда.gpuStartTime > 0,
                  команда.gpuEndTime > команда.gpuStartTime else { return nil }
            return Data(bytes: буфер.contents(), count: 512)
        }
    }

    #if FUMA_VZ_VULKAN
    convenience init(модульVulkan: Data) throws {
        guard !модульVulkan.isEmpty, модульVulkan.count.isMultiple(of: 4) else { throw Машина.Отказ.аргументы }
        let слова = stride(from: 0, to: модульVulkan.count, by: 4).map { смещение in
            UInt32(littleEndian: модульVulkan.withUnsafeBytes { $0.loadUnaligned(fromByteOffset: смещение, as: UInt32.self) })
        }
        let vulkan = try ВычислениеVulkan()
        self.init { вход in
            guard let модуль = try? vulkan.загрузить(слова) else { return nil }
            defer { vulkan.закрыть(модуль) }
            guard let выход = try? vulkan.выполнить(модуль, вход: UInt32(вход)), выход <= 9 else { return nil }
            var ответ = Data(count: 512)
            ответ[0] = 48 + UInt8(выход)
            return ответ
        }
    }
    #endif

    struct ЛистГостя: Sendable {
        let граница: UInt64
        let номер: UInt8
        let текст: String
        var допускПодготовки: UInt8? = nil
        var байтДопуска = 0
    }

    static func медиа(_ видео: [String], показать: ((Data, Int, Data, UInt64, UInt64, ЛистГостя, Data?) -> Data?)? = nil) -> ПробаVirtIO {
        var кадры: Data?
        var маскаХолста: Data?
        var заголовокХолста: Data?
        var ожидаемыйДопуск: (заголовок: Data, маска: Data)?
        return ПробаVirtIO(принятьВидео: { данные in
            if данные.count == 1216272 {
                guard данные.prefix(272) == заголовокХолста else { return nil }
                маскаХолста = Data(данные.dropFirst(272))
                return Data([3]) + Data(count: 511)
            }
            if данные.count == 384272 || данные.count == 272, let показать, let кадры {
                let сектор = данные[10..<16].reversed().reduce(UInt64(0)) { ($0 << 8) | UInt64($1) }
                let принято = данные.withUnsafeBytes { UInt64(littleEndian: $0.loadUnaligned(as: UInt64.self)) }
                let длина = Int(данные[17])
                guard данные[16] < 7, длина <= 254,
                      данные[(18 + длина)..<272].allSatisfy({ $0 == 0 }),
                      let строка = String(data: данные[18..<(18 + длина)], encoding: .utf8) else { return nil }
                let код = данные[8]
                let маска: Data
                if let ожидаемый = ожидаемыйДопуск {
                    ожидаемыйДопуск = nil
                    var сверка = Data(данные.prefix(272))
                    сверка[8] &= 0xfe
                    guard данные.count == 272, сверка == ожидаемый.заголовок else { return nil }
                    маска = ожидаемый.маска
                } else {
                    guard код == 4, данные.count == 384272 else { return nil }
                    маска = Data(данные.dropFirst(272))
                }
                var лист = ЛистГостя(граница: принято & 0x0000_ffff_ffff_ffff, номер: данные[16], текст: строка)
                if код != 4 {
                    лист.допускПодготовки = код & 0x1f
                    лист.байтДопуска = данные.count
                }
                var ключ = Data(данные.prefix(272))
                ключ[8] = 5
                if let прежний = заголовокХолста {
                    ключ[9] = прежний[9]
                    if прежний != ключ { маскаХолста = nil }
                    ключ[9] = данные[9]
                }
                let ответ = показать(кадры, Int(данные[9]), маска, сектор, принято, лист, маскаХолста)
                if let ответ, ответ.first == 6 {
                    guard ответ.count == 512, ответ[1] < 16 else { return nil }
                    ключ[8] = 0x80 | (ответ[1] << 1)
                    ожидаемыйДопуск = (ключ, маска)
                }
                if ответ?.first == 2 { заголовокХолста = ключ }
                return ответ
            }
            guard кадры == nil, SHA256.hash(data: данные).map({ String(format: "%02x", $0) }).joined()
                    == "ee8d62314134bad16c8a7d660171d7ccdad1198ddeb58be5ca781efe6273047e" else { return nil }
            let процесс = Process()
            процесс.executableURL = URL(fileURLWithPath: видео[0])
            процесс.arguments = [видео[1], видео[2], "--hardware"]
            процесс.standardOutput = FileHandle.standardError
            var ответ = Data(repeating: 0, count: 512)
            ответ[0] = 48
            do {
                try данные.write(to: URL(fileURLWithPath: видео[1]), options: .withoutOverwriting)
                try процесс.run()
                процесс.waitUntilExit()
                guard процесс.terminationStatus == 0,
                      let результат = try? Data(contentsOf: URL(fileURLWithPath: видео[2]), options: .mappedIfSafe),
                      результат.count == 14_745_600 else { return ответ }
                кадры = результат
                ответ[0] = 49
                ответ[1] = 12
                ответ.replaceSubrange(2..<34, with: Data(SHA256.hash(data: результат)))
            } catch { return ответ }
            return ответ
        }, вычислить: { _ in nil })
    }

    func подключить() -> VZCustomVirtioDeviceConfiguration {
        let устройство = VZCustomVirtioDeviceConfiguration()
        устройство.deviceID = 63
        устройство.pciClassID = 0xff
        устройство.virtioQueueCount = 1
        устройство.provider = VZCustomVirtioDeviceDelegateProvider(deviceQueue: очередь, delegate: self)
        return устройство
    }

    func customVirtioConfiguration(_ deviceConfiguration: VZCustomVirtioDeviceConfiguration,
                                   didCreateDevice device: VZCustomVirtioDevice) {
        device.delegate = self
    }

    func customVirtioDevice(_ device: VZCustomVirtioDevice, didReceiveNotificationFor queue: VZVirtioQueue) {
        while let запрос = queue.nextElement() {
            let наблюдать = границаМаски != nil && запрос.readBuffersByteCount == 384272 ? границаМаски : nil
            наблюдать?(true)
            defer {
                запрос.returnToQueue()
                наблюдать?(false)
            }
            #if FUMA_CYCLE_DIAGNOSTICS
            if запрос.readBuffersByteCount == 16, запрос.writeBuffersByteCount == 1,
               let сообщение = try? запрос.readBytes(withExactLength: 16),
               сообщение == Data("FUMA:HISTORY:02\n".utf8) ||
               сообщение.starts(with: "FUMIO1".utf8) ||
               сообщение.starts(with: "FUMEM1".utf8) ||
                сообщение == Data("FUMA:SLOTCRC:01\n".utf8) ||
                сообщение == Data("FUMA:SLOTERR:99\n".utf8) ||
                сообщение == Data("FUMA:SLOTERR:18\n".utf8) ||
                сообщение == Data("FUMA:SLOTERR:19\n".utf8) ||
                сообщение == Data("FUMA:RESERVE:99\n".utf8) ||
                (сообщение.starts(with: "FUMA:CHOICE:01".utf8) &&
                 (49...54).contains(сообщение[14]) && сообщение.last == 10) ||
                (сообщение.starts(with: "FUMA:CHOICE:02".utf8) &&
                 (49...57).contains(сообщение[14]) && сообщение.last == 10) ||
                сообщение == Data("FUMA:REPLAY:028\n".utf8) ||
                (сообщение.starts(with: "FUMA:CHOICE:03".utf8) &&
                 (48...52).contains(сообщение[14]) && сообщение.last == 10) {
                if сообщение == Data("FUMA:HISTORY:02\n".utf8) {
                    FileHandle.standardOutput.write(сообщение)
                    try? запрос.write(Data([расширениеИстории ? 2 : 0]))
                    continue
                }
                FileHandle.standardOutput.write(сообщение)
                try? запрос.write(Data([1]))
                continue
            }
            #endif
            if let принятьВидео {
                let размер = запрос.readBuffersByteCount
                if размер == 384009, запрос.writeBuffersByteCount == 2,
                   let черновик, let блок = try? запрос.readBytes(withExactLength: размер), блок[8] == 7 {
                    черновик(Data(блок.dropFirst(9)))
                    try? запрос.write(Data([7, 0]))
                    continue
                }
                if размер == 272 || размер == 384272 || размер == 1216272,
                   запрос.writeBuffersByteCount == 513 || запрос.writeBuffersByteCount == 4609,
                   var блок = try? запрос.readBytes(withExactLength: размер),
                   блок[9] < 12 {
                    switch (размер, блок[8]) {
                    case (272, 0x80...0x9f), (384272, 4), (1216272, 5): break
                    default: continue
                    }
                    if размер == 384272 { извлечьМетки?(&блок) }
                    guard var ответ = принятьВидео(блок) else { continue }
                    if ответ.count == 512 && ответ[0] != 1 && запрос.writeBuffersByteCount == 4609 {
                        ответ.count = 4608
                    }
                    guard ответ.count + 1 == запрос.writeBuffersByteCount else { continue }
                    ответ.append(0)
                    try? запрос.write(ответ)
                    continue
                }
                guard запрос.readBuffersByteCount == 576881, запрос.writeBuffersByteCount == 513,
                      let пакет = try? запрос.readBytes(withExactLength: 576881),
                      пакет.prefix(8).allSatisfy({ $0 == 0 }), пакет[8] == 3,
                      пакет[9..<16].allSatisfy({ $0 == 0 }),
                      var ответ = принятьВидео(Data(пакет.dropFirst(16))) else { continue }
                ответ.append(0)
                try? запрос.write(ответ)
                continue
            }
            guard запрос.readBuffersByteCount == 16, запрос.writeBuffersByteCount == 513,
                  let заголовок = try? запрос.readBytes(withExactLength: 16),
                  заголовок.prefix(8).allSatisfy({ $0 == 0 }), заголовок[8] < 9,
                  заголовок.suffix(7).allSatisfy({ $0 == 0 }),
                  var ответ = вычислить(заголовок[8]) else { continue }
            ответ.append(0)
            try? запрос.write(ответ)
        }
    }
}

#if !FUMA_MEDIA_WINDOW
@main
#endif
struct Машина {
    enum Отказ: Error { case аргументы, нетВиртуализации, машина, срок, срокARM64 }

    @MainActor static func main() async {
        do { try await выполнить(Array(CommandLine.arguments.dropFirst())) }
        catch Отказ.срокARM64 {
            FileHandle.standardError.write(Data("FUMA:VZ:TIMEOUT\n".utf8))
            exit(4)
        }
        catch {
            FileHandle.standardError.write(Data("Linux VM — \(error)\n".utf8))
            exit(1)
        }
    }

    private static func принятьОбраз(_ исходноеЯдро: String? = nil) throws {
        let предел = (исходноеЯдро == nil ? 5 : 6) * 1024 * 1024
        func хеш(_ данные: Data) -> String {
            SHA256.hash(data: данные).map { String(format: "%02x", $0) }.joined()
        }
        var данные = Data()
        while let блок = try FileHandle.standardInput.read(upToCount: 65536), !блок.isEmpty {
            guard данные.count + блок.count <= предел else { throw Отказ.машина }
            данные.append(блок)
        }
        guard let текст = String(data: данные, encoding: .ascii) else { throw Отказ.машина }
        var строки = текст.split(whereSeparator: \.isNewline)
        if строки.last == "reboot: Power down" { строки.removeLast() }
        if строки.count > 1 && строки[1] == "FUMA:CLOCK" { строки.remove(at: 1) }
        var шаг = 100
        while строки.count > 1 && строки[1] == "FUMA:STEP \(шаг)" {
            строки.remove(at: 1)
            шаг += 100
        }
        var эталон = "776921191685ca4d1cfccde69d5905aad3cd0cec238ef93f7edd199f9ece1125"
        if исходноеЯдро != nil {
            эталон = "b43d5ee4d367ba13c1b9344eb07da8a0c9a3d3c7e9fe59c76bb4ebca6bedf85d"
            guard строки.count > 8, строки[1] == "FUMA:CONFIG",
                  let abi = строки.firstIndex(of: "FUMA:ABI"), abi > 2,
                  let начало = строки.firstIndex(of: "FUMA:IMAGE"), начало > abi + 2,
                  строки[начало - 1] == эталон,
                  let конфигурация = Data(base64Encoded: строки[2..<abi].joined()),
                  хеш(конфигурация) == "2414a0d767b86a919886df273d3854539dc949d862d457f3c31db229ba14b643",
                  let таблица = Data(base64Encoded: строки[(abi+1)..<(начало-1)].joined()),
                  хеш(таблица) == "509797b8e967e478eabde58e5eb76852e5440a81ed58cb2ffd855ea0da711fed"
            else { throw Отказ.машина }
            строки.removeSubrange(1..<начало)
        }
        let версия = исходноеЯдро ?? "6.12.120"
        guard строки.count >= 5, строки[0] == "BUILD \(версия)-fuma 13.3.0",
              строки[1] == "FUMA:IMAGE", строки.suffix(2).elementsEqual(["FUMA:END","FUMA:OK"]),
              let образ = Data(base64Encoded: строки.dropFirst(2).dropLast(2).joined()),
              хеш(образ) == эталон else { throw Отказ.машина }
        try FileHandle.standardOutput.write(contentsOf: образ)
    }

    @MainActor
    private final class ИсходГостя: NSObject, VZVirtualMachineDelegate {
        var остановился = false
        var ошибка: (any Error)?

        nonisolated func guestDidStop(_ virtualMachine: VZVirtualMachine) {
            Task { @MainActor in остановился = true }
        }

        nonisolated func virtualMachine(_ virtualMachine: VZVirtualMachine, didStopWithError error: any Error) {
            Task { @MainActor in ошибка = error }
        }
    }

    @MainActor private static func подключитьГрафику(к конфигурация: VZVirtualMachineConfiguration) {
        let устройство = VZVirtioGraphicsDeviceConfiguration()
        устройство.scanouts = [VZVirtioGraphicsScanoutConfiguration(widthInPixels: 640, heightInPixels: 480)]
        конфигурация.graphicsDevices = [устройство]
    }

    @MainActor private static func подключитьКлавиатуру(к конфигурация: VZVirtualMachineConfiguration) {
        конфигурация.keyboards = [VZUSBKeyboardConfiguration()]
        конфигурация.pointingDevices = [VZUSBScreenCoordinatePointingDeviceConfiguration()]
        if #available(macOS 15.0, *) {
            конфигурация.usbControllers = [VZXHCIControllerConfiguration()]
        }
    }

    @MainActor private static func проверитьARM64(_ путь: String, диск: String?, запись: Bool = false, полныйЦикл: Bool = false, расширениеИстории: Bool = false, графика: Bool = false, клавиатура: Bool = false, шейдер: String? = nil, vulkan: Bool = false, торрент: Bool = false, видео: [String] = [], vCPU: Int = 1) async throws {
        guard путь.hasPrefix("/"), FileManager.default.isReadableFile(atPath: путь)
        else { throw Отказ.аргументы }
        guard VZVirtualMachine.isSupported else { throw Отказ.нетВиртуализации }
        let конфигурация = VZVirtualMachineConfiguration()
        конфигурация.bootLoader = VZLinuxBootLoader(kernelURL: URL(fileURLWithPath: путь))
        конфигурация.cpuCount = vCPU
        конфигурация.memorySize = 256 * 1024 * 1024
        if let диск {
            guard диск.hasPrefix("/"), FileManager.default.isReadableFile(atPath: диск) else { throw Отказ.аргументы }
            let накопитель = try VZDiskImageStorageDeviceAttachment(url: URL(fileURLWithPath: диск),
                readOnly: !запись, cachingMode: .automatic, synchronizationMode: .full)
            конфигурация.storageDevices = [VZVirtioBlockDeviceConfiguration(attachment: накопитель)]
        }
        if графика {
            подключитьГрафику(к: конфигурация)
        }
        if клавиатура {
            подключитьКлавиатуру(к: конфигурация)
        }
        let пробаУстройства: AnyObject?
        if !торрент, видео.count == 3 {
            guard #available(macOS 27.0, *) else { throw Отказ.машина }
            let проба = ПробаVirtIO.медиа(видео)
            конфигурация.customVirtioDevices = [проба.подключить()]
            пробаУстройства = проба
        } else if торрент {
            #if FUMA_VZ_TORRENT
            guard #available(macOS 27.0, *) else { throw Отказ.машина }
            let проба = ПробаVirtIO { @Sendable операция in
                if операция == 2, видео.count == 2 {
                    let итог = fum_lt_sample(видео[0], видео[1])
                    FileHandle.standardError.write(Data("torrent status=\(итог)\n".utf8))
                    var ответ = Data(repeating: 0, count: 512)
                    ответ[0] = итог >= 4 ? 49 : 48
                    return ответ
                }
                guard операция == 1, видео.isEmpty else { return nil }
                let узлы = fum_lt_dht_nodes()
                FileHandle.standardError.write(Data("DHT nodes=\(узлы)\n".utf8))
                var ответ = Data(repeating: 0, count: 512)
                ответ[0] = узлы > 0 ? 49 : 48
                withUnsafeBytes(of: узлы.littleEndian) { ответ.replaceSubrange(4..<8, with: $0) }
                return ответ
            }
            конфигурация.customVirtioDevices = [проба.подключить()]
            пробаУстройства = проба
            #else
            throw Отказ.аргументы
            #endif
        } else if let шейдер {
            guard #available(macOS 27.0, *) else { throw Отказ.машина }
            let url = URL(fileURLWithPath: шейдер)
            let проба: ПробаVirtIO
            if vulkan {
                #if FUMA_VZ_VULKAN
                проба = try ПробаVirtIO(модульVulkan: Data(contentsOf: url))
                #else
                throw Отказ.аргументы
                #endif
            } else {
                guard let устройство = MTLCreateSystemDefaultDevice() else { throw Отказ.машина }
                let исходник = try String(contentsOf: url, encoding: .utf8)
                проба = try ПробаVirtIO(устройство, исходник: исходник)
            }
            конфигурация.customVirtioDevices = [проба.подключить()]
            пробаУстройства = проба
        } else {
            #if FUMA_CYCLE_DIAGNOSTICS
            guard #available(macOS 27.0, *) else { throw Отказ.машина }
            let проба = ПробаVirtIO(расширениеИстории: расширениеИстории) { _ in nil }
            конфигурация.customVirtioDevices = [проба.подключить()]
            пробаУстройства = проба
            #else
            пробаУстройства = nil
            #endif
        }
        defer { withExtendedLifetime(пробаУстройства) {} }
        try конфигурация.validate()

        let машина = VZVirtualMachine(configuration: конфигурация)
        let исход = ИсходГостя()
        машина.delegate = исход
        try await машина.start()
        let срок = ContinuousClock.now.advanced(by: .seconds(торрент ? 75 : (полныйЦикл ? 15 : 5)))
        while !исход.остановился {
            if let ошибка = исход.ошибка { throw ошибка }
            if ContinuousClock.now >= срок {
                // Состояние .error может стать видимым до доставки ошибки делегату.
                if машина.state == .error { throw Отказ.машина }
                if машина.canStop { try await машина.stop() }
                throw Отказ.срокARM64
            }
            try await Task.sleep(for: .milliseconds(25))
        }
        print("FUMA:VZ:PSCI:OFF")
    }

    @MainActor static func выполнить(_ пути: [String]) async throws {
        #if FUMA_VZ_MEDIA
        if пути.count == 6, пути[0] == "--проверить-arm64", пути[2] == "--media-engine",
           пути.suffix(3).allSatisfy({ $0.hasPrefix("/") }), !FileManager.default.fileExists(atPath: пути[5]) {
            return try await проверитьARM64(пути[1], диск: nil, видео: Array(пути.suffix(3)))
        }
        #endif
        #if FUMA_VZ_TORRENT
        if пути.count == 5, пути[0] == "--проверить-arm64", пути[2] == "--torrent" {
            let metadata = try Data(contentsOf: URL(fileURLWithPath: пути[3]))
            guard Insecure.SHA1.hash(data: metadata).map({String(format: "%02x", $0)}).joined() == "6d161deec9e8dba11644b484373bc9d3160c922c",
                  пути[4].hasPrefix("/"), !FileManager.default.fileExists(atPath: пути[4]) else { throw Отказ.аргументы }
            try FileManager.default.createDirectory(atPath: пути[4], withIntermediateDirectories: false)
            return try await проверитьARM64(пути[1], диск: nil, торрент: true, видео: Array(пути.suffix(2)))
        }
        if пути.count == 3, пути[0] == "--проверить-arm64", пути[2] == "--dht" {
            return try await проверитьARM64(пути[1], диск: nil, торрент: true)
        }
        #endif
        if пути.count == 4, пути[0] == "--проверить-arm64",
           ["--metal", "--vulkan"].contains(пути[2]), пути[3].hasPrefix("/") {
            return try await проверитьARM64(пути[1], диск: nil, шейдер: пути[3], vulkan: пути[2] == "--vulkan")
        }
        if пути.count == 3, пути[0] == "--проверить-arm64",
           ["--графика", "--клавиатура"].contains(пути[2]) {
            return try await проверитьARM64(пути[1], диск: nil, графика: true, клавиатура: пути[2] == "--клавиатура")
        }
        if пути.count == 3, пути[0] == "--проверить-arm64",
           let число = ["--два-vcpu": 2, "--три-vcpu": 3][пути[2]] {
            return try await проверитьARM64(пути[1], диск: nil, vCPU: число)
        }
        if (2...3).contains(пути.count), пути[0] == "--проверить-arm64" {
            return try await проверитьARM64(пути[1], диск: пути.count == 3 ? пути[2] : nil)
        }
        if пути.count == 4, пути[0] == "--проверить-arm64", пути[3] == "--запись-три-vcpu" {
            return try await проверитьARM64(пути[1], диск: пути[2], запись: true, vCPU: 3)
        }
        if пути.count == 4, пути[0] == "--проверить-arm64",
           ["--запись", "--запись-цикла", "--запись-и-графика", "--запись-и-история"].contains(пути[3]) {
            return try await проверитьARM64(пути[1], диск: пути[2], запись: true, полныйЦикл: пути[3] == "--запись-цикла", расширениеИстории: пути[3] == "--запись-и-история", графика: пути[3] == "--запись-и-графика")
        }
        if пути == ["--принять-образ"] { return try принятьОбраз() }
        if пути.count == 2, пути[0] == "--принять-7.3.7",
           ["6.12.120","7.3.7"].contains(пути[1]) { return try принятьОбраз(пути[1]) }
        let проверкаУстройств = пути.count == 3 && пути[2] == "--проверить-linux-устройства"
        let ramfs = проверкаУстройств || пути.count == 4 && пути[3] == "--ramfs" && пути[2] != "--собрать-ядро"
        let проверкаДиска = пути.count == 4 && пути[2] == "--проверить-linux-диск"
            && FileManager.default.isReadableFile(atPath: пути[3])
        guard пути.count == 3 || ramfs || проверкаДиска,
              ["", "--поток-нативных-вызовов", "--собрать-ядро"].contains(пути[2]) || проверкаДиска || проверкаУстройств,
              пути.prefix(2).allSatisfy({ FileManager.default.isReadableFile(atPath: $0) })
        else { throw Отказ.аргументы }
        guard VZVirtualMachine.isSupported else { throw Отказ.нетВиртуализации }
        let загрузчик = VZLinuxBootLoader(kernelURL: URL(fileURLWithPath: пути[0]))
        загрузчик.initialRamdiskURL = URL(fileURLWithPath: пути[1])
        let rootfs = ramfs ? " rootfstype=ramfs" : ""
        загрузчик.commandLine = "console=hvc0 quiet panic=1\(rootfs) rdinit=/init -- " + пути[2]

        let порт = VZVirtioConsoleDeviceSerialPortConfiguration()
        порт.attachment = VZFileHandleSerialPortAttachment(fileHandleForReading: nil, fileHandleForWriting: .standardOutput)
        let конфигурация = VZVirtualMachineConfiguration()
        конфигурация.bootLoader = загрузчик
        let сборка = пути[2] == "--собрать-ядро"
        конфигурация.cpuCount = сборка ? 6 : 1
        let памятьМиБ = сборка ? 6144 : (проверкаДиска || проверкаУстройств ? 768 : 256)
        конфигурация.memorySize = UInt64(памятьМиБ) * 1024 * 1024
        if проверкаДиска {
            let диск = try VZDiskImageStorageDeviceAttachment(url: URL(fileURLWithPath: пути[3]), readOnly: true)
            конфигурация.storageDevices = [VZVirtioBlockDeviceConfiguration(attachment: диск)]
        }
        if проверкаУстройств {
            подключитьГрафику(к: конфигурация)
            подключитьКлавиатуру(к: конфигурация)
        }
        конфигурация.serialPorts = [порт]
        try конфигурация.validate()

        let машина = VZVirtualMachine(configuration: конфигурация)
        try await машина.start()
        let срок = ContinuousClock.now.advanced(by: .seconds(сборка ? 1800 : 45))
        while машина.state != .stopped {
            if машина.state == .error { throw Отказ.машина }
            if ContinuousClock.now >= срок {
                if машина.canStop { try await машина.stop() }
                throw Отказ.срок
            }
            try await Task.sleep(for: .milliseconds(25))
        }
    }
}
