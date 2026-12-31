import os
import AppKit
import AVFoundation

@available(macOS 26, *)
struct ГрафыЗаписи: Sendable {
    let источник: ВыборИсточника
    private let граница: ВыпускЭфира
    private let стыкСцен: ВыпускЭфира
    let место: ВыпускЭфира
    let порцияПаузы: ВыпускЭфира

    struct СтыкСцен: Decodable, Sendable {
        let пауза, часть: Range<Int64>

        init(from decoder: Decoder) throws {
            var поля = try decoder.unkeyedContainer()
            guard try поля.decode(Bool.self) else { throw CocoaError(.coderInvalidValue) }
            let было = try поля.decode(Int64.self)
            let от = try поля.decode(Int64.self)
            let до = try поля.decode(Int64.self)
            guard поля.isAtEnd, было >= 0, было <= от, от < до else { throw CocoaError(.coderInvalidValue) }
            пауза = было..<от
            часть = от..<до
        }
    }

    func совместить(ноль: Int64, было: Int64, от: Int64, до: Int64) throws -> СтыкСцен {
        try стыкСцен.исполнить(JSONEncoder().encode([ноль, было, от, до]))
    }

    struct Интервал: Decodable, Sendable {
        let время, открытие: Int64
        let сцена, окно: String

        init(from decoder: Decoder) throws {
            var поля = try decoder.unkeyedContainer()
            время = try поля.decode(Int64.self)
            открытие = try поля.decode(Int64.self)
            сцена = try поля.decode(String.self)
            окно = try поля.decode(String.self)
            guard поля.isAtEnd else { throw CocoaError(.coderInvalidValue) }
        }
    }

    func перейти(из было: Интервал?, время: Int64, команды: [String], окно: String) throws -> Интервал {
        let до: [Any] = [было?.время ?? 0, было?.открытие ?? 0, было?.сцена ?? "пауза", было?.окно ?? ""]
        return try граница.исполнить(JSONSerialization.data(withJSONObject: [до, время, команды, окно] as [Any]))
    }
    let стык: СтыкМикрофона
    let готовность: ГотовностьКадра
    var доставка: ДоставкаКадра
    let срез: РасчётСреза
    let допуск: ДопускЭфира

    init(открытие: Int64, читать: (String) throws -> Data) throws {
        источник = try ВыборИсточника(выпуск: читать("источник-окна"))
        граница = try ВыпускЭфира(выпуск: читать("граница-записи"))
        стыкСцен = try ВыпускЭфира(выпуск: читать("стык-сцен"))
        место = try ВыпускЭфира(выпуск: читать("место-архива"))
        порцияПаузы = try ВыпускЭфира(выпуск: читать("порция-паузы"))
        стык = try СтыкМикрофона(выпуск: читать("стык-микрофона"))
        готовность = try ГотовностьКадра(выпуск: читать("готовность-кадра"))
        доставка = try ДоставкаКадра(выпуск: читать("граница-доставки"), начало: открытие)
        срез = try РасчётСреза(выпуск: читать("срез-потока"))
        допуск = try ДопускЭфира(выпуск: читать("допуск-кодирования"))
    }
}

@available(macOS 26, *)
@MainActor
public final class ОкноРепетиции: NSObject, NSWindowDelegate, NSMenuItemValidation, NSMenuDelegate {
    private static let команда = ОкноРепетиции(выбрать: { панель() }, показать: { $0.makeKeyAndOrderFront(nil) })
    private(set) var окно: NSWindow?
    private(set) var показ: Task<Void, Never>?
    private let выбрать: () -> URL?
    private let папка: () -> URL?
    private var каталогЗаписи: URL?
    private var сохранятьАрхив = false
    private(set) var архивЗаписи: СборкаРепетиции?
    var кодСтыков: @MainActor () throws -> Data = { try ОкноРепетиции.граф("стыки-архива") }
    var ошибкаЗаписи: @MainActor (Error) -> Void = { NSAlert(error: $0).runModal() }
    private(set) var запись: Task<Void, Error>?
    private var остановка: AsyncStream<Void>.Continuation?
    private var ожидание: (stream: AsyncStream<Void>, continuation: AsyncStream<Void>.Continuation)?
    private var активныйСеанс: СеансЭфира?
    private nonisolated let готовность = OSAllocatedUnfairLock(initialState: false)
    private var естьПара: Bool {
        get { готовность.withLock { $0 } }
        set { готовность.withLock { $0 = newValue } }
    }
    private var следующаяСцена: ЗаписьЭфира.Сцена?
    private var прошлыйИнтервал: ГрафыЗаписи.Интервал?
    nonisolated func принятьПару() { готовность.withLock { $0 = true } }
    private var нужныИсточники = false
    private(set) var сценаЗаписи = ЗаписьЭфира.Сцена.диалог
    private var записать: (@MainActor (URL, AsyncStream<Void>) async throws -> Void)?
    private let показать: (NSWindow) -> Void

    private(set) var проверкаЗаписи: Task<Void, Never>?
    private let проверка: @MainActor (ОкноРепетиции) async throws -> Void
    private let сообщить: @MainActor () -> Void
    private let предложить: @MainActor (ВыборОкна) throws -> Void
    private let устройства: () -> [(String, String)]
    private var выбранныйID: String?
    var микрофон: String? {
        guard let id = выбранныйID, !id.isEmpty,
              устройства().contains(where: { $0.0.utf8.elementsEqual(id.utf8) }) else {
            выбранныйID = nil
            return nil
        }
        return id
    }
    private var запрос: ВыборОкна?
    private(set) var источник: ВыборОкна.Источник?

    init(выбрать: @escaping () -> URL?, показать: @escaping (NSWindow) -> Void,
         папка: @escaping () -> URL? = {
             let выбор = NSOpenPanel()
             выбор.canChooseDirectories = true
             выбор.canChooseFiles = false
             выбор.canCreateDirectories = true
             выбор.allowsMultipleSelection = false
             return выбор.runModal() == .OK ? выбор.url : nil
         },
         устройства: @escaping () -> [(String, String)] = {
             AVCaptureDevice.DiscoverySession(deviceTypes: [.microphone, .external],
                 mediaType: .audio, position: .unspecified).devices
                 .filter { $0.isConnected }.map { ($0.uniqueID, $0.localizedName) }
         },
         проверка: @escaping @MainActor (ОкноРепетиции) async throws -> Void = { окно in
             _ = try await окно.подготовитьЗапись(ширина: 1920, высота: 1080, частота: 30,
                 открытие: 1, шкала: 1_000_000_000, принять: { _ in })
         },
         сообщить: @escaping @MainActor () -> Void = {
             let ответ = NSAlert()
             ответ.messageText = "Параметры окна и микрофона проверены"
             ответ.informativeText = "Поток подготовлен без запуска. Запись не ведётся."
             ответ.runModal()
         },
         предложить: @escaping @MainActor (ВыборОкна) throws -> Void = { try $0.показать() }) {
        self.папка = папка
        self.проверка = проверка
        self.сообщить = сообщить
        self.устройства = устройства
        self.предложить = предложить
        self.выбрать = выбрать
        self.показать = показать
    }

    public static func добавить(в меню: NSMenu, русский: Bool) {
        команда.подключить(в: меню, русский: русский)
        команда.нужныИсточники = true
        команда.добавитьЗапись(в: меню, русский: русский) { адрес, стоп in
            try await команда.захватить(адрес, стоп)
            if команда.следующаяСцена == nil { NSWorkspace.shared.activateFileViewerSelecting([адрес]) }
        }
    }

    func подключить(в меню: NSMenu, русский: Bool) {
        меню.addItem(withTitle: русский ? "Открыть репетицию…" : "Open Rehearsal…",
                     action: #selector(открыть), keyEquivalent: "").target = self
        меню.addItem(withTitle: русский ? "Выбрать окно для репетиции…" : "Choose Rehearsal Window…",
                     action: #selector(выбратьОкно), keyEquivalent: "").target = self
        меню.addItem(withTitle: русский ? "Сбросить выбор окна" : "Clear Rehearsal Window",
                     action: #selector(сброситьОкно), keyEquivalent: "").target = self
        let заголовок = русский ? "Микрофон для репетиции" : "Rehearsal Microphone"
        let звук = NSMenu(title: заголовок)
        звук.delegate = self
        let пункт = меню.addItem(withTitle: заголовок, action: nil, keyEquivalent: "")
        пункт.representedObject = русский ? "Сбросить выбор" : "Clear Selection"
        пункт.submenu = звук
        меню.addItem(withTitle: русский ? "Папка для записи…" : "Recording Folder…",
                     action: #selector(выбратьПапку), keyEquivalent: "").target = self
        меню.addItem(withTitle: русский ? "Проверить источники записи…" : "Check Recording Sources…",
                     action: #selector(проверитьИсточники), keyEquivalent: "").target = self
        меню.addItem(withTitle: русский ? "Отменить проверку источников" : "Cancel Source Check",
                     action: #selector(отменитьПроверку), keyEquivalent: "").target = self
    }

    public func menuNeedsUpdate(_ menu: NSMenu) {
        let сброс = menu.supermenu?.items.first { $0.submenu === menu }?.representedObject as? String
        menu.removeAllItems()
        menu.addItem(withTitle: сброс ?? "Clear Selection", action: #selector(выбратьВход(_:)),
                     keyEquivalent: "").target = self
        var найден = false
        for (номер, вход) in устройства().enumerated() where !вход.0.isEmpty {
            let пункт = menu.addItem(withTitle: "\(номер + 1). \(вход.1)",
                action: #selector(выбратьВход(_:)), keyEquivalent: "")
            пункт.target = self
            пункт.representedObject = вход.0
            if выбранныйID?.utf8.elementsEqual(вход.0.utf8) == true {
                пункт.state = .on
                найден = true
            }
        }
        if !найден { выбранныйID = nil }
    }

    func добавитьЗапись(в меню: NSMenu, русский: Bool,
                        исполнитель: @escaping @MainActor (URL, AsyncStream<Void>) async throws -> Void) {
        записать = исполнитель
        let архив = меню.addItem(withTitle: русский ? "Сохранять архив без потерь" : "Save Lossless Archive",
                                 action: #selector(переключитьАрхив), keyEquivalent: "")
        архив.target = self
        архив.toolTip = русский ? "Дополнительная папка рядом с MOV. До сжатия около 15 ГБ в минуту."
                                 : "Extra folder beside the MOV. About 15 GB per minute before compression."
        for (сцена, название) in [(ЗаписьЭфира.Сцена.диалог, русский ? "Сцена «Диалог»" : "Dialog Scene"),
                                 (.холст, русский ? "Сцена «Холст»" : "Canvas Scene")] {
            let пункт = меню.addItem(withTitle: название, action: #selector(выбратьСцену(_:)), keyEquivalent: "")
            пункт.target = self
            пункт.representedObject = сцена.rawValue
        }
        меню.addItem(withTitle: русский ? "Начать запись" : "Start Recording",
                     action: #selector(начать), keyEquivalent: "").target = self
        меню.addItem(withTitle: русский ? "Приостановить запись" : "Pause Recording",
                     action: #selector(приостановить), keyEquivalent: "").target = self
        меню.addItem(withTitle: русский ? "Продолжить запись" : "Resume Recording",
                     action: #selector(продолжить), keyEquivalent: "").target = self
        меню.addItem(withTitle: русский ? "Остановить запись" : "Stop Recording",
                     action: #selector(остановить), keyEquivalent: "").target = self
    }

    @objc private func переключитьАрхив() {
        guard запись == nil else { return }
        сохранятьАрхив.toggle()
    }

    private var можноПрервать: Bool {
        естьПара && остановка != nil && следующаяСцена == nil
    }

    @objc private func приостановить() {
        guard можноПрервать else { return }
        ожидание = AsyncStream<Void>.makeStream()
        закрытьЧасть(затем: сценаЗаписи)
    }

    private func закрытьЧасть(затем сцена: ЗаписьЭфира.Сцена) {
        следующаяСцена = сцена
        активныйСеанс?.буферы.закрыть()
        остановка?.finish()
    }

    @objc private func продолжить() {
        ожидание?.continuation.finish()
        ожидание = nil
    }

    @objc private func выбратьСцену(_ пункт: NSMenuItem) {
        guard let имя = пункт.representedObject as? String,
              let сцена = ЗаписьЭфира.Сцена(rawValue: имя) else { return }
        if запись != nil {
            guard можноПрервать, сцена != сценаЗаписи else { return }
            закрытьЧасть(затем: сцена)
            return
        }
        сценаЗаписи = сцена
    }

    private func захватить(_ адрес: URL, _ стоп: AsyncStream<Void>) async throws {
        guard остановка != nil else { throw CancellationError() }
        let шкала: CMTimeScale = 48000
        let момент = CMClockGetTime(CMClockGetHostTimeClock()).convertScale(шкала, method: .roundTowardPositiveInfinity)
        guard момент.isNumeric, момент.value > 0 else { throw ИсточникЭфира.Ошибка.отказ }
        let канал = AsyncStream<ПриёмЭфира.Событие>.makeStream()
        defer { канал.continuation.finish() }
        let (сеанс, графы) = try await подготовитьЗапись(ширина: 1920, высота: 1080, частота: 30,
            открытие: момент.value, шкала: шкала) { канал.continuation.yield($0) }
        guard остановка != nil else { throw CancellationError() }
        let интервал = try графы.перейти(из: прошлыйИнтервал, время: момент.value,
            команды: [сценаЗаписи.rawValue], окно: сеанс.выбор.1)
        guard интервал.открытие == момент.value, интервал.сцена == сценаЗаписи.rawValue else {
            throw ИсточникЭфира.Ошибка.отказ
        }
        прошлыйИнтервал = интервал
        try await вести(сеанс, адрес, ширина: 1920, высота: 1080, графы: графы, канал: канал, стоп: стоп)
    }

    func вести(_ сеанс: СеансЭфира, _ адрес: URL, ширина: Int, высота: Int, графы: ГрафыЗаписи,
               канал: (stream: AsyncStream<ПриёмЭфира.Событие>, continuation: AsyncStream<ПриёмЭфира.Событие>.Continuation),
               стоп: AsyncStream<Void>, архив: СборкаРепетиции? = nil,
               принято: (@MainActor @Sendable () -> Void)? = nil) async throws {
        активныйСеанс = сеанс
        defer { активныйСеанс = nil }
        try await сеанс.записать(адрес, ширина: ширина, высота: высота, графы: графы,
            канал: канал, стоп: стоп, сцена: сценаЗаписи, архив: архивЗаписи ?? архив) {
            self.принятьПару()
            if let принято { await принято() }
        }
    }

    @objc private func начать() {
        guard запись == nil, проверкаЗаписи == nil, запрос == nil, let записать, каталогЗаписи != nil else { return }
        let сигнал = AsyncStream<Void>.makeStream()
        остановка = сигнал.continuation
        запись = Task {
            defer {
                остановить()
                прошлыйИнтервал = nil
                архивЗаписи = nil
                запись = nil
            }
            var причина: Error?
            do {
                var поток = сигнал.stream
                while true {
                    естьПара = false
                    let адрес = try новаяЗапись()
                    if сохранятьАрхив && архивЗаписи == nil {
                        архивЗаписи = try СборкаРепетиции(каталог: адрес.deletingPathExtension())
                    }
                    try await записать(адрес, поток)
                    if let ожидание {
                        for await _ in ожидание.stream {}
                        try Task.checkCancellation()
                    }
                    guard let далее = следующаяСцена, остановка != nil else { break }
                    следующаяСцена = nil
                    сценаЗаписи = далее
                    let новый = AsyncStream<Void>.makeStream()
                    остановка = новый.continuation
                    поток = новый.stream
                }
            } catch {
                остановить()
                причина = error
            }
            if let архивЗаписи {
                do {
                    let непустой = await архивЗаписи.естьЗапись
                    if причина == nil || непустой { try await архивЗаписи.завершить(кодСтыков()) }
                } catch {
                    остановить()
                    if причина == nil { причина = error }
                    else { ошибкаЗаписи(error) }
                }
            }
            if let причина {
                if !(причина is CancellationError) { ошибкаЗаписи(причина) }
                throw причина
            }
        }
    }

    @objc private func остановить() {
        продолжить()
        следующаяСцена = nil
        естьПара = false
        активныйСеанс?.буферы.закрыть()
        остановка?.finish()
        остановка = nil
    }

    @objc private func выбратьПапку() {
        if let адрес = папка(), адрес.isFileURL { каталогЗаписи = адрес }
    }

    func новаяЗапись() throws -> URL {
        guard let каталогЗаписи, try каталогЗаписи.resourceValues(forKeys: [.isDirectoryKey]).isDirectory == true
        else { throw CocoaError(.fileNoSuchFile) }
        return каталогЗаписи.appendingPathComponent("FUMA-" + UUID().uuidString + ".mov")
    }

    @objc private func проверитьИсточники() {
        guard проверкаЗаписи == nil, запрос == nil else { return }
        проверкаЗаписи = Task {
            defer { проверкаЗаписи = nil }
            do {
                try Task.checkCancellation()
                try await проверка(self)
                try Task.checkCancellation()
                сообщить()
            } catch {
                if !Task.isCancelled { NSAlert(error: error).runModal() }
            }
        }
    }

    @objc private func отменитьПроверку() {
        проверкаЗаписи?.cancel()
    }

    @objc private func выбратьВход(_ пункт: NSMenuItem) {
        выбранныйID = пункт.representedObject as? String
        _ = микрофон
    }

    public func validateMenuItem(_ item: NSMenuItem) -> Bool {
        if item.action == #selector(переключитьАрхив) {
            item.state = сохранятьАрхив ? .on : .off
            return запись == nil
        }
        if item.action == #selector(выбратьСцену(_:)) {
            item.state = (item.representedObject as? String) == сценаЗаписи.rawValue ? .on : .off
            return запись == nil || (можноПрервать && item.state == .off)
        }
        if item.action == #selector(приостановить) { return можноПрервать }
        if item.action == #selector(продолжить) { return ожидание != nil }
        if item.action == #selector(остановить) { return остановка != nil }
        if item.action == #selector(начать) {
            if нужныИсточники && (источник == nil || выбранныйID == nil) { return false }
            return запись == nil && каталогЗаписи != nil && проверкаЗаписи == nil && запрос == nil
        }
        if запись != nil { return false }
        if item.action == #selector(выбратьПапку) {
            item.state = каталогЗаписи == nil ? .off : .on
            item.toolTip = каталогЗаписи?.path
            return true
        }
        if item.action == #selector(отменитьПроверку) { return проверкаЗаписи?.isCancelled == false }
        if item.action == #selector(проверитьИсточники) {
            return проверкаЗаписи == nil && запрос == nil && источник != nil && выбранныйID != nil
        }
        if item.action == #selector(сброситьОкно) { return источник != nil && запрос == nil }
        if item.action == #selector(выбратьОкно) {
            item.state = источник == nil ? .off : .on
            return запрос == nil
        }
        return true
    }

    @objc private func сброситьОкно() {
        источник = nil
    }

    @objc private func выбратьОкно() {
        guard запрос == nil else { return }
        let новый = ВыборОкна { [weak self] результат in
            guard let self else { return }
            self.запрос = nil
            switch результат {
            case .success(let выбор):
                if let выбор { self.источник = выбор }
            case .failure(let ошибка):
                NSAlert(error: ошибка).runModal()
            }
        }
        запрос = новый
        do { try предложить(новый) }
        catch { новый.завершить(.failure(error)) }
    }

    private static func панель() -> URL? {
        let выбор = NSOpenPanel()
        выбор.canChooseDirectories = true
        выбор.canChooseFiles = true
        выбор.allowsMultipleSelection = false
        return выбор.runModal() == .OK ? выбор.url : nil
    }

    @objc private func открыть() {
        guard let адрес = выбрать() else { return }
        окно?.close()
        let новое = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 960, height: 540),
                            styleMask: [.titled, .closable, .resizable, .miniaturizable],
                            backing: .buffered, defer: false)
        новое.isReleasedWhenClosed = false
        новое.delegate = self
        новое.backgroundColor = .black
        let холст = NSImageView()
        холст.imageScaling = .scaleProportionallyUpOrDown
        новое.contentView = холст
        новое.title = адрес.lastPathComponent
        новое.center()
        окно = новое
        показать(новое)
        показ = Task {
            do {
                try Task.checkCancellation()
                let двигатель = AVAudioEngine()
                let плеер = try await Self.подготовить(адрес, двигатель)
                defer {
                    плеер.остановить(на: холст)
                    двигатель.stop()
                }
                try Task.checkCancellation()
                try двигатель.start()
                плеер.начать()
                let (поток, выход) = плеер.такты
                let связь = холст.displayLink(target: Такт(выход), selector: #selector(Такт.обновить(_:)))
                связь.add(to: .main, forMode: .common)
                defer { связь.invalidate(); выход.finish() }
                for await _ in поток {
                    try Task.checkCancellation()
                    if try await плеер.обновить(на: холст) != nil {
                        новое.title = [адрес.lastPathComponent, плеер.текущаяСцена].compactMap { $0 }.joined(separator: " — ")
                    }
                }
                if окно === новое { новое.close() }
            } catch {
                guard !Task.isCancelled, окно === новое else { return }
                новое.close()
                NSAlert(error: error).runModal()
            }
        }
    }

    private static func граф(_ имя: String) throws -> Data {
        guard let путь = Bundle.main.url(forResource: имя, withExtension: "json")
        else { throw CocoaError(.fileNoSuchFile) }
        return try Data(contentsOf: путь)
    }

    static func разрешить(_ граф: ВыборИсточника, окно: ВыборИсточника.Окно, микрофон: String,
                          ширина: Int, высота: Int, частота: Int32,
                          доступ: @MainActor () async -> Bool,
                          сейчас: () -> (ВыборИсточника.Окно, String)?) async throws -> ИсточникЭфира {
        try Task.checkCancellation()
        guard await доступ() else { throw ИсточникЭфира.Ошибка.отказ }
        try Task.checkCancellation()
        guard let (наблюдение, вход) = сейчас(), вход.utf8.elementsEqual(микрофон.utf8)
        else { throw ИсточникЭфира.Ошибка.отказ }
        return try граф.сверить(окно, с: наблюдение, микрофон: вход,
                                ширина: ширина, высота: высота, частота: частота)
    }

    func подготовитьЗапись(ширина: Int, высота: Int, частота: Int32, открытие: Int64, шкала: CMTimeScale,
                           принять: @escaping @Sendable (ПриёмЭфира.Событие) -> Void) async throws -> (СеансЭфира, ГрафыЗаписи) {
        guard запрос == nil, let источник, let микрофон else { throw ИсточникЭфира.Ошибка.отказ }
        let графы = try ГрафыЗаписи(открытие: открытие, читать: Self.граф)
        let параметры = try await Self.разрешить(графы.источник, окно: источник.выбор, микрофон: микрофон,
            ширина: ширина, высота: высота, частота: частота,
            доступ: { await AVCaptureDevice.requestAccess(for: .audio) },
            сейчас: {
                guard self.запрос == nil, let выбор = self.источник?.выбор, let вход = self.микрофон
                else { return nil }
                return (выбор, вход)
            })
        let сеанс = try источник.подготовить(открытие: открытие, шкала: шкала, принять: принять) { _ in параметры }
        return (сеанс, графы)
    }

    private static func подготовить(_ адрес: URL, _ двигатель: AVAudioEngine) async throws -> ПроигрывательАрхива {
        let шкала = try граф("шкала-повтора"), размер = try граф("размер-архива"), позиция = try граф("кадр-по-звуку")
        if try адрес.resourceValues(forKeys: [.isDirectoryKey]).isDirectory == true {
            return try await ПроигрывательАрхива(каталог: адрес, двигатель: двигатель,
                стыки: граф("стыки-архива"), шкала: шкала, размер: размер, позиция: позиция)
        }
        let архив = try await прочитать(адрес)
        return try await ПроигрывательАрхива(архив: архив, двигатель: двигатель,
            шкала: шкала, размер: размер, позиция: позиция)
    }

    @concurrent
    private static func прочитать(_ адрес: URL) async throws -> АрхивРепетиции {
        try АрхивРепетиции.прочитать(из: адрес)
    }

    public func windowWillClose(_ notification: Notification) {
        показ?.cancel()
        показ = nil
        окно = nil
    }

    private final class Такт: NSObject {
        let поток: AsyncStream<Void>.Continuation
        init(_ поток: AsyncStream<Void>.Continuation) { self.поток = поток }
        @objc func обновить(_ sender: CADisplayLink) { поток.yield(()) }
    }

}
