import AppKit
import Darwin
import Dispatch
import Testing
import КонтейнерНаблюдений
@testable import ИсполнениеОператора

private let окно = ШагСобытияFUMA(операция: "FUMA.Scene.window(CGRect)",
    аргументы: ["1": "[[150,150],[420,240]]", "сохранить": "окно"])
private let представление = ШагСобытияFUMA(операция: "AppKit.NSView.init(frame:Foundation.NSRect)",
    аргументы: ["1": "[[10,20],[40,40]]", "сохранить": "круг"])

@Test @MainActor func построениеСценыРазрешаетОдноОкноИНовыеИмена() throws {
    let название = ШагСобытияFUMA(операция: "AppKit.NSWindow.title(NSWindow,String) set",
        аргументы: ["1": "@окно", "2": "\"FUMA\""])
    let допуск = Set([окно, представление, название].map(\.операция))
    let план = try ПостроениеСцены([окно, представление, название], каталог: .общий, разрешены: допуск)
    #expect(план.имяОкна == "окно")
    #expect(план.имена == ["окно", "круг"])
    #expect(throws: ПостроениеСцены.Отказ.профиль) {
        try ПостроениеСцены([окно, окно], каталог: .общий, разрешены: допуск)
    }
    #expect(throws: ПамятьAPI.Отказ.аргументы) {
        try ПостроениеСцены([окно, представление, представление], каталог: .общий, разрешены: допуск)
    }
}

@Test @MainActor func построениеСценыПроверяетДопускИОбластьСсылок() throws {
    let допуск: Set<String> = [окно.операция, представление.операция]
    let показ = ШагСобытияFUMA(операция: "AppKit.NSWindow.orderFrontRegardless(NSWindow)", аргументы: ["1": "@окно"])
    #expect(throws: ПостроениеСцены.Отказ.профиль) {
        try ПостроениеСцены([окно, показ], каталог: .общий, разрешены: допуск.union([показ.операция]))
    }
    #expect(throws: ПостроениеСцены.Отказ.профиль) {
        try ПостроениеСцены([окно, представление], каталог: .общий, разрешены: [окно.операция])
    }

    let план = try ПостроениеСцены([окно, представление], каталог: .общий, разрешены: допуск)
    let операция = "AppKit.NSView.setFrameSize(NSView,Foundation.NSSize)"
    let размер = ШагСобытияFUMA(операция: операция, аргументы: ["1": "@круг", "2": "[55,55]"])
    try план.проверитьОбработчик([размер])
    #expect(throws: ПостроениеСцены.Отказ.зависимость) {
        try план.проверитьОбработчик([.init(операция: операция, аргументы: ["1": "@чужойКруг", "2": "[55,55]"])])
    }
}

enum РежимПроверкиСобытия: CaseIterable {
    case безЗначений, соЗначениями, чистыеПоОтпечатку, значенияПоСсылке, безСнимкаПосле, изменённыйСнимок, эффектВнеПрофиля, дваСобытия, отказСобытия
    case длиннаяЦепочка, длиннаяЦепочкаСточкойПосередине, переносВида, полнаяРамка
}

@Test(arguments: РежимПроверкиСобытия.allCases)
@MainActor func построениеСценыВосстанавливаетВыбранныйОбработчик(режим: РежимПроверкиСобытия) async throws {
    let соЗначениями = режим != .безЗначений
    let меняетсяНачало = режим == .переносВида || режим == .полнаяРамка
    let чистыеПоОтпечатку = режим == .чистыеПоОтпечатку
    let значенияПоСсылке = режим == .значенияПоСсылке
    let путь = FileManager.default.temporaryDirectory
        .appendingPathComponent("сцена-тест-" + UUID().uuidString, isDirectory: true)
    try FileManager.default.createDirectory(at: путь, withIntermediateDirectories: false)
    defer { try? FileManager.default.removeItem(at: путь) }
    let физический = try #require(realpath(путь.path, nil))
    defer { free(физический) }
    let каталог = URL(fileURLWithPath: String(cString: физический), isDirectory: true)
    _ = NSApplication.shared

    let программа: [ШагСобытияFUMA] = [
        окно, представление,
        .init(операция: "AppKit.NSTextView.scrollableTextView()", аргументы: ["сохранить": "сцена"]),
        .init(операция: "FUMA.Scene.mount(NSWindow,NSScrollView)", аргументы: ["1": "@окно", "2": "@сцена"]),
        .init(операция: "AppKit.NSScrollView(NSScrollView)->NSView", аргументы: ["1": "@сцена", "сохранить": "вид"]),
        .init(операция: "AppKit.NSView.addSubview(NSView,NSView)", аргументы: ["1": "@вид", "2": "@круг"]),
        .init(операция: "AppKit.NSSlider.init(frame:Foundation.NSRect)",
              аргументы: ["1": "[[10,100],[180,24]]", "сохранить": "ползунок"]),
        .init(операция: "AppKit.NSSlider(NSSlider)->NSControl", аргументы: ["1": "@ползунок", "сохранить": "ввод"]),
        .init(операция: "AppKit.NSControl(NSControl)->NSView", аргументы: ["1": "@ввод", "сохранить": "видВвода"]),
        .init(операция: "AppKit.NSView.addSubview(NSView,NSView)", аргументы: ["1": "@вид", "2": "@видВвода"])
    ]
    let изменить: [ШагСобытияFUMA] = [
        .init(операция: "CoreGraphics.CGSize.init(width:Double,height:Double)",
              аргументы: ["1": "$значение", "2": "$значение"]),
        .init(операция: "AppKit.NSView.setFrameSize(NSView,Foundation.NSSize)",
              аргументы: ["1": "@круг", "2": "$результат:1"])
    ]
    let другая = ШагСобытияFUMA(операция: "AppKit.NSView.wantsLayer(NSView,Bool) set",
        аргументы: ["1": "@круг", "2": "true"])
    let номерОкна = "AppKit.NSWindow.windowNumber(NSWindow)"
    let ключиСвойств = [
        "AppKit.NSWindow.title(NSWindow)", "AppKit.NSWindow.title(NSWindow,String) set",
        "AppKit.NSWindow.frame(NSWindow)", "AppKit.NSWindow.setFrame(NSWindow,Foundation.NSRect,Bool)",
        "AppKit.NSView.frame(NSView)", "AppKit.NSView.frame(NSView,Foundation.NSRect) set",
        "AppKit.NSSlider.minValue(NSSlider)", "AppKit.NSSlider.minValue(NSSlider,Double) set",
        "AppKit.NSSlider.maxValue(NSSlider)", "AppKit.NSSlider.maxValue(NSSlider,Double) set",
        "AppKit.NSControl.doubleValue(NSControl)", "AppKit.NSControl.doubleValue(NSControl,Double) set"
    ]
    let выбранная: [ШагСобытияFUMA]
    switch режим {
    case .соЗначениями, .чистыеПоОтпечатку, .значенияПоСсылке, .безСнимкаПосле:
        выбранная = [
            .init(операция: "Swift.Double./(Double,Double)", аргументы: ["1": "$значение", "2": "1"]),
            .init(операция: изменить[0].операция,
                  аргументы: ["1": "$результат:1", "2": "$результат:1"]),
            .init(операция: изменить[1].операция,
                  аргументы: ["1": "@круг", "2": "$результат:2"]),
        ]
    case .переносВида:
        выбранная = изменить + [
            .init(операция: "AppKit.NSView.setFrameOrigin(NSView,Foundation.NSPoint)",
                  аргументы: ["1": "@круг", "2": "[30,40]"])
        ]
    case .полнаяРамка:
        выбранная = [
            .init(операция: "AppKit.NSView.frame(NSView,Foundation.NSRect) set",
                  аргументы: ["1": "@круг", "2": "[[30,40],[255,255]]"])
        ]
    case .эффектВнеПрофиля:
        выбранная = изменить + [другая]
    case .отказСобытия:
        выбранная = [.init(операция: изменить[0].операция, аргументы: ["1": "\"ошибка\"", "2": "1"])] + изменить.dropFirst()
    default:
        выбранная = изменить
    }
    let ключи = Array(Set((программа + выбранная + [другая]).map(\.операция) + [номерОкна] +
                         (соЗначениями ? ключиСвойств : [])))

    struct Квитанция: Decodable {
        let версия: UUID
        let редакцииОбработчиков: [String: String]
        let сохраненоСвойств: Int?
    }
    struct Состояние: Decodable {
        let редакция: String
        let исполнено: Int
        let ошибка: String?
        let событие: UUID?
    }
    func ответ<T: Decodable>(_ тип: T.Type, _ ответ: (текст: String, ошибка: Bool)) throws -> T {
        try #require(!ответ.ошибка, "\(ответ.текст)")
        return try JSONDecoder().decode(тип, from: Data(ответ.текст.utf8))
    }
    func окноСеанса(_ сеанс: СеансFUMA) async throws -> NSWindow {
        let сырой = await сеанс.вызвать(номерОкна, аргументы: ["1": "@окно"])
        let номер = try ответ(Int.self, сырой)
        return try #require(NSApplication.shared.windows.first { $0.windowNumber == номер })
    }

    let сохранённая: Квитанция
    do {
        let сеанс = try СеансFUMA(разрешить: ключи, записыватьВСцену: каталог)
        _ = try ответ(Квитанция.self, await сеанс.построение(.build, программа: программа))
        let прежнееОкно = try await окноСеанса(сеанс)
        defer { сеанс.отключитьДействия(); прежнееОкно.close() }
        #expect(!сеанс.действие(.bind, элемент: "@ввод", программа: выбранная).ошибка)
        let ползунок = try #require(прежнееОкно.contentView?.subviews.compactMap { $0 as? NSSlider }.first)
        let круг = try #require(прежнееОкно.contentView?.subviews.first { $0.frame.origin == CGPoint(x: 10, y: 20) })
        прежнееОкно.title = "Изменённая сцена"
        круг.setFrameSize(CGSize(width: 64, height: 69))
        ползунок.maxValue = 300
        ползунок.minValue = 200
        ползунок.doubleValue = 247
        сохранённая = try ответ(Квитанция.self, await сеанс.построение(.checkpoint, соЗначениями: соЗначениями))
        #expect(сохранённая.сохраненоСвойств == (соЗначениями ? 7 : nil))
        #expect(!сеанс.действие(.bind, элемент: "@ввод", программа: [другая]).ошибка)
        let поздняя = try ответ(Квитанция.self, await сеанс.построение(.checkpoint))
        #expect(поздняя.редакцииОбработчиков != сохранённая.редакцииОбработчиков)
        #expect(поздняя.сохраненоСвойств == сохранённая.сохраненоСвойств)
    }

    let сегмент = каталог.appendingPathComponent("сегмент.fumobs")
    var префиксБезТочки: Data?
    let событие: UUID
    let версияДо: UUID
    let сохранённаяВерсияПосле: UUID?
    let точкаПосередине = режим == .длиннаяЦепочкаСточкойПосередине
    let длиннаяЦепочка = режим == .длиннаяЦепочка || точкаПосередине
    let длинаЦепочки = длиннаяЦепочка ? 64 : режим == .дваСобытия ? 2 : 1
    let последнееЗначение = длиннаяЦепочка ? 270 : 256
    var событиеДоТочки: UUID?
    var промежуточнаяВерсия: UUID?
    var последнееСобытие: UUID?
    do {
        let новый = try СеансFUMA(разрешить: ключи, записыватьВСцену: каталог,
                                 чистыеОтветыПоОтпечатку: чистыеПоОтпечатку, значенияСценыПоСсылке: значенияПоСсылке)
        let собрана = try ответ(Квитанция.self, await новый.построение(.reopen, версия: сохранённая.версия))
        let новоеОкно = try await окноСеанса(новый)
        defer { новый.отключитьДействия(); новоеОкно.close() }
        #expect(собрана.редакцииОбработчиков == сохранённая.редакцииОбработчиков)
        let ползунок = try #require(новоеОкно.contentView?.subviews.compactMap { $0 as? NSSlider }.first)
        let круг = try #require(новоеОкно.contentView?.subviews.first { $0.frame.origin == CGPoint(x: 10, y: 20) })
        let до = try ответ(Состояние.self, новый.действие(.status, элемент: "@ввод"))
        #expect(до.исполнено == 0)
        if соЗначениями {
            #expect(новоеОкно.title == "Изменённая сцена")
            #expect(круг.frame.size == CGSize(width: 64, height: 69))
            #expect(ползунок.minValue == 200)
            #expect(ползунок.maxValue == 300)
            #expect(ползунок.doubleValue == 247)
        } else {
            #expect(новоеОкно.title.isEmpty)
            #expect(круг.frame.size == CGSize(width: 40, height: 40))
            ползунок.maxValue = 100
        }
        let следующее: Double = соЗначениями ? 255 : 55
        func доставить(_ значение: Double, номер: Int) async throws -> Состояние {
            ползунок.doubleValue = значение
            #expect(NSApplication.shared.sendAction(try #require(ползунок.action), to: ползунок.target, from: ползунок))
            for _ in 0..<200 {
                let после = try ответ(Состояние.self, новый.действие(.status, элемент: "@ввод"))
                if после.исполнено == номер { return после }
                try await Task.sleep(for: .milliseconds(5))
            }
            return try #require(nil as Состояние?, "Событие AppKit не обработано восстановленной сценой")
        }
        let после = try await доставить(следующее, номер: 1)
        #expect(после.редакция == сохранённая.редакцииОбработчиков["ввод"])
        if режим == .отказСобытия {
            #expect(после.ошибка == "неверные-аргументы")
            #expect(круг.frame.size == CGSize(width: 64, height: 69))
        } else {
            #expect(после.ошибка == nil)
            #expect(круг.frame.size == CGSize(width: следующее, height: следующее))
        }
        событие = try #require(после.событие)
        версияДо = собрана.версия
        if режим == .изменённыйСнимок {
            круг.setFrameSize(CGSize(width: 99, height: 99))
        }
        if длинаЦепочки > 1 {
            for номер in 2...длинаЦепочки {
                let значение = номер == длинаЦепочки ? последнееЗначение : 200 + номер
                let итог = try await доставить(Double(значение), номер: номер)
                #expect(итог.ошибка == nil)
                #expect(итог.событие != последнееСобытие && итог.событие != событие)
                последнееСобытие = итог.событие
                if точкаПосередине && номер == длинаЦепочки / 2 {
                    событиеДоТочки = try #require(итог.событие)
                    промежуточнаяВерсия = try ответ(Квитанция.self, await новый.построение(.checkpoint)).версия
                }
            }
        }
        if длиннаяЦепочка {
            префиксБезТочки = try Data(contentsOf: сегмент)
        }
        сохранённаяВерсияПосле = режим == .безСнимкаПосле ? nil :
            try ответ(Квитанция.self, await новый.построение(.checkpoint)).версия
    }

    let байты = try Data(contentsOf: сегмент)
    let декодировщик = JSONDecoder()
    if режим == .безСнимкаПосле || режим == .соЗначениями || меняетсяНачало {
        let данные = try ЖурналСобытийСцены.снимокПослеСобытия(каталог: каталог, событие: событие)
        let снимок = try декодировщик.decode(СнимокЗначенийСцены.self, from: данные)
        let рамка = меняетсяНачало ? "[[30,40],[255,255]]" : "[[10,20],[255,255]]"
        #expect(снимок.объекты.first { $0.имя == "круг" }?.свойства["рамка"] == рамка)
        #expect(снимок.объекты.first { $0.имя == "ввод" }?.свойства["значение"] == "255")
        if let сохранённаяВерсияПосле {
            let точка = try ЖурналСобытийСцены.снимокПостроения(каталог: каталог, версия: сохранённаяВерсияПосле)
            let полный = try декодировщик.decode(СнимокПостроенияСцены.self, from: точка)
            #expect(полный.значения?.объекты == снимок.объекты)
        }
        if режим == .безСнимкаПосле {
            let копия = каталог.appendingPathComponent("холодный-читатель", isDirectory: true)
            try FileManager.default.createDirectory(at: копия, withIntermediateDirectories: false,
                attributes: [.posixPermissions: 0o700])
            let файлКопии = копия.appendingPathComponent("сегмент.fumobs")
            try байты.write(to: файлКопии)
            #expect(try архивнаяКомандаСцены("--снимок-после-события-сцены", в: копия, [событие])
                == данные + Data([10]))
            #expect(try Data(contentsOf: файлКопии) == байты)
        }
        print("Состояние после события \(режим): \(байты.count) байт")
        #expect(try Data(contentsOf: сегмент) == байты)
    }
    if длинаЦепочки > 1 {
        let последнееСобытие = try #require(последнееСобытие)
        let сохранённаяВерсияПосле = try #require(сохранённаяВерсияПосле)
        let данные = try ЖурналСобытийСцены.снимокПослеСобытия(каталог: каталог, событие: последнееСобытие)
        let снимок = try декодировщик.decode(СнимокЗначенийСцены.self, from: данные)
        let точка = try ЖурналСобытийСцены.снимокПостроения(каталог: каталог, версия: сохранённаяВерсияПосле)
        let полный = try декодировщик.decode(СнимокПостроенияСцены.self, from: точка)
        #expect(снимок.объекты.first { $0.имя == "круг" }?.свойства["рамка"] == "[[10,20],[\(последнееЗначение),\(последнееЗначение)]]")
        #expect(снимок.объекты == полный.значения?.объекты)
        #expect(try Data(contentsOf: сегмент) == байты)
    }
    if длиннаяЦепочка {
        let последнееСобытие = try #require(последнееСобытие)
        let версияПосле = try #require(сохранённаяВерсияПосле)
        let префикс = try #require(префиксБезТочки)
        #expect(байты.starts(with: префикс) && байты.count > префикс.count)
        let ожидаемый = try ЖурналСобытийСцены.снимокПослеСобытия(каталог: каталог, событие: последнееСобытие)
        let ожидаемаяТочка = try ЖурналСобытийСцены.снимокПостроения(каталог: каталог, версия: версияПосле)
        if точкаПосередине {
            let среднееСобытие = try #require(событиеДоТочки)
            let версия = try #require(промежуточнаяВерсия)
            let доТочки = try ЖурналСобытийСцены.наблюдение(каталог: каталог, событие: среднееСобытие)
            let послеТочки = try ЖурналСобытийСцены.наблюдение(каталог: каталог, событие: последнееСобытие)
            #expect(доТочки.вход.версияСцены == версияДо.uuidString.lowercased())
            #expect(послеТочки.вход.версияСцены == версия.uuidString.lowercased())
            let средниеДанные = try ЖурналСобытийСцены.снимокПослеСобытия(каталог: каталог, событие: среднееСобытие)
            let среднийСнимок = try декодировщик.decode(СнимокЗначенийСцены.self, from: средниеДанные)
            #expect(среднийСнимок.объекты.first { $0.имя == "круг" }?.свойства["рамка"] == "[[10,20],[232,232]]")
        }
        let часы = ContinuousClock()
        for (имя, записи, команда, адрес, результат) in [
            (точкаПосередине ? "от-середины" : "из-событий", префикс, "--снимок-после-события-сцены", последнееСобытие, ожидаемый),
            (точкаПосередине ? "из-точки-с-серединой" : "из-точки", байты, "--снимок-сцены", версияПосле, ожидаемаяТочка)
        ] {
            let копия = каталог.appendingPathComponent(имя, isDirectory: true)
            try FileManager.default.createDirectory(at: копия, withIntermediateDirectories: false,
                attributes: [.posixPermissions: 0o700])
            let файлКопии = копия.appendingPathComponent("сегмент.fumobs")
            try записи.write(to: файлКопии)
            let началоОткрытия = часы.now
            let читатель = try Сегмент(кореньДанных: копия, запись: false)
            let открытие = началоОткрытия.duration(to: часы.now)
            читатель.закрыть()

            let началоЧтения = часы.now
            let безЗапуска = команда == "--снимок-сцены"
                ? try ЖурналСобытийСцены.снимокПостроения(каталог: копия, версия: адрес)
                : try ЖурналСобытийСцены.снимокПослеСобытия(каталог: копия, событие: адрес)
            let чтение = началоЧтения.duration(to: часы.now)
            #expect(безЗапуска == результат)
            print("Плотность сцены \(имя): открытие сегмента \(открытие), чтение в прогретом процессе \(чтение)")

            for _ in 0..<3 {
                let начало = часы.now
                let ответ = try архивнаяКомандаСцены(команда, в: копия, [адрес])
                let время = начало.duration(to: часы.now)
                #expect(ответ == результат + Data([10]))
                print("Плотность сцены \(имя): \(время), \(записи.count) байт")
            }
            #expect(try Data(contentsOf: файлКопии) == записи)
        }
        #expect(try Data(contentsOf: сегмент) == байты)
        return
    }
    guard let версияПосле = сохранённаяВерсияПосле else { return }
    if меняетсяНачало {
        let сравнение = try await ЖурналСобытийСцены.сверитьВСцене(
            каталог: каталог, событие: событие, версияПосле: версияПосле)
        #expect(сравнение.код == 0)
        #expect(try Data(contentsOf: сегмент) == байты)
        return
    }
    struct ЧтениеБлока: Decodable {
        let версияСцены: UUID
        let редакция: String
        let блок: СтрокаПотокаAPI
    }
    let блок = try декодировщик.decode(ЧтениеБлока.self,
        from: ЖурналСобытийСцены.блокСобытия(каталог: каталог, событие: событие))
    #expect(блок.версияСцены == версияДо)
    #expect(блок.редакция == сохранённая.редакцииОбработчиков["ввод"])
    if case .событие(let пакет) = блок.блок {
        #expect(пакет.вызовы.map(\.операция) == выбранная.map(\.операция))
        #expect(пакет.вызовы.last?.аргументы == выбранная.last?.аргументы)
        #expect(пакет.поля["значение"].flatMap(Double.init) == (соЗначениями ? 255 : 55))
    } else {
        Issue.record("История вернула строку без блока события")
    }
    #expect(try Data(contentsOf: сегмент) == байты)

    if режим == .отказСобытия {
        let лента = try ЖурналСобытийСцены.прочитатьЛенту(каталог: каталог, событие: событие)
        let объект = try #require(JSONSerialization.jsonObject(with: лента) as? [String: Any])
        let строки = try #require(объект["строки"] as? [[String: Any]])
        #expect(строки.map { $0.keys.first } == ["вход", "шаг", "исход"])
        let шаг = try #require(строки.dropFirst().first?["шаг"] as? [String: Any])
        #expect(шаг["операция"] as? String == выбранная.first?.операция)
        #expect(шаг["аргументы"] != nil)
        #expect((строки.last?["исход"] as? [String: Any])?["ошибка"] as? String == "неверные-аргументы")
    }
    if режим == .соЗначениями || чистыеПоОтпечатку || значенияПоСсылке {
        let лента = try ЖурналСобытийСцены.прочитатьЛенту(каталог: каталог, событие: событие)
        let объект = try #require(JSONSerialization.jsonObject(with: лента) as? [String: Any])
        let строки = try #require(объект["строки"] as? [[String: Any]])
        #expect(строки.map { $0.keys.first } == ["вход", "шаг", "ответ", "шаг", "ответ", "шаг", "ответ", "исход"])
        #expect(строки.compactMap { ($0["шаг"] as? [String: Any])?["вид"] as? String }
            == ["вычисление", "вызов-каталога", "вызов-каталога"])
        #expect(строки.compactMap { ($0["шаг"] as? [String: Any])?["номер"] as? Int } == [1, 2, 3])
        let ответы = строки.compactMap { ($0["ответ"] as? [String: Any])?["данные"] as? [String: Any] }
        try #require(ответы.count == 3)
        #expect(ответы[0]["результат"] as? String == (чистыеПоОтпечатку ? nil : "255"))
        #expect((ответы[0]["хэш"] as? String)?.count == (чистыеПоОтпечатку ? 64 : nil))
        #expect(ответы.dropFirst().allSatisfy { $0["результат"] is String })
        let отправленные = строки.compactMap { $0["шаг"] as? [String: Any] }
        #expect(отправленные.compactMap { $0["операция"] as? String } == выбранная.map(\.операция))
        let вызовAppKit = try #require(отправленные.last)
        let аргументыВызова = try #require(вызовAppKit["аргументы"] as? [String: Any])
        let записанныеБайты = try #require(аргументыВызова["результат"] as? String)
        let подстановка = try декодировщик.decode([String: String].self, from: Data(записанныеБайты.utf8))
        #expect(подстановка["1"] == "@круг")
        let размер = try #require(подстановка["2"])
        #expect(try декодировщик.decode([Double].self, from: Data(размер.utf8)) == [255, 255])
        #expect((строки.last?["исход"] as? [String: Any])?["состояние"] as? String == "выполнено")
        let повтор = try await ЖурналСобытийСцены.сверить(каталог: каталог, событие: событие)
        #expect(повтор.код == 0)
        let отчёт = try #require(JSONSerialization.jsonObject(with: повтор.данные) as? [String: Any])
        let шаги = try #require(отчёт["шаги"] as? [[String: Any]])
        #expect(шаги.compactMap { $0["состояние"] as? String } == ["совпало", "из-истории", "из-истории"])
        #expect(шаги.dropFirst().allSatisfy { $0["текущийОтвет"] == nil })
        var вызовыПовтора: [String] = []
        let наблюдение = try ЖурналСобытийСцены.наблюдение(каталог: каталог, событие: событие)
        let (сверка, код) = try await СверкаСобытияСцены.выполнить(наблюдение, каталог: .общий) {
            операция, аргументы, память in
            вызовыПовтора.append(операция)
            return try await КаталогAPI.общий.вызвать(операция, аргументы: аргументы, память: &память)
        }
        #expect(код == 0)
        #expect(сверка.шаги.map(\.состояние) == [.совпало, .изИстории, .изИстории])
        #expect(вызовыПовтора == [выбранная[0].операция])
        #expect(try ЖурналСобытийСцены.прочитатьЛенту(каталог: каталог, событие: событие) == лента)
        struct Точка: Decodable {
            let версия: UUID
            let значения: СнимокЗначенийСцены
        }
        struct ЛентаСоСнимками: Decodable {
            let до: Точка
            let после: Точка
        }
        do {
            let читатель = try Сегмент(кореньДанных: каталог, запись: false)
            let адресДо = версияДо.uuidString.lowercased() + ":построение"
            let записьДо = try #require(читатель.записи.first { $0.описание.идентификатор == адресДо })
            #expect(записьДо.описание.версияСхемы == (значенияПоСсылке ? 2 : 1))
            let до = try декодировщик.decode(СнимокПостроенияСцены.self, from: читатель.извлечь(адресДо))
            let после = try декодировщик.decode(СнимокПостроенияСцены.self,
                from: читатель.извлечь(версияПосле.uuidString.lowercased() + ":построение"))
            #expect(до.источникЗначений?.версия == (значенияПоСсылке ? сохранённая.версия.uuidString.lowercased() : nil))
            #expect((до.значения == nil) == значенияПоСсылке)
            #expect(после.значения != nil && после.источникЗначений == nil)
        }
        let соСнимками = try ЖурналСобытийСцены.прочитатьЛенту(
            каталог: каталог, событие: событие, версияПосле: версияПосле)
        let снимки = try декодировщик.decode(ЛентаСоСнимками.self, from: соСнимками)
        #expect(снимки.до.версия == версияДо && снимки.после.версия == версияПосле)
        #expect(снимки.до.значения.объекты.first { $0.имя == "круг" }?.свойства["рамка"] == "[[10,20],[64,69]]")
        #expect(снимки.после.значения.объекты.first { $0.имя == "круг" }?.свойства["рамка"] == "[[10,20],[255,255]]")
        #expect(try ЖурналСобытийСцены.прочитатьЛенту(
            каталог: каталог, событие: событие, версияПосле: версияПосле) == соСнимками)
        let окнаДоВыбора = NSApplication.shared.windows.map(ObjectIdentifier.init)
        var выбранныеРамки: [String?] = []
        var снимокПрошлого: Data?
        for версия in [версияДо, версияПосле, версияДо] {
            let данные = try ЖурналСобытийСцены.снимокПостроения(каталог: каталог, версия: версия)
            let снимок = try декодировщик.decode(СнимокПостроенияСцены.self, from: данные)
            #expect(снимок.версия == версия.uuidString.lowercased())
            выбранныеРамки.append(снимок.значения?.объекты.first { $0.имя == "круг" }?.свойства["рамка"])
            if версия == версияДо {
                if let снимокПрошлого {
                    #expect(данные == снимокПрошлого)
                } else {
                    снимокПрошлого = данные
                }
            }
        }
        #expect(выбранныеРамки == ["[[10,20],[64,69]]", "[[10,20],[255,255]]", "[[10,20],[64,69]]"])
        #expect(NSApplication.shared.windows.map(ObjectIdentifier.init) == окнаДоВыбора)
        #expect(throws: ПостроениеСцены.Отказ.нетСнимка) {
            _ = try ЖурналСобытийСцены.снимокПостроения(каталог: каталог, версия: событие)
        }
        #expect(throws: ПроверкаСобытияВСцене.Отказ.границы) {
            _ = try ЖурналСобытийСцены.прочитатьЛенту(каталог: каталог, событие: событие, версияПосле: версияДо)
        }
        if значенияПоСсылке {
            let копия = каталог.appendingPathComponent("холодный-читатель", isDirectory: true)
            try FileManager.default.createDirectory(at: копия, withIntermediateDirectories: false,
                attributes: [.posixPermissions: 0o700])
            let файлКопии = копия.appendingPathComponent("сегмент.fumobs")
            try байты.write(to: файлКопии)
            #expect(try архивнаяКомандаСцены("--лента-события-сцены", в: копия, [событие, версияПосле])
                == соСнимками + Data([10]))
            #expect(try архивнаяКомандаСцены("--сверить-событие-сцены", в: копия, [событие])
                == повтор.данные + Data([10]))
            for версия in [версияДо, версияПосле, версияДо] {
                let снимок = try ЖурналСобытийСцены.снимокПостроения(каталог: каталог, версия: версия)
                #expect(try архивнаяКомандаСцены("--снимок-сцены", в: копия, [версия]) == снимок + Data([10]))
            }
            #expect(try Data(contentsOf: файлКопии) == байты)
        }
        let часы = ContinuousClock()
        var длительности: [Duration] = []
        for _ in 0..<5 {
            let начало = часы.now
            let сверкаАрхива = try await ЖурналСобытийСцены.сверить(каталог: каталог, событие: событие)
            длительности.append(начало.duration(to: часы.now))
            #expect(сверкаАрхива.код == 0 && сверкаАрхива.данные == повтор.данные)
        }
        print("Ответы сцены \(режим): \(байты.count) байт, медиана сверки \(длительности.sorted()[2])")
        #expect(try Data(contentsOf: сегмент) == байты)
    }

    if режим == .безЗначений {
        await #expect(throws: ПроверкаСобытияВСцене.Отказ.значения) {
            try await ЖурналСобытийСцены.сверитьВСцене(каталог: каталог, событие: событие, версияПосле: версияПосле)
        }
        return
    }
    await #expect(throws: ПроверкаСобытияВСцене.Отказ.границы) {
        try await ЖурналСобытийСцены.сверитьВСцене(каталог: каталог, событие: событие, версияПосле: версияДо)
    }
    if режим == .дваСобытия {
        await #expect(throws: ПроверкаСобытияВСцене.Отказ.границы) {
            try await ЖурналСобытийСцены.сверитьВСцене(каталог: каталог, событие: событие, версияПосле: версияПосле)
        }
        return
    }
    if режим == .эффектВнеПрофиля {
        await #expect(throws: ПроверкаСобытияВСцене.Отказ.операция) {
            try await ЖурналСобытийСцены.сверитьВСцене(каталог: каталог, событие: событие, версияПосле: версияПосле)
        }
        return
    }

    let результат = try await ЖурналСобытийСцены.сверитьВСцене(
        каталог: каталог, событие: событие, версияПосле: версияПосле, собратьПоток: true)
    #expect(try Data(contentsOf: сегмент) == байты)
    if режим != .изменённыйСнимок {
        #expect(результат.код == 0)
        try await проверитьПотокСобытия(результат.данные, событие: событие)
        return
    }

    struct Сравнение: Decodable {
        let различияОтветов: [Int]
        let различияСвойств: [Свойство]
        struct Свойство: Decodable {
            let объект: String
            let имя: String
            let сохранённое: String
            let наблюдённое: String
        }
    }
    let сравнение = try JSONDecoder().decode(Сравнение.self, from: результат.данные)
    #expect(сравнение.различияОтветов.isEmpty)
    #expect(результат.код == 3)
    let свойство = try #require(сравнение.различияСвойств.first)
    #expect(сравнение.различияСвойств.count == 1)
    #expect(свойство.объект == "круг" && свойство.имя == "рамка")
    #expect(свойство.сохранённое == "[[10,20],[99,99]]")
    #expect(свойство.наблюдённое == "[[10,20],[255,255]]")
}

private final class МестоСборкиСцены: NSObject {}

private func архивнаяКомандаСцены(_ команда: String, в каталог: URL, _ адреса: [UUID]) throws -> Data {
    let процесс = Process()
    процесс.executableURL = Bundle(for: МестоСборкиСцены.self).bundleURL.deletingLastPathComponent()
        .appendingPathComponent("fum-mcp")
    процесс.currentDirectoryURL = каталог
    процесс.arguments = [команда, каталог.path] + адреса.map(\.uuidString)
    процесс.environment = ["PATH": каталог.path, "HOME": каталог.path,
                           "GIT_CEILING_DIRECTORIES": каталог.deletingLastPathComponent().path]
    let файл = каталог.appendingPathComponent("ответ")
    try Data().write(to: файл)
    let вывод = try FileHandle(forWritingTo: файл)
    defer { try? вывод.close() }
    процесс.standardInput = FileHandle.nullDevice
    процесс.standardOutput = вывод
    процесс.standardError = FileHandle.nullDevice
    let завершился = DispatchSemaphore(value: 0)
    процесс.terminationHandler = { _ in завершился.signal() }
    try процесс.run()
    let итог = завершился.wait(timeout: .now() + .seconds(5))
    if итог == .timedOut {
        kill(процесс.processIdentifier, SIGKILL)
        процесс.waitUntilExit()
    }
    try #require(итог == .success, "Архивная команда превысила 5 секунд")
    try #require(процесс.terminationReason == .exit && процесс.terminationStatus == 0, "\(команда)")
    return try Data(contentsOf: файл)
}

@Test @MainActor func построениеСценыПроверяетВерсиюСсылочногоСнимка() throws {
    let путь = FileManager.default.temporaryDirectory
        .appendingPathComponent("сцена-схема-\(UUID())", isDirectory: true)
    try FileManager.default.createDirectory(at: путь, withIntermediateDirectories: false)
    defer { try? FileManager.default.removeItem(at: путь) }
    let физический = try #require(realpath(путь.path, nil))
    defer { free(физический) }
    let каталог = URL(fileURLWithPath: String(cString: физический), isDirectory: true)
    let писатель = try Сегмент(кореньДанных: каталог, запись: true)
    func добавить(_ версия: UUID, схема: Int, значения: СнимокЗначенийСцены?,
                  ссылка: СнимокПостроенияСцены.СсылкаНаЗначения? = nil) throws -> Квитанция {
        let uuid = версия.uuidString.lowercased()
        let снимок = СнимокПостроенияСцены(версия: uuid, прежняя: nil, восстановленИз: nil,
            программа: [], редакцииОбработчиков: [:], значения: значения, источникЗначений: ссылка,
            кадр: nil, вызовыОткрытия: nil)
        let описание = ОписаниеНаблюдения(идентификатор: uuid + ":построение", тип: "fum.построение-сцены",
            версияСхемы: схема, спецификация: Data("fum.программа-события-сцены.1".utf8))
        return try писатель.добавить(описание, данные: JSONEncoder().encode(снимок))
    }
    let источник = UUID(), прежний = UUID(), неверныйХэш = UUID(), нетСсылки = UUID()
    let квитанция = try добавить(источник, схема: 1, значения: .init(профиль: "проверка", объекты: []))
    let версия = источник.uuidString.lowercased()
    _ = try добавить(прежний, схема: 1, значения: nil, ссылка: .init(версия: версия, хэш: квитанция.хэш))
    _ = try добавить(неверныйХэш, схема: 2, значения: nil,
        ссылка: .init(версия: версия, хэш: String(repeating: "0", count: 64)))
    _ = try добавить(нетСсылки, схема: 2, значения: nil)
    писатель.закрыть()

    let байты = try ЖурналСобытийСцены.снимокПостроения(каталог: каталог, версия: прежний)
    let снимок = try JSONDecoder().decode(СнимокПостроенияСцены.self, from: байты)
    #expect(снимок.значения?.профиль == "проверка")
    for адрес in [неверныйХэш, нетСсылки] {
        #expect(throws: ОшибкаКонтейнера.повреждение) {
            _ = try ЖурналСобытийСцены.снимокПостроения(каталог: каталог, версия: адрес)
        }
    }
}

@MainActor private func проверитьПотокСобытия(_ данные: Data, событие: UUID) async throws {
    struct Экспорт: Decodable {
        struct Ожидание: Decodable {
            let id: String
            let ответ: ОтветШагаСцены?
            let ошибка: String?
        }
        let событие: UUID
        let поток: [СтрокаПотокаAPI]
        let ответы: [Ожидание]
    }
    let экспорт = try JSONDecoder().decode(Экспорт.self, from: данные)
    #expect(экспорт.событие == событие)
    let блоки = экспорт.поток.compactMap { строка -> ПакетСобытияAPI? in
        if case .событие(let пакет) = строка { return пакет }
        return nil
    }
    #expect(блоки.count == 1)
    let кодировщик = JSONEncoder()
    кодировщик.outputFormatting = [.withoutEscapingSlashes]
    let строки = try экспорт.поток.map { String(decoding: try кодировщик.encode($0), as: UTF8.self) }
    let ответы = try await обмен(строки.joined(separator: "\n") + "\n",
                                  параметры: ["--поток-нативных-вызовов", "--события"])
    #expect(ответы.map(\.id) == экспорт.ответы.map { Optional($0.id) })
    for (факт, ожидание) in zip(ответы, экспорт.ответы) {
        #expect(факт.ошибка == ожидание.ошибка)
        if let ответ = ожидание.ответ {
            #expect(ответ.совпадает(try #require(факт.результат)))
        } else {
            #expect(факт.результат == nil)
        }
    }
}

@Test @MainActor func построениеСценыПроверяетЛитералыИВерсиюЗначений() throws {
    let ключи: Set<String> = [окно.операция, "AppKit.NSWindow.title(NSWindow)",
        "AppKit.NSWindow.title(NSWindow,String) set", "AppKit.NSWindow.frame(NSWindow)",
        "AppKit.NSWindow.setFrame(NSWindow,Foundation.NSRect,Bool)"]
    let план = try ПостроениеСцены([окно], каталог: .общий, разрешены: ключи)
    let значения = try ЗначенияСцены(план, разрешены: ключи)
    let профиль = "fum.значения-сцены-appkit.1"
    let слепок = СохранённыеЗначенияСцены(имя: "окно",
        свойства: ["рамка": "[[150,150],[420,240]]", "заголовок": "\"Изменённая сцена\""])
    try значения.проверить(.init(профиль: профиль, объекты: [слепок]))
    #expect(throws: ЗначенияСцены.Отказ.формат) {
        try значения.проверить(.init(профиль: "неизвестная.2", объекты: [слепок]))
    }
    let ссылка = СохранённыеЗначенияСцены(имя: "окно",
        свойства: ["рамка": "@чужаяРамка", "заголовок": "\"FUMA\""])
    #expect(throws: ЗначенияСцены.Отказ.формат) {
        try значения.проверить(.init(профиль: профиль, объекты: [ссылка]))
    }
}

@Test @MainActor func построениеСценыПроверяетПолотноИОчередьКадра() throws {
    let поток: [ШагСобытияFUMA] = [
        окно,
        .init(операция: СнимокКадраСцены.операцияПолотна, аргументы: ["1": "@окно", "сохранить": "полотно"]),
        .init(операция: СнимокКадраСцены.операцияОчереди, аргументы: ["1": "@полотно", "сохранить": "очередь"])
    ]
    let план = try ПостроениеСцены(поток, каталог: .общий, разрешены: Set(поток.map(\.операция)))
    let кадр = ВерсииКадраСцены.Версия(событие: "кадр", родитель: nil, цвет: [0.75, 0.25, 0.1],
        заливка: ["1": "@полотно", "2": "@очередь", "3": "0.75", "4": "0.25", "5": "0.1"])
    try план.проверитьКадр(элемент: "полотно", версия: кадр)
    #expect(throws: ПостроениеСцены.Отказ.кадр) {
        try план.проверитьКадр(элемент: "чужоеПолотно", версия: кадр)
    }
    let безСвоейОчереди = try ПостроениеСцены(Array(поток.dropLast()), каталог: .общий,
        разрешены: Set(поток.map(\.операция)))
    #expect(throws: ПостроениеСцены.Отказ.кадр) {
        try безСвоейОчереди.проверитьКадр(элемент: "полотно", версия: кадр)
    }
}

@Test @MainActor func построениеСценыВосстанавливаетКадрИНачалоСерии() async throws {
    let путь = FileManager.default.temporaryDirectory
        .appendingPathComponent("metal-сцена-тест-" + UUID().uuidString, isDirectory: true)
    try FileManager.default.createDirectory(at: путь, withIntermediateDirectories: false)
    defer { try? FileManager.default.removeItem(at: путь) }
    let физический = try #require(realpath(путь.path, nil))
    defer { free(физический) }
    let каталог = URL(fileURLWithPath: String(cString: физический), isDirectory: true)
    _ = NSApplication.shared

    let поток: [ШагСобытияFUMA] = [
        окно,
        .init(операция: СнимокКадраСцены.операцияПолотна, аргументы: ["1": "@окно", "сохранить": "полотно"]),
        .init(операция: СнимокКадраСцены.операцияОчереди, аргументы: ["1": "@полотно", "сохранить": "очередь"])
    ]
    let обработчик = ШагСобытияFUMA(операция: СнимокКадраСцены.операцияЗаливки,
        аргументы: ["1": "@полотно", "2": "@очередь", "3": "$событие:xFraction", "4": "0.25", "5": "0.1"])
    let номерОкна = "AppKit.NSWindow.windowNumber(NSWindow)"
    let ключи = поток.map(\.операция) + [обработчик.операция, номерОкна,
        "AppKit.NSWindow.title(NSWindow)", "AppKit.NSWindow.title(NSWindow,String) set",
        "AppKit.NSWindow.frame(NSWindow)", "AppKit.NSWindow.setFrame(NSWindow,Foundation.NSRect,Bool)"]

    struct ОтветПостроения: Decodable {
        let версия: UUID
        let кадр: String?
        let вызововОткрытия: Int?
    }
    struct СтатусКадра: Decodable {
        let серия: UUID
        let текущая: String?
        let отмена: String?
    }
    struct СтатусДействия: Decodable {
        let исполнено: Int
        let ошибка: String?
    }
    func ответ<T: Decodable>(_ тип: T.Type, _ ответ: (текст: String, ошибка: Bool)) throws -> T {
        try #require(!ответ.ошибка, "\(ответ.текст)")
        return try JSONDecoder().decode(тип, from: Data(ответ.текст.utf8))
    }
    func получитьОкно(_ сеанс: СеансFUMA) async throws -> NSWindow {
        let номер = try ответ(Int.self, await сеанс.вызвать(номерОкна, аргументы: ["1": "@окно"]))
        return try #require(NSApplication.shared.windows.first { $0.windowNumber == номер })
    }
    func доставить(_ доля: CGFloat, сеанс: СеансFUMA, окно: NSWindow, номер: Int) async throws {
        let вид = try #require(окно.contentView)
        let точка = вид.convert(NSPoint(x: вид.bounds.width * доля, y: вид.bounds.height / 2), to: nil)
        let событие = try #require(NSEvent.mouseEvent(with: .leftMouseDown, location: точка, modifierFlags: [],
            timestamp: 0, windowNumber: окно.windowNumber, context: nil, eventNumber: номер, clickCount: 1, pressure: 1))
        NSApplication.shared.sendEvent(событие)
        for _ in 0..<200 {
            let статус = try ответ(СтатусДействия.self, сеанс.действие(.status, элемент: "@полотно"))
            if статус.исполнено == номер {
                try #require(статус.ошибка == nil, "\(статус.ошибка ?? "")")
                return
            }
            try await Task.sleep(for: .milliseconds(5))
        }
        try #require(Bool(false), "Событие AppKit не дошло до привязки указателя")
    }

    let сохранённая: ОтветПостроения
    let прежняяСерия: UUID
    do {
        let сеанс = try СеансFUMA(разрешить: ключи, записыватьВСцену: каталог)
        _ = try ответ(ОтветПостроения.self, await сеанс.построение(.build, программа: поток))
        let староеОкно = try await получитьОкно(сеанс)
        defer { сеанс.отключитьДействия(); староеОкно.close() }
        try #require(!сеанс.действие(.bind, элемент: "@полотно", источник: .pointer, программа: [обработчик]).ошибка)
        try await доставить(0.75, сеанс: сеанс, окно: староеОкно, номер: 1)
        let первая = try ответ(СтатусКадра.self, await сеанс.версияКадра(.статус, элемент: "@полотно"))
        try await доставить(0.25, сеанс: сеанс, окно: староеОкно, номер: 2)
        _ = try ответ(СтатусКадра.self, await сеанс.версияКадра(.undo, элемент: "@полотно"))
        сохранённая = try ответ(ОтветПостроения.self, await сеанс.построение(.checkpoint, соЗначениями: true))
        прежняяСерия = первая.серия
        try #require(сохранённая.кадр != nil)
        #expect(сохранённая.кадр == первая.текущая)
    }

    let новаяСерия: UUID
    let версияОткрытия: UUID
    let версияПослеЩелчка: UUID
    let щелчок: UUID
    do {
        let сеанс = try СеансFUMA(разрешить: ключи, записыватьВСцену: каталог)
        let открытая = try ответ(ОтветПостроения.self, await сеанс.построение(.reopen, версия: сохранённая.версия))
        let новоеОкно = try await получитьОкно(сеанс)
        defer { сеанс.отключитьДействия(); новоеОкно.close() }
        #expect(!новоеОкно.isVisible)
        #expect(открытая.кадр == сохранённая.кадр)
        #expect(открытая.вызововОткрытия == поток.count + 4 + 1)
        версияОткрытия = открытая.версия
        let начальное = try ответ(СтатусКадра.self, await сеанс.версияКадра(.статус, элемент: "@полотно"))
        новаяСерия = начальное.серия
        #expect(новаяСерия != прежняяСерия)
        #expect(начальное.текущая == сохранённая.кадр)
        #expect(начальное.отмена == nil)
        #expect(try ответ(СтатусДействия.self, сеанс.действие(.status, элемент: "@полотно")).исполнено == 0)
        try await доставить(0.5, сеанс: сеанс, окно: новоеОкно, номер: 1)
        let после = try ответ(СтатусКадра.self, await сеанс.версияКадра(.статус, элемент: "@полотно"))
        #expect(после.отмена == сохранённая.кадр)
        щелчок = try #require(после.текущая.flatMap(UUID.init(uuidString:)))
        версияПослеЩелчка = try ответ(ОтветПостроения.self, await сеанс.построение(.checkpoint)).версия
    }
    let байты = try Data(contentsOf: каталог.appendingPathComponent("сегмент.fumobs"))
    let сверка = try await ЖурналСобытийСцены.сверитьВСцене(каталог: каталог,
        событие: щелчок, версияПосле: версияПослеЩелчка, собратьПоток: true)
    #expect(сверка.код == 0)
    try await проверитьПотокСобытия(сверка.данные, событие: щелчок)
    #expect(try Data(contentsOf: каталог.appendingPathComponent("сегмент.fumobs")) == байты)

    let после = try JSONDecoder().decode(СтатусКадра.self,
        from: ЖурналСобытийСцены.версииКадров(каталог: каталог, серия: новаяСерия))
    #expect(после.отмена == сохранённая.кадр)

    struct Экспорт: Decodable {
        struct Вызов: Decodable { let id: String; let операция: String }
        let поток: [Вызов]
        let ответы: [String: String]
    }
    #expect(throws: ПотокСцены.Отказ.нетПодтверждённогоПотока) {
        try ЖурналСобытийСцены.потокСцены(каталог: каталог, версия: сохранённая.версия)
    }
    let экспорт = try JSONDecoder().decode(Экспорт.self,
        from: ЖурналСобытийСцены.потокСцены(каталог: каталог, версия: версияОткрытия))
    #expect(экспорт.поток.prefix(поток.count).map(\.операция) == поток.map(\.операция))
    #expect(экспорт.поток.last?.операция == СнимокКадраСцены.операцияЗаливки)
    let последний = try #require(экспорт.поток.last)
    let ответMetal = try #require(экспорт.ответы[последний.id])
    let drawable = try JSONDecoder().decode([Int].self, from: Data(ответMetal.utf8))
    #expect(drawable.count == 2 && drawable.allSatisfy { $0 > 0 })
}
