import AppKit
import Carbon.HIToolbox
import IOKit.hidsystem
import Darwin
import os
import CryptoKit
import Foundation
import FUMStructuringOperatorMemory
import MetalKit
import Combine
import ИсторияВерсий
import КонтейнерНаблюдений

private enum РежимОкна: String {
    case обычный
    case грамматическийПеренос = "--проверка-грамматического-переноса"
    case целыйЛист = "--проверка-целого-листа"
    case бустрофедон = "--проверка-бустрофедона"
    case восстановление = "--проверка-восстановления-набора"
    case фон = "--проверка-фонового-режима"
    case показ = "--проверка-предъявления"
    case клавиша = "--проверка-физической-клавиши"
    case переносПоШирине = "--проверка-стрелок-при-переносе"
    case правило = "--проверка-правила-ввода"
    case отладочныйMCP = "--отладочный-mcp"
    case проверкаMCP = "--проверка-отладочного-mcp"

    init(_ аргументы: [String]) {
        self = аргументы.dropFirst().first.flatMap(Self.init(rawValue:)) ?? .обычный
    }

    var ширинаПроверкиПереноса: Int? {
        switch self {
        case .бустрофедон: 200
        case .переносПоШирине: 48
        case .грамматическийПеренос: 220
        default: nil
        }
    }
    var проверкаФизическойКлавиши: Bool { self == .клавиша || self == .переносПоШирине }
    var проверкаКлавиатуры: Bool { проверкаФизическойКлавиши || self == .правило }
    var синтетическийВвод: Bool { проверкаКлавиатуры || self == .бустрофедон || self == .восстановление || self == .проверкаMCP || self == .целыйЛист }
    var проверяетПоказ: Bool { self == .показ || self == .восстановление || self == .бустрофедон || self == .целыйЛист || self == .грамматическийПеренос || проверкаКлавиатуры }
    var используетMCP: Bool { self == .отладочныйMCP || self == .проверкаMCP }
}

@MainActor
enum ОкноТекстаFUMA {
    static func main(вход: [String] = CommandLine.arguments) {
        let приложение = NSApplication.shared
        let безАктивации = вход.last == "--без-активации" &&
            [РежимОкна.восстановление, .проверкаMCP].contains(РежимОкна(вход))
        приложение.setActivationPolicy(безАктивации ? .accessory : .regular)
        do {
            var аргументы = вход
            if безАктивации { аргументы.removeLast() }
            let читатьДоску = аргументы.last == "--разрешить-чтение-доски"
            if читатьДоску { аргументы.removeLast() }
            var замена: String?
            if аргументы.count >= 3, аргументы[аргументы.count - 2] == "--заменить-лист" {
                замена = аргументы.removeLast()
                аргументы.removeLast()
            }
            let сеанс = try СеансОкнаТекста(аргументы: аргументы)
            if let замена, !сеанс.заменитьЛист(замена) { throw NSError(domain: "Замена листа", code: #line) }
            сеанс.безАктивации = безАктивации
            let контроллер = ПоверхностьТекста(сеанс: сеанс, читатьДоску: читатьДоску)
            приложение.delegate = контроллер
            let процесс = ProcessInfo.processInfo
            let активность = сеанс.изолированнаяПроверкаMCP &&
                процесс.environment["FUMA_MEASURE_USER_ACTIVITY"] == "1"
                ? процесс.beginActivity(options: .userInitiatedAllowingIdleSystemSleep, reason: "FUMA input measurement")
                : nil
            defer { if let активность { процесс.endActivity(активность) } }
            if активность != nil {
                FileHandle.standardError.write(Data("Замер с активностью процесса\n".utf8))
            }
            приложение.run()
            withExtendedLifetime(контроллер) {}
        } catch {
            let сообщение = "Ошибка запуска редактора FUMA: \(error)"
            if РежимОкна(вход) == .обычный {
                let окно = NSAlert()
                окно.messageText = сообщение
                окно.runModal()
            } else {
                try? FileHandle.standardError.write(contentsOf: Data((сообщение + "\n").utf8))
                exit(2)
            }
        }
    }
}

@MainActor
final class СеансОкнаТекста: ObservableObject {
    let наблюдениеУказателя = НаблюдениеУказателя()
    private let пределОтветов = ProcessInfo.processInfo.environment["FUMA_POINTER_RESPONSE_LIMIT"].flatMap(Int.init).flatMap { $0 > 0 ? $0 : nil }
    enum Раскладка: String, CaseIterable {
        case дворак = "dvorak"
        case латиница = "qwerty"
        case кириллица = "cyrillic"

        var файл: String {
            switch self {
            case .дворак: "дворак"
            case .латиница: "латиница"
            case .кириллица: "кириллица"
            }
        }
    }

    private enum Отказ: Error {
        case нуженПутьКРепозиторию
        case нуженАбсолютныйКаталогИсторииВнеРепозитория
        case проверкаВводаТребуетПустогоСеанса
        case проверкаБустрофедона(String)
        case проверкаВосстановления
        case проверкаКоманд(String)
    }

    @Published private var строка: РендерСтрокиMetal.КадрСтроки
    @Published private(set) var состояние = "Первый кадр"
    @Published private(set) var состояниеПоказа = ""
    @Published private(set) var отказЗаписиИстории: String?
    @Published private(set) var отказИсторииПоказа = false
    private(set) var раскладка = Раскладка.дворак
    @Published private(set) var ширинаПолотна = 640
    @Published private(set) var высотаПолотна = 110

    var кадр: РастрMetal.Кадр { строка.растр }
    var размерРаскладки: (ширина: Int, высота: Int) { (строка.размерОкна.x, строка.размерОкна.y) }
    var расположение: РасположениеСтрокиFUMA { строка.расположение }
    var поиск: ПоискLEAPFUMA? { память.поиск }
    var текстДляДоступности: String { текстВиден ? память.текст.текст : "" }
    var номерВерсии: Int { редактор.номерВерсии }
    var ссылкаНаВерсию: СсылкаНаВерсиюFUMA? { редактор.ссылкаНаВерсию }
    var ревизияРедактора: РевизияРедактораFUMA { редактор.ревизия }
    var безАктивации = false
    var активаций = 0
    var обычноеОкно: Bool { режим == .обычный }
    var проверкаЦелогоЛиста: Bool { режим == .целыйЛист }
    var проверкаБустрофедона: Bool { режим == .бустрофедон }
    var проверкаФона: Bool { режим == .фон }
    var сохраняетСеансБезОкна: Bool { обычноеОкно || проверкаФона }
    var листПроверкиФона: UUID? { проверкаФона ? память.лист : nil }
    func проверитьЧтениеДоски() throws { try редактор.проверитьЧтениеДоски() }
    func наблюдатьДоску() throws -> РедакторСИсториейFUMA.Поток { try редактор.наблюдать() }
    var можноОтменить: Bool { редактор.можноОтменить }
    var можноПовторить: Bool { редактор.можноПовторить }
    var продолжения: [ХранилищеВерсийFUMA<СнимокТекстовогоРедактораFUMA>.Версия] { редактор.продолжения }

    private static let ширина = 640
    private static let высота = 110
    private var ожидаемыйРазмер = (ширина: 640, высота: 110)
    private var растр: РендерСтрокиMetal
    private let загрузитьРастр: (String) throws -> РендерСтрокиMetal
    let определениеОбластейВнимания: Data
    let определениеВидимыхСтрок: Data
    let определениеРазбиения: Data
    let ожиданиеДоски: ОпределениеОператора
    private let операторВремени: ОпределениеОператора
    let показ: ПредъявлениеМаскиMetal
    private(set) var слойСцены: (any MTLTexture)?
    private let снимокСлояСцены: СнимокСлояСцены?
    private let переходСцены: ОпределениеОператора?
    private let журналКнопкиСцены: ЖурналКнопкиСцены?
    private(set) var редакцияСцены = 0

    var кнопкаСцены: СнимокСлояСцены.КнопкаСцены? { снимокСлояСцены?.кнопка }

    private let таблицы: [Раскладка: ТаблицаКлавишFUMA]
    private let графЛистов: ОпределениеОператора?
     private var текстВиден = true
    var разделение: РазделениеПоверхностиFUMA { обычноеОкно && текстВиден ? .штатное : .нет }
    private var кадрХолста: РендерСтрокиMetal.КадрСтроки?
    private var маршрутKeyboard: МаршрутKeyboardFUMA?
    private var аккордПереноса: АккордПереносаFUMA?
    private var ревизияОсновыKeyboard: РевизияРедактораFUMA?
    private let зеркальныеСтроки: Bool
    private let вводТекста: ВводТекстаFUMA
    struct ЗамерЗаписиИстории {
        var записьНс: UInt64 = 0
        var синхронизацияНс: UInt64 = 0
        var синхронизаций = 0
    }

    private let замерыЗаписиИстории: OSAllocatedUnfairLock<ЗамерЗаписиИстории>?
    var замерЗаписиИстории: ЗамерЗаписиИстории? { замерыЗаписиИстории?.withLock { $0 } }

    private let редактор: РедакторСИсториейFUMA
    private let переносПравки: ОпределениеОператора
    private let выборУказателем: ОпределениеОператора
    private let чтение: ОпределениеОператора

    func проверитьОбращение(добавить: Bool) throws -> String {
        guard изолированнаяПроверкаMCP else { throw ОтказИстории.неверныйВход }
        if добавить {
            let поток = try редактор.открытьВнимание(ИсторияВниманияFUMA.местныйПользователь)
            let адрес = try редактор.адресВыборки(0..<1, версия: 0)
            _ = try редактор.просмотреть(адрес, внимание: поток)
        }
        показатьПричины()
        return состояние
    }

    func проверитьКонтекстВнимания(по ревизии: РевизияРедактораFUMA) throws -> Data {
        guard изолированнаяПроверкаMCP else { throw ОтказИстории.неверныйВход }
        let субъект = ИсторияВниманияFUMA.местныйПользователь
        let разделы: Set<СостояниеВниманияFUMA.Раздел> = [.обращение, .причины, .снимок]
        let допуск = РазрешениеЧтенияВниманияFUMA(документ: редактор.документЧтения,
            владелец: субъект, читатель: субъект, разделы: разделы)
        return try каноническиеДанные(редактор.подготовитьКонтекстВнимания(
            читатель: субъект, владелец: субъект, разделы: разделы, допуск: допуск,
            по: ревизии, программой: чтение, журнал: журналПоказа))
    }

    func проверитьЗадержанноеУказание(сеанс: UUID, запись: Int, кадр: Int, x: Int, y: Int) throws -> Data {
        guard изолированнаяПроверкаMCP else { throw ОтказИстории.неверныйВход }
        let внимание = try редактор.открытьВнимание(ИсторияВниманияFUMA.местныйПользователь)
        let ссылка = ИсторияВниманияFUMA.Кадр(запись: запись, сеанс: сеанс, номер: кадр)
        guard let контекст = try редактор.принятьЗадержанноеУказание(ссылка, x: x, y: y,
            внимание: внимание, журнал: журналПоказа) else { throw ОтказИстории.неверныйВход }
        return try контекст.прочитать("выборка", программой: чтение, разрешены: [.выборка])
    }

    func показатьПричины() {
        struct Ответ: Decodable {
            struct Причины: Decodable {
                let достигнуты, недоступны: [String]
            }
            let значение: Причины
        }
        do {
            let субъект = ИсторияВниманияFUMA.местныйПользователь
            let допуск = РазрешениеЧтенияВниманияFUMA(документ: редактор.документЧтения,
                владелец: субъект, читатель: субъект, разделы: [.причины])
            let контекст = try редактор.подготовитьКонтекстВнимания(
                читатель: субъект, владелец: субъект, разделы: [.причины], допуск: допуск,
                по: редактор.ревизия, программой: чтение, журнал: журналПоказа
            )
            guard let номер = контекст.обращение, let данные = контекст.ответы.first?.данные else {
                состояние = "Обращений пока нет"
                return
            }
            let итог = try JSONDecoder().decode(Ответ.self, from: данные).значение
            состояние = "Обращение \(номер) · достигнуто \(итог.достигнуты.count) · недоступно \(итог.недоступны.count)"
        } catch {
            состояние = "Не удалось прочитать причины обращения"
        }
    }
    private let каталогАрхива: URL?
    private var каталогСеанса: URL?
    // Только главный актор ставит записи в очередь. Чтение на нём синхронное
    // и начинается после всех поставленных записей. Писатель не ждёт главного актора.
    private let очередьПоказа = DispatchQueue(label: "FUMA.presentation.log", qos: .userInitiated)
    private var ошибкаОчереди = OSAllocatedUnfairLock(initialState: false)
    private var носительПоказа: OSAllocatedUnfairLock<ЖурналПредъявленияFUMA?> = .init(uncheckedState: nil)
    private var журналПоказа: ЖурналПредъявленияFUMA? {
        get {
            дождатьсяЗаписейПоказа()
            return носительПоказа.withLockUnchecked { $0 }
        }
        set {
            дождатьсяЗаписейПоказа()
            ошибкаОчереди = OSAllocatedUnfairLock(initialState: false)
            носительПоказа = .init(uncheckedState: newValue)
        }
    }

    func дождатьсяЗаписейПоказа() { очередьПоказа.sync {} }
    private var задержатьЗапись = false
    private let проверкаЗаписи = OSAllocatedUnfairLock(initialState: false)
    private var журналРазмеров: ЖурналРазмеровFUMA?
    private let программаРазмеров: Data
    private var первыйКадрСеанса = 0
    private let ревизияСборки: String?
    private var память: ПамятьРедактораFUMA { редактор.память }
    private var подтверждённыйКадр: РендерСтрокиMetal.КадрСтроки
    private var номерСобытия = 0
    private struct НаблюдениеБустрофедона: Encodable {
        let строки: [РасположениеСтрокиFUMA.ПолосаСтроки]
        let выделение: Range<Int>
        let png: Data
    }

    private var наблюденияБустрофедона: [НаблюдениеБустрофедона] = []
    private var проверочноеНажатие = false
    private struct ФизическоеУказание {
        let кадр, запись, позиция, событие: Int
        let ревизия: РевизияРедактораFUMA
        var принято = false
    }
    private var физическоеУказание: ФизическоеУказание?
    var удерживаетПроверочныйПоказ: Bool { физическоеУказание?.принято == false }
    private static let строкиПроверкиЛиста = 420
    private var ожидаемоеВыделениеЛиста: Range<Int>?
    private var высотаДоСжатияЛиста: Int?
    private var высотаПослеСжатияЛиста: Int?
    private var текстПослеКлавишЛиста: String?
    private enum ПроверкаПолногоЭкрана {
        case вход(оконная: CGSize, кадр: Int)
        case выход(оконная: CGSize, полныйКадр: Int)
    }
    private var переходПолногоЭкрана: ПроверкаПолногоЭкрана?
    private var версияПрежнегоЛиста: (ссылка: СсылкаНаВерсиюFUMA, лист: UUID, текст: String, послеReturn: String)?
    private(set) var номерКадра = 1
    private var предъявление: (квитанция: КвитанцияПоказаMetal, запись: Int?, версия: СсылкаНаВерсиюFUMA?,
        сцена: ПредъявлениеFUMA.СценаСтроки, контуры: РастрMetal.ИсточникКонтуров?)?
    var номерПредъявленногоКадра: Int? { предъявление?.квитанция.номерКадра }
    private let режим: РежимОкна
    private var проверкаКлавиши = ПроверкаФизическойКлавиши()
    private var обслуживаетMCP = false
    private var проверкаПравила: ПроверкаПравилаВвода?
    private weak var проверочнаяПоверхность: MTKView?
    var проверочнаяПоверхностьПодключена: Bool {
        guard let вид = проверочнаяПоверхность else { return false }
        return вид.window != nil && !вид.isHiddenOrHasHiddenAncestor
    }

    var запроситьКадр: (() -> Void)?
    var открытьПолноэкранныйХолст: (() -> Void)?
    var синтетическийВвод: Bool { режим.синтетическийВвод }
    var высотаПроверкиКлавиши: CGFloat? { режим.проверкаФизическойКлавиши ? CGFloat(Self.высота) : nil }
    var ширинаПроверкиПереноса: CGFloat? { режим.ширинаПроверкиПереноса.map { CGFloat($0) } }
    var изолированнаяПроверкаMCP: Bool { режим == .проверкаMCP }
    var подтверждённыйРазмер: РазмерПоверхностиFUMA? { журналРазмеров?.текущий }

    struct ОбластьТекста: Encodable {
        let frame: Int
        let version: СсылкаНаВерсиюFUMA?
        let visibleRows: [[Int]]
        let requestedFirstRow: Int?
        let record: Int?

        init(кадр: Int, версия: СсылкаНаВерсиюFUMA?, расположение: РасположениеСтрокиFUMA, запись: Int? = nil) {
            frame = кадр
            version = версия
            requestedFirstRow = расположение.запрошеннаяПерваяСтрока
            record = запись
            if let строки = расположение.строки {
                visibleRows = строки.map { [$0.начало, $0.начало + max(0, $0.границыГрафем.count - 1)] }
            } else {
                visibleRows = [[0, max(0, расположение.границыГрафем.count - 1)]]
            }
        }
    }

    var подготовленнаяОбласть: ОбластьТекста {
        .init(кадр: номерКадра, версия: ссылкаНаВерсию, расположение: расположение)
    }

    var предъявленнаяОбласть: ОбластьТекста? {
        предъявление.map {
            .init(кадр: $0.квитанция.номерКадра, версия: $0.версия, расположение: $0.сцена.строка, запись: $0.запись)
        }
    }

    private let клавиатураПроверочнойОчереди = ФизическаяКлавиатураMac()
    private struct ОтложенныйКадр {
        let план: РендерСтрокиMetal.ПланКадраСтроки
        let ввод: ВремяВводаFUMA
    }
    private var объединяетПроверочныеКадры = false
    private var планПроверочнойСерии: ОтложенныйКадр?
    private var отложенныйКадрВвода: ОтложенныйКадр?
    private var отложеноПравок = 0
    private var таймерКадраВвода: Task<Void, Never>?
    private var проверяетШтатнуюОчередь = false
    private let разрешёнОтложенныйВвод = ProcessInfo.processInfo.environment["FUMA_DEFER_QUEUED_RENDER"] == "1"

    enum ГраницаПроверочнойСерии: String, Decodable {
        case enter, escape, up

        var код: UInt16 {
            switch self {
            case .enter: UInt16(kVK_Return)
            case .escape: UInt16(kVK_Escape)
            case .up: UInt16(kVK_UpArrow)
            }
        }

        var hid: Int {
            switch self {
            case .enter: 40
            case .escape: 41
            case .up: 82
            }
        }
    }
    private var проверочнаяГраницаЛиста = false

    struct ЗамерСерииAppKit {
        let кадр: Int
        let клавиш: Int
        let возрастНс: [UInt64]
        let приёмНс: [UInt64]
        let журналМеждуСобытиямиНс: [UInt64]
        let вводПриЗаписи: Bool
        let раскладкаНс: UInt64
        let история: ЗамерЗаписиИстории
    }

    private(set) var замерСерииAppKit: ЗамерСерииAppKit?
    private var времяЖурналаПоказаНс: UInt64 = 0
    private var подготовкаПроверочнойКлавишиНс: UInt64?

    func проверочноПоставитьКлавиши(_ число: Int, объединитьКадры: Bool,
                                   граница: ГраницаПроверочнойСерии? = nil, штатнаяОчередь: Bool = false,
                                   клавиши: String? = nil, медленно: Bool = false) throws -> Int {
        let клавиатура = клавиатураПроверочнойОчереди
        guard изолированнаяПроверкаMCP, текстВиден, (1...8).contains(число), !клавиатура.подключена,
              let окно = проверочнаяПоверхность?.window, окно.isKeyWindow
        else { throw ОтказИстории.неверныйВход }
        let начало = ProcessInfo.processInfo.systemUptime
        let карта: [Character: UInt16] = ["p": UInt16(kVK_ANSI_R), "r": UInt16(kVK_ANSI_O), "t": UInt16(kVK_ANSI_K),
                                         "n": UInt16(kVK_ANSI_L), " ": UInt16(kVK_Space)]
        let печать = try (клавиши ?? String(repeating: "p", count: число)).map { знак -> (код: UInt16, текст: String) in
            guard let код = карта[знак] else { throw ОтказИстории.неверныйВход }
            return (код, String(знак))
        }
        guard печать.count == число else { throw ОтказИстории.неверныйВход }
        let ввод = печать + (граница.map { [($0.код, "r")] } ?? [])
        let коды = Set(ввод.map(\.код))
        // Эти флаги переживают передачу AppKit и не входят в маску модификаторов FUMA.
        let метка: NSEvent.ModifierFlags = [.function, .numericPad, .help]
        let события = try ввод.flatMap { код, текст in
            try [NSEvent.EventType.keyDown, .keyUp].map { фаза in
                guard let событие = NSEvent.keyEvent(with: фаза, location: .zero, modifierFlags: метка,
                    timestamp: начало, windowNumber: окно.windowNumber, context: nil,
                    characters: текст, charactersIgnoringModifiers: текст, isARepeat: false, keyCode: код)
                else { throw ОтказИстории.неверныйВход }
                return событие
            }
        }
        let номерОкна = окно.windowNumber
        let кадрСерии = номерКадра + число
        let ожидаемыйКадр = кадрСерии + (граница == nil ? 0 : 1)
        var осталось = события.count
        задержатьЗапись = медленно
        var вводПриЗаписи = false
        var возрастНс: [UInt64] = []
        var приёмНс: [UInt64] = []
        var журналНс: [UInt64] = []
        var послеПриёмаНс: UInt64?
        замерСерииAppKit = nil
        let до = граница == nil ? замерЗаписиИстории : nil
        var клавиш = 0
        var раскладкаНс: UInt64 = 0
        объединяетПроверочныеКадры = объединитьКадры
        проверяетШтатнуюОчередь = штатнаяОчередь
        клавиатура.подключить(фильтр: { событие in
            событие.windowNumber == номерОкна && коды.contains(событие.keyCode)
                && событие.modifierFlags.intersection(.deviceIndependentFlagsMask) == метка
        }) { [weak self] код, фаза, модификаторы, ожидание, источник in
            guard let self else { return false }
            осталось -= 1
            let границаСерии = код == граница?.hid
            проверочнаяГраницаЛиста = границаСерии && (граница == .enter || граница == .escape)
            defer { проверочнаяГраницаЛиста = false }
            журналНс.append(послеПриёмаНс.map { времяЖурналаПоказаНс - $0 } ?? 0)
            if границаСерии, фаза == .вниз {
                guard предъявитьПроверочнуюСерию(кадр: кадрСерии, последняяПравка: номерСобытия - 1)
                else {
                    клавиатураПроверочнойОчереди.отключить()
                    return true
                }
            }
            let приЗаписи = медленно && фаза == .вниз && проверкаЗаписи.withLock { $0 }
            let входНс = DispatchTime.now().uptimeNanoseconds
            let принято = принять(клавиша: код, фаза: фаза, модификаторы: модификаторы,
                ожиданиеAppKitНс: ожидание, времяИсточника: источник)
            приёмНс.append(DispatchTime.now().uptimeNanoseconds - входНс)
            if фаза == .вниз && !принято {
                FileHandle.standardError.write(Data("Очередь AppKit отклонила нажатие, осталось событий \(осталось)\n".utf8))
            }
            послеПриёмаНс = времяЖурналаПоказаНс
            if приЗаписи && принято && проверкаЗаписи.withLock({ $0 }) { вводПриЗаписи = true }
            if let ожидание { возрастНс.append(ожидание) }
            if !границаСерии, фаза == .вниз, до != nil, let время = подготовкаПроверочнойКлавишиНс {
                клавиш += 1
                раскладкаНс += время
            }
            подготовкаПроверочнойКлавишиНс = nil
            if осталось == 0 {
                if let до, let после = замерЗаписиИстории, клавиш == число {
                    замерСерииAppKit = .init(кадр: ожидаемыйКадр, клавиш: клавиш,
                        возрастНс: возрастНс, приёмНс: приёмНс, журналМеждуСобытиямиНс: журналНс,
                        вводПриЗаписи: вводПриЗаписи, раскладкаНс: раскладкаНс,
                        история: .init(записьНс: после.записьНс - до.записьНс,
                                       синхронизацияНс: после.синхронизацияНс - до.синхронизацияНс,
                                       синхронизаций: после.синхронизаций - до.синхронизаций))
                }
                проверяетШтатнуюОчередь = false
                if объединитьКадры && граница == nil {
                    _ = предъявитьПроверочнуюСерию(кадр: кадрСерии, последняяПравка: номерСобытия - 1)
                }
                DispatchQueue.main.async { [weak self] in self?.клавиатураПроверочнойОчереди.отключить() }
            }
            return принято
        }
        for событие in события { NSApp.postEvent(событие, atStart: false) }
        Task { @MainActor [weak self] in
            try? await Task.sleep(for: .seconds(2))
            guard let self, (номерПредъявленногоКадра ?? 0) < ожидаемыйКадр else { return }
            let видимо = окно.occlusionState.contains(.visible)
            FileHandle.standardError.write(Data("Цель \(ожидаемыйКадр) остаток \(осталось) видимо \(видимо) фокус \(окно.isKeyWindow) отложено \(отложеноПравок) таймер \(таймерКадраВвода != nil) номер \(номерКадра)\n".utf8))
        }
        return ожидаемыйКадр
    }

    private func предъявитьПроверочнуюСерию(кадр: Int, последняяПравка: Int) -> Bool {
        defer {
            объединяетПроверочныеКадры = false
            планПроверочнойСерии = nil
        }
        guard let серия = планПроверочнойСерии, серия.ввод.событие == последняяПравка else { return false }
        do {
            let готовый = try растр.растеризовать(серия.план)
            номерКадра = кадр
            последнийЗамерВвода = (кадр, серия.ввод)
            подтверждённыйКадр = готовый
            строка = готовый
            запроситьКадр?()
            return true
        } catch {
            показатьОтказЗаписи(error)
            return false
        }
    }

    private func сохранитьОтложенныйКадр(_ кадр: ОтложенныйКадр) {
        отложенныйКадрВвода = кадр
        отложеноПравок += 1
        guard таймерКадраВвода == nil else { return }
        таймерКадраВвода = Task { @MainActor [weak self] in
            do { try await Task.sleep(for: .milliseconds(16)) }
            catch { return }
            guard let self else { return }
            таймерКадраВвода = nil
            // Показ открывает уже записанную версию и может повторить попытку при отказе Metal.
            запроситьКадр?()
        }
    }

    private func закончитьОтложенныйКадр(
        растеризовать: ((РендерСтрокиMetal.ПланКадраСтроки) throws -> РендерСтрокиMetal.КадрСтроки)? = nil
    ) throws {
        guard let кадр = отложенныйКадрВвода else { return }
        let готовый = try (растеризовать ?? растр.растеризовать)(кадр.план)
        номерКадра += отложеноПравок
        последнийЗамерВвода = (номерКадра, кадр.ввод)
        подтверждённыйКадр = готовый
        строка = готовый
        отложенныйКадрВвода = nil
        отложеноПравок = 0
        таймерКадраВвода?.cancel()
        таймерКадраВвода = nil
    }

    func проверочноПрокрутить(_ шаги: Int) throws {
        guard изолированнаяПроверкаMCP, (-32...32).contains(шаги), шаги != 0,
              let вид = проверочнаяПоверхность as? ПолотноКадраMetal.ВидКадра
        else { throw ОтказИстории.неверныйВход }
        try вид.проверочнаяПрокрутка(шаги)
    }

    func установитьПроверочныйРазмер(ширина: Int?, высота: Int?) throws {
        guard (изолированнаяПроверкаMCP || проверкаЦелогоЛиста), (ширина.map { (640...1024).contains($0) } ?? true),
              (высота.map { (110...440).contains($0) } ?? true),
              let вид = проверочнаяПоверхность, let окно = вид.window, let содержимое = окно.contentView
        else { throw ОтказИстории.неверныйВход }
        let размер = NSSize(width: ширина.map { CGFloat($0) } ?? вид.bounds.width,
                             height: высота.map { CGFloat($0) } ?? вид.bounds.height)
        if let ширина { ширинаПолотна = ширина }
        if let высота { высотаПолотна = высота }
        окно.setContentSize(NSSize(width: содержимое.bounds.width + размер.width - вид.bounds.width,
                                   height: содержимое.bounds.height + размер.height - вид.bounds.height))
    }

    func подключитьПроверочнуюПоверхность(_ вид: MTKView) {
        if изолированнаяПроверкаMCP || режим == .переносПоШирине || проверкаБустрофедона || проверкаЦелогоЛиста { проверочнаяПоверхность = вид }
    }

    func проверитьКнопкуДоступностиСцены() throws -> String {
        guard изолированнаяПроверкаMCP, let вид = проверочнаяПоверхность,
              let кнопка = вид.accessibilityChildren()?.compactMap({ $0 as? ПолотноКадраMetal.ВидКадра.ДоступнаяКнопкаСцены }).first,
              кнопка.accessibilityRole() == .button, let подпись = кнопка.accessibilityLabel(),
              !кнопка.accessibilityFrame().isEmpty, кнопка.accessibilityPerformPress()
        else { throw ОтказИстории.неверныйВход }
        return подпись
    }

    func проверитьЩелчокСцены(x: Int, y: Int) throws {
        guard изолированнаяПроверкаMCP, кнопкаСцены != nil,
              let вид = проверочнаяПоверхность as? ПолотноКадраMetal.ВидКадра
        else { throw ОтказИстории.неверныйВход }
        проверочноеНажатие = true
        defer { проверочноеНажатие = false }
        try вид.проверочноеНажатие(x: x, y: y)
    }

    func проверитьПиксели() throws -> [String: Any] {
        guard изолированнаяПроверкаMCP, let запись = предъявление?.запись,
              let показ = try журналПоказа?.предъявление(номер: запись),
              let снимок = показ.снимок else { throw ОтказИстории.неверныйВход }
        var ответ: [String: Any] = ["source": снимок.источник.rawValue, "frame": показ.кадр,
                "record": запись, "width": показ.ширина, "height": показ.высота,
                "firstPixelBGRA": снимок.первыйПиксельBGRA.map(Int.init), "sha256": снимок.sha256]
        ответ["lastPixelBGRA"] = снимок.последнийПиксельBGRA?.map(Int.init)
        return ответ
    }

    func эпизодПоказа(сеанс: UUID, доЗаписи номер: Int) throws -> [ЖурналПредъявленияFUMA.СтрокаЭпизода] {
        try редактор.эпизодПоказа(сеанс: сеанс, доЗаписи: номер, журнал: журналПоказа)
    }

    func измеритьВвод(сеанс: UUID, запись: Int) throws -> ЖурналПредъявленияFUMA.ЗамерВвода? {
        try редактор.измеритьВвод(сеанс: сеанс, запись: запись, оператор: операторВремени, журнал: журналПоказа)
    }

    func повторитьРазбиение(сеанс: UUID, запись: Int) throws -> ЖурналПредъявленияFUMA.ПовторРазбиения? {
        try редактор.повторитьРазбиение(сеанс: сеанс, запись: запись, журнал: журналПоказа)
    }

    func повторитьПрокрутку(сеанс: UUID, запись: Int) throws -> ЖурналПредъявленияFUMA.ПовторПрокрутки? {
        try редактор.повторитьПрокрутку(сеанс: сеанс, запись: запись, журнал: журналПоказа)
    }

    func снятьИсторию(в назначение: URL) throws {
        guard let каталогАрхива, let журналПоказа else { throw ОтказИстории.неверныйВход }
        let файлы = FileManager.default
        let источник = каталогАрхива.resolvingSymlinksInPath()
        let цель = назначение.resolvingSymlinksInPath()
        var цельВАрхиве: FileManager.URLRelationship = .other
        var архивВЦели: FileManager.URLRelationship = .other
        try файлы.getRelationship(&цельВАрхиве, ofDirectoryAt: источник, toItemAt: цель)
        try файлы.getRelationship(&архивВЦели, ofDirectoryAt: цель, toItemAt: источник)
        guard цельВАрхиве == .other, архивВЦели == .other else { throw ОтказИстории.неверныйВход }
        guard Self.приватныйКаталог(назначение) else { throw ОтказИстории.неверныйВход }
        try редактор.скопироватьСегментыСеанса(в: назначение, предъявление: журналПоказа, размеры: журналРазмеров)
    }

    private static func приватныйКаталог(_ адрес: URL) -> Bool {
        guard let атрибуты = try? FileManager.default.attributesOfItem(atPath: адрес.path),
              атрибуты[.type] as? FileAttributeType == .typeDirectory,
              атрибуты[.ownerAccountID] as? UInt32 == geteuid(),
              let права = атрибуты[.posixPermissions] as? Int
        else { return false }
        return права & 0o077 == 0
    }

    func обслужитьЛокальныйРезерв() async {
        guard режим == .обычный || режим == .проверкаMCP, let каталогАрхива else { return }
        let очередь = каталогАрхива.deletingLastPathComponent().appending(
            path: "Резерв-" + каталогАрхива.lastPathComponent, directoryHint: .isDirectory)
        let файлы = FileManager.default
        while !Task.isCancelled {
            if Self.приватныйКаталог(очередь),
               let имена = try? файлы.contentsOfDirectory(atPath: очередь.path) {
                for имя in имена.sorted() where UUID(uuidString: имя)?.uuidString == имя {
                    let запрос = очередь.appending(path: имя, directoryHint: .isDirectory)
                    guard Self.приватныйКаталог(запрос),
                          let содержимое = try? файлы.contentsOfDirectory(atPath: запрос.path), содержимое.isEmpty
                    else { continue }
                    let снимок = запрос.appending(path: "Снимок", directoryHint: .isDirectory)
                    do {
                        try файлы.createDirectory(at: снимок, withIntermediateDirectories: false,
                            attributes: [.posixPermissions: 0o700])
                        try снятьИсторию(в: снимок)
                        try Data("fuma.снимок-истории.1\n".utf8).write(
                            to: запрос.appending(path: "готово"), options: .atomic)
                    } catch {
                        try? Data("fuma.снимок-истории.1 отказ\n".utf8).write(
                            to: запрос.appending(path: "отказ"), options: .atomic)
                    }
                    break
                }
            }
            do { try await Task.sleep(for: .seconds(1)) }
            catch { return }
        }
    }

    func лентаПоказа(сеанс: UUID, сЗаписи начало: Int, предел: Int) throws -> ЖурналПредъявленияFUMA.СтраницаЛенты {
        try редактор.лентаПоказа(сеанс: сеанс, сЗаписи: начало, предел: предел, журнал: журналПоказа)
    }

    func повторитьВвод(сЗаписи номер: Int) throws -> ПамятьРедактораFUMA? {
        try редактор.повторитьВвод(сЗаписи: номер)
    }

    func повторитьВвод(версии адрес: СсылкаНаВерсиюFUMA) throws -> СнимокТекстовогоРедактораFUMA? {
        try редактор.повторитьВвод(версии: адрес)
    }

    func лентаРазмеров(сеанс: UUID, сПоколения начало: Int, предел: Int) throws -> ЖурналРазмеровFUMA.Страница {
        try редактор.лентаРазмеров(сеанс: сеанс, сПоколения: начало, предел: предел)
    }

    func лентаПереходов(сЗаписи начало: Int, предел: Int) throws -> СтраницаПереходовFUMA {
        try редактор.лентаПереходов(сЗаписи: начало, предел: предел)
    }

    func срезЖурналов(сеансПоказа: UUID, предъявления: (Int, Int), версии: (Int, Int),
                       размеры: (Int, Int)?, внимание: (Int, Int)?) throws -> СрезЖурналовРедактораFUMA {
        try редактор.срезЖурналов(сеансПоказа: сеансПоказа, предъявления: предъявления,
                                  версии: версии, размеры: размеры, внимание: внимание, журнал: журналПоказа)
    }

    private func цельПроверкиУказателя(_ диапазон: Range<Int>) throws
        -> (вид: ПолотноКадраMetal.ВидКадра, запись: Int, x: Int, y: Int) {
        guard изолированнаяПроверкаMCP, let предъявление,
              let запись = предъявление.запись, let журналПоказа,
              let вид = проверочнаяПоверхность as? ПолотноКадраMetal.ВидКадра
        else { throw ОтказИстории.неверныйВход }
        let показ = try журналПоказа.предъявление(номер: запись)
        guard let сцена = показ.сцена, показ.снимок != nil,
              сцена.строка.границыГрафем.indices.contains(диапазон.lowerBound),
              сцена.строка.границыГрафем.indices.contains(диапазон.upperBound)
        else { throw ОтказИстории.неверныйВход }
        let границы = сцена.строка.границыГрафем
        let полоса = сцена.строка.полоса
        guard let y = (0..<показ.высота).first(where: { y in
            сцена.геометрия.пиксельИсходника(x: показ.ширина / 2, y: y).map { полоса.contains($0.y) } == true
        }), let x = (0..<показ.ширина).first(where: { x in
            сцена.геометрия.пиксельИсходника(x: x, y: y).map {
                min(границы[диапазон.lowerBound], границы[диапазон.upperBound]) <= $0.x &&
                    $0.x < max(границы[диапазон.lowerBound], границы[диапазон.upperBound])
            } == true
        }) else { throw ОтказИстории.неверныйВход }
        return (вид, запись, x, y)
    }

    func начатьПроверкуФизическогоУказателя(_ цель: АдресТекстовойВыборкиFUMA,
            источник: АдресТекстовойВыборкиFUMA, ревизия: РевизияРедактораFUMA) throws -> [String: Int] {
        guard физическоеУказание == nil, цель.диапазон.count == 1, поиск == nil, текстВиден,
              let кадр = номерПредъявленногоКадра, кадр == номерКадра else { throw ОтказИстории.неверныйВход }
        let цельУказателя = try цельПроверкиУказателя(цель.диапазон)
        let точка = try цельУказателя.вид.проверочнаяТочка(x: цельУказателя.x, y: цельУказателя.y)
        let внимание = try редактор.открытьВнимание(ИсторияВниманияFUMA.местныйПользователь)
        guard try восстановитьВыборку(цель, из: источник, по: ревизия) == .сохранено,
              номерКадра != кадр else { throw ОтказИстории.неверныйВход }
        физическоеУказание = .init(кадр: кадр, запись: цельУказателя.запись,
            позиция: цель.диапазон.lowerBound, событие: внимание.события.count, ревизия: редактор.ревизия)
        цельУказателя.вид.изолированнаяПроверка = false
        return ["frame": кадр, "record": цельУказателя.запись,
                "pixelX": цельУказателя.x, "pixelY": цельУказателя.y,
                "windowX": Int(точка.x.rounded()), "windowY": Int(точка.y.rounded())]
    }

    func отменитьПроверкуФизическогоУказателя() {
        guard физическоеУказание != nil else { return }
        физическоеУказание = nil
        (проверочнаяПоверхность as? ПолотноКадраMetal.ВидКадра)?.изолированнаяПроверка = true
        запроситьКадр?()
    }

    func прочитатьФизическоеУказание() throws -> (выборка: Data, снимок: Data, причины: Data)? {
        guard let проба = физическоеУказание, проба.принято else { return nil }
        return try прочитатьПроверкуУказателя(событие: проба.событие, запись: проба.запись,
            диапазон: проба.позиция..<(проба.позиция + 1), ревизия: проба.ревизия)
    }

    func измеритьПереключениеУказателя() throws -> [Int] {
        guard изолированнаяПроверкаMCP, безАктивации, !NSApp.isActive, наблюдениеУказателя.включено
        else { throw ОтказИстории.неверныйВход }
        let пункт = NSMenuItem()
        пункт.state = .on
        var серии = [Int]()
        for серия in 0...9 {
            let начало = DispatchTime.now().uptimeNanoseconds
            for _ in 0..<1000 { наблюдениеУказателя.переключить(пункт) }
            let время = DispatchTime.now().uptimeNanoseconds - начало
            guard пункт.state == .on, наблюдениеУказателя.включено, время > 0 else { throw ОтказИстории.неверныйВход }
            if серия > 0 { серии.append(Int(время / 1000)) }
        }
        return серии
    }

    func проверитьТекущееУказание(записывать: Bool, повтор: Bool) throws -> (адрес: Int, ответ: String)? {
        guard изолированнаяПроверкаMCP, безАктивации, !NSApp.isActive,
              !удерживаетПроверочныйПоказ, номерПредъявленногоКадра == номерКадра,
              let версия = предъявление?.версия, версия == ссылкаНаВерсию, наблюдениеУказателя.включено == (повтор || !записывать)
        else { throw ОтказИстории.неверныйВход }
        let позиция = повтор ? 2 : (записывать ? 1 : 0)
        let цель = try цельПроверкиУказателя(позиция..<(позиция + 1))
        let до = номерСобытия
        if !повтор { наблюдениеУказателя.переключить(NSMenuItem()) }
        проверочноеНажатие = true
        defer { проверочноеНажатие = false }
        if повтор {
            let поток = try редактор.открытьВнимание(ИсторияВниманияFUMA.местныйПользователь)
            guard поток.события.count == 1, поток.ответыУказателя == [3: 0] else { throw ОтказИстории.неверныйВход }
        } else if записывать, пределОтветов != nil {
            let внимание = try редактор.открытьВнимание(ИсторияВниманияFUMA.местныйПользователь)
            guard let каталогАрхива else { throw ОтказИстории.неверныйВход }
            let папка = каталогАрхива.appendingPathComponent("ввод-указателя", isDirectory: true)
            try FileManager.default.createDirectory(at: папка, withIntermediateDirectories: false)
            _ = try внимание.каналНаДиске(папка, создать: true, версии: версия, маска: 2,
                диапазон: 0..<3, граф: ОтборВниманияFUMA.встроенныйГраф)
        }
        try цель.вид.проверочноеНажатие(x: цель.x, y: цель.y)
        guard !NSApp.isActive, номерСобытия == до + 1,
              память.текст.начало == позиция, память.текст.конец == позиция + 1
        else { throw Отказ.проверкаКоманд("Выделение на текущем кадре") }
        guard записывать else { return nil }
        if повтор {
            guard состояние == "Выборка · исчерпан диапазон ответов указателя",
                  try редактор.открытьВнимание(ИсторияВниманияFUMA.местныйПользователь).ответыУказателя == [3: 0]
            else { throw Отказ.проверкаКоманд("Повтор при исчерпании") }
            return nil
        }
        guard пределОтветов != nil else { return nil }
        let отбор = try ОтборВниманияFUMA()
        let внимание = try редактор.открытьВнимание(ИсторияВниманияFUMA.местныйПользователь)
        let бюджет = 0..<4
        func записать(_ маска: Int) throws -> ИсторияВниманияFUMA.ИтогЗаписиОтвета {
            try редактор.записатьОтветУказателя(0, сеанс: редактор.ревизия.сеанс, показ: цель.запись,
                версия: версия, маска: маска, вПределах: бюджет, отбором: отбор, журнал: журналПоказа)
        }
        let доЗаписи = try внимание.границаЖурнала()
        guard try записать(2) == .пропуск, try внимание.границаЖурнала() == доЗаписи,
              внимание.ответыУказателя == [3: 0]
        else { throw Отказ.проверкаКоманд("Публикация ответа указателя") }
        let адрес = 3
        guard try записать(8) == .исчерпан,
              try внимание.границаЖурнала() == доЗаписи else { throw Отказ.проверкаКоманд("Граница бюджета ответа") }
        return (адрес, try редактор.восстановитьОтветУказателя(адрес, отбором: отбор, журнал: журналПоказа))
    }

    func проверитьУказаниеПослеПравки(_ диапазон: Range<Int>) throws -> (выборка: Data, снимок: Data, причины: Data) {
        guard !удерживаетПроверочныйПоказ, номерПредъявленногоКадра != номерКадра
        else { throw ОтказИстории.неверныйВход }
        let цель = try цельПроверкиУказателя(диапазон)
        let внимание = try редактор.открытьВнимание(ИсторияВниманияFUMA.местныйПользователь)
        let номер = внимание.события.count
        let ревизия = редактор.ревизия
        проверочноеНажатие = true
        defer { проверочноеНажатие = false }
        if безАктивации {
            guard наблюдениеУказателя.включено else { throw ОтказИстории.неверныйВход }
            let пункт = NSMenuItem()
            наблюдениеУказателя.переключить(пункт)
            defer { наблюдениеУказателя.переключить(пункт) }
            try цель.вид.проверочноеНажатие(x: цель.x, y: цель.y)
            guard !NSApp.isActive, редактор.ревизия == ревизия,
                  try редактор.открытьВнимание(ИсторияВниманияFUMA.местныйПользователь).события.count == номер
            else { throw Отказ.проверкаКоманд("Отключённое наблюдение изменило историю или активировало окно") }
        }
        try цель.вид.проверочноеНажатие(x: цель.x, y: цель.y)
        if безАктивации {
            guard !NSApp.isActive, наблюдениеУказателя.включено,
                  try редактор.открытьВнимание(ИсторияВниманияFUMA.местныйПользователь).события.count == номер + 1
            else { throw Отказ.проверкаКоманд("После включения ожидалось одно обращение без активации") }
        }
        return try прочитатьПроверкуУказателя(событие: номер, запись: цель.запись, диапазон: диапазон, ревизия: ревизия)
    }

    private func прочитатьПроверкуУказателя(событие номер: Int, запись: Int, диапазон: Range<Int>,
        ревизия: РевизияРедактораFUMA) throws -> (выборка: Data, снимок: Data, причины: Data) {
        let внимание = try редактор.открытьВнимание(ИсторияВниманияFUMA.местныйПользователь)
        guard let журналПоказа, внимание.события.indices.contains(номер), редактор.ревизия == ревизия,
              внимание.события[номер].кадр?.запись == запись,
              внимание.события[номер].кадр?.исходноеСобытие != nil,
              внимание.события[номер].адрес.диапазон == диапазон
        else { throw ОтказИстории.неверныйВход }
        let срез = try редактор.состояниеВнимания(внимание, номер: номер, по: ревизия, журнал: журналПоказа)
        return (try срез.прочитать("выборка", программой: чтение, разрешены: [.выборка]),
                try срез.прочитать("снимок", программой: чтение, разрешены: [.снимок]),
                try срез.прочитать("причины", программой: чтение, разрешены: [.причины]))
    }

    init(аргументы: [String], проверяемыйМодуль: НативныйПереходТекста? = nil) throws {
        режим = РежимОкна(аргументы)
        var аргументы = режим != .обычный
            ? [аргументы[0]] + аргументы.dropFirst(2) : аргументы
        let записьАдресовСтраниц = аргументы.last == "--запись-адресов-страниц"
        if записьАдресовСтраниц { аргументы.removeLast() }
        let потоковыйВвод = аргументы.dropFirst().first == "--потоковый-ввод-unicode"
        зеркальныеСтроки = потоковыйВвод && аргументы.dropFirst(2).first == "--зеркальные-строки"
        if потоковыйВвод {
            guard режим == .обычный || режим == .проверкаMCP,
                  аргументы.count >= (зеркальныеСтроки ? 6 : 5)
            else { throw ОтказИстории.неверныйВход }
            аргументы.remove(at: 1)
            if зеркальныеСтроки { аргументы.remove(at: 1) }
        }
        var снимокСлоя: СнимокСлояСцены?
        var байтыСнимкаСцены: Data?
        if аргументы.count >= 3, аргументы[аргументы.count - 2] == "--снимок-сцены" {
            let путь = аргументы.removeLast()
            аргументы.removeLast()
            guard путь.hasPrefix("/") else { throw ОтказИстории.неверныйВход }
            let url = URL(filePath: путь)
            guard try url.resourceValues(forKeys: [.isRegularFileKey]).isRegularFile == true
            else { throw ОтказИстории.неверныйВход }
            let файл = try FileHandle(forReadingFrom: url)
            defer { try? файл.close() }
            let предел = 64 * 1024
            guard let байты = try файл.read(upToCount: предел + 1), байты.count <= предел
            else { throw ОтказИстории.неверныйВход }
            снимокСлоя = try JSONDecoder().decode(СнимокСлояСцены.self, from: байты)
            байтыСнимкаСцены = байты
        }
        let (корень, каталог, явныеПродолжения, новыйСегмент) = try Self.вход(аргументы, режим: режим)
        if режим == .грамматическийПеренос, каталог != nil {
            throw Отказ.проверкаВводаТребуетПустогоСеанса
        }
        if режим == .целыйЛист {
            guard let каталог, try FileManager.default.contentsOfDirectory(atPath: каталог.path).isEmpty
            else { throw Отказ.проверкаВводаТребуетПустогоСеанса }
        }
        if записьАдресовСтраниц {
            guard аргументы.count >= 4, let каталог, новыйСегмент == nil,
                  FileManager.default.fileExists(atPath: каталог.appendingPathComponent("сегмент.fumobs").path)
            else { throw ОтказИстории.неверныйВход }
        }

        func данные(_ путь: String) throws -> Data {
            try Data(contentsOf: корень.appending(path: путь))
        }

        определениеОбластейВнимания = try данные("fuma/packages/области-внимания-дисплея/определение.json")

        func программа(_ путь: String) throws -> ОпределениеОператора {
            try ОпределениеОператора.разобрать(данные("fuma/packages/" + путь))
        }

        let опцияKeyboard = потоковыйВвод ? try данные("fuma/packages/раскладка-клавиатуры/опция-keyboard.json") : nil
        таблицы = try Dictionary(uniqueKeysWithValues: Раскладка.allCases.map { раскладка in
            let таблица = try ТаблицаКлавишFUMA(данные("fuma/packages/раскладка-клавиатуры/\(раскладка.файл).json"))
            return (раскладка, try опцияKeyboard.map { try таблица.добавитьОпцию($0) } ?? таблица)
        })
        let профильГрафем: ПрофильГрафемFUMA?
        if потоковыйВвод {
            guard каталог != nil else { throw ОтказИстории.неверныйВход }
            профильГрафем = try .init(ресурсы: .init(
                граф: данные("fuma/packages/правила-unicode/поток-графем.json"),
                таблицы: данные("fuma/packages/правила-unicode/таблицы.json"),
                поискUnicode: .init(
                    раскрытия: данные("fuma/packages/правила-unicode/раскрытия.json"),
                    нормализация: данные("fuma/packages/правила-unicode/поток-нормализации.json"),
                    компоненты: данные("fuma/packages/текстовый-буфер/поиск-компонента-leap.json"),
                    словарьKeyboard: данные("fuma/packages/правила-unicode/компоненты-keyboard.json"))))
        } else {
            профильГрафем = nil
        }
        let байтыПерехода = try данные("fuma/packages/текстовый-буфер/переход.json")
        let переходТекста = try ОпределениеОператора.разобрать(байтыПерехода)
        let исполнительПерехода: ВводТекстаFUMA.ИсполнительПерехода?
        if !потоковыйВвод, let модуль = try проверяемыйМодуль ??
            НативныйПереходТекста.изРесурсовПриложения(граф: байтыПерехода) {
            if проверяемыйМодуль == nil {
                try модуль.активировать(модуль.начальная, пробы: модуль.пробы(граф: переходТекста), записать: {})
            }
            исполнительПерехода = { @Sendable байты in try модуль.исполнить(байты) }
        } else {
            исполнительПерехода = nil
        }
        let вводТекста = try ВводТекстаFUMA(назначение: программа("раскладка-клавиатуры/определение.json"),
            переход: переходТекста,
            меткиКурсора: режим == .обычный || режим == .бустрофедон ? программа("текстовый-буфер/метки-курсора.json") : nil,
            профильГрафем: профильГрафем, исполнительПерехода: исполнительПерехода)
        self.вводТекста = вводТекста
        маршрутKeyboard = потоковыйВвод
            ? try .init(граф: программа("текстовый-буфер/маршрут-command-keyboard.json")) : nil
        графЛистов = режим == .обычный || режим == .целыйЛист || режим == .проверкаMCP ? try программа("текстовый-буфер/листы-и-холст.json") : nil
        let графАккорда = режим == .обычный ? try программа("текстовый-буфер/аккорд-переноса-строки.json") : nil
        аккордПереноса = графАккорда.map { .init(граф: $0) }
        let ввод = try ВводРедактораFUMA(
            ввод: вводТекста,
            маршрут: программа("текстовый-буфер/маршрут-клавиши.json"),
            поиск: программа("текстовый-буфер/поиск-leap.json"),
            команды: ТаблицаКлавишFUMA(данные("fuma/packages/раскладка-клавиатуры/команды-leap.json")),
            композицияKeyboard: потоковыйВвод ? программа("текстовый-буфер/композиция-keyboard.json") : nil,
            аккордПереноса: графАккорда)
        ожиданиеДоски = try программа("текстовый-буфер/ожидание-доски.json")
        операторВремени = try программа("интервал-монотонных-часов/определение.json")
        границаПредъявления = режим == .восстановление ? try программа("текстовый-буфер/граница-предъявления.json") : nil
        let видимыеСтроки = try программа("текстовый-буфер/видимые-строки.json")
        определениеВидимыхСтрок = try видимыеСтроки.данные()
        let разбиениеСтрок = try программа("текстовый-буфер/разложить-строки.json")
        определениеРазбиения = try разбиениеСтрок.данные()
        let метрики = try программа("метрики-ttf/определение.json")
        let контур = try программа("контур-ttf/определение.json")
        let поворотСтроки = try программа("текстовый-буфер/поворот-строки.json")
        let размещение = try программа("текстовый-буфер/кадр-строки.json")
        let вертикальРамкиУдаления = try программа("текстовый-буфер/вертикаль-рамки-удаления.json")
        let контурМеткиВставки = режим == .обычный || режим == .целыйЛист
            ? try программа("текстовый-буфер/контур-метки-вставки.json") : nil
        let вписываниеЛиста = режим == .обычный || режим == .целыйЛист
            ? try программа("текстовый-буфер/вписать-лист.json") : nil
        let морфология = режим == .обычный || режим == .грамматическийПеренос ? try ГраницыМорфологииFUMA(программа: ОпределениеОператора.разобрать(
            данные("Приложения/FUMA/Операторы/Лингвистика/Морфология/границы-доски.json"))) : nil
        let шейдер = try программа("растр-metal/определение.json")
        let построитьРастр: (String) throws -> РендерСтрокиMetal = { файл in
            let байты = try данные("Приложения/FUMA/Операторы/Шрифт/Ресурсы/" + файл)
            if файл == Self.событиеCanada1500.файл {
                let отпечаток = SHA256.hash(data: байты).map { String(format: "%02x", $0) }.joined()
                guard отпечаток == Self.событиеCanada1500.sha256 else { throw ОтказИстории.неверныйВход }
            }
            return try РендерСтрокиMetal(шрифт: байты, метрики: метрики, контур: контур,
                размещение: размещение, шейдер: шейдер, разбиение: (разбиениеСтрок, видимыеСтроки),
                вертикальРамкиУдаления: вертикальРамкиУдаления, контурМеткиВставки: контурМеткиВставки,
                поворотСтроки: поворотСтроки, вписываниеЛиста: вписываниеЛиста, морфология: морфология)
        }
        загрузитьРастр = построитьРастр
        растр = try построитьРастр("Synthax-Regular.ttf")
        if потоковыйВвод, let запас = try? построитьРастр(Self.событиеCanada1500.файл) {
            растр = растр.сРезервом(запас)
        }
        let текстПроверки: String
        switch режим {
        case .грамматическийПеренос: текстПроверки = "раз вокруг дома\nраз вокруг тихо\nраз вокруг, дома"
        case .целыйЛист: текстПроверки = Array(repeating: "pp", count: Self.строкиПроверкиЛиста).joined(separator: "\n")
        case .бустрофедон: текстПроверки = String(repeating: "pp ppp ", count: 10) + "pp\npp"
        case .переносПоШирине: текстПроверки = "ppp"
        default: текстПроверки = ""
        }
        let начало = ПамятьРедактораFUMA(текст: .init(номер: 0, текст: текстПроверки, начало: 0, конец: 0,
            профильГрафем: профильГрафем?.идентичность), лист: режим == .фон || режим == .целыйЛист || потоковыйВвод ? UUID() : nil)
        let история: ХранилищеВерсийFUMA<СнимокТекстовогоРедактораFUMA>
        let продолжения: [URL]
        if let каталог, явныеПродолжения.isEmpty {
            продолжения = try ХранилищеВерсийFUMA<СнимокТекстовогоРедактораFUMA>.продолженияКопии(в: каталог)
        } else {
            продолжения = явныеПродолжения
        }
        let замеры = режим == .проверкаMCP && каталог != nil && продолжения.isEmpty && новыйСегмент == nil
            ? OSAllocatedUnfairLock(initialState: ЗамерЗаписиИстории()) : nil
        замерыЗаписиИстории = замеры
        if let каталог, !продолжения.isEmpty || новыйСегмент != nil {
            история = try ХранилищеВерсийFUMA(архивРедактора: каталог,
                продолжения: продолжения, новыйСегмент: новыйСегмент,
                записьВПоследнийСегмент: новыйСегмент == nil) { снимок in
                    guard снимок.профильГрафем == профильГрафем?.идентичность else {
                        throw ОтказИстории.несовместимыйСегмент
                    }
                }
        } else {
            let системные = ФайловыеОперации.системные
            let операции = замеры.map { замеры in
                ФайловыеОперации(запись: { дескриптор, буфер in
                    let начало = DispatchTime.now().uptimeNanoseconds
                    let байт = try системные.запись(дескриптор, буфер)
                    let время = DispatchTime.now().uptimeNanoseconds - начало
                    замеры.withLock { $0.записьНс += время }
                    return байт
                }, синхронизация: { дескриптор in
                    let начало = DispatchTime.now().uptimeNanoseconds
                    try системные.синхронизация(дескриптор)
                    let время = DispatchTime.now().uptimeNanoseconds - начало
                    замеры.withLock {
                        $0.синхронизацияНс += время
                        $0.синхронизаций += 1
                    }
                })
            } ?? системные
            история = try ХранилищеВерсийFUMA(программа: программа("история-версий/переход.json"),
                основание: СнимокТекстовогоРедактораFUMA(начало),
                профиль: потоковыйВвод ? "текстовый-буфер-unicode.1" : "текстовый-буфер.1", каталог: каталог, операции: операции)
        }
        guard история.снимок.профильГрафем == профильГрафем?.идентичность else {
            throw ОтказИстории.несовместимыйСегмент
        }
        if let каталог {
            try история.подключитьПодготовленныеСтраницыРедактора(в: каталог)
        }
        if записьАдресовСтраниц { try история.включитьЗаписьАдресовСтраницРедактора() }
        let ревизия = Bundle.main.url(forResource: "Ревизия-Git", withExtension: "txt")
            .flatMap { try? String(contentsOf: $0, encoding: .utf8) }
            .map { $0.trimmingCharacters(in: .newlines) }
        let редактор = РедакторСИсториейFUMA(ввод: ввод, история: история, сборка: ревизия)
        self.редактор = редактор
        каталогАрхива = каталог
        переносПравки = try программа("перенос-диапазона-правки/определение.json")
        выборУказателем = try программа("текстовый-буфер/выбор-указателем.json")
        чтение = try программа("история-версий/чтение-состояния.json")
        ревизияСборки = ревизия
        каталогСеанса = новыйСегмент ?? продолжения.last ?? каталог
        носительПоказа = .init(uncheckedState: каталогСеанса.map { ЖурналПредъявленияFUMA(каталог: $0, сеанс: редактор.ревизия.сеанс) })
        let программаРазмеров = try данные("fuma/packages/граница-записи/размер-поверхности.json")
        self.программаРазмеров = программаРазмеров
        журналРазмеров = try каталогСеанса.map {
            try ЖурналРазмеровFUMA(программа: программаРазмеров,
                каталог: ЖурналРазмеровFUMA.каталог(в: $0, сеанс: редактор.ревизия.сеанс))
        }
        let начальнаяШирина = режим.ширинаПроверкиПереноса ?? Self.ширина
        let первый = try Self.кадр(редактор.память.текст, растр: растр, ввод: вводТекста, ширина: начальнаяШирина, сПолями: режим == .обычный || режим == .бустрофедон || режим == .целыйЛист,
            запрошеннаяПерваяСтрока: режим == .обычный ? 0 : история.перваяСтрокаПредъявленнойПрокрутки,
            зеркально: зеркальныеСтроки)
        строка = первый
        подтверждённыйКадр = первый
        let устройство = первый.растр.устройство
        снимокСлояСцены = снимокСлоя
        let восстановленнаяРедакцияСцены: Int
        if let кнопка = снимокСлоя?.кнопка, let байтыСнимкаСцены {
            guard !кнопка.адрес.isEmpty, !кнопка.подпись.isEmpty else { throw ОтказИстории.неверныйВход }
            let граф = try данные("fuma/packages/переход-сцены/определение.json")
            let определение = try ОпределениеОператора.разобрать(граф)
            переходСцены = определение
            let журнал = try каталог.map { try ЖурналКнопкиСцены(архив: $0, снимок: байтыСнимкаСцены, граф: граф) }
            журналКнопкиСцены = журнал
            восстановленнаяРедакцияСцены = try журнал?.восстановить(адрес: кнопка.адрес) {
                try ПереходКнопкиСцены.вычислить($0, определение: определение)
            } ?? 0
        } else {
            переходСцены = nil
            журналКнопкиСцены = nil
            восстановленнаяРедакцияСцены = 0
        }
        редакцияСцены = восстановленнаяРедакцияСцены
        слойСцены = try снимокСлоя?.текстура(устройство: устройство, редакция: восстановленнаяРедакцияСцены)
        показ = try ПредъявлениеМаскиMetal(программа: программа("предъявление-маски-metal/определение.json"),
            устройство: устройство, тёмныеГлифы: true, композицияСцены: слойСцены != nil)
        if режим == .правило {
            проверкаПравила = try ПроверкаПравилаВвода(
                начальное: ПравилоВводаFUMA(определение: программа("текстовый-буфер/начальное-правило-ввода.json")),
                изменение: программа("текстовый-буфер/изменить-правило-ввода.json"))
        }
        if редактор.неполныйХвост {
            показатьОтказЗаписи(ОшибкаКонтейнера.неполныйХвост)
        } else if номерВерсии != 0 {
            состояние = "Восстановлена версия \(номерВерсии) · выделение \(память.текст.начало)…\(память.текст.конец)"
        }
    }

    private static func вход(_ аргументы: [String], режим: РежимОкна) throws -> (URL, URL?, [URL], URL?) {
        let файлы = FileManager.default
        if режим == .фон || режим == .бустрофедон || режим == .восстановление || режим == .целыйЛист, аргументы.count != 4 {
            throw Отказ.нуженАбсолютныйКаталогИсторииВнеРепозитория
        }
        if аргументы.count == 1, Bundle.main.bundleIdentifier == "fum.app.text-editor",
           let ресурсы = Bundle.main.resourceURL {
            guard режим == .обычный else { return (ресурсы, nil, [], nil) }
            let поддержка = try файлы.url(for: .applicationSupportDirectory, in: .userDomainMask,
                appropriateFor: nil, create: true)
            let каталог = поддержка.appending(path: "fum.app.text-editor/История", directoryHint: .isDirectory)
            try файлы.createDirectory(at: каталог, withIntermediateDirectories: true,
                attributes: [.posixPermissions: 0o700])
            return (ресурсы, каталог, [], nil)
        }

        guard аргументы.count >= 2, аргументы.count.isMultiple(of: 2), аргументы[1].hasPrefix("/") else { throw Отказ.нуженПутьКРепозиторию }
        guard !режим.проверкаКлавиатуры || аргументы.count == 2 else {
            throw Отказ.проверкаВводаТребуетПустогоСеанса
        }
        let корень = URL(filePath: аргументы[1], directoryHint: .isDirectory)
        guard аргументы.count >= 4 else { return (корень, nil, [], nil) }
        guard аргументы[2] == "--история", аргументы[3].hasPrefix("/") else {
            throw Отказ.нуженАбсолютныйКаталогИсторииВнеРепозитория
        }
        let адрес = URL(filePath: аргументы[3], directoryHint: .isDirectory)
        var отношение: FileManager.URLRelationship = .other
        try файлы.getRelationship(&отношение, ofDirectoryAt: корень, toItemAt: адрес)
        guard отношение == .other else { throw Отказ.нуженАбсолютныйКаталогИсторииВнеРепозитория }
        if режим == .фон || режим == .бустрофедон || режим == .восстановление, try !файлы.contentsOfDirectory(atPath: адрес.path).isEmpty {
            throw Отказ.проверкаВводаТребуетПустогоСеанса
        }
        var продолжения: [URL] = []
        var новыйСегмент: URL?
        for индекс in stride(from: 4, to: аргументы.count, by: 2) {
            let ключ = аргументы[индекс]
            let имя = аргументы[индекс + 1]
            guard (режим == .обычный || режим == .проверкаMCP), имя.hasPrefix("/"), новыйСегмент == nil,
                  ключ == "--сегмент-истории" || ключ == "--новый-сегмент-истории" else {
                throw Отказ.нуженАбсолютныйКаталогИсторииВнеРепозитория
            }
            let путь = URL(filePath: имя, directoryHint: .isDirectory)
            let проверяемый = ключ == "--новый-сегмент-истории" ? путь.deletingLastPathComponent() : путь
            try файлы.getRelationship(&отношение, ofDirectoryAt: корень, toItemAt: проверяемый)
            guard отношение == .other else { throw Отказ.нуженАбсолютныйКаталогИсторииВнеРепозитория }
            if ключ == "--сегмент-истории" { продолжения.append(путь) }
            else { новыйСегмент = путь }
        }
        return (корень, адрес, продолжения, новыйСегмент)
    }

    private struct СменаШрифта: Codable, Equatable {
        let файл: String
        let sha256: String
    }

    private static let событиеNovem = СменаШрифта(файл: "Novem.ttf",
        sha256: "378a5215e5f35a379ee3a691e0c271d01d27f80feb98a6d023a43ac9a55bb5aa")
    private static let событиеCanada1500 = СменаШрифта(файл: "Canada1500-Regular.ttf",
        sha256: "b7bb9c1621265160b64d2f4418828cdcec1c882f05edef0d1819b5922d4a762b")

    func загрузитьШрифтДоски() {
        guard режим == .обычный else { return }
        do {
            let событие = Self.событиеCanada1500
            let данные = try каноническиеДанные(событие)
            let новыйРастр = try загрузитьРастр(событие.файл)
            let новыйКадр = try Self.кадр(память.текст, растр: новыйРастр, ввод: вводТекста,
                ширина: размерРаскладки.ширина, высота: размерРаскладки.высота, сПолями: true, запрошеннаяПерваяСтрока: 0)
            if let каталогСеанса {
                let путь = каталогСеанса.appending(path: РедакторСИсториейFUMA.каталогШрифтов,
                    directoryHint: .isDirectory)
                try FileManager.default.createDirectory(at: путь, withIntermediateDirectories: true,
                    attributes: [.posixPermissions: 0o700])
                let сегмент = try Сегмент(кореньДанных: путь, запись: true)
                guard !сегмент.естьХвост else { throw ОшибкаКонтейнера.неполныйХвост }
                func описание(_ номер: Int) -> ОписаниеНаблюдения {
                    .init(идентификатор: "шрифт-\(номер)", тип: "fuma.выбор-шрифта",
                        источник: "редактор-FUMA", время: "порядок-\(номер)",
                        спецификация: Data("fuma.шрифт.1".utf8))
                }
                var прежнее: СменаШрифта?
                for (индекс, запись) in сегмент.записи.enumerated() {
                    let ожидаемое = описание(индекс + 1)
                    guard запись.описание == ожидаемое else { throw ОтказИстории.несовместимыйСегмент }
                    let выбор = try JSONDecoder().decode(СменаШрифта.self,
                        from: сегмент.извлечь(ожидаемое.идентификатор))
                    guard выбор == Self.событиеNovem || выбор == событие
                    else { throw ОтказИстории.несовместимыйСегмент }
                    прежнее = выбор
                }
                if прежнее != событие {
                    _ = try сегмент.добавить(описание(сегмент.записи.count + 1), данные: данные)
                }
            }
            растр = новыйРастр
            подтверждённыйКадр = новыйКадр
            номерКадра += 1
            строка = новыйКадр
            запроситьКадр?()
        } catch {
            состояние = "Шрифт · отказ \(error)"
            NSLog("Шрифт FUMA: %@", String(describing: error))
        }
    }

    /// Изолированная проверка физического адаптера, сеанса, маски и повтора без NSWindow.
    struct ЗамерОтложенногоВвода: Encodable {
        let клавиш, версий, кадр: Int
        let отложенныйПоказ: Bool
        let p95ОбработкиНс, p95ПачкиНс, всегоНс: UInt64
        let sha256Маски: String
    }

    static func измеритьОтложенныйВводБезОкна(_ аргументы: [String]) throws -> ЗамерОтложенногоВвода {
        guard аргументы.count == 3, аргументы[0].hasPrefix("/"), аргументы[1].hasPrefix("/"),
              let пачек = Int(аргументы[2]), (1...48).contains(пачек),
              try FileManager.default.contentsOfDirectory(atPath: аргументы[1]).isEmpty
        else { throw Отказ.проверкаВводаТребуетПустогоСеанса }
        let сеанс = try СеансОкнаТекста(аргументы: ["fum-text-window", "--потоковый-ввод-unicode",
            аргументы[0], "--история", аргументы[1]])
        сеанс.раскладка = .латиница
        let размер = сеанс.размерРаскладки
        let начало = DispatchTime.now().uptimeNanoseconds
        var обработка: [UInt64] = []
        var интервалыПачек: [UInt64] = []
        for _ in 0..<пачек {
            let началоПачки = DispatchTime.now().uptimeNanoseconds
            for _ in 0..<8 {
                let приём = DispatchTime.now().uptimeNanoseconds
                _ = сеанс.принять(клавиша: 4, фаза: .вниз, модификаторы: 0, ожиданиеAppKitНс: 30_000_000)
                _ = сеанс.принять(клавиша: 4, фаза: .вверх, модификаторы: 0, ожиданиеAppKitНс: 30_000_000)
                обработка.append(DispatchTime.now().uptimeNanoseconds - приём)
            }
            _ = try сеанс.подготовитьПоказ(ширина: размер.ширина, высота: размер.высота, масштаб: 1)
            интервалыПачек.append(DispatchTime.now().uptimeNanoseconds - началоПачки)
        }
        let время = DispatchTime.now().uptimeNanoseconds - начало
        let клавиш = пачек * 8
        let текст = String(repeating: "a", count: клавиш)
        guard сеанс.текстДляДоступности == текст, сеанс.отложенныйКадрВвода == nil,
              let версия = сеанс.ссылкаНаВерсию, версия.номер == клавиш * 2,
              try сеанс.редактор.повторитьВвод(версии: версия)?.текст == текст
        else { throw Отказ.проверкаКоманд("Повтор записи длинного отложенного ввода") }
        func p95(_ интервалы: [UInt64]) -> UInt64 {
            интервалы.sorted()[(95 * интервалы.count + 99) / 100 - 1]
        }
        let маска = try Data(сеанс.строка.растр.прочитатьМаску())
        let отпечаток = SHA256.hash(data: маска).map { String(format: "%02x", $0) }.joined()
        return .init(клавиш: клавиш, версий: версия.номер, кадр: сеанс.номерКадра,
            отложенныйПоказ: сеанс.разрешёнОтложенныйВвод, p95ОбработкиНс: p95(обработка),
            p95ПачкиНс: p95(интервалыПачек), всегоНс: время, sha256Маски: отпечаток)
    }

    static func проверитьОтложенныйВводБезОкна(_ аргументы: [String]) throws -> [String: Int] {
        guard аргументы.count == 2, аргументы.allSatisfy({ $0.hasPrefix("/") }),
              try FileManager.default.contentsOfDirectory(atPath: аргументы[1]).isEmpty
        else { throw Отказ.проверкаВводаТребуетПустогоСеанса }
        let сеанс = try СеансОкнаТекста(аргументы: ["fum-text-window", "--потоковый-ввод-unicode",
            аргументы[0], "--история", аргументы[1]])
        guard сеанс.разрешёнОтложенныйВвод else { throw Отказ.проверкаКоманд("Нужен FUMA_DEFER_QUEUED_RENDER=1") }
        сеанс.раскладка = .латиница
        let начальныйКадр = сеанс.номерКадра
        for _ in 1...3 {
            _ = сеанс.принять(клавиша: 4, фаза: .вниз, модификаторы: 0, ожиданиеAppKitНс: 30_000_000)
            _ = сеанс.принять(клавиша: 4, фаза: .вверх, модификаторы: 0, ожиданиеAppKitНс: 30_000_000)
        }
        guard сеанс.номерКадра == начальныйКадр, сеанс.отложеноПравок == 3, сеанс.текстДляДоступности == "aaa",
              let версия = сеанс.ссылкаНаВерсию, версия.номер == 6,
              try сеанс.редактор.повторитьВвод(версии: версия)?.текст == "aaa"
        else { throw Отказ.проверкаКоманд("Запись до растеризации: \(сеанс.состояние), отложено \(сеанс.отложеноПравок), текст \(сеанс.текстДляДоступности.debugDescription)") }
        do {
            try сеанс.закончитьОтложенныйКадр { _ in throw РастрMetal.Ошибка.выполнение }
            throw Отказ.проверкаКоманд("Ожидался отказ растеризации после записи")
        } catch РастрMetal.Ошибка.выполнение {
            guard сеанс.отложенныйКадрВвода != nil, сеанс.отложеноПравок == 3,
                  сеанс.номерКадра == начальныйКадр, сеанс.ссылкаНаВерсию == версия,
                  try сеанс.редактор.повторитьВвод(версии: версия)?.текст == "aaa"
            else { throw Отказ.проверкаКоманд("Отказ растеризации изменил записанный ввод") }
        }
        let размер = сеанс.размерРаскладки
        let контроль = try сеанс.разложить(сеанс.память.текст, ширина: размер.ширина, высота: размер.высота)
        let кадр = try сеанс.подготовитьПоказ(ширина: размер.ширина, высота: размер.высота, масштаб: 1)
        guard кадр.номер == начальныйКадр + 3, кадр.версия == версия, сеанс.отложенныйКадрВвода == nil,
              кадр.кадр.расположение == контроль.расположение,
              try кадр.кадр.растр.прочитатьМаску() == контроль.растр.прочитатьМаску()
        else { throw Отказ.проверкаКоманд("Отложенный кадр записанного текста") }

        _ = сеанс.принять(клавиша: 4, фаза: .вниз, модификаторы: 0, ожиданиеAppKitНс: 30_000_000)
        _ = сеанс.принять(клавиша: 4, фаза: .вверх, модификаторы: 0, ожиданиеAppKitНс: 30_000_000)
        let версияДоХолста = сеанс.ссылкаНаВерсию
        _ = сеанс.принять(клавиша: 41, фаза: .вниз, модификаторы: 0)
        let фон = try сеанс.подготовитьПоказ(ширина: размер.ширина, высота: размер.высота, масштаб: 1)
        guard сеанс.отложенныйКадрВвода == nil, фон.версия == nil, сеанс.ссылкаНаВерсию == версияДоХолста,
              сеанс.номерВерсии == 8,
              try фон.кадр.растр.прочитатьМаску().allSatisfy({ $0 == 0 })
        else { throw Отказ.проверкаКоманд("Esc после отложенного ввода") }
        return ["версий": сеанс.номерВерсии, "кадр-текста": кадр.номер, "кадр-холста": фон.номер, "отказов-растеризации": 1]
    }

    static func проверитьКомандыБезОкна(_ аргументы: [String], сЗаписьюСтраниц: Bool = false) throws -> [String: Int] {
        if !сЗаписьюСтраниц, аргументы.count == 4, ["--unicode-undo", "--unicode-redo"].contains(аргументы[3]) {
            guard аргументы.prefix(3).allSatisfy({ $0.hasPrefix("/") }) else { throw ОтказИстории.неверныйВход }
            let отмена = аргументы[3] == "--unicode-undo"
            let источник = URL(filePath: аргументы[1], directoryHint: .isDirectory)
            let цель = URL(filePath: аргументы[2], directoryHint: .isDirectory)
            let история = try ХранилищеВерсийFUMA<СнимокТекстовогоРедактораFUMA>(архивРедактора: источник)
            let до = отмена ? "aйёa" : "aйё"
            let после = отмена ? "aйё" : "aйёa"
            var отношение = FileManager.URLRelationship.other
            try FileManager.default.getRelationship(&отношение, ofDirectoryAt: источник.resolvingSymlinksInPath(),
                                                     toItemAt: цель.resolvingSymlinksInPath())
            guard отношение == .other, !история.неполныйХвост, история.текущая == (отмена ? 8 : 6),
                  история.снимок.текст.utf8.elementsEqual(до.utf8),
                  отмена ? история.отменаДоступна : история.повторДоступен
            else { throw ОтказИстории.неверныйВход }
            _ = try РедакторСИсториейFUMA.скопироватьАрхив(из: история, в: цель)
            let сеанс = try СеансОкнаТекста(аргументы: ["fum-text-window", "--потоковый-ввод-unicode",
                аргументы[0], "--история", аргументы[2]])
            // Нажатие и отпускание записаны отдельно. Между ними буква уже введена.
            for (номер, текст) in [(7, "aйёa"), (отмена ? 6 : 8, после)] {
                guard try сеанс.переходИстории(отмена ? .отменить : .повторить) == (отмена ? .отменено : .повторено),
                      сеанс.ссылкаНаВерсию?.номер == номер,
                      сеанс.текстДляДоступности.utf8.elementsEqual(текст.utf8)
                else { throw ОтказИстории.неверныйВход }
            }
            guard let версия = сеанс.ссылкаНаВерсию else { throw ОтказИстории.неверныйВход }
            return ["версия-текста": версия.номер]
        }
        if !сЗаписьюСтраниц, аргументы.count == 3, аргументы.last == "--экранные-клавиши" {
            guard аргументы.prefix(2).allSatisfy({ $0.hasPrefix("/") }),
                  try FileManager.default.contentsOfDirectory(atPath: аргументы[1]).isEmpty
            else { throw Отказ.проверкаВводаТребуетПустогоСеанса }
            let сеанс = try СеансОкнаТекста(аргументы: ["fum-text-window", "--потоковый-ввод-unicode",
                аргументы[0], "--история", аргументы[1]])
            return try проверитьСлойКлавиш(сеанс)
        }
        if !сЗаписьюСтраниц, аргументы.count == 3, аргументы.last == "--unicode" {
            let корень = аргументы[0], путь = аргументы[1]
            guard корень.hasPrefix("/"), путь.hasPrefix("/"),
                  try FileManager.default.contentsOfDirectory(atPath: путь).isEmpty
            else { throw Отказ.проверкаВводаТребуетПустогоСеанса }
            let версия = try autoreleasepool { () throws -> СсылкаНаВерсиюFUMA in
                let сеанс = try СеансОкнаТекста(аргументы: ["fum-text-window", "--потоковый-ввод-unicode",
                    корень, "--история", путь])
                for (раскладка, код) in [(Раскладка.латиница, 4), (.кириллица, 20), (.кириллица, 53), (.латиница, 4)] {
                    сеанс.раскладка = раскладка
                    сеанс.экранноеНажатие(код, маска: 0)
                }
                guard let версия = сеанс.ссылкаНаВерсию, сеанс.текстДляДоступности.utf8.elementsEqual("aйёa".utf8)
                else { throw ОтказИстории.неверныйВход }
                return версия
            }
            let каталог = URL(filePath: путь, directoryHint: .isDirectory)
            let история = try ХранилищеВерсийFUMA<СнимокТекстовогоРедактораFUMA>(архивРедактора: каталог)
            guard версия.номер == история.текущая,
                  let повтор = try история.повторитьВвод(версии: версия), повтор.текст.utf8.elementsEqual("aйёa".utf8)
            else { throw ОтказИстории.неверныйВход }
            return ["версия-текста": версия.номер]
        }
        guard аргументы.count == 2, аргументы.allSatisfy({ $0.hasPrefix("/") }),
              try FileManager.default.contentsOfDirectory(atPath: аргументы[1]).isEmpty else {
            throw Отказ.проверкаВводаТребуетПустогоСеанса
        }
        let каталог = URL(filePath: аргументы[1], directoryHint: .isDirectory)
        let первый = try проверитьФизическиеКоманды(
            корень: аргументы[0], каталог: аргументы[1])
        if сЗаписьюСтраниц {
            let исходная = try ХранилищеВерсийFUMA<СнимокТекстовогоРедактораFUMA>(архивРедактора: каталог)
            _ = try исходная.подготовитьСтраницыРедактора(в: каталог)
        }
        let (версияТекста, версияЛиста, кадрХолста) = сЗаписьюСтраниц
            ? try проверитьФизическиеКоманды(корень: аргументы[0], каталог: аргументы[1], сЗаписьюСтраниц: true)
            : первый
        let история = try ХранилищеВерсийFUMA<СнимокТекстовогоРедактораFUMA>(архивРедактора: каталог)
        let снимокТекста = try история.прочитатьВерсию(версияТекста).снимок
        let снимокЛиста = try история.прочитатьВерсию(версияЛиста).снимок
        guard снимокТекста.текст == "A\n", снимокЛиста.текст == "A\na\n",
              снимокТекста.лист == снимокЛиста.лист,
              try история.повторитьВвод(версии: версияТекста) == снимокТекста,
              try история.повторитьВвод(версии: версияЛиста) == снимокЛиста
        else { throw ОтказИстории.неверныйВход }
        var итог = ["версия-текста": версияТекста.номер, "версия-листа": версияЛиста.номер, "кадр-холста": кадрХолста]
        if сЗаписьюСтраниц {
            guard try история.адресаСтраницЗаписи(первый.0) == nil,
                  версияТекста.номер > первый.1.номер
            else { throw ОтказИстории.неверныйВход }
            for (версия, ожидаемый) in [(версияТекста, снимокТекста), (версияЛиста, снимокЛиста)] {
                guard let адреса = try история.адресаСтраницЗаписи(версия),
                      адреса.count == 1, let адрес = адреса.first
                else { throw ОтказИстории.неверныйВход }
                let страница = try история.прочитатьСтраницуЗаписи(адрес, версии: версия)
                let снимок = try JSONDecoder().decode(СнимокТекстовогоРедактораFUMA.self,
                    from: Data(страница.prefix(while: { $0 != 0 })))
                guard снимок == ожидаемый else { throw ОтказИстории.неверныйВход }
            }
            итог["страниц-версии-текста"] = 1
        }
        return итог
    }

    struct НаблюдениеИсторииМодуля: Encodable {
        let pid: Int32
        let выпуски: [String]
        let снимки: [String]
        let совместимостьПроверена: Bool
    }

    static func проверитьИсториюМодуля(_ каталог: URL, несовместимый: Bool) throws -> НаблюдениеИсторииМодуля {
        guard let ресурсы = Bundle.main.resourceURL, каталог.path.hasPrefix("/"),
              try FileManager.default.contentsOfDirectory(atPath: каталог.path).isEmpty
        else { throw ОтказИстории.неверныйВход }
        let путь = ресурсы.appending(path: "fuma/packages/текстовый-буфер/переход.json")
        let данные = try НативныйОбразABI1.прочитать(путь, предел: 65_536)
        guard let модуль = try НативныйПереходТекста.изРесурсовПриложения(граф: данные),
              let вторая = модуль.версии.first(where: { $0 != модуль.начальная })
        else { throw НативныйПереходТекста.Отказ.квитанция }
        let пробы = try модуль.пробы(граф: ОпределениеОператора.разобрать(данные))
        var выпуски: [String] = []
        func активировать(_ версия: String) throws {
            try модуль.активировать(версия, пробы: пробы) {
                let квитанция = try JSONEncoder().encode(версия)
                try квитанция.write(to: каталог.appending(path: "активация-\(выпуски.count).json"),
                    options: .withoutOverwriting)
                выпуски.append(версия)
            }
        }
        try активировать(модуль.начальная)
        var ссылки: [СсылкаНаВерсиюFUMA] = []
        var снимки: [СнимокТекстовогоРедактораFUMA] = []
        do {
            let сеанс = try СеансОкнаТекста(аргументы: ["fum-text-window", ресурсы.path, "--история", каталог.path],
                проверяемыйМодуль: модуль)
            let редактор = сеанс.редактор
            guard let раскладка = сеанс.таблицы[.латиница] else { throw ОтказИстории.неверныйВход }
            func клавиша(_ код: Int, номер: Int) throws {
                try редактор.принять(.init(номер: номер, клавиша: код, фаза: .вниз, модификаторы: 0),
                    раскладка: раскладка)
                guard let версия = редактор.ссылкаНаВерсию else { throw ОтказИстории.неверныйВход }
                ссылки.append(версия)
                снимки.append(try редактор.прочитатьВерсию(версия))
            }
            try клавиша(4, номер: 1)
            let адресДоСмены = редактор.последняяЗаписьИстории
            do {
                try активировать(вторая)
                if несовместимый { throw НативныйПереходТекста.Отказ.проба }
            } catch НативныйОбразABI1.Отказ.интерфейс where несовместимый {
                guard модуль.активнаяВерсия == модуль.начальная, выпуски == [модуль.начальная]
                else { throw НативныйПереходТекста.Отказ.проба }
            }
            guard адресДоСмены == редактор.последняяЗаписьИстории, редактор.память.текст.текст == "a"
            else { throw ОтказИстории.неверныйВход }
            try клавиша(5, номер: 2)
            try активировать(модуль.начальная)
            try клавиша(42, номер: 3)
        }
        let архив = try ХранилищеВерсийFUMA<СнимокТекстовогоРедактораFUMA>(архивРедактора: каталог)
        guard снимки.map(\.текст) == ["a", "ab", "a"], Set(ссылки.map(\.номер)).count == 3 else {
            throw ОтказИстории.неверныйВход
        }
        for (ссылка, ожидание) in zip(ссылки, снимки) {
            guard try архив.прочитатьВерсию(ссылка).снимок == ожидание,
                  try архив.повторитьВвод(версии: ссылка) == ожидание
            else { throw ОтказИстории.неверныйВход }
        }
        return .init(pid: ProcessInfo.processInfo.processIdentifier, выпуски: выпуски,
            снимки: снимки.map(\.текст), совместимостьПроверена: несовместимый)
    }

    private static func проверитьФизическиеКоманды(корень: String, каталог: String, сЗаписьюСтраниц: Bool = false)
        throws -> (СсылкаНаВерсиюFUMA, СсылкаНаВерсиюFUMA, Int) {
        let сеанс = try СеансОкнаТекста(аргументы: ["fum-text-window", "--потоковый-ввод-unicode",
            корень, "--история", каталог] + (сЗаписьюСтраниц ? ["--запись-адресов-страниц"] : []))
        сеанс.раскладка = .латиница
        if сЗаписьюСтраниц {
            while !сеанс.текстДляДоступности.isEmpty {
                guard try сеанс.переходИстории(.отменить) == .отменено else {
                    throw ОтказИстории.неверныйВход
                }
            }
        }
        let адаптер = ФизическаяКлавиатураMac()
        func клавиша(_ код: Int, _ фаза: NSEvent.EventType, command: Bool = false) throws {
            guard let событие = NSEvent.keyEvent(with: фаза, location: .zero, modifierFlags: command ? [.command] : [],
                timestamp: 0, windowNumber: 0, context: nil, characters: "", charactersIgnoringModifiers: "",
                isARepeat: false, keyCode: UInt16(код)) else { throw ОтказИстории.неверныйВход }
            _ = адаптер.перехватить(событие, принять: сеанс.принять)
        }
        func command(_ удерживается: Bool) throws {
            guard let событие = CGEvent(keyboardEventSource: nil, virtualKey: UInt16(kVK_Command), keyDown: удерживается)
            else { throw ОтказИстории.неверныйВход }
            событие.type = .flagsChanged
            событие.flags = удерживается
                ? CGEventFlags(rawValue: CGEventFlags.maskCommand.rawValue | UInt64(NX_DEVICELCMDKEYMASK)) : []
            guard let appKit = NSEvent(cgEvent: событие) else { throw ОтказИстории.неверныйВход }
            _ = адаптер.перехватить(appKit, принять: сеанс.принять)
        }
        func нажать(_ код: Int, command: Bool = false) throws {
            try клавиша(код, .keyDown, command: command)
            try клавиша(код, .keyUp, command: command)
        }

        let сценарий = URL(filePath: корень, directoryHint: .isDirectory)
            .appending(path: "fuma/packages/текстовый-буфер/проверка-жестов.json")
        let шаги = try JSONDecoder().decode([[String]].self, from: Data(contentsOf: сценарий))
        guard шаги.count == 4 else { throw ОтказИстории.неверныйВход }
        func выполнитьШаг(_ индекс: Int) throws {
            for действие in шаги[индекс] {
                switch действие {
                case "line-break-chord":
                    try клавиша(kVK_Space, .keyDown)
                    try command(true)
                    try нажать(kVK_ANSI_J, command: true)
                    try command(false)
                    try клавиша(kVK_Space, .keyUp)
                case "escape":
                    try нажать(kVK_Escape)
                case "latin-a":
                    try нажать(kVK_ANSI_A)
                case "command-keypad-enter":
                    try нажать(kVK_ANSI_KeypadEnter, command: true)
                default:
                    throw ОтказИстории.неверныйВход
                }
            }
        }

        try клавиша(kVK_ANSI_A, .keyDown)
        try command(true)
        try нажать(kVK_ANSI_E, command: true)
        try command(false)
        try клавиша(kVK_ANSI_A, .keyUp)
        guard сеанс.текстДляДоступности == "A" else { throw Отказ.проверкаКоманд("Keyboard: \(сеанс.состояние)") }

        try выполнитьШаг(0)
        guard сеанс.текстДляДоступности == "A\n", let версияТекста = сеанс.ссылкаНаВерсию
        else { throw Отказ.проверкаКоманд("Перенос: \(сеанс.состояние)") }

        try command(true)
        guard сеанс.поиск != nil else { throw Отказ.проверкаКоманд("Начало LEAP: \(сеанс.состояние)") }
        try клавиша(kVK_Escape, .keyDown, command: true)
        guard сеанс.поиск == nil, сеанс.текстДляДоступности.isEmpty,
              сеанс.ссылкаНаВерсию == версияТекста else { throw Отказ.проверкаКоманд("Отмена LEAP: \(сеанс.состояние)") }
        try клавиша(kVK_Escape, .keyUp, command: true)
        try command(false)
        let версияДоХолста = сеанс.ссылкаНаВерсию
        try выполнитьШаг(1)
        let фон = try сеанс.подготовитьПоказ(ширина: 640, высота: 110, масштаб: 1)
        guard сеанс.текстДляДоступности.isEmpty, сеанс.ссылкаНаВерсию == версияДоХолста, фон.версия == nil,
              try фон.кадр.растр.прочитатьМаску().allSatisfy({ $0 == 0 }) else { throw Отказ.проверкаКоманд("Фоновый холст: \(сеанс.состояние)") }
        try выполнитьШаг(2)
        guard сеанс.текстДляДоступности == "A\na" else { throw Отказ.проверкаКоманд("Ввод на холсте") }
        try выполнитьШаг(3)
        guard сеанс.текстДляДоступности == "A\na\n", let версияЛиста = сеанс.ссылкаНаВерсию, версияЛиста != версияТекста,
              try сеанс.подготовитьПоказ(ширина: 640, высота: 110, масштаб: 1).версия == версияЛиста
        else { throw Отказ.проверкаКоманд("Перенос строки с холста: \(сеанс.состояние)") }
        return (версияТекста, версияЛиста, фон.номер)
    }

    func потерянФокус() {
        маршрутKeyboard?.сбросить()
        ревизияОсновыKeyboard = nil
        guard память.поиск != nil || аккордПереноса != nil else { return }
        _ = принять(клавиша: 0, фаза: .потеряФокуса, модификаторы: 0)
    }

    func подписи(_ коды: [Int], маска: Int) throws -> [Int: String] {
        guard let таблица = таблицы[раскладка] else { return [:] }
        var результат = [Int: String]()
        for код in коды {
            результат[код] = try вводТекста.подписьКлавиши(
                .init(номер: номерСобытия + 1, клавиша: код, фаза: .вниз, модификаторы: маска),
                раскладка: таблица, правило: память.правилоВвода)
        }
        return результат
    }

    var запросЗнаков: String? {
        let текст = память.текст
        guard обычноеОкно, текстВиден, память.поиск == nil, текст.начало == текст.конец,
              let профиль = вводТекста.профильГрафем,
              let границы = try? профиль.границы(текст.текст).байты, границы.indices.contains(текст.конец)
        else { return nil }
        let начало = границы[max(0, текст.конец - 65)]
        let конец = границы[текст.конец]
        let хвост = String(decoding: текст.текст.utf8.dropFirst(начало).prefix(конец - начало), as: UTF8.self)
        let слово = хвост.reversed().prefix { знак in
            !знак.isWhitespace && знак != "\\" && !знак.unicodeScalars.contains {
                $0.properties.isIdeographic || CharacterSet.symbols.contains($0)
            }
        }
        guard слово.count <= 64, String(слово).utf8.count <= 256 else { return nil }
        return String(слово.reversed())
    }

    func выбратьЗнак(_ знак: String, запрос: String) -> Bool {
        guard запрос == запросЗнаков else { return false }
        return применитьТекст(выбор: .init(запрос: запрос, знак: знак))
    }

    func заменитьЛист(_ текст: String) -> Bool { применитьТекст(замена: текст) }

    private func применитьТекст(выбор: СобытиеКлавишиFUMA.ВыборЗнака? = nil, замена: String? = nil) -> Bool {
        guard let таблица = таблицы[раскладка] else { return false }
        let до = редактор.ревизия
        номерСобытия += 1
        let вход = СобытиеКлавишиFUMA(номер: номерСобытия, клавиша: 0, фаза: .вниз, модификаторы: 0,
            выборЗнака: выбор, заменаЛиста: замена)
        _ = обработатьКлавишу(вход, таблица: таблица, ожиданиеAppKitНс: nil)
        return редактор.ревизия != до
    }

    func экранноеНажатие(_ код: Int, маска: Int) {
        guard обычноеОкно, текстВиден else { return }
        _ = принять(клавиша: код, фаза: .вниз, модификаторы: маска)
        _ = принять(клавиша: код, фаза: .вверх, модификаторы: маска)
    }

    func принять(клавиша: Int, фаза: СобытиеКлавишиFUMA.Фаза, модификаторы: Int) -> Bool {
        принять(клавиша: клавиша, фаза: фаза, модификаторы: модификаторы, ожиданиеAppKitНс: nil)
    }

    func принять(клавиша: Int, фаза: СобытиеКлавишиFUMA.Фаза, модификаторы: Int,
                 ожиданиеAppKitНс: UInt64?, времяИсточника: ОтметкаВремениFUMA? = nil) -> Bool {
        номерСобытия += 1
        guard let таблица = таблицы[раскладка] else { return false }
        let событие = СобытиеКлавишиFUMA(номер: номерСобытия, клавиша: клавиша,
            фаза: фаза, модификаторы: клавиша == 40 ? 0 : модификаторы, времяИсточника: времяИсточника)
        do {
            let дальше = try аккордПереноса?.принять(событие, раскладка: таблица) ?? [событие]
            var перехвачено = true
            for вход in дальше {
                let принято = обработатьКлавишу(вход, таблица: таблица,
                    ожиданиеAppKitНс: вход.номер == событие.номер ? ожиданиеAppKitНс : nil)
                if вход.номер == событие.номер { перехвачено = принято }
            }
            return перехвачено
        } catch {
            показатьОтказЗаписи(error)
            return true
        }
    }

    private func обработатьКлавишу(_ вход: СобытиеКлавишиFUMA, таблица: ТаблицаКлавишFUMA,
                                  ожиданиеAppKitНс: UInt64?) -> Bool {
        let приём = DispatchTime.now().uptimeNanoseconds
        let номер = вход.номер
        let клавиша = вход.клавиша
        let фаза = вход.фаза
        let модификаторы = вход.модификаторы
        let времяИсточника = вход.времяИсточника
        let букваБезМодификаторов = (4...29).contains(клавиша) && модификаторы == 0
        let отложитьКадр = ((режим == .обычный && разрешёнОтложенныйВвод) || проверяетШтатнуюОчередь) && поиск == nil
            && фаза == .вниз && букваБезМодификаторов && (ожиданиеAppKitНс ?? 0) >= 16_000_000
        if отложеноПравок >= 8 || (!отложитьКадр && !(букваБезМодификаторов && фаза == .вверх)) {
            do {
                let былКадр = отложенныйКадрВвода != nil
                try закончитьОтложенныйКадр()
                if былКадр { запроситьКадр?() }
            } catch {
                отказПоказа("Отложенный кадр: \(error)")
                return true
            }
        }
        let текст = память.текст
        let строкиКурсора = фаза == .вниз && (клавиша == 81 || клавиша == 82)
            ? СтрокиКурсораFUMA(диапазоны: строка.диапазоныСтрок, начало: текст.начало, конец: текст.конец)
            : nil
        var событие = СобытиеКлавишиFUMA(номер: номер, клавиша: клавиша,
            фаза: фаза, модификаторы: модификаторы, строкиКурсора: строкиКурсора,
            времяИсточника: времяИсточника, префиксПереноса: вход.префиксПереноса, выборЗнака: вход.выборЗнака, заменаЛиста: вход.заменаЛиста)
        let былПоиск = поиск != nil
        do {
            if let ревизияОсновыKeyboard, ревизияОсновыKeyboard != редактор.ревизия {
                маршрутKeyboard?.сбросить()
                self.ревизияОсновыKeyboard = nil
            }
            if let графЛистов, !изолированнаяПроверкаMCP || проверочнаяГраницаЛиста,
               !былПоиск, клавиша == 41 {
                switch try ЛистыИХолстFUMA.действие(
                    .init(номер: номер, клавиша: клавиша, фаза: фаза, модификаторы: 0),
                    текстВиден: текстВиден, граф: графЛистов) {
                case .новыйЛист:
                    throw ОтказИстории.неверныйВход
                case .скрытьТекст:
                    try показатьХолст()
                case .безИзменения:
                    if фаза == .вниз { открытьПолноэкранныйХолст?() }
                    return true
                }
                маршрутKeyboard?.сбросить()
                ревизияОсновыKeyboard = nil
                запроситьКадр?()
                return true
            }
            let вводПоверхХолста = try !текстВиден && (
                событие.префиксПереноса != nil || вводТекста.назначенаВставка(
                    событие, раскладка: таблица, правило: память.правилоВвода))
            guard текстВиден || вводПоверхХолста else { return модификаторы & 8 == 0 }
            if клавиша == 40 || событие.префиксПереноса != nil || событие.выборЗнака != nil || событие.заменаЛиста != nil {
                маршрутKeyboard?.сбросить()
                ревизияОсновыKeyboard = nil
            } else if case .keyboard(let направление)? = try маршрутKeyboard?.принять(событие) {
                guard let направление else { return true }
                событие = .init(номер: номер, клавиша: клавиша, фаза: фаза, модификаторы: модификаторы,
                    времяИсточника: времяИсточника, направлениеKeyboard: направление,
                    клавишаОсновыKeyboard: направление == "↓" ? маршрутKeyboard?.клавишаОсновы : nil)
            }
            var новыйКадр: РендерСтрокиMetal.КадрСтроки?
            var новыйПлан: РендерСтрокиMetal.ПланКадраСтроки?
            var построениеМаски: ClosedRange<UInt64>?
            let переход = try редактор.принять(событие, раскладка: таблица, меткаРаскладки: раскладка.rawValue) { текст in
                let начало = DispatchTime.now().uptimeNanoseconds
                if объединяетПроверочныеКадры || отложитьКадр {
                    новыйПлан = try планРаскладки(текст, ширина: размерРаскладки.ширина, высота: размерРаскладки.высота)
                } else if границаПредъявления != nil {
                    новыйПлан = try Self.планКадра(текст, растр: растр, ввод: вводТекста,
                        ширина: размерРаскладки.ширина, высота: размерРаскладки.высота)
                } else {
                    новыйКадр = try разложить(текст, ширина: размерРаскладки.ширина, высота: размерРаскладки.высота)
                }
                let конец = DispatchTime.now().uptimeNanoseconds
                построениеМаски = начало...конец
                if режим.проверкаФизическойКлавиши {
                    проверкаКлавиши.подготовкаМаскиМс = Double(конец - начало) / 1_000_000
                }
            }
            if клавиатураПроверочнойОчереди.подключена, переход.изменилось, let построениеМаски {
                подготовкаПроверочнойКлавишиНс = построениеМаски.upperBound - построениеМаски.lowerBound
            }
            if вводПоверхХолста, переход.изменилось {
                текстВиден = true
                кадрХолста = nil
            }
            if let направление = событие.направлениеKeyboard, переход.завершённыйШаг {
                маршрутKeyboard?.подтверждено(направление)
                ревизияОсновыKeyboard = редактор.ревизия
            } else if событие.выборЗнака == nil, событие.префиксПереноса == nil, маршрутKeyboard != nil, фаза == .вниз, модификаторы & 8 == 0,
                      (4...39).contains(клавиша) || (45...56).contains(клавиша),
                      let правка = переход.правка, правка.началоБайт == правка.конецБайт,
                      переход.память.текст.конец == текст.начало + 1,
                      переход.память.текст.начало == переход.память.текст.конец {
                try маршрутKeyboard?.принять(событие, введенаОснова: true)
                ревизияОсновыKeyboard = редактор.ревизия
            }
            if let новыйПлан {
                if объединяетПроверочныеКадры || отложитьКадр {
                    let кадр = ОтложенныйКадр(план: новыйПлан, ввод: .init(домен: ревизияРедактора.сеанс,
                        событие: номер, приём: приём, обработано: DispatchTime.now().uptimeNanoseconds,
                        построениеМаски: построениеМаски,
                        возникло: ожиданиеAppKitНс.flatMap { $0 <= приём ? приём - $0 : nil }))
                    if отложитьКадр {
                        сохранитьОтложенныйКадр(кадр)
                    } else {
                        планПроверочнойСерии = кадр
                    }
                } else {
                    ожидающийПлан = новыйПлан
                }
            }
            if фаза == .вниз, let границаПредъявления {
                новыйКадр = try кадрПослеЗаписи(клавиша: клавиша, граница: границаПредъявления)
            }
            if переход.завершённыйШаг {
                подтверждённыйКадр = новыйКадр ?? строка
            }
            if let новыйКадр {
                номерКадра += 1
                последнийЗамерВвода = (номерКадра, .init(домен: ревизияРедактора.сеанс,
                    событие: номер, приём: приём, обработано: DispatchTime.now().uptimeNanoseconds,
                    построениеМаски: построениеМаски,
                    возникло: ожиданиеAppKitНс.flatMap { $0 <= приём ? приём - $0 : nil }))
                строка = новыйКадр
            }
            if событие.фаза == .вниз && переход.изменилось {
                проверкаПравила?.записать(событие, после: переход.память.текст)
            }
            if клавиша == 41, фаза == .вниз, былПоиск, поиск == nil, !изолированнаяПроверкаMCP {
                try показатьХолст()
                запроситьКадр?()
                return true
            }
            let ввод = "Событие \(номер) · клавиша \(клавиша) · \(фаза.rawValue)"
            let кадр = "состояние \(память.текст.номер) · кадр \(номерКадра)"
            let курсор = "выделение \(память.текст.начало)…\(память.текст.конец)"
            состояние = "\(ввод) · \(кадр) · \(курсор) · \(переход.исход)"
            if новыйКадр != nil { запроситьКадр?() }
            return переход.перехвачено || переход.изменилось || переход.завершённыйШаг
        } catch {
            показатьОтказЗаписи(error)
            if былПоиск {
                редактор.вернутьПодтверждённое()
                номерКадра += 1
                строка = подтверждённыйКадр
            }
            let причина = (error as? ОшибкаИсполнения)?.код ?? String(describing: type(of: error))
            состояние = "Событие \(номер) · отказ \(причина) · состояние \(память.текст.номер) · кадр \(номерКадра)"
            if проверяетШтатнуюОчередь {
                FileHandle.standardError.write(Data("Отказ очереди AppKit, событие \(номер), тип \(причина)\n".utf8))
            }
            if режим == .восстановление { отказПоказа(состояние) }
            return былПоиск
        }
    }

    private func показатьХолст() throws {
        кадрХолста = try растр.кадрХолста(ширина: размерРаскладки.ширина, высота: размерРаскладки.высота)
        текстВиден = false
        предъявление = nil
        состояние = "Фоновый холст"
        номерКадра += 1
        открытьПолноэкранныйХолст?()
    }

    func перейти(_ команда: КомандаИсторииFUMA, ветвь: Int? = nil) {
        guard поиск == nil else { return }
        do {
            _ = try переходИстории(команда, ветвь: ветвь)
        } catch {
            состояние = "История · отказ \(String(describing: error)) · версия \(номерВерсии)"
        }
    }

    @discardableResult
    func переходИстории(_ команда: КомандаИсторииFUMA, ветвь: Int? = nil) throws -> ИсходИсторииFUMA {
        try изменитьИсторию { проверить in
            try редактор.перейти(команда, ветвь: ветвь, проверить: проверить)
        }
    }

    func адресВыборки(_ диапазон: Range<Int>, версия: Int?) throws -> АдресТекстовойВыборкиFUMA {
        try редактор.адресВыборки(диапазон, версия: версия)
    }

    func найтиВИстории(_ шаблон: String, глубина: Int,
                       от начала: СсылкаНаВерсиюFUMA? = nil) throws -> [АдресТекстовойВыборкиFUMA] {
        try редактор.найтиВИстории(шаблон, глубина: глубина, от: начала)
    }

    func предпросмотрВыборочнойОтмены(_ версия: СсылкаНаВерсиюFUMA, по ревизии: РевизияРедактораFUMA)
        throws -> ПредпросмотрВыборочнойОтменыFUMA {
        try редактор.предпросмотрВыборочнойОтмены(версия, перенос: переносПравки, по: ревизии)
    }

    static let пределГлубиныПоиска = 32

    func восстановитьВТекущуюВыборку(_ источник: АдресТекстовойВыборкиFUMA, по ревизии: РевизияРедактораFUMA) throws {
        let текст = память.текст
        let цель = try адресВыборки(текст.начало..<текст.конец, версия: nil)
        _ = try восстановитьВыборку(цель, из: источник, по: ревизии)
    }

    func геометрияПредъявленнойСцены(запрос: СобытиеСнимкаДисплея, рамка: CGRect,
                                       ширина: Int, высота: Int) -> ГеометрияПредъявленнойСцены? {
        guard let предъявление, предъявление.квитанция.номерКадра == номерКадра,
              предъявление.квитанция.ширина == ширина, предъявление.квитанция.высота == высота
        else { return nil }
        return .init(pid: Int(ProcessInfo.processInfo.processIdentifier), запрос: запрос,
                     кадр: предъявление.квитанция.номерКадра, ширина: ширина, высота: высота,
                     рамка: рамка, редакция: редакцияСцены,
                     сцена: снимокСлояСцены ?? .init(схема: "fum.снимок-кадра-сцены.1", цвет: [1, 1, 1], кнопка: nil),
                     текст: предъявление.контуры?.снимок(предъявление.сцена.геометрия))
    }

    func нажатьКнопкуПредъявленнойСцены(адрес: String) throws -> Bool {
        guard предъявление?.квитанция.номерКадра == номерКадра else { return false }
        return try нажатьКнопкуСцены(адрес: адрес, редакция: редакцияСцены, поверхностьДоступна: true)
    }

    func нажатьКнопкуСцены(адрес: String, редакция: Int, поверхностьДоступна: Bool) throws -> Bool {
        guard let снимокСлояСцены, let кнопка = кнопкаСцены, let переходСцены else { return false }
        let вход = НажатиеКнопкиСцены(адресЭлемента: кнопка.адрес, адресНажатия: адрес,
            редакцияСцены: редакцияСцены, редакцияНажатия: редакция,
            поверхностьДоступна: поверхностьДоступна ? 1 : 0)
        let следующая = try ПереходКнопкиСцены.вычислить(вход, определение: переходСцены)
        guard следующая >= 0 else { return false }
        let текстура = try снимокСлояСцены.текстура(устройство: кадр.устройство, редакция: следующая)
        try журналКнопкиСцены?.добавить(вход, итог: следующая)
        редакцияСцены = следующая
        слойСцены = текстура
        номерКадра += 1
        запроситьКадр?()
        return true
    }

    func указатьСЗаписью(_ событие: СобытиеУказателяAppKitFUMA, поверхность: ПоверхностьУказателяFUMA?) {
        указать(событие, поверхность: поверхность, записывать: true)
    }

    func указатьБезЗаписи(_ событие: СобытиеУказателяAppKitFUMA, поверхность: ПоверхностьУказателяFUMA?) {
        указать(событие, поверхность: поверхность, записывать: false)
    }

    @inline(__always)
    private func указать(_ событие: СобытиеУказателяAppKitFUMA, поверхность: ПоверхностьУказателяFUMA?, записывать: Bool) {
        guard текстВиден, (!синтетическийВвод || проверочноеНажатие || удерживаетПроверочныйПоказ),
              поиск == nil, !отказИсторииПоказа,
              let предъявление, let версия = предъявление.версия,
              let поверхность,
              (поверхность.ширина, поверхность.высота) == (предъявление.квитанция.ширина, предъявление.квитанция.высота),
              let пиксель = поверхность.пиксель(в: событие.точкаВОкне)
        else { return }
        do {
            let x = Double(пиксель.x) / Double(поверхность.ширина)
            let y = Double(пиксель.y) / Double(поверхность.высота)
            let размер = SIMD2(поверхность.ширина, поверхность.высота)
            let (поX, поY) = разделение.границыКнопки(размер)
            if let кнопка = кнопкаСцены, поX.contains(x), поY.contains(y) {
                _ = try нажатьКнопкуПредъявленнойСцены(адрес: кнопка.адрес)
                return
            }
            let текст = разделение.размерТекста(размер)
            guard пиксель.x < текст.x, пиксель.y < текст.y else { return }
            if версия != ссылкаНаВерсию {
                guard записывать, let запись = предъявление.запись, let журналПоказа else { return }
                if удерживаетПроверочныйПоказ, let проба = физическоеУказание {
                    guard !проверочноеНажатие, событие.кнопка == 0, событие.щелчки == 1,
                          проба.кадр == предъявление.квитанция.номерКадра,
                          проба.запись == запись, проба.ревизия == редактор.ревизия,
                          try журналПоказа.предъявление(номер: запись).выборка(x: пиксель.x, y: пиксель.y)?.диапазон
                              == (проба.позиция..<(проба.позиция + 1))
                    else { return }
                }
                let ссылка = ИсторияВниманияFUMA.Кадр(запись: запись, сеанс: редактор.ревизия.сеанс,
                    номер: предъявление.квитанция.номерКадра)
                let внимание = try редактор.открытьВнимание(ИсторияВниманияFUMA.местныйПользователь)
                if try редактор.принятьЗадержанноеУказание(ссылка, x: пиксель.x, y: пиксель.y,
                    внимание: внимание, журнал: журналПоказа, исходноеСобытие: событие, поверхность: поверхность) != nil {
                    показатьПричины()
                    if удерживаетПроверочныйПоказ {
                        физическоеУказание?.принято = true
                        (проверочнаяПоверхность as? ПолотноКадраMetal.ВидКадра)?.изолированнаяПроверка = true
                        запроситьКадр?()
                    }
                }
                return
            }
            guard let исходный = предъявление.сцена.геометрия.пиксельИсходника(x: пиксель.x, y: пиксель.y) else { return }
            let адрес: АдресТекстовойВыборкиFUMA
            if let запись = предъявление.запись, let журналПоказа {
                let сохранённое = try журналПоказа.предъявление(номер: запись)
                guard сохранённое.версия == версия, сохранённое.кадр == предъявление.квитанция.номерКадра,
                      сохранённое.сцена?.строка.проекцияUTF8?.профиль == память.текст.профильГрафем,
                      let выборка = try сохранённое.выборка(x: пиксель.x, y: пиксель.y) else { return }
                адрес = выборка
            } else {
                guard let временный = try предъявление.сцена.строка.выборка(
                    x: исходный.x, y: исходный.y, программа: выборУказателем
                ) else { return }
                адрес = try .init(версия: версия, диапазон: временный,
                    байтыUTF8: предъявление.сцена.строка.проекцияUTF8?.выборка(временный))
            }
            let указание = УказаниеВыборкиFUMA(выборка: адрес, кадр: предъявление.квитанция.номерКадра, x: пиксель.x, y: пиксель.y,
                исходноеСобытие: событие, поверхность: поверхность)
            let номер = номерСобытия + 1
            let ревизия = редактор.ревизия
            let итог: ИсходИсторииFUMA
            if записывать {
                итог = try изменитьИсторию { проверить in
                    try редактор.выбратьУказателем(указание, номер: номер, по: ревизия, записьПоказа: предъявление.запись, проверить: проверить)
                }
            } else {
                итог = try изменитьИсторию { проверить in
                    try редактор.выбратьБезНаблюдения(указание, номер: номер, по: ревизия, проверить: проверить)
                }
            }
            if итог == .сохранено { номерСобытия = номер }
            if записывать, итог == .сохранено, let пределОтветов,
               let показ = предъявление.запись, let журналПоказа {
                let внимание = try редактор.открытьВнимание(ИсторияВниманияFUMA.местныйПользователь)
                guard let индекс = внимание.события.indices.last else { throw ОтказИстории.неверныйВход }
                let ответ = try редактор.записатьОтветУказателя(индекс, сеанс: ревизия.сеанс, показ: показ,
                    версия: версия, маска: 8, вПределах: 0..<пределОтветов, отбором: ОтборВниманияFUMA(), журнал: журналПоказа)
                if ответ == .исчерпан { состояние = "Выборка · исчерпан диапазон ответов указателя" }
            }
        } catch {
            состояние = "Выборка · отказ \(String(describing: error)) · версия \(номерВерсии)"
        }
    }

    func восстановитьВыборку(_ цель: АдресТекстовойВыборкиFUMA, из источника: АдресТекстовойВыборкиFUMA,
                             по ревизии: РевизияРедактораFUMA) throws -> ИсходИсторииFUMA {
        try изменитьИсторию { проверить in
            try редактор.восстановитьВыборку(цель, из: источника, по: ревизии, проверить: проверить)
        }
    }

    func сохранитьВыборочнуюОтмену(_ версия: СсылкаНаВерсиюFUMA, по ревизии: РевизияРедактораFUMA)
        throws -> РезультатВыборочнойОтменыFUMA {
        try изменитьИсторию(показать: { итог in
            switch итог {
            case .сохранено: "Выборочная отмена сохранена"
            case .конфликт(let версия): "Конфликт в версии \(версия.номер)"
            }
        }) { проверить in
            try редактор.сохранитьВыборочнуюОтмену(версия, перенос: переносПравки, по: ревизии,
                                                  проверить: проверить)
        }
    }

    private func изменитьИсторию(
        _ применить: ((ПамятьТекстаFUMA) throws -> Void) throws -> ИсходИсторииFUMA
    ) throws -> ИсходИсторииFUMA {
        try изменитьИсторию(показать: { $0.rawValue }, применить)
    }

    private func изменитьИсторию<Итог>(
        показать: (Итог) -> String, _ применить: ((ПамятьТекстаFUMA) throws -> Void) throws -> Итог
    ) throws -> Итог {
        var новыйКадр: РендерСтрокиMetal.КадрСтроки?
        let итог: Итог
        do {
            try закончитьОтложенныйКадр()
            итог = try применить { текст in
                новыйКадр = try разложить(текст, ширина: размерРаскладки.ширина, высота: размерРаскладки.высота)
            }
        } catch {
            показатьОтказЗаписи(error)
            throw error
        }
        if let новыйКадр {
            подтверждённыйКадр = новыйКадр
            номерКадра += 1
            строка = новыйКадр
        }
        состояние = "\(показать(итог)) · версия \(номерВерсии) · кадр \(номерКадра) · выделение \(память.текст.начало)…\(память.текст.конец)"
        return итог
    }

    func продолжитьИсторию(в каталог: URL) throws {
        guard отказЗаписиИстории != nil, каталог.isFileURL, каталог.path.hasPrefix("/") else {
            throw ОтказИстории.неверныйВход
        }
        try закончитьОтложенныйКадр()
        let сеанс = UUID()
        let размеры = try ЖурналРазмеровFUMA(программа: программаРазмеров,
            каталог: ЖурналРазмеровFUMA.каталог(в: каталог, сеанс: сеанс))
        try редактор.продолжитьЗапись(в: каталог, сеанс: сеанс)
        каталогСеанса = каталог
        журналПоказа = ЖурналПредъявленияFUMA(каталог: каталог, сеанс: сеанс)
        журналРазмеров = размеры
        номерКадра += 1
        первыйКадрСеанса = номерКадра
        предъявление = nil
        последнийЗамерВвода = nil
        последняяПрокрутка = nil
        отказИсторииПоказа = false
        отказЗаписиИстории = nil
        состояние = "История продолжена · версия \(номерВерсии)"
    }

    private func показатьОтказЗаписи(_ ошибка: any Error) {
        guard отказЗаписиИстории == nil, let отказ = ошибка as? ОшибкаКонтейнера else { return }
        let причина: String
        switch отказ {
        case .система(ENOSPC): причина = "Недостаточно места"
        case .неполныйХвост: причина = "Обнаружена незавершённая запись"
        default: return
        }
        отказЗаписиИстории = "\(причина) · подтверждена версия \(номерВерсии) · выберите «Продолжить историю в новом сегменте» или закройте окно и выполните --скопировать-архив-редактора"
    }

    func подтвердитьРазмер(ширина: Int, высота: Int, масштаб: Double) throws -> РазмерПоверхностиFUMA? {
        let наблюдение = try журналРазмеров?.подтвердить(ширина: ширина, высота: высота, масштаб: масштаб)
        guard масштаб.isFinite, масштаб > 0 else { return наблюдение }
        let часть = разделение.размерТекста(.init(ширина, высота))
        let размерОкна = (ширина: Int(min(16_384, max(16, Double(часть.x) / масштаб))),
                           высота: Int(min(16_384, max(110, Double(часть.y) / масштаб))))
        if размерОкна != ожидаемыйРазмер {
            ожидаемыйРазмер = размерОкна
            Task { @MainActor [weak self] in
                guard let self, self.ожидаемыйРазмер == размерОкна else { return }
                self.переразложить(ширина: размерОкна.ширина, высота: размерОкна.высота)
            }
        }
        return наблюдение
    }

    func подготовитьПоказ(ширина: Int, высота: Int, масштаб: Double) throws -> ПодготовкаПоказаMetal {
        try закончитьОтложенныйКадр()
        let наблюдение = try подтвердитьРазмер(ширина: ширина, высота: высота, масштаб: масштаб)
        let размер = ожидаемыйРазмер
        if !текстВиден {
            if let прежний = кадрХолста, (прежний.растр.ширина, прежний.растр.высота) != размер {
                кадрХолста = nil
                номерКадра += 1
            }
            let фон = try кадрХолста ?? растр.кадрХолста(ширина: размер.ширина, высота: размер.высота)
            кадрХолста = фон
            return .init(номер: номерКадра, версия: nil, кадр: фон, размер: наблюдение,
                прокрутка: nil, времяВвода: nil)
        }
        переразложить(ширина: размер.ширина, высота: размер.высота)
        guard (размерРаскладки.ширина, размерРаскладки.высота) == размер else { throw РастрMetal.Ошибка.команда }
        return .init(номер: номерКадра, версия: ссылкаНаВерсию, кадр: строка, размер: наблюдение,
            прокрутка: прокруткаКадра, времяВвода: последнийЗамерВвода?.кадр == номерКадра ? последнийЗамерВвода?.время : nil)
    }

    private(set) var последнийЗамерВвода: (кадр: Int, время: ВремяВводаFUMA)?

    private var последняяПрокрутка: (кадр: Int, вход: ПрокруткаКадраFUMA)?

    var прокруткаКадра: ПрокруткаКадраFUMA? {
        guard let последняяПрокрутка, последняяПрокрутка.кадр == номерКадра else { return nil }
        return последняяПрокрутка.вход
    }

    func прокрутить(_ событие: СобытиеПрокруткиMacFUMA) {
        let шаги = событие.сдвигСтрок
        guard режим != .обычный, шаги != 0, строка.диапазоныСтрок.count > 1 else { return }
        let перваяДо = строка.перваяВидимаяСтрока
        let запрос = перваяДо + шаги
        do {
            let новый = try Self.кадр(память.текст, растр: растр, ширина: размерРаскладки.ширина, высота: размерРаскладки.высота,
                запрошеннаяПерваяСтрока: запрос)
            guard новый.перваяВидимаяСтрока != строка.перваяВидимаяСтрока else { return }
            if поиск == nil { подтверждённыйКадр = новый }
            номерКадра += 1
            последняяПрокрутка = (номерКадра, .init(событие: событие, перваяДо: перваяДо,
                перваяПосле: новый.перваяВидимаяСтрока, запрос: новый.запросВидимыхСтрок))
            строка = новый
        } catch {
            отказПоказа("Прокрутка текста: \(error)")
        }
    }

    private func переразложить(ширина: Int, высота: Int) {
        do { try закончитьОтложенныйКадр() }
        catch {
            отказПоказа("Отложенный кадр: \(error)")
            return
        }
        guard (ширина, высота) != (размерРаскладки.ширина, размерРаскладки.высота) else { return }
        do {
            let ручнаяСтрока = строка.расположение.запрошеннаяПерваяСтрока.map { _ in строка.перваяВидимаяСтрока }
            let подтверждённый = try разложить(редактор.подтверждённыйТекст, ширина: ширина, высота: высота,
                запрошеннаяПерваяСтрока: поиск == nil ? ручнаяСтрока : nil)
            let текущий = поиск == nil ? подтверждённый
                : try разложить(память.текст, ширина: ширина, высота: высота,
                    запрошеннаяПерваяСтрока: ручнаяСтрока)
            подтверждённыйКадр = подтверждённый
            номерКадра += 1
            строка = текущий
        } catch {
            отказПоказа("Перераскладка текста: \(error)")
        }
    }

    func записатьПоказ(_ квитанция: КвитанцияПоказаMetal, версия: СсылкаНаВерсиюFUMA,
                       масштаб: Double, время: Double?, поколениеРазмера: Int?,
                       сцена: ПредъявлениеFUMA.СценаСтроки, подготовка: Int?,
                       снимок: ПредъявлениеFUMA.СвидетельствоСнимка?, отправленоНс: UInt64?, отправка: Int?) async -> Int? {
        guard квитанция.номерКадра >= первыйКадрСеанса, !отказИсторииПоказа else { return nil }
        let носитель = носительПоказа
        let ошибка = ошибкаОчереди
        let начало = изолированнаяПроверкаMCP ? DispatchTime.now().uptimeNanoseconds : nil
        let задержка = задержатьЗапись ? проверкаЗаписи : nil
        задержатьЗапись = false
        do {
            let запись = try ПредъявлениеFUMA.СценаСтроки(геометрия: сцена.геометрия, строка: сцена.строка,
                    отпечатокВыбора: ПредъявлениеFUMA.СценаСтроки.отпечаток(выборУказателем),
                    определениеВыбора: выборУказателем.данные(), прокрутка: сцена.прокрутка, определениеВидимыхСтрок: сцена.определениеВидимыхСтрок,
                    разбиениеСтрок: сцена.разбиениеСтрок, определениеРазбиения: сцена.определениеРазбиения,
                    диапазоныРазбиения: сцена.диапазоныРазбиения,
                    времяВвода: сцена.времяВвода, началоОтрисовки: сцена.началоОтрисовки,
                    передОтправкой: сцена.передОтправкой,
                    полученаКвитанция: сцена.полученаКвитанция)
            let позиция = редактор.последняяЗаписьИстории
            let сборка = ревизияСборки
            let номер: Int? = try await withCheckedThrowingContinuation { продолжение in
                очередьПоказа.async {
                    do {
                        if ошибка.withLock({ $0 }) { throw ОтказИстории.неверныйВход }
                        if let задержка {
                            задержка.withLock { $0 = true }
                            Thread.sleep(forTimeInterval: 0.4)
                            задержка.withLock { $0 = false }
                        }
                        let итог = try носитель.withLockUnchecked { журнал in
                            try журнал?.записать(кадр: квитанция.номерКадра, версия: версия,
                                ширина: квитанция.ширина, высота: квитанция.высота, масштаб: масштаб,
                                времяMetalСекунды: время ?? 0, сборка: сборка, поколениеРазмера: поколениеРазмера,
                                сцена: запись, пропуск: время == 0, подготовлено: время == nil && отправленоНс == nil,
                                подготовка: подготовка, снимок: снимок, отправленоНс: отправленоНс,
                                отправка: отправка, позицияИстории: позиция)
                        }
                        продолжение.resume(returning: итог)
                    } catch {
                        ошибка.withLock { $0 = true }
                        продолжение.resume(throwing: error)
                    }
                }
                if let начало { времяЖурналаПоказаНс += DispatchTime.now().uptimeNanoseconds - начало }
            }
            return квитанция.номерКадра >= первыйКадрСеанса ? номер : nil
        } catch {
            if квитанция.номерКадра >= первыйКадрСеанса { отказИсторииПоказа = true }
            return nil
        }
    }

    func предъявлено(_ квитанция: КвитанцияПоказаMetal, запись: Int?, версия: СсылкаНаВерсиюFUMA?,
                    сцена: ПредъявлениеFUMA.СценаСтроки, снимок: ПредъявлениеМаскиMetal.КопияТекстуры?,
                    контуры: РастрMetal.ИсточникКонтуров?) {
        guard !удерживаетПроверочныйПоказ, квитанция.номерКадра >= первыйКадрСеанса else { return }
        предъявление = (квитанция, запись, версия, сцена, контуры)
        состояниеПоказа = "Metal · \(квитанция.ширина) × \(квитанция.высота) пикселей · показан кадр \(квитанция.номерКадра)"
        guard квитанция.номерКадра == номерКадра else { return }
        if режим != .обычный, поиск == nil, let запись, let версия, let журналПоказа {
            let первая = сцена.строка.запрошеннаяПерваяСтрока.map { _ in строка.перваяВидимаяСтрока }
            do {
                try редактор.сохранитьПредъявленнуюПрокрутку(строка: первая, версия: версия,
                    запись: запись, в: журналПоказа)
            } catch {
                показатьОтказЗаписи(error)
            }
        }
        guard режим.проверяетПоказ else { return }
        do {
            if режим == .восстановление {
                try проверитьВосстановление(запись: запись, версия: версия)
            } else if режим == .грамматическийПеренос {
                try проверитьГрамматическийПеренос(сцена)
            } else if проверкаЦелогоЛиста {
                try проверитьЦелыйЛист(квитанция, сцена: сцена)
            } else if проверкаБустрофедона {
                try проверитьБустрофедон(квитанция, сцена: сцена, снимок: снимок)
            } else if режим.проверкаФизическойКлавиши {
                switch try проверкаКлавиши.принять(квитанция, события: номерСобытия, память: память.текст,
                    расположение: расположение, версия: номерВерсии, переносПоШирине: режим == .переносПоШирине) {
                case .нажать(let код, let текстСистемы):
                    try ПроверкаФизическойКлавиши.отправить(текстСистемы, клавиша: код, принять: принять)
                    проверкаКлавиши.закончитьВвод()
                case .прокрутить(let шаги):
                    guard let вид = проверочнаяПоверхность as? ПолотноКадраMetal.ВидКадра
                    else { throw ОтказИстории.неверныйВход }
                    try вид.проверочнаяПрокрутка(шаги)
                case .завершить(let наблюдения):
                    try завершитьПроверку(наблюдения)
                }
            } else if let шаг = try проверкаПравила?.принять(квитанция, память: память, события: номерСобытия) {
                try выполнитьПроверкуПравила(шаг)
            } else {
                try завершитьПроверку(квитанция)
            }
        } catch {
            отказПоказа(String(describing: error))
        }
    }

    private let границаПредъявления: ОпределениеОператора?
    private var ожидающийПлан: РендерСтрокиMetal.ПланКадраСтроки?
    private var восстановленнаяВерсия: Int?
    private var проверяетВосстановление = false

    private func кадрПослеЗаписи(клавиша: Int, граница: ОпределениеОператора) throws -> РендерСтрокиMetal.КадрСтроки? {
        guard let план = ожидающийПлан else { return nil }
        struct Вход: Encodable {
            let естьПринятоеСостояние = true
            let клавиша: Int
            let границаГруппы = false
            let запросПоказа = false
        }
        let вход = String(decoding: try каноническиеДанные(Вход(клавиша: клавиша)), as: UTF8.self)
        let результат = try AutomationExecutor.выполнить(граница, вход: .текст(вход)).результат
        guard case .текст(let ответ) = результат else { throw Отказ.проверкаВосстановления }
        guard try JSONDecoder().decode(Bool.self, from: Data(ответ.utf8)) else { return nil }
        let проба = клавиша == 41 && восстановленнаяВерсия == nil
        let готовый: РендерСтрокиMetal.КадрСтроки
        do {
            if проба { throw РастрMetal.Ошибка.выполнение }
            готовый = try растр.растеризовать(план)
        } catch РастрMetal.Ошибка.выполнение where проба {
            guard let версия = ссылкаНаВерсию, версия.номер == 3,
                  let повтор = try редактор.повторитьВвод(версии: версия),
                  повтор == СнимокТекстовогоРедактораFUMA(память)
            else { throw Отказ.проверкаВосстановления }
            готовый = try разложить(повтор.открыть(номер: память.текст.номер).текст, ширина: размерРаскладки.ширина, высота: размерРаскладки.высота)
            guard готовый.расположение == план.расположение else { throw Отказ.проверкаВосстановления }
            восстановленнаяВерсия = версия.номер
        }
        ожидающийПлан = nil
        return готовый
    }

    private func проверитьВосстановление(запись: Int?, версия: СсылкаНаВерсиюFUMA?) throws {
        if !проверяетВосстановление {
            проверяетВосстановление = true
            for _ in 0..<3 {
                _ = принять(клавиша: 21, фаза: .вниз, модификаторы: 0)
                _ = принять(клавиша: 21, фаза: .вверх, модификаторы: 0)
            }
            guard номерВерсии == 3, память.текст.текст == "ppp" else { throw Отказ.проверкаВосстановления }
            _ = принять(клавиша: 41, фаза: .вниз, модификаторы: 0)
            _ = принять(клавиша: 41, фаза: .вверх, модификаторы: 0)
            guard номерВерсии == 3, восстановленнаяВерсия == 3 else { throw Отказ.проверкаВосстановления }
            return
        }
        if номерВерсии == 3 {
            guard восстановленнаяВерсия == 3, версия == ссылкаНаВерсию, запись != nil, ожидающийПлан == nil
            else { throw Отказ.проверкаВосстановления }
            _ = принять(клавиша: 40, фаза: .вниз, модификаторы: 0)
            _ = принять(клавиша: 40, фаза: .вверх, модификаторы: 0)
            return
        }
        guard номерВерсии == 4, версия == ссылкаНаВерсию, запись != nil, ожидающийПлан == nil,
              память.текст.текст == "ppp\n", let восстановленнаяВерсия
        else { throw Отказ.проверкаВосстановления }
        var итог = ["восстановленнаяВерсия": восстановленнаяВерсия, "версияПослеEnter": номерВерсии,
            "событий": номерСобытия, "последнийКадр": номерКадра]
        if безАктивации {
            guard !NSApp.isActive, NSApp.keyWindow == nil, активаций == 0 else { throw Отказ.проверкаВосстановления }
            итог["активаций"] = активаций
        }
        try завершитьПроверку(итог)
    }

    private func проверитьГрамматическийПеренос(_ сцена: ПредъявлениеFUMA.СценаСтроки) throws {
        guard var запрос = сцена.разбиениеСтрок, let диапазоны = сцена.диапазоныРазбиения,
              запрос.запрещённыеГраницы == Array(5..<15),
              диапазоны.filter({ $0.lowerBound < 15 }) == [0..<4, 4..<15],
              сцена.строка.строки?.map(\.начало) == диапазоны.map(\.lowerBound)
        else { throw Отказ.проверкаКоманд("Грамматические границы предъявленного листа: \(String(describing: сцена.диапазоныРазбиения))") }
        запрос.запрещённыеГраницы = nil
        let обычные = try запрос.выполнить(ОпределениеОператора.разобрать(определениеРазбиения))
        guard обычные.contains(where: { (5..<15).contains($0.lowerBound) }),
              диапазоны.filter({ $0.lowerBound >= 16 }) == обычные.filter({ $0.lowerBound >= 16 }),
              обычные.contains(where: { (21..<31).contains($0.lowerBound) })
        else { throw Отказ.проверкаКоманд("Контрольный перенос без грамматических ограничений") }
        try завершитьПроверку([
            "строки": диапазоны.map { [$0.lowerBound, $0.upperBound] },
            "контроль": обычные.map { [$0.lowerBound, $0.upperBound] },
        ])
    }

    private func проверитьЦелыйЛист(_ квитанция: КвитанцияПоказаMetal,
                                    сцена: ПредъявлениеFUMA.СценаСтроки) throws {
        if let прежний = версияПрежнегоЛиста {
            guard память.лист == прежний.лист,
                  память.текст.текст == прежний.послеReturn, let новаяВерсия = ссылкаНаВерсию,
                  новаяВерсия != прежний.ссылка,
                  сцена.геометрия.размерИсходника.y > 16_384,
                  сцена.геометрия.пиксельИсходника(x: 0, y: квитанция.высота / 2) == nil,
                  let выделение = ожидаемоеВыделениеЛиста, let высотаДоСжатияЛиста, let высотаПослеСжатияЛиста
            else { throw Отказ.проверкаКоманд("Перенос на текущем листе или его масштаб") }
            let снимок = try редактор.прочитатьВерсию(прежний.ссылка).открыть(номер: прежний.ссылка.номер)
            guard снимок.лист == прежний.лист, снимок.текст.текст == прежний.текст
            else { throw Отказ.проверкаКоманд("Прежний лист не восстановился из архива") }
            guard let вид = проверочнаяПоверхность as? ПолотноКадраMetal.ВидКадра,
                  let окно = вид.window else { throw Отказ.проверкаКоманд("Окно полноэкранной пробы") }
            let размер = CGSize(width: квитанция.ширина, height: квитанция.высота)
            let полныйЭкран = окно.styleMask.contains(.fullScreen)
            let номерПолногоКадра: Int
            switch переходПолногоЭкрана {
            case nil:
                guard !полныйЭкран else { throw Отказ.проверкаКоманд("Начальный оконный режим") }
                переходПолногоЭкрана = .вход(оконная: размер, кадр: квитанция.номерКадра)
                DispatchQueue.main.async { окно.toggleFullScreen(nil) }
                return
            case let .вход(оконная, кадр):
                guard полныйЭкран, размер != оконная, квитанция.номерКадра > кадр else { return }
                переходПолногоЭкрана = .выход(оконная: оконная, полныйКадр: квитанция.номерКадра)
                DispatchQueue.main.async { окно.toggleFullScreen(nil) }
                return
            case let .выход(оконная, полныйКадр):
                guard !полныйЭкран, размер == оконная, квитанция.номерКадра > полныйКадр else { return }
                номерПолногоКадра = полныйКадр
            }
            try завершитьПроверку(["строк": Self.строкиПроверкиЛиста, "началоВыделения": выделение.lowerBound,
                                  "конецВыделения": выделение.upperBound, "высотаОкна": высотаДоСжатияЛиста,
                                  "высотаПослеИзменения": высотаПослеСжатияЛиста,
                                  "новаяВерсия": новаяВерсия.номер, "прежняяВерсия": прежний.ссылка.номер,
                                  "провереноДействийКлавиатуры": 4, "полноэкранныйКадр": номерПолногоКадра,
                                  "кадрПослеВозврата": квитанция.номерКадра])
            return
        }
        guard let полосы = сцена.строка.строки, полосы.map(\.начало) == (0..<Self.строкиПроверкиЛиста).map({ $0 * 3 }),
              сцена.геометрия.размерИсходника.y > 16_384, кадр.высота <= размерРаскладки.высота,
              сцена.геометрия.пиксельИсходника(x: 0, y: квитанция.высота / 2) == nil,
              let последняя = полосы.last, последняя.границыГрафем.count == (текстПослеКлавишЛиста == nil ? 3 : 4)
        else { throw Отказ.проверкаКоманд("Геометрия целого листа") }
        if let текстПослеКлавишЛиста {
            guard память.текст.текст == текстПослеКлавишЛиста, let версия = ссылкаНаВерсию, let лист = память.лист
            else { throw Отказ.проверкаКоманд("Предъявление после клавиатурной вставки") }
            var символы = Array(текстПослеКлавишЛиста)
            символы.insert("\n", at: память.текст.начало)
            версияПрежнегоЛиста = (версия, лист, текстПослеКлавишЛиста, String(символы))
            try ПроверкаФизическойКлавиши.отправить("\r", клавиша: kVK_Return, принять: принять)
            return
        }
        if let ожидаемоеВыделениеЛиста {
            let выделение = память.текст.начало..<память.текст.конец
            guard выделение == ожидаемоеВыделениеЛиста else {
                throw Отказ.проверкаКоманд("Щелчок по последней строке: \(выделение)")
            }
            if let высотаДоСжатияЛиста {
                guard размерРаскладки.высота != высотаДоСжатияЛиста else { return }
                высотаПослеСжатияЛиста = размерРаскладки.высота
                try проверитьКлавишиЛиста(выделение)
            } else {
                высотаДоСжатияЛиста = размерРаскладки.высота
                try установитьПроверочныйРазмер(ширина: nil, высота: размерРаскладки.высота == 300 ? 320 : 300)
            }
            return
        }
        let координаты = последняя.границыГрафем
        let между = min(координаты[0], координаты[1])..<max(координаты[0], координаты[1])
        guard let вид = проверочнаяПоверхность as? ПолотноКадраMetal.ВидКадра,
              let y = (0..<квитанция.высота).first(where: {
                  сцена.геометрия.пиксельИсходника(x: квитанция.ширина / 2, y: $0)
                      .map { последняя.полоса.contains($0.y) } == true
              }),
              let x = (0..<квитанция.ширина).first(where: {
                  сцена.геометрия.пиксельИсходника(x: $0, y: y).map { между.contains($0.x) } == true
              })
        else { throw Отказ.проверкаКоманд("Последняя строка недоступна для указателя") }
        ожидаемоеВыделениеЛиста = последняя.начало..<(последняя.начало + 1)
        проверочноеНажатие = true
        defer { проверочноеНажатие = false }
        try вид.проверочноеНажатие(x: x, y: y)
    }

    private func проверитьКлавишиЛиста(_ выделение: Range<Int>) throws {
        let конец = выделение.upperBound
        var символы = Array(память.текст.текст)
        try ПроверкаФизическойКлавиши.отправить("\u{f703}", клавиша: kVK_RightArrow, принять: принять)
        guard память.текст.начало == конец, память.текст.конец == конец
        else { throw Отказ.проверкаКоманд("Стрелка на вписанном листе") }
        let адаптер = ФизическаяКлавиатураMac()
        func command(_ удерживается: Bool) throws {
            guard let событие = CGEvent(keyboardEventSource: nil, virtualKey: UInt16(kVK_Command), keyDown: удерживается)
            else { throw Отказ.проверкаКоманд("Модификатор LEAP") }
            событие.type = .flagsChanged
            событие.flags = удерживается ? CGEventFlags(rawValue: CGEventFlags.maskCommand.rawValue | UInt64(NX_DEVICELCMDKEYMASK)) : []
            guard let appKit = NSEvent(cgEvent: событие) else { throw Отказ.проверкаКоманд("Событие LEAP") }
            _ = адаптер.перехватить(appKit, принять: принять)
        }
        try command(true)
        guard поиск != nil else { throw Отказ.проверкаКоманд("Начало LEAP на вписанном листе") }
        try ПроверкаФизическойКлавиши.отправить("p", клавиша: kVK_ANSI_P, модификаторы: [.command], принять: принять)
        try command(false)
        guard поиск == nil, память.текст.начало == выделение.lowerBound, память.текст.конец == конец
        else { throw Отказ.проверкаКоманд("Выделение LEAP на вписанном листе") }
        символы.insert("x", at: выделение.lowerBound)
        let ожидаемый = String(символы)
        try ПроверкаФизическойКлавиши.отправить("x", клавиша: kVK_ANSI_X, принять: принять)
        guard память.текст.текст == ожидаемый, память.текст.начало == выделение.lowerBound + 1,
              память.текст.конец == конец + 1
        else { throw Отказ.проверкаКоманд("Вставка на вписанном листе") }
        текстПослеКлавишЛиста = ожидаемый
    }

    private func проверитьБустрофедон(_ квитанция: КвитанцияПоказаMetal,
        сцена: ПредъявлениеFUMA.СценаСтроки, снимок: ПредъявлениеМаскиMetal.КопияТекстуры?) throws {
        let символы = Array(память.текст.текст)
        guard let строки = сцена.строка.строки, строки.count == 12,
              let перевод = символы.firstIndex(of: "\n"),
              строки.last?.начало == перевод + 1, строки.last?.зеркально != true,
              строки.last?.границыГрафем.first == строки.first?.границыГрафем.first,
              строки[1].зеркально == true, строки[2].зеркально != true
        else { throw Отказ.проверкаБустрофедона("порядок строк и абзацев") }
        for (текущая, следующая) in zip(строки, строки.dropFirst()) where следующая.начало <= перевод {
            var конец = следующая.начало
            while конец > текущая.начало && символы[конец - 1] == " " { конец -= 1 }
            guard текущая.границыГрафем[конец - текущая.начало] == следующая.границыГрафем.first
            else { throw Отказ.проверкаБустрофедона("стык строк") }
        }

        let вторая = строки[1]
        let позиции = вторая.границыГрафем
        guard позиции.count >= 2, позиции[0] > позиции[1] else { throw Отказ.проверкаБустрофедона("границы зеркальной графемы") }
        let выделение = память.текст.начало..<память.текст.конец
        let png = try Self.png(снимок)
        наблюденияБустрофедона.append(.init(строки: строки, выделение: выделение, png: png))
        if наблюденияБустрофедона.count == 1 {
            let цельX = (позиции[0] + позиции[1]) / 2
            let цельY = (вторая.полоса.lowerBound + вторая.полоса.upperBound) / 2
            guard let вид = проверочнаяПоверхность as? ПолотноКадраMetal.ВидКадра,
                  let y = (0..<квитанция.высота).first(where: {
                      сцена.геометрия.пиксельИсходника(x: квитанция.ширина / 2, y: $0)?.y == цельY
                  }),
                  let x = (0..<квитанция.ширина).first(where: {
                      сцена.геометрия.пиксельИсходника(x: $0, y: y)?.x == цельX
                  })
            else { throw Отказ.проверкаБустрофедона("обратное преобразование указателя") }
            переразложить(ширина: размерРаскладки.ширина, высота: размерРаскладки.высота + 1)
            guard номерКадра > квитанция.номерКадра else { throw Отказ.проверкаБустрофедона("новый кадр до предъявления") }
            проверочноеНажатие = true
            defer { проверочноеНажатие = false }
            try вид.проверочноеНажатие(x: x, y: y)
            guard номерСобытия == 1 else { throw Отказ.проверкаБустрофедона("приём оконного щелчка") }
        } else if наблюденияБустрофедона.count == 2 {
            guard выделение == вторая.начало..<(вторая.начало + 1),
                  png != наблюденияБустрофедона[0].png
            else { throw Отказ.проверкаБустрофедона("выделение зеркальной графемы") }
            try ПроверкаФизическойКлавиши.отправить("\u{f703}", клавиша: kVK_RightArrow, принять: принять)
        } else {
            let вставка = вторая.начало + 1
            let метки = try вводТекста.текущиеМетки(после: память.текст)
            let изменилсяКадр = png != наблюденияБустрофедона[1].png
            guard выделение == вставка..<вставка, метки?.вставка == вставка,
                  метки?.удалить == [вторая.начало, вставка], изменилсяКадр
            else {
                throw Отказ.проверкаБустрофедона(
                    "после сворачивания выделения ожидалась позиция \(вставка), выделение \(выделение), метки \(String(describing: метки)), кадр изменился \(изменилсяКадр)")
            }
            try завершитьПроверку(наблюденияБустрофедона)
        }
    }

    private static func png(_ снимок: ПредъявлениеМаскиMetal.КопияТекстуры?) throws -> Data {
        guard let текстура = try снимок?.прочитать(),
              let байты = CGDataProvider(data: текстура.bgra as CFData),
              let изображение = CGImage(width: текстура.ширина, height: текстура.высота, bitsPerComponent: 8,
                  bitsPerPixel: 32, bytesPerRow: текстура.ширина * 4, space: CGColorSpaceCreateDeviceRGB(),
                  bitmapInfo: [.byteOrder32Little, CGBitmapInfo(rawValue: CGImageAlphaInfo.noneSkipFirst.rawValue)],
                  provider: байты, decode: nil, shouldInterpolate: false, intent: .defaultIntent),
              let png = NSBitmapImageRep(cgImage: изображение).representation(using: .png, properties: [:])
        else { throw ОтказИстории.неверныйВход }
        return png
    }

    private func выполнитьПроверкуПравила(_ шаг: ПроверкаПравилаВвода.Шаг) throws {
        switch шаг {
        case .нажать(let клавиша, let текст, let правило):
            if let правило { try редактор.принятьПравило(правило, по: редактор.ревизия) }
            try ПроверкаФизическойКлавиши.отправить(текст, клавиша: клавиша, принять: принять)
        case .отменить:
            перейти(.отменить)
        case .завершить(let наблюдения):
            try завершитьПроверку(наблюдения)
        }
    }

    private func завершитьПроверку(_ свидетельство: some Encodable) throws {
        let данные = try каноническиеДанные(свидетельство)
        try FileHandle.standardOutput.write(contentsOf: данные + Data([10]))
        NSApplication.shared.terminate(nil)
    }

    func отказПоказа(_ причина: String) {
        состояниеПоказа = "Metal · отказ предъявления · \(причина)"
        if режим.проверяетПоказ {
            try? FileHandle.standardError.write(contentsOf: Data((состояниеПоказа + "\n").utf8))
            exit(2)
        }
    }

    var наблюдениеПоказа: ((String) -> Void)? {
        guard режим.проверяетПоказ || режим.используетMCP else { return nil }
        return { сообщение in
            try? FileHandle.standardError.write(contentsOf: Data(("Metal · " + сообщение + "\n").utf8))
        }
    }

    func служебныйРежим() async {
        if режим.используетMCP, !обслуживаетMCP {
            обслуживаетMCP = true
            var сервер = ОтладочныйMCPРедактора(сеанс: self)
            do {
                try await сервер.обслужить()
                NSApplication.shared.terminate(nil)
            } catch {
                let сообщение = "Отладочный MCP редактора: \(error)\n"
                try? FileHandle.standardError.write(contentsOf: Data(сообщение.utf8))
                exit(2)
            }
        }
        guard режим.проверяетПоказ else { return }
        do {
            let предел = проверкаЦелогоЛиста ? 12 : 5
            try await Task.sleep(for: .seconds(предел))
            отказПоказа("За \(предел) секунд не получена квитанция предъявления")
        } catch {
            return
        }
    }

    private func разложить(_ память: ПамятьТекстаFUMA, ширина: Int, высота: Int,
                           запрошеннаяПерваяСтрока: Int? = nil) throws -> РендерСтрокиMetal.КадрСтроки {
        try растр.растеризовать(планРаскладки(память, ширина: ширина, высота: высота,
            запрошеннаяПерваяСтрока: запрошеннаяПерваяСтрока))
    }

    private func планРаскладки(_ память: ПамятьТекстаFUMA, ширина: Int, высота: Int,
                               запрошеннаяПерваяСтрока: Int? = nil) throws -> РендерСтрокиMetal.ПланКадраСтроки {
        try Self.планКадра(память, растр: растр, ввод: вводТекста, ширина: ширина, высота: высота,
            сПолями: обычноеОкно || проверкаБустрофедона || проверкаЦелогоЛиста,
            запрошеннаяПерваяСтрока: режим == .обычный ? 0 : запрошеннаяПерваяСтрока,
            зеркально: зеркальныеСтроки)
    }

    private static func кадр(_ память: ПамятьТекстаFUMA, растр: РендерСтрокиMetal,
                             ввод: ВводТекстаFUMA? = nil,
                             ширина: Int = ширина, высота: Int = высота, сПолями: Bool = false,
                             запрошеннаяПерваяСтрока: Int? = nil, зеркально: Bool = false)
        throws -> РендерСтрокиMetal.КадрСтроки {
        try растр.растеризовать(планКадра(память, растр: растр, ввод: ввод, ширина: ширина, высота: высота,
            сПолями: сПолями, запрошеннаяПерваяСтрока: запрошеннаяПерваяСтрока, зеркально: зеркально))
    }

    private static func планКадра(_ память: ПамятьТекстаFUMA, растр: РендерСтрокиMetal,
                                 ввод: ВводТекстаFUMA?, ширина: Int, высота: Int, сПолями: Bool = false,
                                 запрошеннаяПерваяСтрока: Int? = nil, зеркально: Bool = false)
        throws -> РендерСтрокиMetal.ПланКадраСтроки {
        let полеЛиста = 24
        let координаты = try ввод?.подготовитьКоординаты(после: память)
        let цель = координаты?.метки?.удалить
        let меткаУдаления = цель.flatMap { границы -> Range<Int>? in
            guard границы.count == 2, границы[0] < границы[1] else { return nil }
            return границы[0]..<границы[1]
        }
        return try растр.дляТекста(память.текст).планКадраСтроки(память.текст, выделение: память.начало..<память.конец,
            ширина: ширина, высота: высота, размер: 36, х: сПолями ? полеЛиста : 16, база: 33,
            поле: сПолями ? полеЛиста : 0,
            запрошеннаяПерваяСтрока: запрошеннаяПерваяСтрока, меткаУдаления: меткаУдаления,
            границыUTF8: координаты?.границыUTF8, профильГрафем: память.профильГрафем, зеркально: зеркально)
    }
}

private extension СнимокСлояСцены {
    func текстура(устройство: any MTLDevice, редакция: Int = 0) throws -> any MTLTexture {
        let палитра: (фон: [UInt8], кнопка: [UInt8])
        do { палитра = try цвета(редакция: редакция) }
        catch { throw ОтказИстории.неверныйВход }
        let описание = MTLTextureDescriptor.texture2DDescriptor(pixelFormat: .bgra8Unorm, width: кнопка == nil ? 1 : 4, height: кнопка == nil ? 1 : 4,
            mipmapped: false)
        описание.storageMode = .shared
        описание.usage = .shaderRead
        guard let текстура = устройство.makeTexture(descriptor: описание)
        else { throw РастрMetal.Ошибка.устройство }
        let сторона = описание.width
        let пиксели = (0..<(сторона * сторона)).flatMap { индекс in
            let x = индекс % сторона
            let y = индекс / сторона
            let кнопка = сторона > 1 && ГеометрияКнопкиСцены.содержитТексель(x: x, y: y, сторона: сторона)
            return кнопка ? палитра.кнопка : палитра.фон
        }
        пиксели.withUnsafeBytes { байты in
            текстура.replace(region: MTLRegionMake2D(0, 0, сторона, сторона), mipmapLevel: 0,
                withBytes: байты.baseAddress!, bytesPerRow: сторона * 4)
        }
        return текстура
    }
}
