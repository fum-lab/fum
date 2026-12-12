import AppKit
import Carbon.HIToolbox
import FUMStructuringOperatorMemory
import IOKit.hidsystem

@MainActor
final class ОкноВводаFUMOS: NSWindowController, NSWindowDelegate, NSApplicationDelegate {
    private let полоса: Полоса
    private let поток: ПотокВводаFUMOS
    private let журнал: ЖурналВводаFUMOS?
    private let графемы: ПрофильГрафемFUMA
    private enum КомандаКаретки { case влево, вправо, удалить }
    private enum Ввод {
        case отчёты([(UInt64, UInt64)])
        case каретка(КомандаКаретки)
    }
    private static let пустойСнимок: Data = {
        var байты = Data(repeating: 0, count: 512)
        байты[8] = 1
        байты[16] = 1
        return байты
    }()
    private var снимок = пустойСнимок
    private var очередь: [Ввод] = []
    private var обработка: Task<Void, Never>?
    private var переходНаПолныйЭкран = false
    private var завершение = false

    init(исполнитель: URL, каталог: URL? = nil) throws {
        журнал = try каталог.map(ЖурналВводаFUMOS.init)
        поток = try ПотокВводаFUMOS(исполнитель: исполнитель)
        полоса = Полоса(frame: NSRect(x: 0, y: 0, width: 720, height: 480))
        guard let ресурсы = Bundle.main.resourceURL else { throw ПотокВводаFUMOS.Отказ.недоступен }
        let unicode = ресурсы.appending(path: "fuma/packages/правила-unicode", directoryHint: .isDirectory)
        графемы = try ПрофильГрафемFUMA(ресурсы: .init(
            граф: Data(contentsOf: unicode.appending(path: "поток-графем.json")),
            таблицы: Data(contentsOf: unicode.appending(path: "таблицы.json")),
            поискUnicode: nil))
        let опция = ресурсы.appending(path: "fuma/packages/раскладка-клавиатуры/опция-keyboard.json")
        полоса.слойОпции = try JSONDecoder().decode([Int: Полоса.Назначение].self, from: Data(contentsOf: опция))
        let окно = NSWindow(contentRect: полоса.frame,
            styleMask: [.titled, .closable, .resizable, .miniaturizable], backing: .buffered, defer: false)
        super.init(window: окно)
        окно.title = "FUMOS — Unix"
        окно.delegate = self
        окно.collectionBehavior.insert(.fullScreenPrimary)
        полоса.isEditable = false
        полоса.isSelectable = true
        полоса.font = .monospacedSystemFont(ofSize: 24, weight: .regular)
        полоса.textContainerInset = NSSize(width: 20, height: 20)
        let холст = NSView(frame: полоса.frame)
        холст.wantsLayer = true
        холст.layer?.backgroundColor = Полоса.цветХолста.cgColor
        полоса.autoresizingMask = [.width, .height]
        холст.addSubview(полоса)
        окно.contentView = холст
        окно.makeFirstResponder(полоса)
        полоса.принять = { [weak self] in self?.поставитьВОчередь(.отчёты($0)) }
        полоса.каретка = { [weak self] in self?.поставитьВОчередь(.каретка($0)) }
        полоса.указать = { [weak self] смещение in
            guard let self else { return }
            guard обработка == nil else {
                window?.subtitle = "Дождитесь подтверждения ввода"
                return
            }
            поставитьВОчередь(.отчёты([(3, UInt64(смещение))]))
        }
    }

    required init?(coder: NSCoder) { nil }

    func windowDidBecomeKey(_ notification: Notification) {
        открытьПолноэкранныйХолст()
    }

    func windowDidEnterFullScreen(_ notification: Notification) {
        переходНаПолныйЭкран = false
        window?.makeFirstResponder(полоса)
    }

    func windowDidFailToEnterFullScreen(_ window: NSWindow) {
        переходНаПолныйЭкран = false
    }

    private func открытьПолноэкранныйХолст() {
        guard снимок[16] == 0, !переходНаПолныйЭкран, let window, window.isVisible,
              !window.styleMask.contains(.fullScreen) else { return }
        переходНаПолныйЭкран = true
        window.toggleFullScreen(nil)
    }

    func windowShouldClose(_ sender: NSWindow) -> Bool {
        guard обработка != nil else { return true }
        отложитьВыход(NSApplication.shared)
        return false
    }

    func windowWillClose(_ notification: Notification) {
        NSApplication.shared.terminate(nil)
    }

    func applicationShouldTerminate(_ sender: NSApplication) -> NSApplication.TerminateReply {
        guard обработка != nil else { return .terminateNow }
        отложитьВыход(sender)
        return .terminateCancel
    }

    private func отложитьВыход(_ приложение: NSApplication) {
        guard !завершение else { return }
        завершение = true
        Task {
            await завершитьВвод()
            приложение.terminate(nil)
        }
    }

    private func завершитьВвод() async {
        завершение = true
        await обработка?.value
        await поток.закрыть()
    }

    private func поставитьВОчередь(_ ввод: Ввод) {
        guard !завершение else { return }
        очередь.append(ввод)
        guard обработка == nil else { return }
        обработка = Task { await обработатьВвод() }
    }

    private func отчёты(_ ввод: Ввод) throws -> [(UInt64, UInt64)] {
        switch ввод {
        case .отчёты(let отчёты):
            return отчёты
        case .каретка(let команда):
            guard снимок[16] != 0 else { return [] }
            let длина = Int(снимок[24])
            let позиция = снимок[468] == 0 ? длина : Int(снимок[468]) - 1
            let текст = try Self.прочитатьСнимок(снимок).текст
            let границы = try графемы.границы(текст).байты
            let слева = границы.last { $0 < позиция }
            switch команда {
            case .влево:
                return слева.map { [(UInt64(3), UInt64($0))] } ?? []
            case .вправо:
                return границы.first { $0 > позиция }.map { [(UInt64(3), UInt64($0))] } ?? []
            case .удалить:
                guard let слева, let справа = границы.first(where: { $0 >= позиция }) else { return [] }
                return [(4, UInt64(слева) | (UInt64(справа) << 32))]
            }
        }
    }

    private func обработатьВвод() async {
        defer { обработка = nil }
        // Каждый пакет завершается отпущенными клавишами. Порция
        // создаётся в обработчике события и сохраняет порядок ввода.
        while !очередь.isEmpty {
            let ввод = очередь.removeFirst()
            let отчёты: [(UInt64, UInt64)]
            do {
                отчёты = try self.отчёты(ввод)
            } catch {
                window?.subtitle = "FUMOS не определил границы графем"
                continue
            }
            guard !отчёты.isEmpty else { continue }
            var диск = Data("FUMAINP2".utf8)
            func дописать(_ значение: UInt64) {
                var число = значение.littleEndian
                withUnsafeBytes(of: &число) { диск.append(contentsOf: $0) }
            }
            дописать(UInt64(отчёты.count))
            for (вид, значение) in отчёты {
                дописать(вид)
                дописать(значение)
            }
            диск.append(Data(repeating: 0, count: 512 - диск.count))
            диск.append(снимок)
            диск.append(Data(repeating: 0, count: 3072))
            do {
                guard let результат = try await поток.повторить(диск) else {
                    window?.subtitle = "FUMOS отклонил ввод"
                    continue
                }
                let новыйСнимок = результат.subdata(in: 1024..<1536)
                let вид = try Self.прочитатьСнимок(новыйСнимок)
                try журнал?.добавить(ввод: диск.prefix(512), снимок: новыйСнимок)
                показать(новыйСнимок, вид: вид)
                window?.subtitle = ""
            } catch {
                window?.subtitle = "Связь с FUMOS прервана"
                очередь.removeAll()
            }
        }
    }

    func восстановить() async throws {
        guard let журнал, журнал.количествоЗаписей > 0 else { return }
        let номер = журнал.количествоЗаписей
        let основание = номер > 1 ? Data(try журнал.прочитать(номер - 1).suffix(512)) : Self.пустойСнимок
        let восстановлен = try await Self.повторитьЗапись(try журнал.прочитать(номер),
            основание: основание, поток: поток)
        показать(восстановлен, вид: try Self.прочитатьСнимок(восстановлен))
    }

    private static func повторитьЗапись(_ запись: Data, основание: Data, поток: ПотокВводаFUMOS) async throws -> Data {
        var диск = Data(запись.prefix(512))
        диск.append(основание)
        диск.append(Data(repeating: 0, count: 3072))
        guard let результат = try await поток.повторить(диск),
              результат.subdata(in: 1024..<1536) == запись.suffix(512)
        else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
        return Data(запись.suffix(512))
    }

    struct НесовпадениеИстории: Error {
        let номер: Int
        let причина: any Error
    }

    static func сверитьИсторию(каталог: URL, исполнитель: URL) async throws -> (записей: Int, снимок: Data) {
        let журнал = try ЖурналВводаFUMOS(каталог: каталог)
        let поток = try ПотокВводаFUMOS(исполнитель: исполнитель)
        let снимок = try await сверитьИсторию(журнал, поток: поток)
        await поток.закрыть()
        return (журнал.количествоЗаписей, снимок)
    }

    private static func сверитьИсторию(_ журнал: ЖурналВводаFUMOS, поток: ПотокВводаFUMOS) async throws -> Data {
        var снимок = пустойСнимок
        for индекс in 0..<журнал.количествоЗаписей {
            let номер = индекс + 1
            do {
                снимок = try await повторитьЗапись(try журнал.прочитать(номер), основание: снимок, поток: поток)
            } catch {
                throw НесовпадениеИстории(номер: номер, причина: error)
            }
        }
        return снимок
    }

    static func принятьДискAppleVM(_ адрес: URL, каталог: URL, исполнитель: URL) async throws -> Int {
        let файл = try FileHandle(forReadingFrom: адрес)
        defer { try? файл.close() }
        guard let диск = try файл.read(upToCount: 4097), диск.count == 4096,
              диск.prefix(8) == Data("FUMAINP2".utf8)
        else { throw ПотокВводаFUMOS.Отказ.неверныйЗапрос }

        let секторы = (1..<8).map { диск.subdata(in: ($0 * 512)..<(($0 + 1) * 512)) }
        let нулевой = Data(repeating: 0, count: 512)
        let записано = секторы.prefix { $0 != нулевой }
        guard записано.count >= 2, секторы.dropFirst(записано.count).allSatisfy({ $0 == нулевой }),
              let снимок = записано.last else { throw ПотокВводаFUMOS.Отказ.неверныйЗапрос }
        let основание = записано[записано.count - 2]
        guard основание[0..<16] == пустойСнимок[0..<16], снимок[0..<16] == пустойСнимок[0..<16]
        else { throw ПотокВводаFUMOS.Отказ.неверныйЗапрос }

        let журнал = try ЖурналВводаFUMOS(каталог: каталог)
        let поток = try ПотокВводаFUMOS(исполнитель: исполнитель)
        let последний = try await сверитьИсторию(журнал, поток: поток)
        let запись = диск.prefix(512) + снимок
        let естьЗапись = журнал.количествоЗаписей > 0
        if естьЗапись, try журнал.прочитать(журнал.количествоЗаписей) == запись {
            // Повторный импорт той же записи не меняет историю.
            let номер = журнал.количествоЗаписей
            let предыдущее = номер > 1 ? Data(try журнал.прочитать(номер - 1).suffix(512)) : пустойСнимок
            guard предыдущее == основание else { throw ПотокВводаFUMOS.Отказ.неверныйЗапрос }
        } else {
            guard последний == основание else { throw ПотокВводаFUMOS.Отказ.неверныйЗапрос }
            _ = try await повторитьЗапись(запись, основание: основание, поток: поток)
            _ = try прочитатьСнимок(снимок)
            try журнал.добавить(ввод: диск.prefix(512), снимок: снимок)
        }
        await поток.закрыть()
        return журнал.количествоЗаписей
    }

    private static func прочитатьСнимок(_ снимок: Data) throws -> (текст: String, каретка: Int) {
        let длина = Int(снимок[24])
        let байт = снимок[468] == 0 ? длина : Int(снимок[468]) - 1
        let профиль = снимок[470]
        guard профиль <= 1, длина <= (профиль == 0 ? 60 : 254), байт <= длина,
              let текст = String(data: снимок.subdata(in: 25..<(25 + длина)), encoding: .utf8),
              let префикс = String(data: снимок.subdata(in: 25..<(25 + байт)), encoding: .utf8)
        else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
        return (текст, префикс.utf16.count)
    }

    private func показать(_ снимок: Data, вид: (текст: String, каретка: Int)) {
        self.снимок = снимок
        let виденТекст = снимок[16] != 0
        полоса.string = виденТекст ? вид.текст : ""
        полоса.позицияКаретки = виденТекст ? вид.каретка : nil
        полоса.drawsBackground = виденТекст
        открытьПолноэкранныйХолст()
    }

    func проверитьВосстановление() throws {
        guard полоса.string == "A\na\n", снимок[16] == 1, снимок[468] == 5
        else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
    }

    func проверитьПределПолосы() async throws {
        for _ in 0..<8 { полоса.вставить(String(repeating: "x", count: 30)) }
        полоса.вставить(String(repeating: "x", count: 14))
        await обработка?.value
        guard полоса.string == String(repeating: "x", count: 254), снимок[468] == 255, снимок[470] == 1
        else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
        полоса.вставить("x")
        await обработка?.value
        guard полоса.string.utf8.count == 254, window?.subtitle == "FUMOS отклонил ввод"
        else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
        await поток.закрыть()
    }

    func проверить(предъявление: Bool = false) async throws {
        if предъявление {
            for _ in 0..<20 {
                if window?.occlusionState.contains(.visible) == true, полоса.нарисована { break }
                try await Task.sleep(for: .milliseconds(100))
            }
            guard window?.occlusionState.contains(.visible) == true, полоса.нарисована
            else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
        }
        guard let начало = полоса.прямоугольникКаретки() else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
        func клавиша(_ код: Int, _ текст: String, _ флаги: NSEvent.ModifierFlags = [],
                     вниз: Bool = true, цель: Полоса? = nil) throws {
            guard let событие = NSEvent.keyEvent(with: вниз ? .keyDown : .keyUp, location: .zero,
                modifierFlags: флаги, timestamp: 0, windowNumber: 0, context: nil,
                characters: текст, charactersIgnoringModifiers: текст, isARepeat: false, keyCode: UInt16(код))
            else { throw ПотокВводаFUMOS.Отказ.неверныйЗапрос }
            let получатель = цель ?? полоса
            if вниз { получатель.keyDown(with: событие) } else { получатель.keyUp(with: событие) }
        }
        let проба = Полоса(frame: .zero)
        var отчётыПробелаиCommand: [(UInt64, UInt64)] = []
        проба.принять = { отчётыПробелаиCommand.append(contentsOf: $0) }
        try клавиша(kVK_Space, " ", цель: проба)
        let правыйCommand = NSEvent.ModifierFlags(rawValue:
            NSEvent.ModifierFlags.command.rawValue | UInt(NX_DEVICERCMDKEYMASK))
        try клавиша(kVK_ANSI_J, "j", правыйCommand, цель: проба)
        try клавиша(kVK_Space, " ", вниз: false, цель: проба)
        guard отчётыПробелаиCommand.count == 1, отчётыПробелаиCommand.first?.0 == 2,
              отчётыПробелаиCommand.first?.1 == 0x20
        else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }

        try клавиша(kVK_ANSI_A, "A", .shift)
        try клавиша(kVK_Space, " ")
        let левыйCommand = NSEvent.ModifierFlags(rawValue:
            NSEvent.ModifierFlags.command.rawValue | UInt(NX_DEVICELCMDKEYMASK))
        try клавиша(kVK_ANSI_J, "j", левыйCommand)
        try клавиша(kVK_Space, " ", вниз: false)
        await обработка?.value
        guard полоса.string == "A\n", снимок[468] == 3,
              let перенос = полоса.прямоугольникКаретки(), перенос.minY > начало.minY,
              перенос.minX == начало.minX
        else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
        try полоса.проверитьРастрКаретки()
        try клавиша(kVK_Escape, "\u{1b}")
        await обработка?.value
        guard полоса.string.isEmpty, снимок[16] == 0, полоса.прямоугольникКаретки() == nil,
              !полоса.drawsBackground, let холст = window?.contentView,
              let растрХолста = холст.bitmapImageRepForCachingDisplay(in: холст.bounds)
        else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
        холст.cacheDisplay(in: холст.bounds, to: растрХолста)
        let пиксельФона = растрХолста.colorAt(x: растрХолста.pixelsWide / 2, y: растрХолста.pixelsHigh / 2)?
            .usingColorSpace(.sRGB)
        guard let пиксельФона, пиксельФона.redComponent < 0.2, пиксельФона.greenComponent < 0.25,
              пиксельФона.blueComponent > пиксельФона.redComponent
        else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
        if предъявление {
            for _ in 0..<40 {
                if переходНаПолныйЭкран == false { break }
                try await Task.sleep(for: .milliseconds(100))
            }
            guard window?.styleMask.contains(.fullScreen) == true
            else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
        }
        try клавиша(kVK_ANSI_A, "a")
        try клавиша(kVK_ANSI_4, "4")
        try клавиша(kVK_ANSI_J, "∆", .option)
        await обработка?.value
        guard полоса.string == "A\na44", полоса.drawsBackground else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
        try клавиша(kVK_Delete, "\u{7f}")
        try клавиша(kVK_Delete, "\u{7f}")
        try клавиша(kVK_ANSI_E, "e\u{301}")
        try клавиша(kVK_LeftArrow, "\u{f702}")
        await обработка?.value
        guard снимок[468] == 4 else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
        try клавиша(kVK_RightArrow, "\u{f703}")
        await обработка?.value
        guard снимок[468] == 7 else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
        try клавиша(kVK_Delete, "\u{7f}")
        try клавиша(kVK_ANSI_F, "ё")
        try клавиша(kVK_LeftArrow, "\u{f702}")
        await обработка?.value
        guard снимок[468] == 4, let цель = полоса.прямоугольникКаретки()
        else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
        try клавиша(kVK_RightArrow, "\u{f703}")
        await обработка?.value
        guard снимок[468] == 6,
              let щелчок = NSEvent.mouseEvent(with: .leftMouseDown,
                location: полоса.convert(NSPoint(x: цель.minX, y: цель.midY), to: nil), modifierFlags: [],
                timestamp: 0, windowNumber: window?.windowNumber ?? 0, context: nil,
                eventNumber: 1, clickCount: 1, pressure: 1)
        else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
        полоса.mouseDown(with: щелчок)
        await обработка?.value
        guard снимок[468] == 4 else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
        try клавиша(kVK_ANSI_Z, "z")
        await обработка?.value
        guard полоса.string == "A\nazё", снимок[468] == 5 else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
        try клавиша(kVK_Delete, "\u{7f}")
        try клавиша(kVK_RightArrow, "\u{f703}")
        try клавиша(kVK_Delete, "\u{7f}")
        try клавиша(kVK_Return, "\r")
        guard обработка != nil else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
        if предъявление, let окно = window {
            FileHandle.standardOutput.write(Data("FUMA:UNIX:INPUT:PRESENT:OK\n".utf8))
            окно.performClose(nil)
            return
        }
        await завершитьВвод()
        guard полоса.string == "A\na\n", снимок[16] == 1, снимок[468] == 5
        else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
    }

    private final class Полоса: NSTextView {
        static let цветХолста = NSColor(srgbRed: 24 / 255, green: 38 / 255, blue: 53 / 255, alpha: 1)

        struct Назначение: Decodable {
            let операция: String
            let текст: String
        }

        var слойОпции: [Int: Назначение] = [:]
        var принять: (([(UInt64, UInt64)]) -> Void)?
        var каретка: ((КомандаКаретки) -> Void)?
        var указать: ((Int) -> Void)?

        override func mouseDown(with event: NSEvent) {
            guard позицияКаретки != nil else { return }
            let точка = convert(event.locationInWindow, from: nil)
            let индекс = characterIndexForInsertion(at: точка)
            let текст = string
            guard индекс >= 0, индекс <= текст.utf16.count else { return }
            let utf16 = текст.utf16.index(текст.utf16.startIndex, offsetBy: индекс)
            guard let utf8 = utf16.samePosition(in: текст.utf8) else { return }
            указать?(текст.utf8.distance(from: текст.utf8.startIndex, to: utf8))
        }
        private var ждётПробел = false
        private(set) var нарисована = false
        private var видимаКаретка = true
        private var таймерКаретки: Timer?
        var позицияКаретки: Int? = 0 {
            didSet { обновитьМигание() }
        }

        override func viewDidMoveToWindow() {
            super.viewDidMoveToWindow()
            обновитьМигание()
        }

        private func обновитьМигание() {
            таймерКаретки?.invalidate()
            таймерКаретки = nil
            видимаКаретка = true
            needsDisplay = true
            guard window != nil, позицияКаретки != nil else { return }
            таймерКаретки = Timer.scheduledTimer(withTimeInterval: 0.53, repeats: true) { [weak self] _ in
                MainActor.assumeIsolated { self?.сменитьФазуКаретки() }
            }
        }

        private func сменитьФазуКаретки() {
            guard let каретка = прямоугольникКаретки() else { return }
            видимаКаретка.toggle()
            setNeedsDisplay(каретка)
        }

        func проверитьРастрКаретки() throws {
            func растр() throws -> Data {
                guard let снимок = bitmapImageRepForCachingDisplay(in: bounds)
                else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
                cacheDisplay(in: bounds, to: снимок)
                guard let байты = снимок.representation(using: .png, properties: [:])
                else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
                return байты
            }
            обновитьМигание()
            let видима = try растр()
            сменитьФазуКаретки()
            let скрыта = try растр()
            сменитьФазуКаретки()
            guard видима != скрыта, try растр() == видима
            else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
        }

        func прямоугольникКаретки() -> NSRect? {
            guard let позицияКаретки, let layoutManager, let textContainer, let font
            else { return nil }
            layoutManager.ensureLayout(for: textContainer)
            let начало = textContainerOrigin
            let отступ = textContainer.lineFragmentPadding
            let высота = layoutManager.defaultLineHeight(for: font)
            if string.isEmpty {
                return NSRect(x: начало.x + отступ, y: начало.y, width: 2, height: высота)
            }
            if позицияКаретки == string.utf16.count, layoutManager.extraLineFragmentTextContainer == textContainer {
                let строка = layoutManager.extraLineFragmentRect
                return NSRect(x: начало.x + строка.minX + отступ, y: начало.y + строка.minY,
                    width: 2, height: высота)
            }
            let вКонце = позицияКаретки == string.utf16.count
            let глиф = вКонце ? layoutManager.numberOfGlyphs - 1
                : layoutManager.glyphIndexForCharacter(at: позицияКаретки)
            let строка = layoutManager.lineFragmentRect(forGlyphAt: глиф, effectiveRange: nil)
            let x = вКонце ? layoutManager.lineFragmentUsedRect(forGlyphAt: глиф, effectiveRange: nil).maxX
                : строка.minX + layoutManager.location(forGlyphAt: глиф).x
            return NSRect(x: начало.x + x, y: начало.y + строка.minY, width: 2, height: высота)
        }

        override func draw(_ dirtyRect: NSRect) {
            super.draw(dirtyRect)
            нарисована = true
            guard видимаКаретка, let каретка = прямоугольникКаретки(), каретка.intersects(dirtyRect) else { return }
            NSColor.secondaryLabelColor.setFill()
            каретка.fill()
        }

        func вставить(_ текст: String) {
            let скаляры = текст.unicodeScalars
            guard !скаляры.isEmpty, скаляры.count <= 30,
                  скаляры.allSatisfy({ $0.value >= 32 && !(0x7f...0x9f).contains($0.value) &&
                      !(0xf700...0xf8ff).contains($0.value) }) else { return }
            принять?(скаляры.map { (2, UInt64($0.value)) })
        }

        func отправитьКлавишу(_ код: UInt64) {
            принять?([(0, код << 16), (0, 0)])
        }

        func переносАккордом() {
            let пробел: UInt64 = 44 << 16
            принять?([(0, пробел), (0, пробел | 8), (0, (44 << 24) | (13 << 16) | 8),
                      (0, пробел | 8), (0, пробел), (0, 0)])
        }

        override func keyDown(with event: NSEvent) {
            if event.keyCode == kVK_Space && !event.modifierFlags.contains(.command) {
                ждётПробел = true
                return
            }
            if ждётПробел && event.keyCode == kVK_ANSI_J && event.modifierFlags.contains(.command)
                && event.modifierFlags.rawValue & UInt(NX_DEVICELCMDKEYMASK) != 0 {
                ждётПробел = false
                переносАккордом()
                return
            }
            if ждётПробел {
                ждётПробел = false
                вставить(" ")
            }
            switch event.keyCode {
            case UInt16(kVK_Return), UInt16(kVK_ANSI_KeypadEnter): отправитьКлавишу(40)
            case UInt16(kVK_Escape): отправитьКлавишу(41)
            case UInt16(kVK_Delete) where !event.modifierFlags.contains(.command): каретка?(.удалить)
            case UInt16(kVK_RightArrow) where !event.modifierFlags.contains(.command): каретка?(.вправо)
            case UInt16(kVK_LeftArrow) where !event.modifierFlags.contains(.command): каретка?(.влево)
            default:
                guard event.modifierFlags.intersection([.command, .control]).isEmpty else { return }
                if event.modifierFlags.contains(.option) {
                    guard let код = ФизическаяКлавиатураMac.кодHID(event.keyCode),
                          let назначение = слойОпции[код], назначение.операция == "вставить" else { return }
                    вставить(назначение.текст)
                } else {
                    вставить(event.characters ?? "")
                }
            }
        }

        override func keyUp(with event: NSEvent) {
            if event.keyCode == kVK_Space && ждётПробел {
                ждётПробел = false
                вставить(" ")
            }
        }

        override func resignFirstResponder() -> Bool {
            ждётПробел = false
            return super.resignFirstResponder()
        }
    }
}
