import AppKit
import Metal
import QuartzCore
import Virtualization

@MainActor
private final class Лист: NSView {
    func обновитьРазмер() {
        guard let слой = layer as? CAMetalLayer, let окно = window else { return }
        let размер = convertToBacking(bounds).size
        guard размер.width > 0, размер.height > 0 else { return }
        слой.contentsScale = окно.backingScaleFactor
        let пиксели = CGSize(width: размер.width.rounded(), height: размер.height.rounded())
        if слой.drawableSize != пиксели { слой.drawableSize = пиксели }
    }
    override func layout() {
        super.layout()
        обновитьРазмер()
    }
    override func viewDidChangeBackingProperties() {
        super.viewDidChangeBackingProperties()
        обновитьРазмер()
    }
    let пробуждение = DispatchSemaphore(value: 0)
    var такт = ТактВидео()
    var завершение = false
    var связь = ПодключениеХолста(модель: nil, настроен: false)
    var выполняетсяВызов = false
    var события = ОчередьВвода()
    override var acceptsFirstResponder: Bool { true }
    override func keyDown(with event: NSEvent) {
        let пусто = события.пуста
        defer {
            if пусто && !события.пуста { пробуждение.signal() }
            if события.сбой { window?.title = "FUMA — ошибка записи ввода" }
        }
        guard !завершение, event.modifierFlags.intersection([.command, .control]).isEmpty else { return }
        if let запись = ОчередьВвода.возврат(код: event.keyCode, сдвиг: event.modifierFlags.contains(.shift)) {
            события.добавить(запись)
            return
        }
        if event.keyCode == 51 {
            события.добавить(Data([5] + Array(repeating: 0, count: 7) + [42] + Array(repeating: 0, count: 7)))
            return
        }
        for символ in (event.characters ?? "").unicodeScalars where символ.value >= 32 && символ.value < 0xf700 {
            var запись = Data(repeating: 0, count: 16)
            запись[0] = 2
            withUnsafeBytes(of: символ.value.littleEndian) { запись.replaceSubrange(8..<12, with: $0) }
            события.добавить(запись)
        }
    }
}

@main @MainActor
final class ВидеоFUMOS: NSObject, NSApplicationDelegate, NSWindowDelegate {
    private let слой = CAMetalLayer()
    private var основа: (данные: MTLBuffer, текст: MTLBuffer, ответ: Bool, размер: SIMD2<UInt32>)?
    private var экранQEMU = ЭкранQEMU(ProcessInfo.processInfo.environment["FUMA_QEMU_FRAME"])
    private var временныйКаталог: URL?
    private var адаптер: ПробаVirtIO?
    private var окно: NSWindow?
    private var носитель: ДискРедактора?
    private var машина: VZVirtualMachine?

    private static let проверка = Bundle.main.bundleIdentifier == "org.fum-lab.fuma.vz.window-test"
    private var кадрПроверен = false
    private var циклОтклонён = false

    static func main() {
        let запрос = CommandLine.arguments.dropFirst().first == "--проверить-окно"
        guard запрос == проверка else { exit(2) }
        if проверка {
            guard Bundle.main.object(forInfoDictionaryKey: "FUMACodexExecutable") == nil,
                  getenv("FUMA_FUM_GIT") == nil, getenv("FUMA_FUM_INBOX") == nil else { exit(2) }
            alarm(60)
        }
        #if FUMA_APP_CYCLE
        if let операция = CommandLine.arguments.dropFirst().first, ["--повторить-решение", "--повторить-источник"].contains(операция) {
            guard CommandLine.arguments.count == 4, CommandLine.arguments[2].hasPrefix("/") else { exit(2) }
            Task { @MainActor in
                do {
                    let база = URL(fileURLWithPath: CommandLine.arguments[2])
                    let принято: Bool
                    if операция == "--повторить-источник" {
                        принято = try await ЦиклВыпуска.общий.повторитьИсточник(CommandLine.arguments[3], из: база)
                    } else {
                        принято = try await ЦиклВыпуска.общий.повторитьРешение(CommandLine.arguments[3], из: база)
                    }
                    print(принято ? "FUMA:REPLAY:ACCEPT" : "FUMA:REPLAY:REJECT")
                    exit(0)
                } catch {
                    FileHandle.standardError.write(Data("FUMA:REPLAY:ERROR \(error)\n".utf8))
                    exit(1)
                }
            }
            dispatchMain()
        }
        if Array(CommandLine.arguments.dropFirst()) == ["--проверить-источник-графа"] {
            Task { @MainActor in
                do {
                    try await ЦиклВыпуска.общий.проверитьИсточник()
                    exit(0)
                } catch {
                    FileHandle.standardError.write(Data("FUMA:SOURCE:ERROR \(error)\n".utf8))
                    exit(1)
                }
            }
            dispatchMain()
        }
        if CommandLine.arguments.dropFirst().first == "--проверить-цикл" {
            guard CommandLine.arguments.count == 3, CommandLine.arguments[2].hasPrefix("/") else { exit(2) }
            Task { @MainActor in
                do {
                    try await ЦиклВыпуска.шаг(каталог: URL(fileURLWithPath: CommandLine.arguments[2]))
                    exit(0)
                } catch {
                    FileHandle.standardError.write(Data("FUMA:CYCLE:ERROR \(error)\n".utf8))
                    exit(1)
                }
            }
            dispatchMain()
        }
        #endif
        if let id = Bundle.main.bundleIdentifier,
           let другое = NSRunningApplication.runningApplications(withBundleIdentifier: id).first(where: {
               $0.processIdentifier != ProcessInfo.processInfo.processIdentifier && !$0.isTerminated
           }) {
            if проверка { exit(2) }
            другое.activate(options: [])
            return
        }
        let приложение = NSApplication.shared
        let делегат = ВидеоFUMOS()
        приложение.delegate = делегат
        приложение.setActivationPolicy(проверка ? .accessory : .regular)
        withExtendedLifetime(делегат) { приложение.run() }
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        Task {
            do { try await показать() }
            catch {
                if Self.проверка {
                    FileHandle.standardError.write(Data("FUMA:WINDOW:ERROR \(error)\n".utf8))
                    exit(1)
                }
                NSAlert(error: error).runModal()
                NSApp.terminate(nil)
            }
        }
    }

    private func показать() async throws {
        guard let образ = Bundle.main.url(forResource: "FUMOS", withExtension: "Image") else {
            throw CocoaError(.fileNoSuchFile)
        }
        let путьCLI = Bundle.main.object(forInfoDictionaryKey: "FUMACodexExecutable") as? String
        let версияCLI = Bundle.main.object(forInfoDictionaryKey: "FUMACodexVersion") as? String
        let профильCLI = Bundle.main.url(forResource: "Профиль-Codex", withExtension: "json")
        let подключить: @Sendable () -> CodexCLIContinuation? = {
            CodexCLIContinuation.подключить(путь: путьCLI, версия: версияCLI, профиль: профильCLI)
        }
        let недоступен = " · Codex недоступен, ввод сохраняется локально"
        let конфигурация = VZVirtualMachineConfiguration()
        конфигурация.bootLoader = VZLinuxBootLoader(kernelURL: образ)
        конфигурация.cpuCount = 1
        конфигурация.memorySize = 256 * 1024 * 1024
        guard let gpu = MTLCreateSystemDefaultDevice(), let очередь = gpu.makeCommandQueue(),
              let импорт = Bundle.main.url(forAuxiliaryExecutable: "import") else { throw CocoaError(.featureUnsupported) }
        let каталог = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: каталог, withIntermediateDirectories: false,
                                                attributes: [.posixPermissions: 0o700])
        временныйКаталог = каталог
        слой.device = gpu
        слой.pixelFormat = .bgra8Unorm
        слой.framebufferOnly = false
        let конвейер = try await КомпозицияMetal.создать(gpu)
        let пути = [импорт.path, каталог.appendingPathComponent("guest.mp4").path,
                    каталог.appendingPathComponent("video.raw").path]
        let поддержка = Self.проверка
            ? Bundle.main.bundleURL.deletingLastPathComponent().appendingPathComponent("данные")
            : try FileManager.default.url(for: .applicationSupportDirectory, in: .userDomainMask,
                                                     appropriateFor: nil, create: true)
        if Self.проверка {
            try FileManager.default.createDirectory(at: поддержка, withIntermediateDirectories: true)
        }
        let диск = try ОчередьВвода.дискОкна(Bundle.main.bundleURL.deletingLastPathComponent(),
                                           ресурсы: Bundle.main.bundleURL.appendingPathComponent("Contents"),
                                           хранилище: поддержка.appendingPathComponent("org.fum-lab.fuma.vz.video"))
        let (файл, очередьВвода) = try ДискРедактора.подключитьОкно(диск)
        носитель = файл
        конфигурация.storageDevices = [файл.устройство]
        let экран = VZVirtioGraphicsDeviceConfiguration()
        экран.scanouts = [VZVirtioGraphicsScanoutConfiguration(widthInPixels: 640, heightInPixels: 480)]
        конфигурация.graphicsDevices = [экран]
        let размер = NSRect(x: 0, y: 0, width: 800, height: 570)
        let вид = Лист(frame: размер)
        вид.события = очередьВвода
        вид.связь = ПодключениеХолста(модель: подключить(), настроен: путьCLI != nil)
        let сигнал = вид.пробуждение
        let проба = ProcessInfo.processInfo.environment["FUMA_PREVIEW"] == "1"
        let черновики = ОчередьЧерновика()
        let устройство = ПробаVirtIO.медиа(пути) { @Sendable [weak self] кадры, номер, текст, сектор, заголовок, лист, холст in
            if проба { черновики.подтвердить() }
            enum Ожидание { case выход, сбой, срок(DispatchTime), допуск(Data) }
            let ожидание: Ожидание = DispatchQueue.main.sync {
                guard вид.события.подтвердитьГостя(сектор, заголовок: заголовок) else {
                    self?.окно?.title = "FUMA — сохранение ввода не подтверждено"
                    return .выход
                }
                let свободно = вид.события.пуста && !вид.завершение && !вид.выполняетсяВызов
                if лист.допускПодготовки != nil {
                    if свободно, let модель = вид.связь.модель, let работа = вид.события.запустить(модель, после: лист) {
                        вид.выполняетсяВызов = true
                        Task { @MainActor [weak self] in
                            defer { вид.выполняетсяВызов = false }
                            do {
                                let ответ = try await работа.value
                                if !вид.события.завершитьВызов(ответ) {
                                    self?.окно?.title = "FUMA — ответ не сохранён"
                                }
                            } catch {
                                self?.окно?.title = "FUMA — исход вызова Codex неизвестен"
                            }
                        }
                    } else if вид.события.сбой { return .выход }
                } else if let запрос = вид.связь.принять(лист, свободно: свободно,
                          изЖурнала: вид.события.кадрИзЖурнала, подключить: подключить),
                          let модель = вид.связь.модель {
                    if вид.события.отметитьЗапрос(запрос, провайдер: модель.provider) {
                        return .допуск(вид.события.запросДопуска())
                    } else if вид.события.сбой {
                        self?.окно?.title = "FUMA — не удалось сохранить запрос холста"
                        return .выход
                    }
                }
                if вид.связь.настроен, let окно = self?.окно {
                    if вид.связь.модель == nil {
                        if !окно.title.hasSuffix(недоступен) { окно.title += недоступен }
                    } else if окно.title.hasSuffix(недоступен) {
                        окно.title.removeLast(недоступен.count)
                    }
                }
                if вид.завершение && вид.события.пуста { return .выход }
                let ответ = вид.события.актуальныйОтвет(для: лист) == nil ? nil : холст
                let внешний = ответ == nil ? self?.экранQEMU?.прочитать(gpu) : nil
                let размер = внешний?.1 ?? .zero
                guard let полотно = self?.слой.nextDrawable(), let команда = очередь.makeCommandBuffer(),
                      let код = команда.makeComputeCommandEncoder(),
                      let маска = текст.withUnsafeBytes({ gpu.makeBuffer(bytes: $0.baseAddress!, length: $0.count) }),
                      let данные = внешний?.0 ?? (ответ ?? кадры).withUnsafeBytes({ адрес in
                          gpu.makeBuffer(bytes: адрес.baseAddress!.advanced(by: ответ == nil ? номер * 1228800 : 0),
                                         length: ответ?.count ?? 1228800, options: .storageModeShared)
                      }) else { return .сбой }
                КомпозицияMetal.наложить(код, конвейер, данные, маска, полотно.texture, ответ: ответ != nil, размер: размер)
                if проба { self?.основа = (данные, маска, ответ != nil, размер) }
                команда.present(полотно)
                команда.commit()
                if Self.проверка, self?.кадрПроверен == false {
                    NSLog("FUMA:WINDOW:FRAME")
                    команда.waitUntilCompleted()
                    guard команда.status == .completed else { exit(1) }
                    self?.кадрПроверен = true
                }
                // На главном потоке снимаем прежний сигнал до проверки очереди.
                while сигнал.wait(timeout: .now()) == .success {}
                return .срок(вид.такт.ожидание(ввод: !вид.события.пуста || вид.завершение))
            }
            switch ожидание {
            case .допуск(let пакет): return пакет
            case .выход: return Data(count: 512)
            case .сбой: return nil
            case .срок(let срок): _ = сигнал.wait(timeout: срок)
            }
            return DispatchQueue.main.sync {
                if холст == nil && !вид.завершение, let ответ = вид.события.пакетХолста(для: лист) { return ответ }
                let пакет = вид.события.передатьСтраницу(группировать: true)
                var выдача = вид.такт.ответ(пакет, завершение: вид.завершение)
                if проба && выдача[0] == 1 { выдача[505] = 7 }
                return выдача
            }
        }
        if проба {
            устройство.черновик = { @Sendable [weak self] текст in
                черновики.передать { [weak self] актуален in
                    guard let self, let основа = self.основа,
                          let полотно = self.слой.nextDrawable(), let команда = очередь.makeCommandBuffer(),
                          let код = команда.makeComputeCommandEncoder(),
                          let маска = текст.withUnsafeBytes({ gpu.makeBuffer(bytes: $0.baseAddress!, length: $0.count) })
                    else { return }
                    КомпозицияMetal.наложить(код, конвейер, основа.данные, маска, полотно.texture,
                                             ответ: основа.ответ, сохранено: основа.текст, размер: основа.размер)
                    guard актуален() else { return }
                    команда.present(полотно)
                    команда.commit()
                }
            }
        }
        адаптер = устройство
        конфигурация.customVirtioDevices = [устройство.подключить()]
        try конфигурация.validate()
        let гость = VZVirtualMachine(configuration: конфигурация)
        машина = гость
        вид.layer = слой
        вид.wantsLayer = true
        let новое = NSWindow(contentRect: размер, styleMask: [.titled, .closable, .resizable, .miniaturizable],
                             backing: .buffered, defer: false)
        окно = новое
        новое.isReleasedWhenClosed = false
        новое.delegate = self
        let безОтвета = вид.события.учётХолста.безОтвета
        let источник = экранQEMU == nil ? "Squirrel / RFART419 · CC0" : "QEMU"
        новое.title = безОтвета == 0
            ? "FUMA — FUMOS · Apple VM · \(источник)"
            : "FUMA — при открытии запусков без сохранённого ответа: \(безОтвета)"
        if вид.связь.настроен && вид.связь.модель == nil {
            новое.title += недоступен
        }
        новое.contentAspectRatio = размер.size
        новое.contentView = вид
        новое.makeFirstResponder(вид)
        новое.center()
        вид.обновитьРазмер()
        try await гость.start()
        if !Self.проверка {
            новое.makeKeyAndOrderFront(nil)
            NSApp.activate()
        }
        #if FUMA_APP_CYCLE
        Task {
            do {
                let каталог = поддержка.appendingPathComponent("FUMA/ЦиклВыпуска")
                try await ЦиклВыпуска.шаг(каталог: каталог, доЗавершения: true)
            } catch {
                NSLog("FUMA: ошибка цикла выпуска %@", String(describing: error))
                guard Self.проверка else { return }
                циклОтклонён = true
                FileHandle.standardError.write(Data("FUMA:CYCLE:ERROR \(error)\n".utf8))
            }
            if Self.проверка {
                while !кадрПроверен {
                    do { try await Task.sleep(for: .milliseconds(10)) } catch { exit(1) }
                }
                // Событие выхода должно прийти вне текущей задачи главной очереди.
                RunLoop.main.perform { MainActor.assumeIsolated { NSApp.terminate(nil) } }
            }
        }
        #endif
    }

    func applicationWillTerminate(_ notification: Notification) {
        if let временныйКаталог { try? FileManager.default.removeItem(at: временныйКаталог) }
        if Self.проверка && циклОтклонён { exit(1) }
    }

    func windowShouldClose(_ sender: NSWindow) -> Bool {
        NSApp.terminate(nil)
        return false
    }

    func applicationShouldTerminate(_ sender: NSApplication) -> NSApplication.TerminateReply {
        guard let лист = окно?.contentView as? Лист else { return .terminateNow }
        func спросить() -> Bool {
            if Self.проверка { return false }
            let предупреждение = NSAlert()
            предупреждение.messageText = "FUMOS не подтвердила завершение работы"
            предупреждение.informativeText = "При выходе часть набранного текста может потеряться."
            предупреждение.addButton(withTitle: "Оставить окно открытым")
            предупреждение.addButton(withTitle: "Выйти")
            return предупреждение.runModal() == .alertSecondButtonReturn
        }
        guard let машина else {
            return лист.события.пуста || спросить() ? .terminateNow : .terminateCancel
        }
        if Self.проверка { NSLog("FUMA:WINDOW:TERMINATE") }
        лист.завершение = true
        лист.пробуждение.signal()
        Task {
            if Self.проверка { NSLog("FUMA:WINDOW:WAIT") }
            let выход = await ЗавершениеГостя.разрешить(машина,
                сохранено: { лист.события.пуста && !лист.события.сбой }, спросить: спросить)
            if Self.проверка {
                guard выход, машина.state == .stopped else { exit(1) }
                print(циклОтклонён ? "FUMA:WINDOW:METAL:REJECTED:STOP" : "FUMA:WINDOW:METAL:CYCLE:STOP")
            }
            if !выход {
                лист.завершение = false
                окно?.title = "FUMA — сохранение не подтверждено"
            }
            sender.reply(toApplicationShouldTerminate: выход)
        }
        return .terminateLater
    }
}
