import FUMRehearsal
import FUMPureModelStep
import AppKit
import AVFoundation
import CoreImage
import CryptoKit
import Carbon.HIToolbox
import FUMStructuringOperatorMemory
import IOKit.hidsystem
import ImageIO
import Metal
import QuartzCore

@MainActor
final class ОкноВводаFUMOS: NSWindowController, NSWindowDelegate, NSApplicationDelegate {
    private let полоса: Полоса
    private let областьВвода = Прокрутка()
    private let поток: ПотокВводаFUMOS
    private let журнал: ЖурналВводаFUMOS?
    private let графемы: ПрофильГрафемFUMA
    private enum КомандаКаретки { case влево, вправо, удалить }
    private let поиск: ПоискUnicodeFUMA
    private enum Жест { case начать(Int), добавить(String), стереть, принять, отменить }
    private struct Сеанс {
        let направление, начало: Int
        var шаблон = ""
        var совпадение: Range<Int>?
    }
    private var сеанс: Сеанс?
    private enum Ввод {
        var толькоТекст: Bool {
            guard case .отчёты(let пакет) = self else { return false }
            return !пакет.isEmpty && пакет.allSatisfy { $0.0 == 2 }
        }
        case leap(Жест)
        case отчёты([(UInt64, UInt64)])
        case каретка(КомандаКаретки)
    }
    static let пустойСнимок: Data = {
        var байты = Data(repeating: 0, count: 512)
        байты[8] = 1
        байты[16] = 1
        return байты
    }()
    private var снимок = пустойСнимок
    private var редакцияЗапроса = 0
    private var кареткаЗапроса = 0
    private var редакцияХолста = 0
    private var форматХолста = "пусто"
    private var запросХолста = 0
    private(set) var неполныйПоказ = false
    var состояниеПоказа: [Int] { [редакцияХолста, редакцияРисунка, запросХолста] }
    private var модельХолста: CodexCLIContinuation?
    private var задачаМодели: Task<Void, Never>?
    private var изменениеFUMA: ИзменениеFUMA?
    private var задачаИзменения: Task<Void, Never>?
    private final class Прокрутка: NSView {
        override var isFlipped: Bool { true }
        var documentView: NSView? {
            didSet {
                oldValue?.removeFromSuperview()
                clipsToBounds = true
                if let documentView { addSubview(documentView) }
            }
        }
        func сместить(_ y: CGFloat) {
            guard let документ = documentView else { return }
            let предел = max(0, документ.frame.height - bounds.height)
            документ.setFrameOrigin(.init(x: 0, y: -min(предел, max(0, y))))
            if документ is Полоса { документ.needsDisplay = true }
        }
        override func scrollWheel(with event: NSEvent) {
            guard let документ = documentView else { return }
            сместить(-документ.frame.minY - event.scrollingDeltaY * (event.hasPreciseScrollingDeltas ? 1 : 28))
        }
    }

    private final class Лента: NSView {
        override var isFlipped: Bool { true }
    }
    private let прокруткаХолста = Прокрутка()
    private let лента = Лента()
    private final class ИзображениеХолста: NSImageView {
        var указание: ((NSPoint) throws -> String?)?
        override func mouseDown(with event: NSEvent) {
            do { toolTip = try указание?(event.locationInWindow) }
            catch { toolTip = "Не удалось проверить контур" }
        }
    }
    private let результатХолста = ИзображениеХолста()
    private let состояниеCodex = NSTextField(labelWithString: "")
    private let повторCodex = NSButton(title: "Повторить запрос", target: nil, action: nil)
    private var текстРезультатаХолста: String?
    private let кнопкаВоспроизведения = NSButton(title: "Воспроизвести", target: nil, action: nil)
    private var медиаХолста: Медиаресурс?
    private var таймерВоспроизведения: Timer?
    private let кадрыВидео = CIContext()
    private var показТекста: (очередь: any MTLCommandQueue, показ: ПредъявлениеМаскиMetal)?
    private var подготовокПоказа = 0
    private var этапКадра: ((Int) -> Void)?
    private var замерВвода: ((Int) -> Void)?
    private var замерЖурнала: (() -> Void)?
    private var передЗаписью: (() throws -> Void)?
    private var отложеннаяЗапись: (диск: Data, снимок: Data)?
    // Шрифт, профиль графем и размер знаков постоянны в пределах окна.
    private struct КлючПлана: Equatable {
        let байты: [UInt8]
        let границы: [Int]
        let цель: Range<Int>
        let ширина, высота, первая: Int
    }
    private var планыВвода: [(КлючПлана, РендерСтрокиMetal.ПланКадраСтроки)] = []
    private var составныеДляПоказа = [[UInt8]: String]()
    private var повторовПлана = 0
    private var рендерВвода: РендерСтрокиMetal?
    private var рендерРезультата: РендерСтрокиMetal?
    private var рендерМодели: МодельХолстаMetal?
    private var очередь: [(ввод: Ввод, время: TimeInterval?, занятие: UUID)] = []
    private var занятие = UUID()
    private var графыНабора: (шаг: ОпределениеОператора, показ: ОпределениеОператора, образец: ОпределениеОператора)?
    private var началоОбразца = 0
    private var образец: String?
    private let подсказкаНабора = NSTextField(labelWithString: "")
    private var показатели = Array(repeating: 0, count: 6)
    private var предыдущаяКлавиша: TimeInterval?
    private let режимНабора = NSPopUpButton(frame: .zero, pullsDown: false)

    private func установитьТренажёр(_ окно: NSWindow) {
        режимНабора.addItems(withTitles: ["Тренажёр выключен", "Свободный набор", "алый парус", "a small boat"])
        режимНабора.sizeToFit()
        режимНабора.target = self
        режимНабора.action = #selector(выбратьТренировку)
        let панель = NSTitlebarAccessoryViewController()
        панель.layoutAttribute = .right
        панель.view = режимНабора
        окно.addTitlebarAccessoryViewController(панель)
        let строка = NSTitlebarAccessoryViewController()
        строка.layoutAttribute = .bottom
        подсказкаНабора.frame = NSRect(x: 0, y: 0, width: 340, height: 24)
        подсказкаНабора.alignment = .center
        подсказкаНабора.font = .systemFont(ofSize: 15, weight: .medium)
        строка.view = подсказкаНабора
        строка.isHidden = true
        окно.addTitlebarAccessoryViewController(строка)
        панельПодсказки = строка
    }

    private weak var панельПодсказки: NSTitlebarAccessoryViewController?

    private func позицияНабора(_ данные: Data) throws -> Int {
        let вид = try Self.прочитатьСнимок(данные)
        return (вид.текст as NSString).substring(to: вид.каретка).count
    }

    private func цельНабора(_ данные: Data) throws -> String {
        guard let графыНабора, let образец else { return "" }
        let адрес = try позицияНабора(данные) - началоОбразца
        let пара: [String] = try выполнитьНабор(графыНабора.образец, [образец, адрес])
        guard пара.count == 2 else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
        подсказкаНабора.stringValue = пара[1]
        return пара[0]
    }

    @objc private func выбратьТренировку() {
        занятие = UUID()
        образец = режимНабора.indexOfSelectedItem >= 2 ? режимНабора.titleOfSelectedItem : nil
        панельПодсказки?.isHidden = образец == nil
        графыНабора = nil
        предыдущаяКлавиша = nil
        показатели = Array(repeating: 0, count: 6)
        window?.title = "FUMOS — Unix"
        guard режимНабора.indexOfSelectedItem > 0 else { return }
        do {
            func прочитать(_ имя: String) throws -> ОпределениеОператора {
                guard let путь = Bundle.main.url(forResource: имя, withExtension: "json")
                else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
                return try ОпределениеОператора.разобрать(Data(contentsOf: путь))
            }
            графыНабора = try (прочитать("шаг-набора"), прочитать("показатели-набора"), прочитать("образец-набора"))
            началоОбразца = try позицияНабора(снимок)
            _ = try цельНабора(снимок)
            try показатьНабор()
        } catch { сбойНабора() }
    }

    private func сбойНабора() {
        панельПодсказки?.isHidden = true
        образец = nil
        графыНабора = nil
        режимНабора.selectItem(at: 0)
        window?.title = "FUMOS — Тренажёр недоступен"
    }

    private func выполнитьНабор<T: Decodable>(_ граф: ОпределениеОператора, _ вход: [Any]) throws -> T {
        let данные = try JSONSerialization.data(withJSONObject: вход)
        guard case .текст(let ответ) = try AutomationExecutor.выполнить(граф,
            вход: .текст(String(decoding: данные, as: UTF8.self))).результат
        else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
        return try JSONDecoder().decode(T.self, from: Data(ответ.utf8))
    }

    private func показатьНабор() throws {
        guard let графыНабора else { return }
        let строка: String = try выполнитьНабор(графыНабора.показ, показатели)
        window?.title = "FUMOS — " + строка
    }

    private func принятьНабор(_ ввод: Ввод, _ время: TimeInterval) {
        guard let графыНабора else { return }
        let действие: String
        var знак = ""
        switch ввод {
        case .каретка(.удалить): действие = "удаление"
        case .отчёты(let пакет) where ввод.толькоТекст:
            действие = "ввод"
            for (_, код) in пакет {
                guard let скаляр = Unicode.Scalar(UInt32(clamping: код)) else { return }
                знак.unicodeScalars.append(скаляр)
            }
        default: return
        }
        let мс = Int(((время - (предыдущаяКлавиша ?? время)) * 1000).rounded())
        do {
            let цель = try цельНабора(снимок)
            показатели = try выполнитьНабор(графыНабора.шаг, [показатели, действие, знак.precomposedStringWithCanonicalMapping, цель, !цель.isEmpty, false, false, мс])
            if ввод.толькоТекст { предыдущаяКлавиша = время }
            try показатьНабор()
        } catch { сбойНабора() }
    }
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
            поискUnicode: .изПриложения()))
        поиск = try ПоискUnicodeFUMA(графемы: графемы)
        let опция = ресурсы.appending(path: "fuma/packages/раскладка-клавиатуры/опция-keyboard.json")
        полоса.слойОпции = try JSONDecoder().decode([Int: Полоса.Назначение].self, from: Data(contentsOf: опция))
        let окно = NSWindow(contentRect: полоса.frame,
            styleMask: [.titled, .closable, .resizable, .miniaturizable], backing: .buffered, defer: false)
        super.init(window: окно)
        окно.title = "FUMOS — Unix"
        установитьТренажёр(окно)
        окно.delegate = self
        окно.collectionBehavior.insert(.fullScreenPrimary)
        let холст = NSView(frame: полоса.frame)
        холст.wantsLayer = true
        холст.layer?.backgroundColor = Полоса.цветХолста.cgColor
        областьВвода.frame = холст.bounds
        полоса.wantsLayer = true
        областьВвода.documentView = полоса
        результатХолста.imageAlignment = .alignTop
        результатХолста.imageScaling = .scaleProportionallyUpOrDown
        результатХолста.указание = { [weak self] точка in try self?.указатьКонтур(точка) }
        прокруткаХолста.documentView = лента
        лента.addSubview(результатХолста)
        холст.addSubview(прокруткаХолста)
        холст.addSubview(областьВвода)
        кнопкаВоспроизведения.target = self
        кнопкаВоспроизведения.action = #selector(переключитьВоспроизведение)
        кнопкаВоспроизведения.isHidden = true
        кнопкаВоспроизведения.translatesAutoresizingMaskIntoConstraints = false
        холст.addSubview(кнопкаВоспроизведения)
        NSLayoutConstraint.activate([
            кнопкаВоспроизведения.trailingAnchor.constraint(equalTo: холст.trailingAnchor, constant: -16),
            кнопкаВоспроизведения.topAnchor.constraint(equalTo: холст.topAnchor, constant: 16),
        ])
        состояниеCodex.isHidden = true
        состояниеCodex.alignment = .center
        состояниеCodex.font = .systemFont(ofSize: 13, weight: .medium)
        состояниеCodex.drawsBackground = true
        состояниеCodex.backgroundColor = .windowBackgroundColor
        повторCodex.isHidden = true
        повторCodex.target = self
        повторCodex.action = #selector(повторитьЗапросCodex)
        let строкаCodex = NSStackView(views: [состояниеCodex, повторCodex])
        строкаCodex.orientation = .horizontal
        строкаCodex.translatesAutoresizingMaskIntoConstraints = false
        холст.addSubview(строкаCodex)
        NSLayoutConstraint.activate([
            строкаCodex.centerXAnchor.constraint(equalTo: холст.centerXAnchor),
            строкаCodex.topAnchor.constraint(equalTo: холст.topAnchor, constant: 12),
            строкаCodex.widthAnchor.constraint(lessThanOrEqualTo: холст.widthAnchor, constant: -32),
        ])
        полоса.подготовить = { [weak self] полоса in
            guard let self else { return }
            do { _ = try кадрТекстаMetal(полоса.string, ввод: полоса) }
            catch { window?.subtitle = "FUMA не построила кадр ввода" }
        }
        окно.contentView = холст
        разложитьПолосу()
        окно.makeFirstResponder(полоса)
        полоса.жест = { [weak self] in self?.поставитьВОчередь(.leap($0)) }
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
        guard задачаИзменения == nil else { return false }
        guard обработка != nil || отложеннаяЗапись != nil else { return true }
        отложитьВыход(NSApplication.shared)
        return false
    }

    func windowWillClose(_ notification: Notification) {
        задачаМодели?.cancel()
        остановитьВоспроизведение()
        медиаХолста = nil
        NSApplication.shared.terminate(nil)
    }

    func applicationShouldTerminate(_ sender: NSApplication) -> NSApplication.TerminateReply {
        guard задачаИзменения == nil else { return .terminateCancel }
        задачаМодели?.cancel()
        guard обработка != nil || отложеннаяЗапись != nil else { return .terminateNow }
        отложитьВыход(sender)
        return .terminateCancel
    }

    private func отложитьВыход(_ приложение: NSApplication) {
        guard !завершение else { return }
        завершение = true
        Task {
            await завершитьВвод()
            if завершение { приложение.terminate(nil) }
        }
    }

    private func завершитьВвод() async {
        завершение = true
        if обработка == nil && отложеннаяЗапись != nil { начатьОбработку() }
        await обработка?.value
        guard отложеннаяЗапись == nil else { завершение = false; return }
        await поток.закрыть()
    }

    private func поставитьВОчередь(_ ввод: Ввод) {
        guard !неполныйПоказ else { return }
        guard !завершение else { return }
        очередь.append((ввод, графыНабора == nil ? nil : полоса.моментКлавиши, занятие))
        начатьОбработку()
    }

    private func начатьОбработку() {
        guard обработка == nil else { return }
        обработка = Task { await обработатьВвод() }
    }

    func windowDidResignKey(_ notification: Notification) {
        полоса.отменитьПоиск()
    }

    private func перейти(_ жест: Жест) throws -> [(UInt64, UInt64)] {
        guard снимок[16] != 0 else { сеанс = nil; return [] }
        let вид = try Self.прочитатьСнимок(снимок)
        if case .начать(let направление) = жест {
            let адрес = Self.позиция(снимок)
            if let начало = try графемы.границы(вид.текст).байты.firstIndex(of: адрес) {
                сеанс = Сеанс(направление: направление, начало: начало)
            }
            return []
        }
        guard var шаг = сеанс else { return [] }
        switch жест {
        case .начать: return []
        case .отменить, .принять:
            сеанс = nil
            полоса.setSelectedRange(NSRange(location: вид.каретка, length: 0))
            полоса.позицияКаретки = вид.каретка
            if case .принять = жест, let адрес = шаг.совпадение?.lowerBound {
                return [(3, UInt64(адрес))]
            }
            return []
        case .добавить(let знак):
            шаг.шаблон += знак
        case .стереть:
            let границы = try графемы.границы(шаг.шаблон).байты
            guard let конец = границы.dropLast().last else { return [] }
            шаг.шаблон = String(decoding: шаг.шаблон.utf8.prefix(конец), as: UTF8.self)
        }
        if шаг.шаблон.isEmpty {
            шаг.совпадение = nil
            полоса.setSelectedRange(NSRange(location: вид.каретка, length: 0))
            полоса.позицияКаретки = вид.каретка
        } else if let цель = try поиск.найти(в: вид.текст, шаблон: шаг.шаблон,
            от: шаг.начало, направление: шаг.направление) {
            шаг.совпадение = цель.байты
            func индекс(_ адрес: Int) -> Int {
                String(decoding: вид.текст.utf8.prefix(адрес), as: UTF8.self).utf16.count
            }
            let начало = индекс(цель.байты.lowerBound)
            полоса.setSelectedRange(NSRange(location: начало, length: индекс(цель.байты.upperBound) - начало))
            полоса.позицияКаретки = начало
        }
        сеанс = шаг
        return []
    }

    private func отчёты(_ ввод: Ввод) throws -> [(UInt64, UInt64)] {
        switch ввод {
        case .leap(let жест): return try перейти(жест)
        case .отчёты(let отчёты):
            return отчёты
        case .каретка(let команда):
            guard снимок[16] != 0 else { return [] }
            let позиция = Self.позиция(снимок)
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
                if снимок[470] == 2 && справа == позиция { return [(5, UInt64(слева))] }
                return [(4, UInt64(слева) | (UInt64(справа) << 32))]
            }
        }
    }

    // На диске остаются две секции по 512 байт. В памяти за второй секцией
    // следует материализованный текст. Правка адресует предыдущую ревизию.
    private static func позиция(_ данные: Data) -> Int {
        if данные[470] == 2 { return Int(clamping: данные.слово(24)) }
        return данные[468] == 0 ? Int(данные[24]) : Int(данные[468]) - 1
    }

    private static func переход(_ ввод: Data, от основание: Data, поток: ПотокВводаFUMOS) async throws -> Data? {
        let отказ = ПотокВводаFUMOS.Отказ.неверныйОтвет
        guard ввод.count == 512, ввод.prefix(8) == Data("FUMAINP2".utf8),
              (1...30).contains(ввод.слово(8)) else { throw отказ }
        func выполнить(_ старт: Data) async throws -> Data? {
            let диск = ввод + старт + Data(repeating: 0, count: 3072)
            return try await поток.повторить(диск)?.subdata(in: 1024..<1536)
        }
        if основание[470] != 2, let результат = try await выполнить(основание) { return результат }
        let текст = Data(try прочитатьСнимок(основание).текст.utf8)
        let курсор = позиция(основание)
        var начало = курсор, конец = курсор, новый = курсор
        var вставка = Data()
        var видимость = основание[16]
        let вид = ввод.слово(16)
        let аргумент = ввод.слово(24)
        if вид == 3 || вид == 4 || вид == 5 {
            guard основание[470] == 2, ввод.слово(8) == 1, видимость != 0 else { return nil }
            if вид == 3 { новый = Int(clamping: аргумент) }
            else {
                начало = вид == 5 ? Int(clamping: аргумент) : Int(аргумент & 0xffffffff)
                конец = вид == 5 ? курсор : Int(аргумент >> 32)
                новый = начало
            }
        } else {
            var пустой = пустойСнимок
            пустой[16] = видимость
            guard let часть = try await выполнить(пустой) else { return nil }
            вставка = Data(try прочитатьСнимок(часть).текст.utf8)
            guard основание[470] == 2 || текст.count + вставка.count > 254 else { return nil }
            новый += вставка.count
            видимость = часть[16]
        }
        guard начало <= конец, конец <= текст.count else { return nil }
        guard let путь = Bundle.main.resourceURL?.appending(path: "fuma/packages/текстовый-буфер/разрез-диапазона.json")
        else { throw отказ }
        let оператор = try ОпределениеОператора.разобрать(Data(contentsOf: путь))
        let вход = "[0,0,\(текст.count),\(начало),\(конец)]"
        guard case .текст(let json) = try AutomationExecutor.выполнить(оператор, вход: .текст(вход)).результат
        else { throw отказ }
        let части = try JSONDecoder().decode([[Int]].self, from: Data(json.utf8))
        guard части.count == 2, части.allSatisfy({ $0.count == 2 && $0[0] >= 0 && $0[0] <= текст.count &&
            $0[1] >= 0 && $0[1] <= текст.count - $0[0] }), вставка.count <= 120 else { throw отказ }
        var кадр = пустойСнимок
        кадр[470] = 2
        кадр[16] = видимость
        for (i, число) in [новый, части[0][1], части[1][0], вставка.count].enumerated() {
            withUnsafeBytes(of: UInt64(число).littleEndian) { кадр.replaceSubrange(24+i*8..<32+i*8, with: $0) }
        }
        кадр.replaceSubrange(56..<56+вставка.count, with: вставка)
        let итог = текст.prefix(части[0][1]) + вставка + текст.dropFirst(части[1][0])
        кадр.replaceSubrange(176..<208, with: Data(SHA256.hash(data: итог)))
        кадр.append(итог)
        _ = try прочитатьСнимок(кадр)
        return кадр
    }

    private func обработатьВвод() async {
        var ожидает: (текст: String, каретка: Int)?
        var принято = 0
        func предъявить() {
            guard let вид = ожидает else { return }
            показать(снимок, вид: вид)
            замерВвода?(2)
            ожидает = nil
            принято = 0
        }
        defer {
            предъявить()
            обработка = nil
        }
        // Каждый пакет завершается отпущенными клавишами. Порция
        // создаётся в обработчике события и сохраняет порядок ввода.
        while !очередь.isEmpty {
            замерВвода?(0)
            let записьВвода = очередь.removeFirst()
            let ввод = записьВвода.ввод
            if !ввод.толькоТекст { предъявить() }
            do {
                var диск: Data
                let новыйСнимок: Data
                if let отложеннаяЗапись {
                    диск = отложеннаяЗапись.диск
                    новыйСнимок = отложеннаяЗапись.снимок
                } else {
                    let отчёты: [(UInt64, UInt64)]
                    do {
                        отчёты = try self.отчёты(ввод)
                    } catch {
                        window?.subtitle = "FUMOS не определил границы графем"
                        continue
                    }
                    guard !отчёты.isEmpty else { continue }
                    диск = Data("FUMAINP2".utf8)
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
                    guard let результат = try await Self.переход(диск, от: снимок, поток: поток) else {
                        window?.subtitle = "FUMOS отклонил ввод"
                        continue
                    }
                    новыйСнимок = результат
                }
                let вид = try Self.прочитатьСнимок(новыйСнимок)
                let изменилсяТекст = Data(вид.текст.utf8) != Data(try Self.прочитатьСнимок(снимок).текст.utf8)
                let прежняяРедакция = редакцияЗапроса
                замерЖурнала?()
                do {
                    try передЗаписью?()
                    try журнал?.добавить(ввод: диск, снимок: Data(новыйСнимок.prefix(512)))
                } catch {
                    отложеннаяЗапись = (диск, новыйСнимок)
                    очередь.insert(записьВвода, at: 0)
                    предъявить()
                    показатьСостояниеCodex(nil)
                    return
                }
                if отложеннаяЗапись != nil {
                    отложеннаяЗапись = nil
                    показатьСостояниеCodex(nil)
                }
                замерЖурнала?()
                if изменилсяТекст {
                    if записьВвода.занятие == занятие, let время = записьВвода.время { принятьНабор(ввод, время) }
                    редакцияЗапроса = журнал?.количествоЗаписей ?? редакцияЗапроса + 1
                    кареткаЗапроса = Self.позиция(новыйСнимок)
                }
                замерВвода?(1)
                // Сохраняем каждый переход. При уже накопившемся наборе один кадр
                // показывает до восьми подтверждений без ожидания новых клавиш.
                снимок = новыйСнимок
                if образец != nil {
                    do {
                        if записьВвода.занятие != занятие { началоОбразца = try позицияНабора(снимок) }
                        _ = try цельНабора(снимок)
                    } catch { сбойНабора() }
                }
                ожидает = вид
                принято += 1
                window?.subtitle = ""
                if принято >= 8 || !ввод.толькоТекст || очередь.first?.ввод.толькоТекст != true {
                    предъявить()
                }
                if прежняяРедакция != редакцияЗапроса { обновитьМодель(вид.текст) }
            } catch {
                window?.subtitle = "Связь с FUMOS прервана"
                очередь.removeAll()
            }
        }
    }

    func восстановить() async throws {
        guard let журнал, журнал.количествоЗаписей > 0 else { return }
        let номер = журнал.количествоЗаписей
        let основание = номер > 1 ? try журнал.снимок(номер - 1) : Self.пустойСнимок
        let восстановлен = try await Self.повторитьЗапись(try журнал.прочитать(номер),
            основание: основание, поток: поток)
        редакцияЗапроса = try журнал.редакцияТекста(восстановлен)
        if редакцияЗапроса > 0 {
            кареткаЗапроса = Self.позиция(Data(try журнал.прочитать(редакцияЗапроса).suffix(512)))
        }
        показать(восстановлен, вид: try Self.прочитатьСнимок(восстановлен))
    }

    private static func повторитьЗапись(_ запись: Data, основание: Data, поток: ПотокВводаFUMOS) async throws -> Data {
        guard let результат = try await переход(Data(запись.prefix(512)), от: основание, поток: поток),
              результат.prefix(512) == запись.suffix(512) else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
        return результат
    }

    struct НесовпадениеИстории: Error {
        let номер: Int
        let причина: any Error
    }

    struct КвитанцияСверкиВвода: Encodable {
        let схема = "fumos-unix.сверка-ввода.1"
        let основание, последняяЗапись: Int
        let sha256Основания, sha256Записей, sha256Снимка: String
    }

    static func сверитьИсторию(каталог: URL, исполнитель: URL, диапазон: ClosedRange<Int>? = nil,
                              сКвитанцией: Bool = false)
        async throws -> (записей: Int, снимок: Data, квитанция: КвитанцияСверкиВвода?) {
        let журнал = try ЖурналВводаFUMOS(каталог: каталог)
        if let диапазон, диапазон.lowerBound < 1 || диапазон.upperBound > журнал.количествоЗаписей {
            throw ПотокВводаFUMOS.Отказ.неверныйЗапрос
        }
        let поток = try ПотокВводаFUMOS(исполнитель: исполнитель)
        do {
            let итог = try await сверитьИсторию(журнал, поток: поток, диапазон: диапазон, сКвитанцией: сКвитанцией)
            await поток.закрыть()
            return (журнал.количествоЗаписей, итог.снимок, итог.квитанция)
        } catch {
            await поток.закрыть()
            throw error
        }
    }

    private static func сверитьИсторию(_ журнал: ЖурналВводаFUMOS, поток: ПотокВводаFUMOS,
                                      диапазон: ClosedRange<Int>? = nil, сКвитанцией: Bool = false)
        async throws -> (снимок: Data, квитанция: КвитанцияСверкиВвода?) {
        let основание = (диапазон?.lowerBound ?? 1) - 1
        let последняя = диапазон?.upperBound ?? журнал.количествоЗаписей
        var снимок = пустойСнимок
        if основание > 0 {
            do {
                снимок = try журнал.снимок(основание)
            } catch {
                throw НесовпадениеИстории(номер: основание, причина: error)
            }
        }
        let начальныйСнимок = снимок
        var sha256 = SHA256()
        for индекс in основание..<последняя {
            let номер = индекс + 1
            do {
                let запись = try журнал.прочитать(номер)
                снимок = try await повторитьЗапись(запись, основание: снимок, поток: поток)
                if сКвитанцией { sha256.update(data: запись) }
            } catch {
                throw НесовпадениеИстории(номер: номер, причина: error)
            }
        }
        let квитанция = сКвитанцией ? КвитанцияСверкиВвода(основание: основание, последняяЗапись: последняя,
            sha256Основания: ЖурналВводаFUMOS.отпечаток(начальныйСнимок),
            sha256Записей: sha256.finalize().map { String(format: "%02x", $0) }.joined(),
            sha256Снимка: ЖурналВводаFUMOS.отпечаток(снимок)) : nil
        return (снимок, квитанция)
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
        let последний = try await сверитьИсторию(журнал, поток: поток).снимок
        let запись = диск.prefix(512) + снимок
        let естьЗапись = журнал.количествоЗаписей > 0
        if естьЗапись, try журнал.прочитать(журнал.количествоЗаписей) == запись {
            // Повторный импорт той же записи не меняет историю.
            let номер = журнал.количествоЗаписей
            let предыдущее = номер > 1 ? try журнал.снимок(номер - 1) : пустойСнимок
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

    static func прочитатьСнимок(_ снимок: Data) throws -> (текст: String, каретка: Int) {
        guard снимок.count >= 512 else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
        if снимок[470] == 2 {
            let адрес = позиция(снимок)
            guard адрес <= снимок.count - 512,
                  let текст = String(data: снимок.dropFirst(512), encoding: .utf8),
                  let до = String(data: снимок[512..<512+адрес], encoding: .utf8)
            else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
            return (текст, до.utf16.count)
        }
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
        полоса.выделение = NSRange(location: вид.каретка, length: 0)
        полоса.string = виденТекст ? вид.текст : ""
        полоса.позицияКаретки = виденТекст ? вид.каретка : nil
        полоса.drawsBackground = виденТекст
        открытьПолноэкранныйХолст()
    }

    private struct РесурсРезультата: Codable {
        let адрес, формат: String
    }

    private struct ПредложениеРезультата: Codable {
        let основание, запрос: Int
        let ресурс: РесурсРезультата
    }

    private struct ПакетРезультата: Codable {
        let предложение: ПредложениеРезультата
        let текст: String?
        let байты: Data?

        var содержимое: Data? {
            switch предложение.ресурс.формат {
            case "text/plain": return байты == nil ? текст.map { Data($0.utf8) } : nil
            case "image/png": return текст == nil ? байты : nil
            default: return nil
            }
        }
    }

    private struct КонтекстМодели: Encodable {
        let схема = "fum.контекст-агента-fumos.1"
        let редакцияЗапроса: Int
        let редакцияХолста: Int
        let внешниеКаналы = "не-подключены"

        func сообщение() throws -> String {
            let кодировщик = JSONEncoder()
            кодировщик.outputFormatting = [.sortedKeys, .withoutEscapingSlashes]
            return String(decoding: try кодировщик.encode(self), as: UTF8.self)
        }
    }

    private struct УказаниеКонтура: Codable, Equatable {
        let редакция: Int
        let png: String
        let номерОтЕдиницы: Int
    }
    private var выбранныйКонтур: УказаниеКонтура?

    private static func привязать(_ контур: УказаниеКонтура?, к состояние: inout СостояниеДляАгента, граф: Data?) throws {
        if контур == nil && граф == nil { return }
        guard let контур, let граф, let сцена = состояние.сцена, состояние.внимание != nil
        else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
        let число = try путиАгента(сцена.команды).count
        let вход: [Any] = [состояние.редакцияХолста, сцена.png, число, контур.редакция, контур.png, контур.номерОтЕдиницы]
        let ответ = try контекстАгента(JSONSerialization.data(withJSONObject: вход), граф: граф, имя: "привязка-контура")
        guard try JSONDecoder().decode(Bool.self, from: Data(ответ.utf8)) else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
        состояние.внимание?.контур = контур
    }

    private struct ВниманиеАгента: Encodable {
        let запись, кареткаUTF8: Int
        var контур: УказаниеКонтура? = nil
    }

    private var вниманиеАгента: ВниманиеАгента? {
        guard let журнал else { return nil }
        return .init(запись: журнал.количествоЗаписей, кареткаUTF8: Self.позиция(снимок))
    }

    private struct СостояниеДляАгента: Encodable {
        let редакцияЗапроса, редакцияХолста: Int
        let форматХолста: String
        var текст: String? = nil
        var инструкция: String? = nil
        var байты = 0
        var кареткаUTF8: Int? = nil
        var внимание: ВниманиеАгента? = nil
        var путьЧтения: [String]?
        var наблюдение: String?
        var предыдущееЧтение: ЧтениеАгента?
        var последнийРисунок: РисунокИстории?
        var сцена: СценаАгента?
        var навигация: КорниАгента? = nil
    }

    private struct КорниАгента: Codable {
        let ревизия: Int
        let связи: [String: String]
    }

    private static func графКонтекста(_ путь: String = "переход-сцены/контекст-агента") throws -> Data {
        guard let ресурс = Bundle.main.resourceURL?.appending(path: "fuma/packages/\(путь).json")
        else { throw ПотокВводаFUMOS.Отказ.недоступен }
        return try Data(contentsOf: ресурс)
    }

    private static func контекстАгента(_ состояние: some Encodable, граф: Data, имя: String = "подготовить-контекст-агента") throws -> String {
        let оператор = try ОпределениеОператора.разобрать(граф)
        guard оператор.идентификатор == имя, оператор.правила.isEmpty,
              оператор.шаги.count == 1, case .вычислитьJSON = оператор.шаги[0].действие
        else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
        let данные = try (состояние as? Data) ?? JSONEncoder().encode(состояние)
        let вход = String(decoding: данные, as: UTF8.self)
        let результат = try AutomationExecutor.выполнить(оператор, вход: .текст(вход)).результат
        guard case .текст(let json) = результат else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
        return json
    }

    private struct КвитанцияМодели: Codable {
        let идентификатор: String
        let sha256Входа: String
        var профиль: Int? = nil
        var sha256ГрафаКонтекста: String? = nil
        var sha256Навигации: String? = nil
        var sha256ВыбораРисунка: String? = nil
        var sha256Привязки: String? = nil
        var контур: УказаниеКонтура? = nil
        var путьЧтения: [String]? = nil
        var предыдущийПуть: [String]? = nil
        var записьВнимания: Int? = nil
        var адресСцены: String? = nil
        let провайдер: ModelProviderIdentity

        var рисунки: Bool { профиль == 1 || хранитВход }
        var хранитВход: Bool { профиль == 2 || профиль == 3 || профиль == 4 || профиль == 5 }
    }

    private struct СценаАгента: Codable {
        let команды, png: String
        let запрос, ширина, высота: Int
        let осьY: String
    }

    private var редакцияРисунка = 0

    private struct РисунокИстории: Encodable {
        let редакция: Int
        let сцена: СценаАгента
    }

    private static func состояниеАгента(_ запрос: Int, _ холст: Int, _ формат: String,
                                        _ рисунок: Int, _ журнал: ЖурналВводаFUMOS?, каретка: Int, выбор: Data?) throws -> СостояниеДляАгента {
        guard рисунок >= 0, рисунок <= холст else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
        var состояние = СостояниеДляАгента(редакцияЗапроса: запрос, редакцияХолста: холст, форматХолста: формат)
        состояние.кареткаUTF8 = каретка
        let сцена = try сценаХолста(рисунок, журнал, требоватьПоказ: выбор != nil)
        let место: String
        if let выбор {
            let признаки: [Any] = [холст, формат, рисунок, сцена != nil]
            место = try решениеПоказа("выбор-рисунка", JSONSerialization.data(withJSONObject: признаки), граф: выбор)
        } else {
            // Воспроизведение квитанций до сохранения графа выбора.
            место = сцена == nil ? "нет" : (рисунок == холст ? "холст" : "история")
        }
        if место == "нет" { return состояние }
        guard let сцена, место == "холст" || место == "история" else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
        if место == "холст" { состояние.сцена = сцена }
        состояние.последнийРисунок = .init(редакция: рисунок, сцена: сцена)
        return состояние
    }

    private static func сценаХолста(_ редакция: Int, _ журнал: ЖурналВводаFUMOS?, требоватьПоказ: Bool) throws -> СценаАгента? {
        guard редакция > 0, let журнал else { return nil }
        let запись = try JSONDecoder().decode(ЗаписьРезультата.self, from: журнал.результатХолста(редакция))
        guard запись.редакция == редакция else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
        if требоватьПоказ, try сверитьПоказ(запись, журнал) == nil { return nil }
        return try прочитатьСцену(запись, журнал)
    }

    private static func прочитатьСцену(_ запись: ЗаписьРезультата, _ журнал: ЖурналВводаFUMOS) throws -> СценаАгента? {
        guard let адрес = запись.квитанцияМодели?.адресСцены else { return nil }
        let данные = try журнал.ресурсХолста(адрес: адрес, предел: ЖурналВводаFUMOS.пределСцены)
        let сцена = try JSONDecoder().decode(СценаАгента.self, from: данные)
        let предложение = запись.пакет.предложение
        guard предложение.ресурс.формат == "image/png", сцена.png == предложение.ресурс.адрес,
              сцена.запрос == предложение.запрос, сцена.ширина == 720, сцена.высота == 480, сцена.осьY == "вниз"
        else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
        _ = try геометрияАгента(сцена.команды)
        return сцена
    }

    private struct ЗаписьРезультата: Codable {
        var требуетсяПоказ: Bool? = nil
        let квитанцияМодели: КвитанцияМодели?
        let редакция: Int
        let sha256Графа: String
        let пакет: ПакетРезультата
    }

    // Свидетельство установки изображения в NSImageView. Сканирование экрана не измеряется.
    private static func графПоказа(_ имя: String) throws -> Data {
        guard let каталог = Bundle.main.resourceURL else { throw ПотокВводаFUMOS.Отказ.недоступен }
        let план = try Data(contentsOf: каталог.appending(path: "fuma/packages/переход-сцены/" + имя + ".fuma"))
        let выпуск = try Data(contentsOf: каталог.appending(path: "fuma/packages/типизация/развернуть-правило.fuma"))
        return try ОпределениеОператора.развернутьПравило(имя, план, .разобрать(выпуск))
    }

    private static func решениеПоказа(_ имя: String, _ вход: Data, граф: Data? = nil) throws -> String {
        let граф = try граф ?? графПоказа(имя)
        let ответ = try контекстАгента(вход, граф: граф, имя: имя)
        return try JSONDecoder().decode(String.self, from: Data(ответ.utf8))
    }

    private static func сверитьПоказ(_ запись: ЗаписьРезультата, _ журнал: ЖурналВводаFUMOS) throws -> Data? {
        let отказ = ПотокВводаFUMOS.Отказ.неверныйОтвет
        let предложение = запись.пакет.предложение
        guard let показ = try журнал.показ(запись.редакция) else {
            guard запись.требуетсяПоказ != true else { throw отказ }
            return nil
        }
        guard предложение.ресурс.формат == "image/png" else { throw отказ }
        let адрес = запись.квитанцияМодели?.адресСцены ?? ""
        let источник = try прочитатьСцену(запись, журнал) == nil ? "" : адрес
        let строка: [Any] = [запись.редакция, предложение.запрос, предложение.ресурс.адрес, адрес]
        var наблюдение = try JSONSerialization.jsonObject(with: показ)
        if let повтор = наблюдение as? [String: Any] {
            guard повтор.count == 2, let ключ = повтор["повтор"] as? String, let строка = повтор["показ"],
                  запись.требуетсяПоказ == true,
                  ключ == ЖурналВводаFUMOS.отпечаток(try журнал.результатХолста(запись.редакция))
            else { throw отказ }
            наблюдение = строка
        }
        let вход = try JSONSerialization.data(withJSONObject: [строка, наблюдение, источник] as [Any])
        switch try решениеПоказа("проверить-показ-сцены", вход) {
        case "сцена", "только растр": return показ
        default: throw отказ
        }
    }

    private struct ВходПерехода: Encodable {
        let текущаяРедакцияХолста, текущаяРедакцияЗапроса: Int
        let предложение: ПредложениеРезультата
    }

    private struct КвитанцияРезультата: Codable {
        var редакция: Int? = nil
        var отказ: String? = nil
    }

    private static func разобратьГрафХолста(_ байты: Data) throws -> ОпределениеОператора {
        let граф = try ОпределениеОператора.разобрать(байты)
        guard граф.идентификатор == "принять-результат-холста", граф.правила.isEmpty,
              граф.шаги.count == 1, case .вычислитьJSON = граф.шаги[0].действие
        else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
        return граф
    }

    private static func принять(_ предложение: ПредложениеРезультата, редакция: Int, запрос: Int,
                               граф: ОпределениеОператора) throws -> КвитанцияРезультата {
        let вход = ВходПерехода(текущаяРедакцияХолста: редакция,
            текущаяРедакцияЗапроса: запрос, предложение: предложение)
        let данные = try JSONEncoder().encode(вход)
        let результат = try AutomationExecutor.выполнить(граф,
            вход: .текст(String(decoding: данные, as: UTF8.self))).результат
        guard case .текст(let json) = результат else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
        return try JSONDecoder().decode(КвитанцияРезультата.self, from: Data(json.utf8))
    }

    private final class Медиаресурс {
        let каталог: URL
        let игрок: AVPlayer
        let вывод: AVPlayerItemVideoOutput?

        init(каталог: URL, ресурс: AVURLAsset, видео: Bool) {
            self.каталог = каталог
            let элемент = AVPlayerItem(asset: ресурс)
            if видео {
                let видеовывод = AVPlayerItemVideoOutput(pixelBufferAttributes: [
                    kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA,
                ])
                элемент.add(видеовывод)
                вывод = видеовывод
            } else {
                вывод = nil
            }
            игрок = AVPlayer(playerItem: элемент)
        }

        deinit {
            игрок.pause()
            try? FileManager.default.removeItem(at: каталог)
        }
    }

    private typealias КадрРезультата = (изображение: NSImage, текст: String?, медиа: Медиаресурс?)

    @objc private func переключитьВоспроизведение() {
        guard let медиаХолста else { return }
        if таймерВоспроизведения != nil {
            остановитьВоспроизведение()
            return
        }
        let конец = медиаХолста.игрок.currentItem?.duration
        if let конец, конец.isNumeric, медиаХолста.игрок.currentTime() >= конец {
            медиаХолста.игрок.seek(to: .zero)
        }
        медиаХолста.игрок.play()
        кнопкаВоспроизведения.title = "Пауза"
        таймерВоспроизведения = Timer.scheduledTimer(withTimeInterval: 1.0 / 30, repeats: true) { [weak self] _ in
            MainActor.assumeIsolated { self?.обновитьВоспроизведение() }
        }
    }

    private func остановитьВоспроизведение() {
        таймерВоспроизведения?.invalidate()
        таймерВоспроизведения = nil
        медиаХолста?.игрок.pause()
        кнопкаВоспроизведения.title = "Воспроизвести"
    }

    private func обновитьВоспроизведение() {
        guard let медиаХолста else { return }
        if let вывод = медиаХолста.вывод {
            let время = вывод.itemTime(forHostTime: CACurrentMediaTime())
            if вывод.hasNewPixelBuffer(forItemTime: время),
               let пиксели = вывод.copyPixelBuffer(forItemTime: время, itemTimeForDisplay: nil) {
                let ciКадр = CIImage(cvPixelBuffer: пиксели)
                if let кадр = кадрыВидео.createCGImage(ciКадр, from: ciКадр.extent),
                   let изображение = try? Self.изображениеЧерезMetal(кадр) {
                    результатХолста.image = изображение
                }
            }
        }
        if let длительность = медиаХолста.игрок.currentItem?.duration, длительность.isNumeric,
           медиаХолста.игрок.currentTime() >= длительность {
            остановитьВоспроизведение()
        }
    }

    private func предъявитьРезультат(_ кадр: КадрРезультата, редакция: Int, формат: String) {
        остановитьВоспроизведение()
        медиаХолста = кадр.медиа
        кнопкаВоспроизведения.isHidden = кадр.медиа == nil
        выбранныйКонтур = nil
        результатХолста.toolTip = nil
        результатХолста.image = кадр.изображение
        текстРезультатаХолста = кадр.текст
        редакцияХолста = редакция
        if формат == "image/png" { редакцияРисунка = редакция }
        форматХолста = формат
        разложитьПолосу()
        прокруткаХолста.сместить(0)
    }

    func windowDidResize(_ notification: Notification) {
        разложитьПолосу()
    }

    private func разложитьПолосу() {
        guard let рамка = window?.contentView?.bounds else { return }
        if результатХолста.image != nil {
            let ширина = min(1200, рамка.width - min(48, рамка.width / 8))
            let отступ = min(16, рамка.height / 12)
            let высота = min(рамка.height - 2 * отступ, max(212, floor(рамка.height / 3)))
            областьВвода.frame = NSRect(x: floor(рамка.midX - ширина / 2), y: отступ,
                                        width: ширина, height: высота)
        } else {
            областьВвода.frame = рамка
        }
        прокруткаХолста.frame = рамка
        let ширина = прокруткаХолста.bounds.size.width
        let высота = прокруткаХолста.bounds.size.height
        var высотаКадра = высота
        if let размер = результатХолста.image?.size, размер.width > 0, размер.height > 0 {
            let масштаб = min(ширина / размер.width, высота / min(размер.height, текстРезультатаХолста == nil ? размер.height : 480))
            высотаКадра = ceil(размер.height * масштаб)
        }
        let запас = результатХолста.image == nil ? 0 : областьВвода.frame.maxY + 12
        лента.setFrameSize(.init(width: ширина, height: max(высота, высотаКадра + запас)))
        прокруткаХолста.сместить(-лента.frame.minY)
        результатХолста.frame = NSRect(x: 0, y: 0, width: ширина, height: высотаКадра)
        полоса.показатьКаретку()
    }

    private static func проверитьВходАгента(_ запись: ЗаписьРезультата, журнал: ЖурналВводаFUMOS,
                                             предыдущийФормат: String, рисунок: inout Int) throws {
        let предложение = запись.пакет.предложение
        let запрос = предложение.запрос
        _ = try прочитатьСцену(запись, журнал)
        let редакция = запись.редакция
        guard запрос >= 0 else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
        if let вызов = запись.квитанцияМодели,
           запрос == 0 || (вызов.профиль != nil && !вызов.рисунки) ||
           (предложение.ресурс.формат != "text/plain" &&
            !(вызов.рисунки && предложение.ресурс.формат == "image/png")) {
            throw ПотокВводаFUMOS.Отказ.неверныйОтвет
        }
        if запрос > 0 {
            let снимокЗапроса = try журнал.снимок(запрос)
            let до = запрос > 1 ? try журнал.снимок(запрос - 1) : Self.пустойСнимок
            let текстЗапроса = try Self.прочитатьСнимок(снимокЗапроса).текст
            if let квитанция = запись.квитанцияМодели {
                if квитанция.хранитВход {
                    let байты = try журнал.ресурсХолста(адрес: квитанция.sha256Входа, предел: ModelStepJSON.maximumEnvelopeBytes)
                    let задание = try ModelStepJSON.decodeRequest(байты)
                    let сообщения = задание.messages.filter { $0.role == .user }
                    guard задание.invocationID == квитанция.идентификатор,
                          задание.provider == квитанция.провайдер,
                          сообщения.count == 1,
                          сообщения[0].content.utf8.elementsEqual(текстЗапроса.utf8)
                    else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
                    if квитанция.профиль == 5 {
                        guard let адрес = квитанция.sha256ГрафаКонтекста else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
                        let граф = try журнал.графХолста(отпечаток: адрес)
                        guard ЖурналВводаFUMOS.отпечаток(граф) == адрес else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
                        func прочитатьГраф(_ адрес: String) throws -> Data {
                            let байты = try журнал.графХолста(отпечаток: адрес)
                            guard ЖурналВводаFUMOS.отпечаток(байты) == адрес else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
                            return байты
                        }
                        let выбор = try квитанция.sha256ВыбораРисунка.map(прочитатьГраф)
                        var состояние = try состояниеАгента(запрос, редакция - 1, предыдущийФормат, рисунок, журнал, каретка: Self.позиция(снимокЗапроса), выбор: выбор)
                        if let номер = квитанция.записьВнимания {
                            guard номер >= запрос, номер <= журнал.количествоЗаписей else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
                            let кадр = номер == запрос ? снимокЗапроса : try журнал.снимок(номер)
                            if номер != запрос {
                                guard try журнал.редакцияТекста(кадр, запись: номер) == запрос
                                else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
                            }
                            состояние.внимание = .init(запись: номер, кареткаUTF8: Self.позиция(кадр))
                        }
                        try Self.привязать(квитанция.контур, к: &состояние, граф: квитанция.sha256Привязки.map(прочитатьГраф))
                        let сообщения = try Self.сообщенияАгента(состояние, текстЗапроса, граф, try квитанция.sha256Навигации.map { адрес in
                                let данные = try журнал.графХолста(отпечаток: адрес)
                                guard ЖурналВводаFUMOS.отпечаток(данные) == адрес else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
                                return данные
                            }, путь: квитанция.путьЧтения, предыдущий: квитанция.предыдущийПуть)
                        let повтор = try Self.запросКМодели(сообщения, идентификатор: квитанция.идентификатор,
                                                          провайдер: квитанция.провайдер)
                        guard try ModelStepJSON.encodeRequest(повтор) == байты else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
                    } else if квитанция.профиль == 3 || квитанция.профиль == 4 {
                        let контекст: String
                        if квитанция.профиль == 4 {
                            guard let адрес = квитанция.sha256ГрафаКонтекста
                            else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
                            let граф = try журнал.графХолста(отпечаток: адрес)
                            guard ЖурналВводаFUMOS.отпечаток(граф) == адрес
                            else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
                            контекст = try Self.контекстАгента(СостояниеДляАгента(редакцияЗапроса: запрос,
                                редакцияХолста: редакция - 1, форматХолста: предыдущийФормат), граф: граф)
                        } else {
                            контекст = try КонтекстМодели(редакцияЗапроса: запрос,
                                                           редакцияХолста: редакция - 1).сообщение()
                        }
                        guard задание.messages.count == 3,
                              задание.messages[1].role == .system,
                              задание.messages[1].content.utf8.elementsEqual(контекст.utf8)
                        else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
                    }
                } else {
                    let задание = try Self.запросКМодели(текстЗапроса, идентификатор: квитанция.идентификатор,
                                                        провайдер: квитанция.провайдер, рисунки: квитанция.рисунки)
                    guard try Self.отпечатокМодельногоВхода(задание) == квитанция.sha256Входа
                    else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
                }
            }
            guard Data(текстЗапроса.utf8)
                != Data(try Self.прочитатьСнимок(до).текст.utf8)
            else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
        }
        if предложение.ресурс.формат == "image/png" { рисунок = редакция }
    }

    static func скопироватьИсторию(из источник: URL, в назначение: URL) throws {
        let журнал = try ЖурналВводаFUMOS(каталог: источник)
        try журнал.скопировать(в: назначение) { копия in
            var графы: Set<String> = []
            var ресурсы: Set<String> = []
            var предыдущийФормат = "пусто"
            var рисунок = 0
            for индекс in 0..<(try журнал.редакцииХолста()) {
                let редакция = индекс + 1
                let байты = try журнал.результатХолста(редакция)
                let запись = try JSONDecoder().decode(ЗаписьРезультата.self, from: байты)
                guard запись.редакция == редакция else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
                try Self.проверитьВходАгента(запись, журнал: журнал, предыдущийФормат: предыдущийФормат, рисунок: &рисунок)
                предыдущийФормат = запись.пакет.предложение.ресурс.формат
                if графы.insert(запись.sha256Графа).inserted {
                    let граф = try журнал.графХолста(отпечаток: запись.sha256Графа)
                    guard ЖурналВводаFUMOS.отпечаток(граф) == запись.sha256Графа else {
                        throw ПотокВводаFUMOS.Отказ.неверныйОтвет
                    }
                    try копия.сохранитьГрафХолста(граф, отпечаток: запись.sha256Графа)
                }
                for адрес in [запись.квитанцияМодели?.sha256ГрафаКонтекста, запись.квитанцияМодели?.sha256Навигации, запись.квитанцияМодели?.sha256ВыбораРисунка, запись.квитанцияМодели?.sha256Привязки]
                    .compactMap({ $0 }) where графы.insert(адрес).inserted {
                    let граф = try журнал.графХолста(отпечаток: адрес)
                    guard ЖурналВводаFUMOS.отпечаток(граф) == адрес else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
                    try копия.сохранитьГрафХолста(граф, отпечаток: адрес)
                }
                if let модель = запись.квитанцияМодели, модель.хранитВход,
                   ресурсы.insert(модель.sha256Входа).inserted {
                    try журнал.скопироватьРесурс(адрес: модель.sha256Входа, в: копия, предел: ModelStepJSON.maximumEnvelopeBytes)
                }
                if let адрес = запись.квитанцияМодели?.адресСцены, ресурсы.insert(адрес).inserted {
                    try журнал.скопироватьРесурс(адрес: адрес, в: копия, предел: ЖурналВводаFUMOS.пределСцены)
                }
                if запись.пакет.текст == nil, запись.пакет.байты == nil {
                    let адрес = запись.пакет.предложение.ресурс.адрес
                    if ресурсы.insert(адрес).inserted {
                        try журнал.скопироватьРесурс(адрес: адрес, в: копия)
                    }
                }
                if let показ = try сверитьПоказ(запись, журнал) {
                    try копия.сохранитьПоказ(показ, редакция: редакция)
                }
                try копия.сохранитьРезультатХолста(байты, редакция: редакция)
            }
        }
    }

    private func сохранитьУстановку(_ кадр: КадрРезультата, _ запись: ЗаписьРезультата,
                                    _ байты: Data, _ журнал: ЖурналВводаFUMOS, повтор: String? = nil) throws {
        guard результатХолста.image === кадр.изображение else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
        let строка: [Any] = [редакцияРисунка, запросХолста, ЖурналВводаFUMOS.адресРесурса(байты),
                             запись.квитанцияМодели?.адресСцены ?? ""]
        let данные: Any
        if let повтор { данные = ["повтор": повтор, "показ": строка] as [String: Any] }
        else { данные = строка }
        try журнал.сохранитьПоказ(JSONSerialization.data(withJSONObject: данные), редакция: редакцияРисунка)
    }

    private func удержатьПоказ() {
        неполныйПоказ = true
        задачаМодели?.cancel()
        модельХолста = nil
        изменениеFUMA = nil
        показатьСостояниеCodex(nil)
    }

    func восстановитьХолст(повтор: String? = nil) async throws {
        guard let журнал else {
            if повтор != nil { throw ПотокВводаFUMOS.Отказ.неверныйЗапрос }
            return
        }
        let число = try журнал.редакцииХолста()
        guard число > 0 else {
            if повтор != nil { throw ПотокВводаFUMOS.Отказ.неверныйЗапрос }
            return
        }
        var последнее: (формат: String, байты: Data)?
        var предыдущийЗапрос = 0
        var рисунок = 0
        var граф: (отпечаток: String, определение: ОпределениеОператора)?
        for редакция in 1...число {
            let исходник = try журнал.результатХолста(редакция)
            let запись = try JSONDecoder().decode(ЗаписьРезультата.self, from: исходник)
            let предложение = запись.пакет.предложение
            let запрос = предложение.запрос
            guard запись.редакция == редакция,
                  запрос >= предыдущийЗапрос, запрос <= редакцияЗапроса,
                  let байты = try содержимоеРезультата(запись.пакет)
            else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
            let прежнийРисунок = рисунок
            try Self.проверитьВходАгента(запись, журнал: журнал, предыдущийФормат: последнее?.формат ?? "пусто", рисунок: &рисунок)
            if граф?.отпечаток != запись.sha256Графа {
                let байты = try журнал.графХолста(отпечаток: запись.sha256Графа)
                guard ЖурналВводаFUMOS.отпечаток(байты) == запись.sha256Графа
                else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
                граф = (запись.sha256Графа, try Self.разобратьГрафХолста(байты))
            }
            guard let граф,
                  try Self.принять(предложение, редакция: редакция - 1, запрос: запрос,
                    граф: граф.определение).редакция == редакция
            else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
            if let обязателен = запись.требуетсяПоказ {
                let признаки = [обязателен, предложение.ресурс.формат == "image/png",
                                try журнал.показ(редакция) != nil, редакция == число]
                let граница = try Self.решениеПоказа("граница-показа", JSONEncoder().encode(признаки))
                switch граница {
                case "префикс":
                    if let повтор {
                        let ключ = ЖурналВводаFUMOS.отпечаток(исходник)
                        let вход = try JSONEncoder().encode([граница, повтор, ключ])
                        guard try Self.решениеПоказа("повтор-показа", вход) == "предъявить"
                        else { throw ПотокВводаFUMOS.Отказ.неверныйЗапрос }
                        let кадр = try await кадрРезультатаMetal(формат: предложение.ресурс.формат, байты: байты)
                        guard try журнал.редакцииХолста() == число,
                              try журнал.результатХолста(редакция) == исходник,
                              try журнал.показ(редакция) == nil
                        else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
                        предъявитьРезультат(кадр, редакция: редакция, формат: предложение.ресурс.формат)
                        запросХолста = запрос
                        try сохранитьУстановку(кадр, запись, байты, журнал, повтор: ключ)
                        _ = try Self.сверитьПоказ(запись, журнал)
                        return
                    }
                    рисунок = прежнийРисунок
                    удержатьПоказ()
                case "сверить": break
                default: throw ПотокВводаFUMOS.Отказ.неверныйОтвет
                }
                if неполныйПоказ { break }
            }
            _ = try Self.сверитьПоказ(запись, журнал)
            предыдущийЗапрос = запрос
            последнее = (предложение.ресурс.формат, байты)
        }
        guard повтор == nil else { throw ПотокВводаFUMOS.Отказ.неверныйЗапрос }
        guard let последнее else { return }
        let кадр = try await кадрРезультатаMetal(формат: последнее.формат, байты: последнее.байты)
        предъявитьРезультат(кадр, редакция: неполныйПоказ ? число - 1 : число, формат: последнее.формат)
        редакцияРисунка = рисунок
        запросХолста = предыдущийЗапрос
    }

    private static func байтыГрафаХолста() throws -> Data {
        guard let ресурс = Bundle.main.resourceURL?.appending(path: "fuma/packages/переход-сцены/результат-холста.json")
        else { throw ПотокВводаFUMOS.Отказ.недоступен }
        return try Data(contentsOf: ресурс)
    }

    private func принятьПакетХолста(_ пакет: ПакетРезультата,
                                    квитанцияМодели: КвитанцияМодели? = nil) async throws -> КвитанцияРезультата {
        guard !неполныйПоказ else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
        let байтыГрафа = try Self.байтыГрафаХолста()
        let sha256Графа = ЖурналВводаFUMOS.отпечаток(байтыГрафа)
        let граф = try Self.разобратьГрафХолста(байтыГрафа)
        let кодировщик = JSONEncoder()
        let ответ: КвитанцияРезультата
        let переход = try Self.принять(пакет.предложение, редакция: редакцияХолста,
            запрос: редакцияЗапроса, граф: граф)
        if let редакция = переход.редакция {
            let ресурс = пакет.предложение.ресурс
            if !["text/plain", "image/png", "video/mp4", "audio/flac", "model/obj"].contains(ресурс.формат) {
                ответ = КвитанцияРезультата(отказ: "формат-не-предъявляется")
            } else if let байты = try? содержимоеРезультата(пакет) {
                if let кадр = try? await кадрРезультатаMetal(формат: ресурс.формат, байты: байты) {
                    guard !неполныйПоказ else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
                    let повтор = try Self.принять(пакет.предложение, редакция: редакцияХолста,
                        запрос: редакцияЗапроса, граф: граф)
                    if повтор.редакция == редакция {
                        try Task.checkCancellation()
                        try журнал?.сохранитьГрафХолста(байтыГрафа, отпечаток: sha256Графа)
                        let запись = ЗаписьРезультата(требуетсяПоказ: ресурс.формат == "image/png" ? true : nil,
                                                     квитанцияМодели: квитанцияМодели,
                                                     редакция: редакция, sha256Графа: sha256Графа, пакет: пакет)
                        try журнал?.сохранитьРезультатХолста(кодировщик.encode(запись), редакция: редакция)
                        предъявитьРезультат(кадр, редакция: редакция, формат: ресурс.формат)
                        запросХолста = пакет.предложение.запрос
                        if let журнал, ресурс.формат == "image/png" {
                            do {
                                try сохранитьУстановку(кадр, запись, байты, журнал)
                            } catch {
                                удержатьПоказ()
                                throw error
                            }
                        }
                    }
                    ответ = повтор
                } else {
                    ответ = КвитанцияРезультата(отказ: "отказ-кадра-metal")
                }
            } else {
                ответ = КвитанцияРезультата(отказ: "расхождение-адреса-ресурса")
            }
        } else {
            ответ = переход
        }
        return ответ
    }

    func подключитьМодель(_ модель: CodexCLIContinuation) throws {
        модельХолста = модель
        обновитьМодель(try Self.прочитатьСнимок(снимок).текст)
    }

    private func показатьСостояниеCodex(_ текст: String?, можноПовторить: Bool = false) {
        if отложеннаяЗапись != nil {
            состояниеCodex.stringValue = "Ввод не сохранён. Проверьте место на диске."
            состояниеCodex.isHidden = false
            повторCodex.title = "Повторить запись"
            повторCodex.isHidden = false
            return
        }
        if неполныйПоказ {
            состояниеCodex.stringValue = "Показ последнего рисунка не подтверждён. Только чтение."
            состояниеCodex.isHidden = false
            повторCodex.isHidden = true
            return
        }
        повторCodex.title = "Повторить запрос"
        состояниеCodex.stringValue = текст ?? ""
        состояниеCodex.isHidden = текст == nil
        повторCodex.isHidden = !можноПовторить
    }

    @objc private func повторитьЗапросCodex() {
        if отложеннаяЗапись != nil { начатьОбработку(); return }
        guard !повторCodex.isHidden, обработка == nil, задачаИзменения == nil,
              let текст = try? Self.прочитатьСнимок(снимок).текст else { return }
        обновитьМодель(текст, повтор: true)
    }

    private static let инструкцияРисунка = ИнструкцияХолста.рисунок

    private static func путиАгента(_ строка: String) throws -> [[[Int]]] {
        let отказ = ПотокВводаFUMOS.Отказ.неверныйОтвет
        guard строка.utf8.count <= 4096, строка.hasPrefix("FUMA1 ") else { throw отказ }
        let пути = try JSONDecoder().decode([[[Int]]].self, from: Data(строка.dropFirst(6).utf8))
        guard (1...64).contains(пути.count), пути.reduce(0, { $0 + $1.count }) <= 256 else { throw отказ }
        return try пути.map { исходный in
            var путь = исходный
            for j in путь.indices {
                for (i, число) in путь[j].dropFirst().enumerated() {
                    guard (0...(i.isMultiple(of: 2) ? 720 : 480)).contains(число) else { throw отказ }
                    // FUMA1 отсчитывает Y от верха, сцена растеризатора Metal — от низа.
                    if !i.isMultiple(of: 2) { путь[j][i + 1] = 480 - число }
                }
            }
            return путь
        }
    }

    private static func геометрияАгента(_ строка: String) throws -> РастрMetal.Сцена {
        var сцена = РастрMetal.Сцена()
        for путь in try путиАгента(строка) {
            try сцена.добавить(путь, масштаб: 2, x: 0, y: 0)
        }
        return сцена
    }

    private static func растрАгента() throws -> РастрMetal {
        let отказ = ПотокВводаFUMOS.Отказ.неверныйОтвет
        guard let ресурс = Bundle.main.url(forResource: "определение", withExtension: "json",
                  subdirectory: "fuma/packages/растр-metal") else { throw отказ }
        let программа = try ОпределениеОператора.разобрать(Data(contentsOf: ресурс))
        return try РастрMetal(программа: программа, сетка: 4)
    }

    private static func рисунокАгента(_ строка: String) throws -> Data {
        let отказ = ПотокВводаFUMOS.Отказ.неверныйОтвет
        let сцена = try геометрияАгента(строка)
        let растр = try растрАгента()
        let маска = try растр.маска(сцена, ширина: 720, высота: 480)
        guard маска.contains(where: { $0 > 0 }) else { throw отказ }
        let кадр = try РастрMetal.изображениеМаски(маска, ширина: 720, высота: 480)
        guard let png = NSBitmapImageRep(cgImage: кадр).representation(using: .png, properties: [:]) else { throw отказ }
        return png
    }

    private struct ЧтениеАгента: Codable {
        let путь: [String]
        let наблюдение: String
    }

    private enum ОтказЧтения: String, Error {
        case предел = "предел-чтений"
        case тип = "тип-связи"
        case повтор = "повтор-пути"
        case формат = "формат-пути"
        case размер = "размер-пути"
    }

    private static func путьАгента(_ строка: String) throws -> [String]? {
        let префикс = "FUMAREAD "
        guard строка.hasPrefix(префикс) else { return nil }
        do { return try JSONDecoder().decode([String].self, from: Data(строка.dropFirst(префикс.count).utf8)) }
        catch { throw ОтказЧтения.формат }
    }

    private static func сообщенияАгента(_ состояние: СостояниеДляАгента, _ текст: String,
                                        _ граф: Data, _ навигация: Data?, путь: [String]? = nil, предыдущий: [String]? = nil) throws -> [[String: String]] {
        var вход = состояние
        вход.текст = текст
        вход.инструкция = инструкцияРисунка
        вход.байты = текст.utf8.count
        if let навигация {
            let описание = try контекстАгента(вход, граф: граф)
            guard let объект = try JSONSerialization.jsonObject(with: Data(описание.utf8)) as? [String: Any],
                  let снимок = объект["снимок"] as? [String: Any] else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
            func шаг(_ позиция: String, _ операция: String, _ имя: String = "") throws -> String {
                let пакет: [String: Any] = [
                    "снимок": снимок, "позиция": позиция, "запрос": ["операция": операция, "имя": имя],
                    "допуск": ["читатель": "агент", "область": "текущий-документ", "ревизия": состояние.редакцияЗапроса] as [String: Any]
                ]
                return try контекстАгента(JSONSerialization.data(withJSONObject: пакет), граф: навигация, имя: "навигация-состояния")
            }
            вход.навигация = try JSONDecoder().decode(КорниАгента.self, from: Data(шаг("", "связи").utf8))
            func прочитать(_ путь: [String]) throws -> String {
                guard (1...8).contains(путь.count), путь.allSatisfy({ (1...128).contains($0.utf8.count) })
                else { throw ОтказЧтения.размер }
                var позиция = ""
                for имя in путь {
                    let ответ = try шаг(позиция, "перейти", имя)
                    guard let объект = try JSONSerialization.jsonObject(with: Data(ответ.utf8)) as? [String: Any],
                          let адрес = объект["позиция"] as? String else {
                        return ответ
                    }
                    позиция = адрес
                }
                return try шаг(позиция, "читать")
            }
            if let предыдущий {
                guard let путь, путь != предыдущий else { throw ОтказЧтения.повтор }
                вход.предыдущееЧтение = try ЧтениеАгента(путь: предыдущий, наблюдение: прочитать(предыдущий))
            }
            вход.путьЧтения = путь
            вход.наблюдение = try путь.map(прочитать)
        } else if путь != nil || предыдущий != nil {
            throw ПотокВводаFUMOS.Отказ.неверныйОтвет
        }
        let json = try контекстАгента(вход, граф: граф)
        let отказ = ПотокВводаFUMOS.Отказ.неверныйОтвет
        guard let пакет = try JSONSerialization.jsonObject(with: Data(json.utf8)) as? [String: Any],
              let сообщения = пакет["messages"] as? [[String: Any]] else { throw отказ }
        return try сообщения.map { сообщение in
            guard let роль = сообщение["role"] as? String, let значение = сообщение["content"] else { throw отказ }
            let содержание: String
            if let строка = значение as? String { содержание = строка }
            else {
                guard JSONSerialization.isValidJSONObject(значение) else { throw отказ }
                содержание = String(decoding: try JSONSerialization.data(withJSONObject: значение,
                    options: [.sortedKeys, .withoutEscapingSlashes]), as: UTF8.self)
            }
            return ["role": роль, "content": содержание]
        }
    }

    // Воспроизведение прежних квитанций без сохранённого входа.
    private static func запросКМодели(_ текст: String, идентификатор: String,
                                     провайдер: ModelProviderIdentity, рисунки: Bool) throws -> ModelStepRequest {
        var сообщения = [["role": "user", "content": текст]]
        if рисунки { сообщения.insert(["role": "system", "content": инструкцияРисунка], at: 0) }
        return try запросКМодели(сообщения, идентификатор: идентификатор, провайдер: провайдер)
    }

    private static func запросКМодели(_ сообщения: [[String: String]], идентификатор: String,
                                     провайдер: ModelProviderIdentity) throws -> ModelStepRequest {
        let вход: [String: Any] = [
            "schema_version": 1, "invocation_id": идентификатор,
            "provider": ["kind": провайдер.kind, "id": провайдер.id,
                         "model": провайдер.model, "runtime": провайдер.runtime],
            "messages": сообщения,
            "response_format": "text",
            "limits": ["max_output_bytes": 4096, "timeout_milliseconds": 60_000],
            "capabilities": ["tools": false, "files": false, "network": false],
        ]
        return try ModelStepJSON.decodeRequest(JSONSerialization.data(withJSONObject: вход))
    }

    private static func отпечатокМодельногоВхода(_ задание: ModelStepRequest) throws -> String {
        "sha256:" + ЖурналВводаFUMOS.отпечаток(try ModelStepJSON.encodeRequest(задание))
    }

    private func сохранитьВходМодели(_ запрос: ModelStepRequest, граф: Data, навигация: Data, путь: [String]?, предыдущий: [String]? = nil, внимание: ВниманиеАгента?, выбор: Data, привязка: Data? = nil) throws -> КвитанцияМодели {
        let байты = try ModelStepJSON.encodeRequest(запрос)
        let адрес = try журнал?.сохранитьВходМодели(байты)
        let адресНавигации = ЖурналВводаFUMOS.отпечаток(навигация)
        try журнал?.сохранитьГрафХолста(навигация, отпечаток: адресНавигации)
        let отпечатокГрафа = ЖурналВводаFUMOS.отпечаток(граф)
        try журнал?.сохранитьГрафХолста(граф, отпечаток: отпечатокГрафа)
        let адресВыбора = ЖурналВводаFUMOS.отпечаток(выбор)
        try журнал?.сохранитьГрафХолста(выбор, отпечаток: адресВыбора)
        let адресПривязки = try привязка.map { данные in
            let ключ = ЖурналВводаFUMOS.отпечаток(данные)
            try журнал?.сохранитьГрафХолста(данные, отпечаток: ключ)
            return ключ
        }
        return .init(идентификатор: запрос.invocationID, sha256Входа: адрес ?? ЖурналВводаFUMOS.адресРесурса(байты),
            профиль: адрес == nil ? 1 : 5, sha256ГрафаКонтекста: адрес == nil ? nil : отпечатокГрафа,
            sha256Навигации: адрес == nil ? nil : адресНавигации, sha256ВыбораРисунка: адрес == nil ? nil : адресВыбора, sha256Привязки: адресПривязки, контур: внимание?.контур, путьЧтения: путь, предыдущийПуть: предыдущий, записьВнимания: внимание?.запись, провайдер: запрос.provider)
    }

    private func обновитьМодель(_ текст: String, повтор: Bool = false) {
        guard !неполныйПоказ else { return }
        задачаМодели?.cancel()
        показатьСостояниеCodex(nil)
        guard задачаИзменения == nil, let модельХолста, повтор || редакцияЗапроса != запросХолста,
              !текст.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
        let запрос = редакцияЗапроса
        let каретка = кареткаЗапроса
        let основание = редакцияХолста
        let указание = выбранныйКонтур
        задачаМодели = Task { [weak self] in
            do {
                try await Task.sleep(for: .milliseconds(750))
                guard self?.редакцияЗапроса == запрос, self?.редакцияХолста == основание,
                      let формат = self?.форматХолста else { return }
                self?.показатьСостояниеCodex("Codex готовит ответ…")
                let граф = try Self.графКонтекста()
                let навигация = try Self.графКонтекста("источники-состояния/навигация")
                let выбор = try Self.графПоказа("выбор-рисунка")
                var состояние = try Self.состояниеАгента(запрос, основание, формат, self?.редакцияРисунка ?? 0, self?.журнал, каретка: каретка, выбор: выбор)
                состояние.внимание = self?.вниманиеАгента
                let привязка = try указание.map { _ in try Self.графПоказа("привязка-контура") }
                try Self.привязать(указание, к: &состояние, граф: привязка)
                @MainActor func новоеЗадание(_ путь: [String]? = nil, _ предыдущий: [String]? = nil) throws -> ModelStepRequest {
                    let сообщения = try Self.сообщенияАгента(состояние, текст, граф, навигация, путь: путь, предыдущий: предыдущий)
                    return try Self.запросКМодели(сообщения, идентификатор: UUID().uuidString.lowercased(),
                                          провайдер: модельХолста.provider)
                }
                var задание = try новоеЗадание()
                var ответ: ModelStepResponse
                do {
                    ответ = try await модельХолста.complete(задание)
                } catch let ошибка as ModelStepContractError where ошибка.code == ModelOnlyFailureCode.providerTimedOut.rawValue {
                    try Task.checkCancellation()
                    guard let self, запрос == редакцияЗапроса else { return }
                    guard основание == редакцияХолста else {
                        показатьСостояниеCodex(nil)
                        return
                    }
                    показатьСостояниеCodex("Codex не ответил вовремя. Повтор запроса…")
                    задание = try новоеЗадание()
                    ответ = try await модельХолста.complete(задание)
                }
                try Task.checkCancellation()
                guard let self, запрос == редакцияЗапроса else { return }
                guard основание == редакцияХолста else {
                    показатьСостояниеCodex(nil)
                    return
                }
                guard try ответ.inputSHA256 == Self.отпечатокМодельногоВхода(задание),
                      ответ.invocationID == задание.invocationID, ответ.provider == задание.provider
                else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
                var путь: [String]?
                var предыдущий: [String]?
                var переходЧтения: ВоспроизводимыйГраф.Связь?
                while let выбор = try Self.путьАгента(ответ.output.content) {
                    if переходЧтения == nil {
                        let источник = try ВоспроизводимыйГраф(Self.графКонтекста("обратная-связь/состояние-чтений"))
                        let цель = try ВоспроизводимыйГраф(Self.графКонтекста("обратная-связь/продолжить-чтение"))
                        do {
                            переходЧтения = try источник.связать(с: цель, поля: ["прочитано": "прочитано"])
                        } catch let ошибка as ОшибкаИсполнения where ошибка.код == "тип-связи" {
                            throw ОтказЧтения.тип
                        }
                    }
                    guard let переходЧтения else { throw ОтказЧтения.тип }
                    let признаки = ["последнее": путь != nil, "предыдущее": предыдущий != nil]
                    let вход = String(decoding: try JSONEncoder().encode(признаки), as: UTF8.self)
                    let допуск = try переходЧтения.продолжить(переходЧтения.источник.записьВПамяти(вход))
                    guard try переходЧтения.приёмник.исполнить(допуск) == "true" else { throw ОтказЧтения.предел }
                    предыдущий = путь
                    путь = выбор
                    задание = try новоеЗадание(выбор, предыдущий)
                    ответ = try await модельХолста.complete(задание)
                    try Task.checkCancellation()
                    guard запрос == редакцияЗапроса, основание == редакцияХолста else { return }
                    guard try ответ.inputSHA256 == Self.отпечатокМодельногоВхода(задание),
                          ответ.invocationID == задание.invocationID, ответ.provider == задание.provider
                    else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
                }
                let вызов = try сохранитьВходМодели(задание, граф: граф, навигация: навигация, путь: путь, предыдущий: предыдущий, внимание: состояние.внимание, выбор: выбор, привязка: привязка)
                let квитанция = try await предъявитьТекстАгента(ответ.output.content, основание: основание,
                                                               запрос: запрос, квитанцияМодели: вызов)
                if запрос == редакцияЗапроса {
                    показатьСостояниеCodex(квитанция.отказ.map { "Ответ Codex не показан (\($0))" }, можноПовторить: квитанция.отказ != nil)
                }
            } catch {
                guard !Task.isCancelled, let self, запрос == редакцияЗапроса else { return }
                let код = (error as? ModelStepContractError)?.code ?? (error as? ОтказЧтения)?.rawValue ?? "локальный-отказ"
                показатьСостояниеCodex("Ответ Codex не получен (\(код))", можноПовторить: true)
            }
        }
    }

    private func предъявитьТекстАгента(_ текст: String, основание: Int, запрос: Int,
                                       квитанцияМодели: КвитанцияМодели? = nil) async throws -> КвитанцияРезультата {
        let ответ = текст.trimmingCharacters(in: .whitespacesAndNewlines)
        if квитанцияМодели?.рисунки == true, ответ.hasPrefix("FUMA1 ") {
            let png = try Self.рисунокАгента(ответ)
            let ресурс = РесурсРезультата(адрес: ЖурналВводаFUMOS.адресРесурса(png), формат: "image/png")
            let предложение = ПредложениеРезультата(основание: основание, запрос: запрос, ресурс: ресурс)
            var квитанция = квитанцияМодели
            if let журнал {
                let сцена = СценаАгента(команды: ответ, png: ресурс.адрес, запрос: запрос, ширина: 720, высота: 480, осьY: "вниз")
                let кодер = JSONEncoder()
                кодер.outputFormatting = [.sortedKeys, .withoutEscapingSlashes]
                квитанция?.адресСцены = try журнал.сохранитьСцену(кодер.encode(сцена))
            }
            return try await принятьПакетХолста(ПакетРезультата(предложение: предложение, текст: nil, байты: png),
                                               квитанцияМодели: квитанция)
        }
        let ресурс = РесурсРезультата(адрес: "sha256:" + ЖурналВводаFUMOS.отпечаток(Data(текст.utf8)),
                                     формат: "text/plain")
        let предложение = ПредложениеРезультата(основание: основание, запрос: запрос, ресурс: ресурс)
        return try await принятьПакетХолста(ПакетРезультата(предложение: предложение, текст: текст, байты: nil),
                                             квитанцияМодели: квитанцияМодели)
    }

    func подключитьИзменениеFUMA(_ исполнитель: ИзменениеFUMA) {
        изменениеFUMA = исполнитель
    }

    func добавитьМенюИзменения(_ приложение: NSApplication) {
        guard изменениеFUMA != nil || модельХолста != nil else { return }
        let меню = приложение.mainMenu ?? NSMenu()
        if меню.items.isEmpty {
            let приложениеПункт = NSMenuItem()
            let системное = NSMenu()
            системное.addItem(withTitle: "Завершить FUMA", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
            приложениеПункт.submenu = системное
            меню.addItem(приложениеПункт)
        }
        let пункт = NSMenuItem()
        let работа = NSMenu(title: "Агент")
        if #available(macOS 26, *) { ОкноРепетиции.добавить(в: работа, русский: true) }
        if модельХолста != nil {
            работа.addItem(withTitle: "Обновить холст", action: #selector(обновитьХолст), keyEquivalent: "").target = self
        }
        if изменениеFUMA != nil {
            работа.addItem(withTitle: "Изменить FUMA", action: #selector(начатьИзменениеFUMA), keyEquivalent: "").target = self
        }
        пункт.submenu = работа
        меню.addItem(пункт)
        приложение.mainMenu = меню
    }

    @objc private func обновитьХолст() {
        guard обработка == nil, задачаИзменения == nil,
              let текст = try? Self.прочитатьСнимок(снимок).текст else { return }
        обновитьМодель(текст, повтор: true)
    }

    @objc private func начатьИзменениеFUMA() {
        guard задачаИзменения == nil, let изменениеFUMA,
              let текст = try? Self.прочитатьСнимок(снимок).текст,
              !текст.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
              let window else { return }
        let подтверждение = NSAlert()
        подтверждение.messageText = "Изменить FUMA в отдельной ветке?"
        подтверждение.informativeText = изменениеFUMA.дерево.path
        подтверждение.addButton(withTitle: "Начать")
        подтверждение.addButton(withTitle: "Отмена")
        let версия = редакцияЗапроса
        подтверждение.beginSheetModal(for: window) { [weak self] ответ in
            guard ответ == .alertFirstButtonReturn, let self, версия == редакцияЗапроса else { return }
            запуститьИзменениеFUMA(текст)
        }
    }

    private func запуститьИзменениеFUMA(_ текст: String) {
        guard задачаИзменения == nil, let изменениеFUMA else { return }
        задачаМодели?.cancel()
        показатьСостояниеCodex(nil)
        let запрос = редакцияЗапроса
        let основание = редакцияХолста
        window?.subtitle = "Агент работает в отдельной ветке"
        задачаИзменения = Task {
            defer { задачаИзменения = nil }
            do {
                let результат = try await изменениеFUMA.выполнить(текст)
                guard запрос == редакцияЗапроса, основание == редакцияХолста else {
                    window?.subtitle = "Правки агента доступны в рабочей ветке"
                    return
                }
                let итог = try await предъявитьТекстАгента(результат, основание: основание, запрос: запрос)
                window?.subtitle = итог.отказ ?? "Правки агента доступны в рабочей ветке"
            } catch {
                window?.subtitle = "Изменение FUMA: \(error)"
            }
        }
    }

    func проверитьИзменениеFUMA(восстановление: Bool) async throws {
        let части = ["In FUMA.txt replace the line ", "OLD with NEW. Change nothing ", "else. Verify the file."]
        if !восстановление {
            guard изменениеFUMA != nil else { throw ПотокВводаFUMOS.Отказ.недоступен }
            for часть in части { полоса.вставить(часть) }
            await обработка?.value
            let текст = try Self.прочитатьСнимок(снимок).текст
            guard текст == части.joined() else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
            запуститьИзменениеFUMA(текст)
            await задачаИзменения?.value
        }
        guard редакцияХолста == 1, текстРезультатаХолста?.contains("FUMA.txt") == true,
              результатХолста.image != nil, полоса.string == части.joined(), задачаИзменения == nil else {
            FileHandle.standardError.write(Data(((window?.subtitle ?? "") + "\n").utf8))
            throw ПотокВводаFUMOS.Отказ.неверныйОтвет
        }
    }

    func обслужитьРезультатыХолста() async throws {
        let декодировщик = JSONDecoder()
        let кодировщик = JSONEncoder()
        var строка = Data()
        for try await байт in FileHandle.standardInput.bytes {
            if байт != 10 {
                guard строка.count < 8192 else { throw ПотокВводаFUMOS.Отказ.неверныйЗапрос }
                строка.append(байт)
                continue
            }
            guard !строка.isEmpty else { continue }
            let ответ: КвитанцияРезультата
            do {
                let пакет = try декодировщик.decode(ПакетРезультата.self, from: строка)
                ответ = try await принятьПакетХолста(пакет)
            } catch {
                ответ = КвитанцияРезультата(отказ: неполныйПоказ ? "показ-не-подтверждён" : "неверный-пакет")
            }
            строка.removeAll(keepingCapacity: true)
            let квитанция = try кодировщик.encode(ответ) + Data([10])
            try await Task.detached {
                try FileHandle.standardOutput.write(contentsOf: квитанция)
            }.value
        }
        guard строка.isEmpty else { throw ПотокВводаFUMOS.Отказ.неверныйЗапрос }
    }

    private func содержимоеРезультата(_ пакет: ПакетРезультата) throws -> Data? {
        let адрес = пакет.предложение.ресурс.адрес
        if let данные = пакет.содержимое {
            return ЖурналВводаFUMOS.адресРесурса(данные) == адрес ? данные : nil
        }
        guard пакет.текст == nil, пакет.байты == nil else { return nil }
        return try журнал?.ресурсХолста(адрес: адрес)
    }

    private func подготовитьМедиа(_ байты: Data, видео: Bool) async throws -> КадрРезультата {
        let вернаяСигнатура = видео ? байты.count >= 12 && байты[4..<8].elementsEqual("ftyp".utf8)
            : байты.starts(with: "fLaC".utf8)
        guard вернаяСигнатура else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
        let каталог = FileManager.default.temporaryDirectory.appending(path: "fumos-media-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: каталог, withIntermediateDirectories: false,
            attributes: [.posixPermissions: 0o700])
        do {
            let файл = каталог.appending(path: видео ? "ресурс.mp4" : "ресурс.flac")
            try байты.write(to: файл, options: .withoutOverwriting)
            let ресурс = AVURLAsset(url: файл, options: [
                AVURLAssetReferenceRestrictionsKey: AVAssetReferenceRestrictions.forbidAll.rawValue,
            ])
            if !видео {
                guard try await !ресурс.loadTracks(withMediaType: .audio).isEmpty
                else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
                let длительность = try await ресурс.load(.duration)
                guard длительность.isNumeric, длительность.seconds > 0 else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
                let подпись = "FLAC\n" + String(format: "%.2f с", длительность.seconds)
                return (try кадрТекстаMetal(подпись), nil, Медиаресурс(каталог: каталог, ресурс: ресурс, видео: false))
            }
            guard let дорожка = try await ресурс.loadTracks(withMediaType: .video).first
            else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
            let размер = try await дорожка.load(.naturalSize)
            guard (1...2048).contains(размер.width), (1...2048).contains(размер.height)
            else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
            let генератор = AVAssetImageGenerator(asset: ресурс)
            генератор.appliesPreferredTrackTransform = true
            генератор.requestedTimeToleranceBefore = .zero
            генератор.requestedTimeToleranceAfter = .zero
            let первый = try await генератор.image(at: .zero).image
            let изображение = try Self.изображениеЧерезMetal(первый)
            return (изображение, nil, Медиаресурс(каталог: каталог, ресурс: ресурс, видео: true))
        } catch {
            try? FileManager.default.removeItem(at: каталог)
            throw error
        }
    }

    private func кадрРезультатаMetal(формат: String, байты: Data) async throws -> КадрРезультата {
        if формат == "text/plain", let текст = String(data: байты, encoding: .utf8) {
            return (try кадрТекстаMetal(текст), текст, nil)
        }
        if формат == "video/mp4" || формат == "audio/flac" {
            return try await подготовитьМедиа(байты, видео: формат == "video/mp4")
        }
        if формат == "model/obj" {
            let рендер = try рендерМодели ?? МодельХолстаMetal()
            рендерМодели = рендер
            let (текстура, команда) = try рендер.кадр(байты)
            return (try Self.показатьКадрMetal(текстура, команда: команда), nil, nil)
        }
        guard формат == "image/png", let источник = CGImageSourceCreateWithData(байты as CFData, nil),
              CGImageSourceGetType(источник) as String? == "public.png",
              CGImageSourceGetCount(источник) == 1,
              let свойства = CGImageSourceCopyPropertiesAtIndex(источник, 0, nil) as? [CFString: Any],
              let ширина = свойства[kCGImagePropertyPixelWidth] as? Int,
              let высота = свойства[kCGImagePropertyPixelHeight] as? Int,
              (1...2048).contains(ширина), (1...2048).contains(высота),
              let кадр = CGImageSourceCreateImageAtIndex(источник, 0, nil),
              кадр.width == ширина, кадр.height == высота
        else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
        return (try Self.изображениеЧерезMetal(кадр), nil, nil)
    }

    private static let очередьИзображенийMetal = MTLCreateSystemDefaultDevice()?.makeCommandQueue()

    private static func изображениеЧерезMetal(_ кадр: CGImage) throws -> NSImage {
        let ширина = кадр.width, высота = кадр.height
        guard (1...2048).contains(ширина), (1...2048).contains(высота),
              let очередь = очередьИзображенийMetal
        else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
        let описание = MTLTextureDescriptor.texture2DDescriptor(pixelFormat: .bgra8Unorm,
            width: ширина, height: высота, mipmapped: false)
        описание.storageMode = .shared
        guard let текстура = очередь.device.makeTexture(descriptor: описание),
              let команда = очередь.makeCommandBuffer()
        else { throw РастрMetal.Ошибка.устройство }

        let шаг = ширина * 4
        var пиксели = Data(count: шаг * высота)
        try пиксели.withUnsafeMutableBytes { приёмник in
            guard let адрес = приёмник.baseAddress,
                  let контекст = CGContext(data: адрес, width: ширина, height: высота,
                    bitsPerComponent: 8, bytesPerRow: шаг, space: CGColorSpaceCreateDeviceRGB(),
                    bitmapInfo: Self.форматПикселей.rawValue)
            else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
            контекст.setBlendMode(.copy)
            контекст.draw(кадр, in: CGRect(x: 0, y: 0, width: ширина, height: высота))
            текстура.replace(region: MTLRegionMake2D(0, 0, ширина, высота), mipmapLevel: 0,
                withBytes: адрес, bytesPerRow: шаг)
        }
        return try Self.показатьКадрMetal(текстура, команда: команда)
    }

    private static let форматПикселей = CGBitmapInfo.byteOrder32Little.union(
        CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedFirst.rawValue))

    private func кадрТекстаMetal(_ текст: String, ввод: Полоса? = nil) throws -> NSImage {
        guard let ресурсы = Bundle.main.resourceURL else { throw ПотокВводаFUMOS.Отказ.недоступен }
        func программа(_ путь: String) throws -> ОпределениеОператора {
            try ОпределениеОператора.разобрать(Data(contentsOf: ресурсы.appending(path: "fuma/packages/" + путь)))
        }
        let рендер: РендерСтрокиMetal
        if let рендерРезультата = ввод == nil ? рендерРезультата : рендерВвода {
            рендер = рендерРезультата
        } else {
            let шрифт = ресурсы.appending(path: "Приложения/FUMA/Операторы/Шрифт/Ресурсы/Synthax-Regular.ttf")
            рендер = try РендерСтрокиMetal(шрифт: Data(contentsOf: шрифт),
                метрики: программа("метрики-ttf/определение.json"), контур: программа("контур-ttf/определение.json"),
                размещение: программа("текстовый-буфер/кадр-строки.json"), шейдер: программа("растр-metal/определение.json"),
                разбиение: (программа("текстовый-буфер/разложить-строки.json"), программа("текстовый-буфер/видимые-строки.json")),
                вертикальРамкиУдаления: ввод == nil ? nil : программа("текстовый-буфер/вертикаль-рамки-удаления.json"),
                контурМеткиВставки: ввод == nil ? nil : программа("текстовый-буфер/контур-метки-вставки.json"))
            if ввод == nil { рендерРезультата = рендер } else { рендерВвода = рендер }
        }
        let показанныйТекст = ввод == nil ? рендер.текстДляПредъявления(текст) : текст
        let этап = ввод == nil ? nil : этапКадра
        этап?(0)
        let границы = try графемы.границы(показанныйТекст).байты
        этап?(1)
        let поле = 24, шаг = 28
        func страница(_ начало: Int, _ высота: Int) throws -> РендерСтрокиMetal.КадрСтроки {
            try рендер.кадрСтроки(показанныйТекст, выделение: 0..<0, ширина: 720, высота: высота,
                размер: 24, х: поле, база: 48, поле: поле, запрошеннаяПерваяСтрока: начало,
                границыUTF8: границы, профильГрафем: графемы.идентичность)
        }
        func изображениеСтрок(_ кадр: РендерСтрокиMetal.КадрСтроки, безМетки: Bool = false) throws -> NSImage {
            let размер = кадр.размерОкна
            let устройство = кадр.растр.устройство
            let описание = MTLTextureDescriptor.texture2DDescriptor(pixelFormat: .bgra8Unorm,
                width: размер.x, height: размер.y, mipmapped: false)
            описание.usage = [.shaderWrite]
            if показТекста?.очередь.device.registryID != устройство.registryID {
                guard let очередь = устройство.makeCommandQueue() else { throw РастрMetal.Ошибка.устройство }
                let показ = try ПредъявлениеМаскиMetal(программа: программа("предъявление-маски-metal/определение.json"),
                    устройство: устройство)
                показТекста = (очередь, показ)
                подготовокПоказа += 1
            }
            guard let показТекста, let команда = показТекста.очередь.makeCommandBuffer(),
                  let текстура = устройство.makeTexture(descriptor: описание)
            else { throw РастрMetal.Ошибка.устройство }
            try показТекста.показ.записать(безМетки ? (кадр.растрБезМеткиВставки ?? кадр.растр) : кадр.растр, в: текстура, команда: команда,
                геометрияЛиста: кадр.геометрияЛиста(дляТекстуры: размер))
            let изображение = try Self.показатьКадрMetal(текстура, команда: команда)
            if let ввод {
                ввод.очередьПоказа = показТекста.очередь
                if безМетки {
                    guard let индекс = ввод.страницы.indices.last else { throw РастрMetal.Ошибка.команда }
                    ввод.страницы[индекс].скрыта = текстура
                } else {
                    ввод.страницы.append((текстура, nil))
                }
            }
            return изображение
        }

        if let ввод {
            let адреса = границы
            var вывод = "", проекция = [0], индексы = [0]
            let байты = Array(текст.utf8)
            for (от, до) in zip(адреса, адреса.dropFirst()) {
                let часть = String(decoding: байты[от..<до], as: UTF8.self)
                var знак = часть
                if часть.unicodeScalars.count > 1 {
                    let ключ = Array(байты[от..<до])
                    if let готовый = составныеДляПоказа[ключ] {
                        знак = готовый
                    } else if let форма = try? поиск.нормализоватьNFC(часть) {
                        знак = форма
                        if составныеДляПоказа.count >= 64 { составныеДляПоказа.removeAll(keepingCapacity: true) }
                        составныеДляПоказа[ключ] = форма
                    }
                }
                вывод += рендер.текстДляПредъявления(знак)
                проекция.append(вывод.utf8.count)
                индексы.append((индексы.last ?? 0) + часть.utf16.count)
            }
            let курсор = индексы.firstIndex(of: ввод.позицияКаретки ?? 0) ?? 0
            let конец = ввод.выделение.length > 0 ? индексы.firstIndex(of: NSMaxRange(ввод.выделение)) : nil
            let цель = курсор..<max(курсор, конец ?? курсор)
            var первая = 0, осталось = 20
            repeat {
                этап?(2)
                let ключ = КлючПлана(байты: Array(вывод.utf8), границы: проекция, цель: цель,
                    ширина: ввод.ширина, высота: 2 * поле + min(20, осталось) * шаг, первая: первая)
                let раскладка: РендерСтрокиMetal.ПланКадраСтроки
                if let индекс = планыВвода.firstIndex(where: { $0.0 == ключ }) {
                    раскладка = планыВвода.remove(at: индекс).1
                    повторовПлана += 1
                } else {
                    раскладка = try рендер.планКадраСтроки(вывод, выделение: цель,
                        ширина: ключ.ширина, высота: ключ.высота,
                        размер: 24, х: поле, база: 48, поле: поле, запрошеннаяПерваяСтрока: первая,
                        меткаУдаления: цель.isEmpty ? nil : цель, границыUTF8: проекция,
                        профильГрафем: графемы.идентичность)
                }
                планыВвода.insert((ключ, раскладка), at: 0)
                if планыВвода.count > 4 { планыВвода.removeLast() }
                этап?(3)
                let кадр = try рендер.растеризовать(раскладка)
                этап?(4)
                let план = кадр.расположение
                let число = план.строки?.count ?? 1
                guard число > 0, кадр.перваяВидимаяСтрока == первая else { throw РастрMetal.Ошибка.предел }
                let y = первая * шаг
                let снимок = try изображениеСтрок(кадр)
                let второй = кадр.растрБезМеткиВставки == nil ? nil : try изображениеСтрок(кадр, безМетки: true)
                этап?(5)
                let рамка = NSRect(x: 0, y: y, width: ввод.ширина, height: кадр.размерОкна.y)
                ввод.кадры.append((рамка, снимок, второй))
                func добавить(_ начало: Int, _ столбцы: [Int], _ полоса: Range<Int>) {
                    for (i, x) in столбцы.enumerated() where адреса.indices.contains(начало + i) {
                        let место = NSRect(x: x, y: y + полоса.lowerBound, width: 2, height: полоса.count)
                        ввод.точки.append((адреса[начало + i], место))
                        if начало + i == курсор { ввод.метка = место }
                    }
                }
                if let строки = план.строки {
                    for строка in строки { добавить(строка.начало, строка.границыГрафем, строка.полоса) }
                } else { добавить(0, план.границыГрафем, план.полоса) }
                первая += число
                осталось = кадр.диапазоныСтрок.count - первая
                if первая >= кадр.диапазоныСтрок.count {
                    ввод.высотаТекста = 2 * поле + первая * шаг
                    return снимок
                }
            } while true
        }

        let первый = try страница(0, 480)
        let строк = первый.диапазоныСтрок.count
        let высота = 2 * поле + строк * шаг
        if высота <= 480 { return try изображениеСтрок(первый) }
        // Каждая текстура укладывается в предел Metal. Внутренние поля срезаются на стыках.
        let порция = (2048 - 2 * поле) / шаг
        var части: [(NSImage, NSRect, NSRect)] = []
        for начало in stride(from: 0, to: строк, by: порция) {
            let число = min(порция, строк - начало)
            let кадр = try страница(начало, число * шаг + 2 * поле)
            guard кадр.перваяВидимаяСтрока == начало else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
            let верх = начало == 0 ? 0 : поле
            let низ = начало + число == строк ? 0 : поле
            let длина = число * шаг + 2 * поле - верх - низ
            let откуда = NSRect(x: 0, y: низ, width: 720, height: длина)
            let куда = NSRect(x: 0, y: высота - начало * шаг - верх - длина, width: 720, height: длина)
            части.append((try изображениеСтрок(кадр), откуда, куда))
        }
        return NSImage(size: .init(width: 720, height: высота), flipped: false) { [части] область in
            for (снимок, откуда, куда) in части where куда.intersects(область) {
                снимок.draw(in: куда, from: откуда, operation: .copy, fraction: 1)
            }
            return true
        }
    }

    private static func показатьКадрMetal(_ текстура: any MTLTexture, команда: any MTLCommandBuffer) throws -> NSImage {
        let копия = try ПредъявлениеМаскиMetal.снятьТекстуру(текстура, команда: команда)
        команда.commit()
        команда.waitUntilCompleted()
        let снимок = try копия.прочитать()
        guard let провайдер = CGDataProvider(data: снимок.bgra as CFData),
              let изображение = CGImage(width: снимок.ширина, height: снимок.высота,
                bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: снимок.ширина * 4,
                space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: форматПикселей,
                provider: провайдер, decode: nil, shouldInterpolate: true, intent: .defaultIntent)
        else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
        return NSImage(cgImage: изображение, size: NSSize(width: снимок.ширина, height: снимок.высота))
    }

    func проверитьВидеоклипХолста() async throws {
        func цвет() -> (синий: UInt8, красный: UInt8)? {
            guard let кадр = результатХолста.image?.cgImage(forProposedRect: nil, context: nil, hints: nil),
                  кадр.width == 16, кадр.height == 16, let копия = кадр.dataProvider?.data
            else { return nil }
            let данные = копия as Data
            let i = (8 * кадр.bytesPerRow) + 8 * 4
            guard данные.count > i + 2 else { return nil }
            return (данные[i], данные[i + 2])
        }
        guard редакцияХолста == 3, let медиаХолста, let первый = цвет(),
              первый.красный > 180, первый.синий < 80, полоса.string == "A\na\n"
        else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
        медиаХолста.игрок.isMuted = true
        переключитьВоспроизведение()
        defer { остановитьВоспроизведение() }
        for _ in 0..<80 {
            if let кадр = цвет(), кадр.синий > 180, кадр.красный < 80 { return }
            try await Task.sleep(for: .milliseconds(50))
        }
        throw ПотокВводаFUMOS.Отказ.неверныйОтвет
    }

    func проверитьАудиоХолста() async throws {
        guard редакцияХолста == 4, let медиаХолста, медиаХолста.вывод == nil,
              результатХолста.image?.isValid == true, let ресурс = медиаХолста.игрок.currentItem?.asset,
              let дорожка = try await ресурс.loadTracks(withMediaType: .audio).first
        else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
        let чтение = try AVAssetReader(asset: ресурс)
        let pcm = AVAssetReaderTrackOutput(track: дорожка, outputSettings: [AVFormatIDKey: kAudioFormatLinearPCM])
        guard чтение.canAdd(pcm) else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
        чтение.add(pcm)
        guard чтение.startReading(),
              let порция = pcm.copyNextSampleBuffer(), CMSampleBufferGetNumSamples(порция) > 0,
              let данные = CMSampleBufferGetDataBuffer(порция)
        else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
        var байты = Data(count: CMBlockBufferGetDataLength(данные))
        let статус = байты.withUnsafeMutableBytes { приёмник in
            guard let адрес = приёмник.baseAddress else { return kCMBlockBufferBadPointerParameterErr }
            return CMBlockBufferCopyDataBytes(данные, atOffset: 0, dataLength: приёмник.count, destination: адрес)
        }
        чтение.cancelReading()
        guard статус == noErr, байты.contains(where: { $0 != 0 })
        else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }

        медиаХолста.игрок.isMuted = true
        переключитьВоспроизведение()
        defer { остановитьВоспроизведение() }
        for _ in 0..<40 {
            if медиаХолста.игрок.currentTime().seconds > 0.1 { return }
            try await Task.sleep(for: .milliseconds(50))
        }
        throw ПотокВводаFUMOS.Отказ.неверныйОтвет
    }

    func проверитьМодельХолста() throws {
        guard редакцияХолста == 5, текстРезультатаХолста == nil, медиаХолста == nil,
              let кадр = результатХолста.image?.cgImage(forProposedRect: nil, context: nil, hints: nil),
              кадр.width == 640, кадр.height == 480, let копия = кадр.dataProvider?.data,
              полоса.string == "A\na\n", редакцияЗапроса == 21
        else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
        let пиксели = копия as Data
        let центр = (кадр.height / 2) * кадр.bytesPerRow + (кадр.width / 2) * 4
        var оттенки = Set<UInt8>()
        for i in stride(from: 0, to: пиксели.count, by: 4) where пиксели[i] > 80 { оттенки.insert(пиксели[i]) }
        guard пиксели[0] == 53, пиксели[центр] > 80, оттенки.count >= 2
        else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
    }

    func проверитьИзображениеХолста() throws {
        guard редакцияХолста == 2, текстРезультатаХолста == nil,
              let кадр = результатХолста.image?.cgImage(forProposedRect: nil, context: nil, hints: nil),
              кадр.width == 2, кадр.height == 2, let копия = кадр.dataProvider?.data,
              (копия as Data) == Data([0, 0, 255, 255, 0, 255, 0, 255,
                                      255, 0, 0, 255, 255, 255, 255, 255]),
              полоса.string == "A\na\n", редакцияЗапроса == 21
        else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
    }

    func проверитьЦелевойТекст() throws {
        guard редакцияХолста == 6, текстРезультатаХолста == "Исправленный результат\n",
              let растр = результатХолста.image?.cgImage(forProposedRect: nil, context: nil, hints: nil),
              растр.width == 720, растр.height == 480,
              let копия = растр.dataProvider?.data,
              полоса.string == "A\na\n", редакцияЗапроса == 21,
              прокруткаХолста.superview === областьВвода.superview, областьВвода.frame.height == 212
        else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
        let пиксели = копия as Data
        guard stride(from: 4, to: пиксели.count, by: 4).contains(where: {
            пиксели[$0] != пиксели[0] || пиксели[$0 + 1] != пиксели[1] || пиксели[$0 + 2] != пиксели[2]
        }) else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
    }

    func проверитьЗаменуЗапроса(каталог: URL) async throws {
        let отметка = каталог.appendingPathComponent("codex-started")
        guard модельХолста != nil, редакцияЗапроса == 0,
              !FileManager.default.fileExists(atPath: отметка.path)
        else { throw ПотокВводаFUMOS.Отказ.неверныйЗапрос }
        полоса.вставить("ALPHA")
        await обработка?.value
        guard let прежняяЗадача = задачаМодели else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
        defer { прежняяЗадача.cancel() }
        for _ in 0..<100 {
            if FileManager.default.fileExists(atPath: отметка.path) { break }
            try await Task.sleep(for: .milliseconds(50))
        }
        guard FileManager.default.fileExists(atPath: отметка.path), редакцияХолста == 0
        else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
        полоса.вставить(" BETA")
        await обработка?.value
        await задачаМодели?.value
        await прежняяЗадача.value
        guard прежняяЗадача.isCancelled, редакцияХолста == 1, редакцияЗапроса == 2,
              запросХолста == редакцияЗапроса, текстРезультатаХолста == "BETA 🙂",
              результатХолста.image != nil, состояниеCodex.isHidden
        else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
    }

    private enum ОтказПробыРисунка: Error {
        case нетЗаписиХолста
        case показНеПодтверждён
        case ожидалосьИзображение720x480
        case контрольныеПиксели
        case изображениеНеПредъявлено
    }

    private func указатьКонтур(_ точка: NSPoint) throws -> String? {
        выбранныйКонтур = nil
        guard форматХолста == "image/png", !неполныйПоказ, редакцияРисунка == редакцияХолста,
              let корень = window?.contentView, let родитель = корень.superview,
              корень.hitTest(родитель.convert(точка, from: nil)) === результатХолста,
              let пиксель = try пиксельРисунка(вОкне: точка),
              let сцена = try Self.сценаХолста(редакцияРисунка, журнал, требоватьПоказ: true),
              let кадр = результатХолста.image?.cgImage(forProposedRect: nil, context: nil, hints: nil),
              кадр.width == 720, кадр.height == 480, кадр.bitsPerPixel == 32,
              let данные = кадр.dataProvider?.data else { return nil }
        let x = Int(пиксель.x), y = Int(пиксель.y)
        guard (0..<кадр.width).contains(x), (0..<кадр.height).contains(y) else { return nil }
        let карта = данные as Data
        let индекс = y * кадр.bytesPerRow + x * 4
        guard индекс < карта.count else { return nil }
        let растр = try Self.растрАгента()
        let пути = try Self.путиАгента(сцена.команды)
        let маски = try пути.map { путь in
            var проба = РастрMetal.Сцена()
            try проба.добавить(путь, масштаб: 2, x: -Double(x), y: Double(y + 1 - кадр.height))
            return Int(try растр.маска(проба, ширина: 1, высота: 1)[0])
        }
        let имя = "выбор-контура"
        let вход: [Any] = [Int(карта[индекс]), маски]
        let ответ = try Self.контекстАгента(JSONSerialization.data(withJSONObject: вход), граф: Self.графПоказа(имя), имя: имя)
        let выбор = try JSONDecoder().decode([Int].self, from: Data(ответ.utf8))
        guard выбор.count == 2 else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
        if выбор[0] == 0 { return nil }
        if выбор[0] == 1 {
            выбранныйКонтур = .init(редакция: редакцияРисунка, png: сцена.png, номерОтЕдиницы: выбор[1])
        }
        return выбор[0] == 1 ? "Контур \(выбор[1])" : "Контуров под указателем — \(выбор[0])"
    }

    private func пиксельРисунка(вОкне точка: NSPoint) throws -> NSPoint? {
        guard let ячейка = результатХолста.cell, результатХолста.image != nil,
              !результатХолста.isFlipped, результатХолста.window != nil else { return nil }
        let рамка = результатХолста.convert(ячейка.imageRect(forBounds: результатХолста.bounds), to: nil)
        // Ось окна направлена вверх. Сохраняем дробные координаты AppKit в общей сетке.
        let вход = try [точка.x, -точка.y, рамка.minX, -рамка.maxY, рамка.width, рамка.height].map {
            guard let значение = Int32(exactly: ($0 * 1024).rounded()) else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
            return Int(значение)
        }
        let имя = "точка-рисунка"
        let ответ = try Self.контекстАгента(вход, граф: Self.графПоказа(имя), имя: имя)
        let части = try JSONDecoder().decode(ПиксельРисунка.self, from: Data(ответ.utf8))
        return части.точка
    }

    private struct ПиксельРисунка: Decodable {
        let точка: NSPoint?
        init(from decoder: Decoder) throws {
            var поля = try decoder.unkeyedContainer()
            let внутри = try поля.decode(Bool.self)
            let x = try поля.decode(Int.self)
            let y = try поля.decode(Int.self)
            guard поля.isAtEnd else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
            точка = внутри ? NSPoint(x: x, y: y) : nil
        }
    }
    func проверитьИсториюРисунка(подготовка: Bool) async throws {
        if подготовка || редакцияХолста == 2 {
            guard редакцияХолста == (подготовка ? 1 : 2) else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
            if подготовка {
                guard let ячейка = результатХолста.cell else { throw ОтказПробыРисунка.изображениеНеПредъявлено }
                let рамка = ячейка.imageRect(forBounds: результатХолста.bounds)
                let центр = NSPoint(x: рамка.minX + 34.5 * рамка.width / 720, y: рамка.maxY - 30.5 * рамка.height / 480)
                guard let щелчок = NSEvent.mouseEvent(with: .leftMouseDown, location: результатХолста.convert(центр, to: nil),
                    modifierFlags: [], timestamp: 0, windowNumber: window?.windowNumber ?? 0, context: nil,
                    eventNumber: 1, clickCount: 1, pressure: 1) else { throw ОтказПробыРисунка.изображениеНеПредъявлено }
                результатХолста.mouseDown(with: щелчок)
                guard выбранныйКонтур?.номерОтЕдиницы == 2 else { throw ОтказПробыРисунка.контрольныеПиксели }
            }
            полоса.вставить(подготовка ? " Explain." :
                " Move only the triangle down by 60. Preserve the exact other contours from the last drawing. Return the updated drawing.")
            await обработка?.value
            await задачаМодели?.value
            if подготовка {
                guard выбранныйКонтур == nil, редакцияХолста == 2, текстРезультатаХолста == "TEXT", редакцияРисунка == 1
                else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
                guard let журнал,
                      let квитанция = try JSONDecoder().decode(ЗаписьРезультата.self, from: журнал.результатХолста(2)).квитанцияМодели,
                      let указание = квитанция.контур, указание.редакция == 1, указание.номерОтЕдиницы == 2
                else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
                let байты = try журнал.ресурсХолста(адрес: квитанция.sha256Входа, предел: ModelStepJSON.maximumEnvelopeBytes)
                let сообщения = try ModelStepJSON.decodeRequest(байты).messages
                struct КонтекстПробы: Decodable {
                    struct Внимание: Decodable { let контур: УказаниеКонтура }
                    let внимание: Внимание
                }
                guard сообщения.count == 3, сообщения[1].role == .system,
                      try JSONDecoder().decode(КонтекстПробы.self, from: Data(сообщения[1].content.utf8)).внимание.контур == указание
                else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
                return
            }
        }
        guard !неполныйПоказ else { throw ОтказПробыРисунка.показНеПодтверждён }
        guard редакцияХолста == 3, редакцияРисунка == 3, текстРезультатаХолста == nil,
              запросХолста == редакцияЗапроса,
              let кадр = результатХолста.image?.cgImage(forProposedRect: nil, context: nil, hints: nil),
              кадр.width == 720, кадр.height == 480, кадр.bitsPerPixel == 32,
              let данные = кадр.dataProvider?.data else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
        let карта = данные as Data
        guard карта[30 * кадр.bytesPerRow + 34 * 4] == 0,
              карта[90 * кадр.bytesPerRow + 34 * 4] == 255,
              карта[240 * кадр.bytesPerRow + 360 * 4] == 255
        else { throw ОтказПробыРисунка.контрольныеПиксели }
        guard let ячейка = результатХолста.cell else { throw ОтказПробыРисунка.изображениеНеПредъявлено }
        let рамка = ячейка.imageRect(forBounds: результатХолста.bounds)
        for (x, y, подсказка) in [(34, 90, "Контур 2"), (34, 30, nil), (360, 240, "Контур 1"), (80, 115, nil)] {
            let центр = NSPoint(x: рамка.minX + (CGFloat(x) + 0.5) * рамка.width / CGFloat(кадр.width),
                                 y: рамка.maxY - (CGFloat(y) + 0.5) * рамка.height / CGFloat(кадр.height))
            let указание = результатХолста.convert(центр, to: nil)
            guard try пиксельРисунка(вОкне: указание) == NSPoint(x: x, y: y)
            else { throw ОтказПробыРисунка.контрольныеПиксели }
            guard let событие = NSEvent.mouseEvent(with: .leftMouseDown, location: указание, modifierFlags: [],
                timestamp: 0, windowNumber: window?.windowNumber ?? 0, context: nil,
                eventNumber: 1, clickCount: 1, pressure: 1) else { throw ОтказПробыРисунка.изображениеНеПредъявлено }
            результатХолста.mouseDown(with: событие)
            guard результатХолста.toolTip == подсказка else { throw ОтказПробыРисунка.контрольныеПиксели }
            if подсказка == "Контур 2" {
                let смещение = -лента.frame.minY
                let ввод = областьВвода.frame
                defer {
                    областьВвода.frame = ввод
                    прокруткаХолста.сместить(смещение)
                }
                прокруткаХолста.сместить(смещение + 8)
                let после = результатХолста.convert(центр, to: nil)
                guard после != указание, try указатьКонтур(после) == подсказка
                else { throw ОтказПробыРисунка.контрольныеПиксели }
                guard let вид = областьВвода.superview else { throw ОтказПробыРисунка.изображениеНеПредъявлено }
                let место = вид.convert(после, from: nil)
                областьВвода.frame = NSRect(x: место.x - 10, y: место.y - 10, width: 20, height: 20)
                guard try указатьКонтур(после) == nil else { throw ОтказПробыРисунка.контрольныеПиксели }
            }
        }
    }

    func проверитьРисунокАгента(живой: Bool, предъявление: Bool = false) async throws {
        let верх = try Self.рисунокАгента("FUMA1 [[[0,20,20],[1,120,20],[1,120,80],[1,20,80],[3]]]")
        let метка = try await кадрРезультатаMetal(формат: "image/png", байты: верх)
        guard let проба = метка.изображение.cgImage(forProposedRect: nil, context: nil, hints: nil),
              проба.bitsPerPixel == 32, let пиксели = проба.dataProvider?.data else { throw ОтказПробыРисунка.контрольныеПиксели }
        let карта = пиксели as Data
        guard карта[50 * проба.bytesPerRow + 70 * 4] == 255, карта[429 * проба.bytesPerRow + 70 * 4] == 0
        else { throw ОтказПробыРисунка.контрольныеПиксели }
        guard !живой || модельХолста != nil else { throw ПотокВводаFUMOS.Отказ.недоступен }
        let отказ = ПотокВводаFUMOS.Отказ.неверныйОтвет
        for подмена in ["FUMA1 []", "FUMA1 [[[0,0,0],[1,721,1],[3]]]", "FUMA1 [[[0,1,1],[1,3,3],[3]]]"] {
            guard (try? Self.рисунокАгента(подмена)) == nil else { throw отказ }
        }
        if редакцияХолста == 0, модельХолста != nil {
            for часть in ["Narisuj belyj pryamougoljnik ", "ot (100,100) do (600,400) ", "na chyornom fone."] {
                полоса.вставить(часть)
            }
            await обработка?.value
            await задачаМодели?.value
            if !состояниеCodex.isHidden { print(состояниеCodex.stringValue) }
        } else if редакцияХолста == 0 {
            полоса.вставить("Draw a white rectangle")
            await обработка?.value
            поставитьВОчередь(.каретка(.влево))
            await обработка?.value
            let провайдер = try JSONDecoder().decode(ModelProviderIdentity.self, from:
                Data(#"{"kind":"test","id":"fixture","model":"test","runtime":"local"}"#.utf8))
            let id = UUID().uuidString.lowercased()
            let граф = try Self.графКонтекста()
            let навигация = try Self.графКонтекста("источники-состояния/навигация")
            let путь = try Self.путьАгента(#"FUMAREAD ["редактор","холст"]"#)
            let сообщения = try Self.сообщенияАгента(.init(редакцияЗапроса: редакцияЗапроса,
                редакцияХолста: редакцияХолста, форматХолста: форматХолста, кареткаUTF8: кареткаЗапроса, внимание: вниманиеАгента), полоса.string, граф, навигация, путь: путь)
            let вход = try Self.запросКМодели(сообщения, идентификатор: id,
                провайдер: провайдер)
            let вызов = try сохранитьВходМодели(вход, граф: граф, навигация: навигация, путь: путь, внимание: вниманиеАгента, выбор: Self.графПоказа("выбор-рисунка"))
            let ответ = try await предъявитьТекстАгента(
                "FUMA1 [[[0,100,100],[1,600,100],[1,600,400],[1,100,400],[3]]]",
                основание: 0, запрос: редакцияЗапроса, квитанцияМодели: вызов)
            guard ответ.отказ == nil else { throw отказ }
        }
        guard !неполныйПоказ else { throw ОтказПробыРисунка.показНеПодтверждён }
        guard редакцияХолста == 1 else { throw ОтказПробыРисунка.нетЗаписиХолста }
        guard текстРезультатаХолста == nil,
              let кадр = результатХолста.image?.cgImage(forProposedRect: nil, context: nil, hints: nil),
              кадр.width == 720, кадр.height == 480, кадр.bitsPerPixel == 32,
              let копия = кадр.dataProvider?.data
        else { throw ОтказПробыРисунка.ожидалосьИзображение720x480 }
        let данные = копия as Data
        guard данные[0] == 0, данные[240 * кадр.bytesPerRow + 360 * 4] == 255
        else { throw ОтказПробыРисунка.контрольныеПиксели }
        if предъявление {
            for _ in 0..<40 {
                if let окно = window, окно.occlusionState.contains(.visible), полоса.нарисована,
                   результатХолста.window === окно, !результатХолста.visibleRect.isEmpty { return }
                try await Task.sleep(for: .milliseconds(100))
            }
            throw ОтказПробыРисунка.изображениеНеПредъявлено
        }
    }

    func проверитьМодельныйСеанс(восстановление: Bool) async throws {
        guard модельХолста != nil else { throw ПотокВводаFUMOS.Отказ.недоступен }
        let части = ["Without a second line, reply ", "only ALPHA. Otherwise copy ", "only line 2 verbatim."]
        let начало = части.joined()
        let правка = "\nBETA 🙂"
        func вывестиОтказCodex() {
            if !повторCodex.isHidden {
                FileHandle.standardError.write(Data((состояниеCodex.stringValue + "\n").utf8))
            }
        }
        if !восстановление {
            for часть in части { полоса.вставить(часть) }
            await обработка?.value
            await задачаМодели?.value
            guard редакцияХолста == 1, текстРезультатаХолста == "ALPHA"
            else {
                вывестиОтказCodex()
                throw ПотокВводаFUMOS.Отказ.неверныйОтвет
            }
            полоса.отправитьКлавишу(40)
            полоса.вставить(String(правка.dropFirst()))
            await обработка?.value
            await задачаМодели?.value
            вывестиОтказCodex()
        } else {
            guard задачаМодели == nil else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
        }
        guard редакцияХолста == 2, полоса.string == начало + правка, текстРезультатаХолста == "BETA 🙂",
              результатХолста.image != nil, запросХолста == редакцияЗапроса, состояниеCodex.isHidden
        else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
    }

    func проверитьВосстановление() throws {
        guard полоса.string == "A\na\n", снимок[16] == 1, снимок[468] == 5
        else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
    }

    func проверитьПовторГрафем() async throws {
        let отказ = ПотокВводаFUMOS.Отказ.неверныйОтвет
        guard let журнал else { throw отказ }
        let повтор = журнал.количествоЗаписей > 0
        let часть = String(repeating: "a", count: 21)
        let основа = String(repeating: часть, count: 3)
        let составная = основа + "е\u{308}"
        var шаги: [(String?, String)] = [(часть, часть), (часть, часть + часть), (часть, основа)]
        for _ in 0..<8 {
            шаги += [("е", основа + "е"), ("\u{308}", составная), (nil, основа),
                     ("ё", основа + "ё"), (nil, основа)]
        }
        шаги += [("е", основа + "е"), ("\u{308}", составная)]
        var времена = [UInt64]()
        let имена = ["очередь", "исполнение", "журнал", "редакция", "до кадра",
                     "графемы", "проекция", "план", "растр", "чтение", "после кадра", "завершение"]
        var метки = [UInt64]()
        var образец: (Data, NSRect)?
        let доПовторов = повторовПлана
        var длительности = [[UInt64]](repeating: [], count: имена.count)
        if !повтор {
            замерВвода = { _ in метки.append(DispatchTime.now().uptimeNanoseconds) }
            замерЖурнала = { метки.append(DispatchTime.now().uptimeNanoseconds) }
            этапКадра = замерВвода
        }
        defer { замерВвода = nil; замерЖурнала = nil; этапКадра = nil }
        for (i, шаг) in шаги.enumerated() {
            if !повтор {
                let начало = DispatchTime.now().uptimeNanoseconds
                метки = [начало]
                if let ввод = шаг.0 { полоса.вставить(ввод) } else { полоса.каретка?(.удалить) }
                await обработка?.value
                let конец = DispatchTime.now().uptimeNanoseconds
                метки.append(конец)
                guard метки.count == имена.count + 1 else { print("Этапы", i + 1, метки.count); throw отказ }
                for j in имена.indices { длительности[j].append(метки[j + 1] - метки[j]) }
                времена.append(конец - начало)
                guard журнал.количествоЗаписей == i + 1 else { print("Запись", i + 1, журнал.количествоЗаписей); throw отказ }
            }
            let кадр = try журнал.снимок(i + 1)
            let длина = Int(кадр[24])
            guard кадр[25..<(25 + длина)].elementsEqual(шаг.1.utf8),
                  кадр[468] == 0 || Int(кадр[468]) == длина + 1 else { print("Снимок", i + 1); throw отказ }
            if !повтор || i == шаги.count - 1 {
                guard снимок == кадр, полоса.string.utf8.elementsEqual(шаг.1.utf8),
                      полоса.позицияКаретки == шаг.1.utf16.count else { print("Полоса", i + 1); throw отказ }
                if длина == 67 || шаг.1.utf8.elementsEqual((основа + "ё").utf8) {
                    guard let маска = полоса.кадры.last?.2?.cgImage(forProposedRect: nil, context: nil, hints: nil)?.dataProvider?.data,
                          let метка = полоса.метка, полоса.точки.last?.адрес == длина,
                          !полоса.точки.contains(where: { $0.адрес > 63 && $0.адрес < длина })
                    else { print("Адрес графемы", i + 1); throw отказ }
                    if let образец {
                        guard образец.0 == маска as Data, образец.1 == метка else {
                            print("Различие масок ё", i + 1, образец.1.minX, метка.minX)
                            throw отказ
                        }
                    } else { образец = (маска as Data, метка) }
                }
            }
        }
        guard журнал.количествоЗаписей == шаги.count,
              try await Self.сверитьИсторию(журнал, поток: поток).снимок == снимок else { throw отказ }
        if !повтор {
            print("Повторов плана", повторовПлана - доПовторов)
            guard повторовПлана - доПовторов >= шаги.count - 6 else { throw отказ }
            for (имя, ряд) in zip(имена + ["всего"], длительности + [времена]) {
                let значения = ряд.sorted()
                print(имя, "мкс p50/p95/max", значения[значения.count / 2] / 1000,
                      значения[(значения.count * 95 - 1) / 100] / 1000, значения[значения.count - 1] / 1000)
            }
        }
        print("FUMA:UNIX:GRAPHEMES:\(шаги.count):\(повтор ? "REPLAY" : "INPUT"):OK")
    }

    func проверитьСериюВвода(предъявление: Bool = false) async throws {
        guard let журнал, журнал.количествоЗаписей == 0 else { throw ПотокВводаFUMOS.Отказ.неверныйЗапрос }
        let отказ = ПотокВводаFUMOS.Отказ.неверныйОтвет
        let коды: [UInt16] = [0, 11, 8, 2, 14, 3, 5, 4, 34, 38, 40, 37, 46, 45, 31, 35]
        var задержки = [Double]()
        if предъявление {
            for _ in 0..<100 {
                if window?.occlusionState.contains(.visible) == true && полоса.нарисована { break }
                try await Task.sleep(for: .milliseconds(50))
            }
            guard window?.occlusionState.contains(.visible) == true, полоса.нарисована,
                  window?.firstResponder === полоса else { throw отказ }
        }
        var времена = [[UInt64]](repeating: [], count: 4)
        var кадров = 0
        замерВвода = { этап in
            let сейчас = DispatchTime.now().uptimeNanoseconds
            if этап == 2 {
                кадров += 1
                while времена[3].count < времена[2].count { времена[3].append(сейчас) }
            } else {
                времена[этап + 1].append(сейчас)
            }
        }
        var отметки = [[UInt64]](repeating: [], count: 6)
        этапКадра = { отметки[$0].append(DispatchTime.now().uptimeNanoseconds) }
        defer { замерВвода = nil; этапКадра = nil }
        var ожидается = ""
        for номер in 0..<12 {
            for знак in "abcdefghijklmnop".dropFirst(номер) + "abcdefghijklmnop".prefix(номер) {
                ожидается.append(знак)
                времена[0].append(DispatchTime.now().uptimeNanoseconds)
                if предъявление {
                    guard let ascii = знак.asciiValue, (97...112).contains(ascii), let окно = window,
                          let событие = NSEvent.keyEvent(with: .keyDown, location: .zero,
                        modifierFlags: [], timestamp: ProcessInfo.processInfo.systemUptime,
                        windowNumber: окно.windowNumber, context: nil, characters: String(знак),
                        charactersIgnoringModifiers: String(знак), isARepeat: false,
                        keyCode: коды[Int(ascii - 97)])
                    else { throw отказ }
                    окно.sendEvent(событие)
                } else { полоса.вставить(String(знак)) }
            }
            await обработка?.value
            let конец = (номер + 1) * 2
            guard отметки.allSatisfy({ $0.count == конец }) else { print("число кадров", кадров, конец); throw отказ }
            var суммы = [Double]()
            for (от, до) in zip(отметки, отметки.dropFirst()) {
                var нс: UInt64 = 0
                for i in (конец - 2)..<конец {
                    guard до[i] >= от[i] else { throw отказ }
                    нс += до[i] - от[i]
                }
                суммы.append(Double(нс) / 1e6)
            }
            print("Этапы кадра, серия", номер + 1, "графемы проекция план растр чтение, мс", суммы)
            guard полоса.string == ожидается, редакцияЗапроса == ожидается.count,
                  полоса.метка != nil, полоса.кадры.last?.2 != nil,
                  времена.allSatisfy({ $0.count == ожидается.count }) else { throw отказ }
            if предъявление {
                let поколение = полоса.поколение
                for _ in 0..<500 {
                    if полоса.показ?.номер == поколение { break }
                    try await Task.sleep(for: .milliseconds(10))
                }
                guard let показ = полоса.показ, показ.номер == поколение,
                      window?.occlusionState.contains(.visible) == true,
                      let ввод = времена[0].last, let кадр = времена[3].last,
                      показ.время >= кадр else { throw отказ }
                let задержка = Double(показ.время - ввод) / 1e6
                задержки.append(задержка)
                print("Metal", номер + 1, "из 12, мс", задержка, "после кадра", Double(показ.время - кадр) / 1e6)
            }
        }
        let повтор = try await Self.сверитьИсторию(журнал, поток: поток).снимок
        guard повтор == снимок, журнал.количествоЗаписей == 192 else { throw отказ }
        for (имя, от, до) in [("очередь", 0, 1), ("приём", 1, 2), ("после приёма до кадра", 2, 3), ("всего", 0, 3)] {
            let мс = времена[0].indices.map { Double(времена[до][$0] - времена[от][$0]) / 1e6 }
            let ряд = мс.sorted()
            print(имя, "мс p50 p95 max первая последняя", ряд[95], ряд[182], ряд[191], мс[15], мс[191])
        }
        let первые = stride(from: 7, to: 16, by: 8).map { Double(времена[3][$0] - времена[2][$0]) / 1e6 }
        print("Первые два кадра после приёма последнего символа группы, мс", первые)
        print("Подготовок показа Metal", подготовокПоказа)
        print("Кадров серии", кадров)
        if предъявление {
            guard задержки.count == 12 else { throw отказ }
            print("Metal, последние клавиши, мс p50 p95", задержки.sorted()[5], задержки.sorted()[11])
        }
        guard подготовокПоказа == 1, кадров == 24 else { throw отказ }
    }

    func проверитьLEAP() async throws {
        let префикс = String(repeating: "q", count: 253) + "е\u{308}Z"
        if let журнал, журнал.количествоЗаписей > 0 {
            let повтор = try await Self.сверитьИсторию(журнал, поток: поток)
            guard повтор.снимок == снимок, Self.позиция(снимок) == 257,
                  полоса.string.utf8.elementsEqual((префикс + "xе\u{308}AB AC AB").utf8)
            else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
            print("FUMA:UNIX:LEAP:REPLAY:257:OK")
            return
        }
        полоса.вставить("AB AC AB")
        поставитьВОчередь(.отчёты([(3, 3)]))
        await обработка?.value
        let редакция = редакцияЗапроса
        let отказ = ПотокВводаFUMOS.Отказ.неверныйОтвет
        func событие(_ код: UInt16, _ знак: String = "", _ нажата: Bool = true) throws {
            let тип: NSEvent.EventType = знак.isEmpty ? .flagsChanged : .keyDown
            guard let ввод = NSEvent.keyEvent(with: тип, location: .zero,
                modifierFlags: нажата ? [.command, .shift] : [], timestamp: 0,
                windowNumber: window?.windowNumber ?? 0, context: nil,
                characters: знак, charactersIgnoringModifiers: знак, isARepeat: false, keyCode: код)
            else { throw отказ }
            if знак.isEmpty { полоса.flagsChanged(with: ввод) }
            else if !полоса.performKeyEquivalent(with: ввод) { throw отказ }
        }
        for (код, адрес) in [(UInt16(54), 6), (UInt16(55), 0)] {
            try событие(код)
            try событие(0, "A")
            try событие(6, "Z")
            try событие(51, "\u{7f}")
            try событие(11, "B")
            await обработка?.value
            guard полоса.выделение == NSRange(location: адрес, length: 2),
                  полоса.метка != nil, полоса.кадры.first?.2 != nil else { throw отказ }
            try событие(код, "", false)
            await обработка?.value
            guard Int(снимок[468]) == адрес + 1, редакцияЗапроса == редакция,
                  полоса.string == "AB AC AB" else { throw отказ }
        }
        try событие(54)
        try событие(0, "A")
        полоса.отменитьПоиск()
        await обработка?.value
        guard снимок[468] == 1, сеанс == nil, полоса.выделение.length == 0,
              редакцияЗапроса == редакция else { throw отказ }
        полоса.вставить("xе\u{308}")
        поставитьВОчередь(.отчёты([(3, 0)]))
        await обработка?.value
        let до = редакцияЗапроса
        try событие(54)
        try событие(50, "ё")
        await обработка?.value
        guard полоса.выделение == NSRange(location: 1, length: 2) else { throw отказ }
        try событие(54, "", false)
        await обработка?.value
        guard снимок[468] == 2, редакцияЗапроса == до else { throw отказ }
        let хвост = полоса.string
        поставитьВОчередь(.отчёты([(3, 0)]))
        полоса.вставить(префикс)
        поставитьВОчередь(.отчёты([(3, 0)]))
        await обработка?.value
        let версия = редакцияЗапроса
        for (знаки, диапазон, байт) in [(["ё", "Z"], NSRange(location: 253, length: 3), 253),
                                          (["Z"], NSRange(location: 255, length: 1), 257)] {
            try событие(54)
            for знак in знаки { try событие(знак == "ё" ? 50 : 6, знак) }
            await обработка?.value
            guard полоса.выделение == диапазон else { throw отказ }
            try событие(54, "", false)
            await обработка?.value
            guard Self.позиция(снимок) == байт, редакцияЗапроса == версия,
                  полоса.string.utf8.elementsEqual((префикс + хвост).utf8) else { throw отказ }
        }
        print("FUMA:UNIX:LEAP:UTF8:257:OK")
    }

    func проверитьПределПолосы(предъявление: Bool = false) async throws {
        let итог = String(repeating: "x", count: 253) + "yx" + String(repeating: "я", count: 300) + "\n"
        if let журнал, журнал.количествоЗаписей > 0 {
            let повтор = try await Self.сверитьИсторию(журнал, поток: поток)
            guard !предъявление, повтор.снимок == снимок, Self.позиция(снимок) == 257,
                  полоса.string.utf8.elementsEqual(итог.utf8)
            else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
            await поток.закрыть()
            print("FUMA:UNIX:INPUT:CAPACITY:REPLAY:OK \(итог.utf8.count)")
            return
        }
        if предъявление {
            for _ in 0..<40 {
                if window?.occlusionState.contains(.visible) == true, полоса.нарисована { break }
                try await Task.sleep(for: .milliseconds(100))
            }
            guard window?.occlusionState.contains(.visible) == true, полоса.нарисована
            else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
        }
        предъявитьРезультат((NSImage(size: .init(width: 1, height: 1)), nil, nil), редакция: 1, формат: "image/png")
        func виднаСтрока() throws {
            guard let каретка = полоса.прямоугольникКаретки(),
                  полоса.visibleRect.contains(каретка.insetBy(dx: 0, dy: -10)) else {
                throw ПотокВводаFUMOS.Отказ.неверныйОтвет
            }
        }
        guard областьВвода.frame.height > 160, областьВвода.frame.width < 720,
              областьВвода.frame.midX == 360 else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
        func жест(_ область: NSView, _ шаг: Int32, поперёк: Int32 = 0, инерция: Bool = false) throws {
            guard let cg = CGEvent(scrollWheelEvent2Source: nil, units: .pixel, wheelCount: 2,
                                   wheel1: шаг, wheel2: поперёк, wheel3: 0)
            else { throw ПотокВводаFUMOS.Отказ.неверныйЗапрос }
            if инерция { cg.setIntegerValueField(.scrollWheelEventMomentumPhase, value: 2) }
            guard let событие = NSEvent(cgEvent: cg), событие.hasPreciseScrollingDeltas,
                  !инерция || событие.momentumPhase == .changed
            else { throw ПотокВводаFUMOS.Отказ.неверныйЗапрос }
            область.scrollWheel(with: событие)
        }
        let длинный = String(repeating: "abc\n", count: 76) + "xyz"
        предъявитьРезультат((try кадрТекстаMetal(длинный), длинный, nil), редакция: 2, формат: "text/plain")
        guard лента.frame.height > 2048, лента.visibleRect.minY == 0 else {
            throw ПотокВводаFUMOS.Отказ.неверныйОтвет
        }
        try жест(результатХолста, -80)
        guard лента.visibleRect.minY > 0 else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
        // CGEvent округляет пиксельные дельты. Здесь проверяем дробные значения на границе NSEvent.
        final class ДробнаяПрокрутка: NSEvent {
            override var hasPreciseScrollingDeltas: Bool { true }
            override var scrollingDeltaY: CGFloat { -0.25 }
        }
        let положение = лента.frame.minY
        for четверть in 1...4 {
            результатХолста.scrollWheel(with: ДробнаяПрокрутка())
            guard лента.frame.minY == положение - CGFloat(четверть) / 4
            else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
        }
        let послеЖеста = лента.visibleRect.minY
        try жест(результатХолста, 0, поперёк: 40)
        guard лента.visibleRect.minY == послеЖеста else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
        try жест(результатХолста, -40, инерция: true)
        guard лента.visibleRect.minY == послеЖеста + 40 else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
        try жест(результатХолста, -3000)
        let конецХолста = лента.visibleRect.minY
        try жест(результатХолста, -40, инерция: true)
        guard лента.visibleRect.minY == конецХолста else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
        guard конецХолста > 400, текстРезультатаХолста == длинный,
              результатХолста.convert(результатХолста.bounds, to: window?.contentView).minY >= областьВвода.frame.maxY,
              let снимокЛенты = результатХолста.image?.cgImage(forProposedRect: nil, context: nil, hints: nil),
              результатХолста.image?.size == NSSize(width: 720, height: 2204),
              let буфер = CGContext(data: nil, width: 720, height: 2204, bitsPerComponent: 8,
                bytesPerRow: 720 * 4, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: Self.форматПикселей.rawValue),
              let данные = буфер.data
        else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
        буфер.draw(снимокЛенты, in: CGRect(x: 0, y: 0, width: 720, height: 2204))
        let пиксели = данные.assumingMemoryBound(to: UInt8.self)
        for номер in [0, 70, 71, 76] {
            let начало = (24 + номер * 28) * буфер.bytesPerRow
            let конец = начало + 24 * буфер.bytesPerRow
            guard stride(from: начало, to: конец, by: 4).contains(where: {
                пиксели[$0] != пиксели[начало] || пиксели[$0 + 1] != пиксели[начало + 1]
            }) else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
        }
        guard window?.firstResponder === полоса else {
            throw ПотокВводаFUMOS.Отказ.неверныйОтвет
        }
        let строки = String(repeating: "abc\n", count: 42)
        полоса.string = строки
        полоса.позицияКаретки = строки.utf16.count
        try виднаСтрока()
        guard полоса.кадры.count == 3 else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
        let низВвода = полоса.visibleRect.minY
        try жест(полоса, 60)
        guard полоса.visibleRect.minY < низВвода, лента.visibleRect.minY == конецХолста,
              полоса.string == строки else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
        for размер in [NSSize(width: 1728, height: 1117), NSSize(width: 500, height: 370)] {
            window?.setContentSize(размер)
            разложитьПолосу()
            guard let рамка = window?.contentView?.bounds, рамка.contains(областьВвода.frame),
                  областьВвода.frame.width <= 1200, abs(областьВвода.frame.midX - рамка.midX) < 1,
                  областьВвода.frame.minY >= 12 else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
            try виднаСтрока()
        }
        полоса.позицияКаретки = 0
        try виднаСтрока()
        полоса.string = ""
        полоса.позицияКаретки = 0
        for _ in 0..<8 { полоса.вставить(String(repeating: "x", count: 30)) }
        полоса.вставить(String(repeating: "x", count: 14))
        await обработка?.value
        try виднаСтрока()
        guard полоса.string == String(repeating: "x", count: 254), снимок[468] == 255, снимок[470] == 1
        else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
        полоса.каретка?(.удалить)
        полоса.вставить("y")
        полоса.вставить("x")
        await обработка?.value
        guard полоса.string == String(repeating: "x", count: 253) + "yx" else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
        let основание = снимок
        let записей = журнал?.количествоЗаписей
        передЗаписью = { throw POSIXError(.ENOSPC) }
        полоса.вставить(String(repeating: "я", count: 300))
        await обработка?.value
        повторитьЗапросCodex()
        await обработка?.value
        await завершитьВвод()
        guard !завершение else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
        передЗаписью = nil
        guard отложеннаяЗапись != nil, !повторCodex.isHidden, снимок == основание, журнал?.количествоЗаписей == записей, !очередь.isEmpty
        else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
        полоса.отправитьКлавишу(40)
        полоса.вставить("е\u{308}")
        await обработка?.value
        полоса.каретка?(.удалить)
        await обработка?.value
        guard полоса.string == итог else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
        поставитьВОчередь(.отчёты([(3, 257)]))
        полоса.вставить("猫")
        await обработка?.value
        guard полоса.string == String(repeating: "x", count: 253) + "yxя猫" + String(repeating: "я", count: 299) + "\n"
        else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
        полоса.каретка?(.удалить)
        await обработка?.value
        guard полоса.string == итог, Self.позиция(снимок) == 257 else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
        if let журнал {
            let повтор = try await Self.сверитьИсторию(журнал, поток: поток)
            guard повтор.снимок == снимок, try Self.прочитатьСнимок(повтор.снимок).текст.utf8.elementsEqual(итог.utf8) else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
        }
        await поток.закрыть()
        if !предъявление { print("FUMA:UNIX:INPUT:CAPACITY:OK \(итог.utf8.count)") }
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
                     вниз: Bool = true, повтор: Bool = false, цель: Полоса? = nil) throws {
            guard let событие = NSEvent.keyEvent(with: вниз ? .keyDown : .keyUp, location: .zero,
                modifierFlags: флаги, timestamp: 0, windowNumber: 0, context: nil,
                characters: текст, charactersIgnoringModifiers: текст, isARepeat: повтор, keyCode: UInt16(код))
            else { throw ПотокВводаFUMOS.Отказ.неверныйЗапрос }
            let получатель = цель ?? полоса
            if вниз { получатель.keyDown(with: событие) } else { получатель.keyUp(with: событие) }
        }
        if предъявление, журнал?.количествоЗаписей ?? 0 > 0 {
            try проверитьВосстановление()
            guard let окно = window, окно.firstResponder === полоса,
                  let ввод = NSEvent.keyEvent(with: .keyDown, location: .zero, modifierFlags: [],
                    timestamp: 0, windowNumber: окно.windowNumber, context: nil,
                    characters: "x", charactersIgnoringModifiers: "x", isARepeat: false, keyCode: UInt16(kVK_ANSI_X))
            else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
            окно.sendEvent(ввод)
            await обработка?.value
            guard полоса.string == "A\na\nx" else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
            FileHandle.standardOutput.write(Data("FUMA:UNIX:INPUT:REOPEN:OK\n".utf8))
            окно.performClose(nil)
            return
        }
        let проба = Полоса(frame: .zero)
        var удалений = 0
        проба.каретка = { if case .удалить = $0 { удалений += 1 } }
        try клавиша(kVK_Delete, "\u{7f}", цель: проба)
        try клавиша(kVK_Delete, "\u{7f}", повтор: true, цель: проба)
        guard удалений == 1 else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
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

        режимНабора.selectItem(at: 1)
        выбратьТренировку()
        try клавиша(kVK_ANSI_A, "A", .shift)
        try клавиша(kVK_ANSI_A, "A", .shift, повтор: true)
        try клавиша(kVK_Space, " ")
        let левыйCommand = NSEvent.ModifierFlags(rawValue:
            NSEvent.ModifierFlags.command.rawValue | UInt(NX_DEVICELCMDKEYMASK))
        try клавиша(kVK_ANSI_J, "j", левыйCommand)
        try клавиша(kVK_Space, " ", вниз: false)
        await обработка?.value
        guard window?.title == "FUMOS — Вводов 1 · Удалений 0" else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
        режимНабора.selectItem(at: 0)
        выбратьТренировку()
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
        режимНабора.selectItem(at: 3)
        выбратьТренировку()
        try клавиша(kVK_ANSI_A, "a")
        try клавиша(kVK_ANSI_4, "4")
        try клавиша(kVK_ANSI_J, "∆", .option)
        await обработка?.value
        guard полоса.string == "A\na44", полоса.drawsBackground else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
        guard показатели == [3,0,3,1,0,0], подсказкаНабора.stringValue.hasSuffix("«m»")
        else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
        try клавиша(kVK_Delete, "\u{7f}")
        try клавиша(kVK_Delete, "\u{7f}")
        await обработка?.value
        guard показатели == [3,2,3,1,0,0], подсказкаНабора.stringValue.hasSuffix("пробел")
        else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
        try клавиша(kVK_ANSI_E, "e\u{301}")
        режимНабора.selectItem(at: 2)
        выбратьТренировку()
        await обработка?.value
        guard показатели == [0,0,0,0,0,0], подсказкаНабора.stringValue.hasSuffix("«а»")
        else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
        режимНабора.selectItem(at: 0)
        выбратьТренировку()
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

    private final class Полоса: NSView {
        override var isFlipped: Bool { true }
        override var acceptsFirstResponder: Bool { true }
        var string = ""
        var drawsBackground = true { didSet { needsDisplay = true } }
        var выделение = NSRange(location: 0, length: 0)
        var поколение = 0
        var показ: (номер: Int, время: UInt64)?
        var подготовить: ((Полоса) -> Void)?
        var кадры: [(NSRect, NSImage, NSImage?)] = []
        var точки: [(адрес: Int, место: NSRect)] = []
        var метка: NSRect?
        var высотаТекста = 0
        var ширина = 720
        func setSelectedRange(_ диапазон: NSRange) { выделение = диапазон }

        static let цветХолста = NSColor(srgbRed: 24 / 255, green: 38 / 255, blue: 53 / 255, alpha: 1)

        struct Назначение: Decodable {
            let операция: String
            let текст: String
        }

        var слойОпции: [Int: Назначение] = [:]
        var принять: (([(UInt64, UInt64)]) -> Void)?
        var каретка: ((КомандаКаретки) -> Void)?
        var указать: ((Int) -> Void)?

        var жест: ((Жест) -> Void)?
        private var команда: UInt16?

        func отменитьПоиск() {
            if команда != nil { жест?(.отменить) }
            команда = nil
            ждётПробел = false
        }

        override func flagsChanged(with event: NSEvent) {
            let код = event.keyCode
            guard код == 55 || код == 54 else { super.flagsChanged(with: event); return }
            if !event.modifierFlags.contains(.command) || команда == код {
                if команда != nil { жест?(.принять) }
                команда = nil
            } else if команда == nil && !ждётПробел {
                команда = код
                жест?(.начать(код == 55 ? -1 : 1))
            }
        }

        override func performKeyEquivalent(with event: NSEvent) -> Bool {
            if window?.firstResponder === self && обработатьКоманду(event) { return true }
            return super.performKeyEquivalent(with: event)
        }

        private func обработатьКоманду(_ event: NSEvent) -> Bool {
            if event.type == .keyDown && event.isARepeat { return true }
            guard event.type == .keyDown, event.modifierFlags.contains(.command) else { return false }
            if ждётПробел && event.keyCode == kVK_ANSI_J &&
                event.modifierFlags.rawValue & UInt(NX_DEVICELCMDKEYMASK) != 0 {
                ждётПробел = false
                переносАккордом()
                return true
            }
            guard команда != nil else { return false }
            switch Int(event.keyCode) {
            case kVK_Return, kVK_ANSI_KeypadEnter, kVK_Escape:
                отменитьПоиск()
                отправитьКлавишу(event.keyCode == kVK_Escape ? 41 : 40)
            case kVK_Delete: жест?(.стереть)
            case kVK_ANSI_Q, kVK_ANSI_W: return false
            default:
                guard !event.modifierFlags.contains(.control) else { return false }
                let знак: String
                if event.modifierFlags.contains(.option) {
                    guard let код = ФизическаяКлавиатураMac.кодHID(event.keyCode),
                          let действие = слойОпции[код], действие.операция == "вставить" else { return true }
                    знак = действие.текст
                } else {
                    знак = event.charactersIgnoringModifiers ?? event.characters ?? ""
                }
                guard let первый = знак.unicodeScalars.first, первый.value >= 32,
                      !(0xf700...0xf8ff).contains(первый.value) else { return false }
                жест?(.добавить(знак))
            }
            return true
        }

        override func mouseDown(with event: NSEvent) {
            отменитьПоиск()
            guard позицияКаретки != nil else { return }
            let точка = convert(event.locationInWindow, from: nil)
            let строка = точки.filter { $0.место.minY <= точка.y && точка.y < $0.место.maxY }
            if let цель = строка.min(by: { abs($0.место.minX - точка.x) < abs($1.место.minX - точка.x) }) {
                указать?(цель.адрес)
            }
        }
        private var ждётПробел = false
        private(set) var моментКлавиши: TimeInterval?
        private(set) var нарисована = false
        private var видимаКаретка = true
        private var таймерКаретки: Timer?
        var позицияКаретки: Int? = 0 {
            didSet {
                показатьКаретку()
                обновитьМигание()
            }
        }

        func показатьКаретку() {
            guard let область = superview as? Прокрутка else { return }
            ширина = min(2048, max(96, Int(область.bounds.width)))
            поколение += 1
            резервныйКадр = false
            высотаТекста = 0
            страницы.removeAll()
            кадры.removeAll()
            точки.removeAll()
            метка = nil
            if позицияКаретки != nil { подготовить?(self) }
            setFrameSize(.init(width: область.bounds.width,
                height: max(область.bounds.height, CGFloat(высотаТекста))))
            var y = -frame.minY
            if let метка {
                y = max(метка.maxY + 16 - область.bounds.height, min(y, метка.minY - 16))
            }
            область.сместить(y)
            needsDisplay = true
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
            setNeedsDisplay(каретка.insetBy(dx: -48, dy: -20))
        }

        func проверитьРастрКаретки() throws {
            снимаетсяРастр = true
            defer { снимаетсяРастр = false }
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

        func прямоугольникКаретки() -> NSRect? { метка }

        private let экран = CAMetalLayer()
        var очередьПоказа: (any MTLCommandQueue)?
        var страницы: [(основа: any MTLTexture, скрыта: (any MTLTexture)?)] = []
        private var запрос = 0
        private var снимаетсяРастр = false
        private var резервныйКадр = false

        private func вывестиНаЭкран() -> Bool {
            guard drawsBackground, let окно = window, окно.isVisible,
                  окно.occlusionState.contains(.visible), let слой = layer,
                  let очередь = очередьПоказа, !страницы.isEmpty, страницы.count == кадры.count
            else { return false }
            let область = visibleRect.integral.intersection(bounds)
            let ширина = Int(область.width), высота = Int(область.height)
            guard ширина > 0, высота > 0, ширина <= 16384, высота <= 16384 else { return false }
            CATransaction.begin()
            CATransaction.setDisableActions(true)
            defer { CATransaction.commit() }
            if экран.superlayer == nil {
                экран.presentsWithTransaction = true
                экран.framebufferOnly = false
                экран.pixelFormat = .bgra8Unorm
                слой.addSublayer(экран)
            }
            if экран.device?.registryID != очередь.device.registryID { экран.device = очередь.device }
            экран.frame = convertToLayer(область)
            let размер = CGSize(width: ширина, height: высота)
            if экран.drawableSize != размер { экран.drawableSize = размер }
            guard let полотно = экран.nextDrawable(), let команда = очередь.makeCommandBuffer(),
                  полотно.texture.width == ширина, полотно.texture.height == высота else { return false }
            let фон = MTLRenderPassDescriptor()
            фон.colorAttachments[0].texture = полотно.texture
            фон.colorAttachments[0].loadAction = .clear
            фон.colorAttachments[0].storeAction = .store
            фон.colorAttachments[0].clearColor = MTLClearColorMake(0, 0, 0, 1)
            guard let очистка = команда.makeRenderCommandEncoder(descriptor: фон) else { return false }
            очистка.endEncoding()
            guard let перенос = команда.makeBlitCommandEncoder() else { return false }
            for (кадр, пара) in zip(кадры, страницы) {
                let источник = видимаКаретка ? пара.основа : (пара.скрыта ?? пара.основа)
                let часть = кадр.0.insetBy(dx: 0, dy: 24).intersection(область)
                guard !часть.isEmpty else { continue }
                перенос.copy(from: источник, sourceSlice: 0, sourceLevel: 0,
                    sourceOrigin: .init(x: Int(часть.minX), y: Int(часть.minY - кадр.0.minY), z: 0),
                    sourceSize: .init(width: Int(часть.width), height: Int(часть.height), depth: 1),
                    to: полотно.texture, destinationSlice: 0, destinationLevel: 0,
                    destinationOrigin: .init(x: Int(часть.minX - область.minX), y: Int(часть.minY - область.minY), z: 0))
            }
            перенос.endEncoding()
            let номер = поколение, отправка = запрос
            полотно.addPresentedHandler { [weak self] результат in
                let время = результат.presentedTime
                Task { @MainActor in
                    guard let self, self.поколение == номер else { return }
                    guard время.isFinite, время > 0 else {
                        if self.запрос == отправка {
                            self.экран.isHidden = true
                            self.резервныйКадр = true
                            self.needsDisplay = true
                        }
                        return
                    }
                    if self.показ?.номер != номер {
                        self.показ = (номер, UInt64(время * 1e9))
                    }
                }
            }
            экран.isHidden = false
            команда.commit()
            команда.waitUntilScheduled()
            полотно.present()
            return true
        }

        override func draw(_ dirtyRect: NSRect) {
            нарисована = true
            if !снимаетсяРастр {
                запрос += 1
                let резерв = резервныйКадр
                резервныйКадр = false
                if !резерв && вывестиНаЭкран() { return }
                экран.isHidden = true
            }
            guard drawsBackground else { return }
            NSColor.black.setFill()
            dirtyRect.fill()
            for (рамка, кадр, безМетки) in кадры where рамка.intersects(dirtyRect) {
                let снимок = видимаКаретка ? кадр : (безМетки ?? кадр)
                NSGraphicsContext.saveGraphicsState()
                NSGraphicsContext.current?.cgContext.clip(to: рамка.insetBy(dx: 0, dy: 24))
                снимок.draw(in: рамка, from: .zero, operation: .copy, fraction: 1, respectFlipped: true, hints: nil)
                NSGraphicsContext.restoreGraphicsState()
            }
        }

        func вставить(_ текст: String) {
            let скаляры = текст.unicodeScalars
            guard !скаляры.isEmpty,
                  скаляры.allSatisfy({ $0.value >= 32 && !(0x7f...0x9f).contains($0.value) &&
                      !(0xf700...0xf8ff).contains($0.value) }) else { return }
            var пакет: [(UInt64, UInt64)] = []
            for знак in скаляры {
                пакет.append((2, UInt64(знак.value)))
                if пакет.count == 30 { принять?(пакет); пакет.removeAll(keepingCapacity: true) }
            }
            if !пакет.isEmpty { принять?(пакет) }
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
            моментКлавиши = event.timestamp
            defer { моментКлавиши = nil }
            if обработатьКоманду(event) { return }
            if команда != nil && !event.modifierFlags.contains(.command) { отменитьПоиск() }
            if event.keyCode == kVK_Space && !event.modifierFlags.contains(.command) {
                ждётПробел = true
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
            моментКлавиши = event.timestamp
            defer { моментКлавиши = nil }
            if event.keyCode == kVK_Space && ждётПробел {
                ждётПробел = false
                вставить(" ")
            }
        }

        override func resignFirstResponder() -> Bool {
            ждётПробел = false
            отменитьПоиск()
            return super.resignFirstResponder()
        }
    }
}
