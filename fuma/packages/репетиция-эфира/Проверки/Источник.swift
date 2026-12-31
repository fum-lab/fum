import Synchronization
import AppKit
import Foundation
import ScreenCaptureKit
import Testing
@testable import FUMRehearsal

func выполнитьГраф(_ имя: String, входные: Data) throws -> Data {
    try вызватьКонструктор("исполнить-план", имя, входные)
}

func вызватьКонструктор(_ команда: String, _ имя: String, _ входные: Data) throws -> Data {
    let каталог = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
    let граф = каталог.appendingPathComponent(имя)
    let корень = каталог.deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
    let процесс = Process()
    процесс.executableURL = корень.appendingPathComponent(".build/release/fum-konstruktor")
    процесс.currentDirectoryURL = корень
    процесс.arguments = [команда, граф.path]
    let вход = Pipe(), выход = Pipe()
    процесс.standardInput = вход
    процесс.standardOutput = выход
    try процесс.run()
    try вход.fileHandleForWriting.write(contentsOf: входные)
    try вход.fileHandleForWriting.close()
    let данные = try #require(try выход.fileHandleForReading.readToEnd())
    процесс.waitUntilExit()
    try #require(процесс.terminationStatus == 0)
    return данные
}

@available(macOS 15, *)
@MainActor @Test func привязкаЭфира() throws {
    let данные = try выполнитьГраф("источник-окна.fuma", входные: Data(#"[[31,42,"A"],[31,42,"A"],"fixture",640,360,30]"#.utf8))
    let источник = try JSONDecoder().decode(ИсточникЭфира.self, from: данные)
    let граф = try ВыборИсточника(выпуск: вызватьКонструктор("выпустить-план", "источник-окна.fuma", Data()))
    let окно = ВыборИсточника.Окно(номер: 31, процесс: 42, экземпляр: "A")
    let выбор = try граф.сверить(окно, с: окно, микрофон: "fixture", ширина: 640, высота: 360, частота: 30)
    #expect(выбор.номер == источник.номер && выбор.процесс == источник.процесс)
    #expect(выбор.экземпляр == источник.экземпляр && выбор.микрофон == источник.микрофон)
    #expect(выбор.ширина == 640 && выбор.высота == 360 && выбор.частота == 30)
    for другое in [ВыборИсточника.Окно(номер: 32, процесс: 42, экземпляр: "A"),
                   .init(номер: 31, процесс: 43, экземпляр: "A"),
                   .init(номер: 31, процесс: 42, экземпляр: "B")] {
        #expect(throws: ИсточникЭфира.Ошибка.отказ) {
            _ = try граф.сверить(окно, с: другое, микрофон: "fixture", ширина: 640, высота: 360, частота: 30)
        }
    }
    let c = источник.настройки()
    #expect(c.width == 640 && c.height == 360)
    #expect(c.minimumFrameInterval == CMTime(value: 1, timescale: 30))
    #expect(c.captureMicrophone && c.microphoneCaptureDeviceID == "fixture")
    #expect(!c.capturesAudio)
    #expect(!c.includeChildWindows)
    #expect(c.ignoreShadowsSingleWindow)
    #expect(throws: ИсточникЭфира.Ошибка.отказ) {
        try JSONDecoder().decode(ИсточникЭфира.self, from: Data(#"[false,0,0,"","",0,0,0]"#.utf8))
    }
}

let выпускДопуска = Result {
    try ДопускЭфира(выпуск: вызватьКонструктор("выпустить-план", "допуск-кодирования.fuma", Data()))
}

@Test func допускЗаписи() throws {
    let граф = try выпускДопуска.get()
    for окно in ["A", "B"] {
        let вход: [Any] = [[1,"A"] as [Any], [1,окно] as [Any], 2,8,8,3,5,[[4,8],[5,9]]]
        let ответ = try выполнитьГраф("допуск-кодирования.fuma", входные: JSONSerialization.data(withJSONObject: вход))
        let ожидание = try JSONDecoder().decode(Bool.self, from: ответ)
        #expect(ожидание == (окно == "A"))
        let снимок = СнимокУправления(выбор: (1,"A"), сейчас: (1,окно), начало: 2, конец: 8,
                                     подтверждено: 8, учтено: 3, издано: 5, изменения: [(4,8),(5,9)])
        let результат = try граф.проверить(снимок)
        #expect(результат == ожидание)
    }
}

@available(macOS 26, *)
@Test(arguments: [true, false]) func отзывПриОжидании(отзыв: Bool) async throws {
    let граф = try выпускДопуска.get()
    let журнал = try ЖурналВыдачи(.init(выбор: (1,"A"), сейчас: (1,"A"), начало: 2, конец: 8,
                                   подтверждено: 8, учтено: 3, издано: 3, изменения: []), буферы: БуферыЭфира(глубина: 1), команды: КомандыЭфира())
    var попытки = 0
    let принято = try await журнал.передать(граф, ожидание: {
        if отзыв { журнал.команды.опубликовать(номер: 4, время: 7, сейчас: (1,"A")) }
    }) {
        попытки += 1
        return попытки == 2
    }
    #expect(принято == !отзыв)
    #expect(попытки == (отзыв ? 1 : 2))
}

@available(macOS 26, *)
@Test func командаСеанса() async throws {
    let граф = try выпускДопуска.get()
    let источник = try JSONDecoder().decode(ИсточникЭфира.self,
        from: Data(#"[true,31,42,"A","fixture",64,64,30]"#.utf8))
    let сеанс = try ПриёмЭфира(источник: источник, открытие: 1, шкала: 48000) { _ in }
    func интервал(_ начало: Int64, _ конец: Int64) throws -> ЖурналВыдачи {
        try сеанс.журнал(.init(выбор: (1,"A"), сейчас: (1,"A"), начало: начало, конец: конец,
                                подтверждено: конец, учтено: 3, издано: 3, изменения: []))
    }
    let ранний = try интервал(2, 8)
    let следующий = try интервал(8, 14)
    сеанс.команды.опубликовать(номер: 4, время: 8, сейчас: (1,"A"))
    let поздний = try интервал(14, 20)
    let результаты = try await [ранний.передать(граф) { true }, следующий.передать(граф) { true },
                               поздний.передать(граф) { true }]
    #expect(результаты == [true, false, false])
}


@available(macOS 26, *)
@MainActor @Test func паузаЗаписи() async throws {
    _ = NSApplication.shared
    let граф = try выпускДопуска.get()
    let источник = try JSONDecoder().decode(ИсточникЭфира.self,
        from: Data(#"[true,31,42,"A","fixture",64,64,30]"#.utf8))
    let события = Mutex<[ПриёмЭфира.МеткаПаузы]>([])
    let сеанс = try ПриёмЭфира(источник: источник, открытие: 1, шкала: 48000) { событие in
        if case let .пауза(метка) = событие { события.withLock { $0.append(метка) } }
    }
    let снимок = СнимокУправления(выбор: (1,"A"), сейчас: (1,"A"), начало: 2, конец: 8,
                                 подтверждено: 8, учтено: 0, издано: 0, изменения: [])
    let журнал = try сеанс.журнал(снимок)
    let до = try await журнал.передать(граф) { @Sendable in true }
    #expect(до)
    var вызовы = 0
    var закрыто = false
    var закрытие: ContinuousClock.Instant?
    let кнопка = ПаузаЭфира(приём: сеанс, время: { CMTime(value: 11, timescale: 96000) }) {
        вызовы += 1
        закрыто = сеанс.буферы.покаОткрыто { true } == false
        закрытие = .now
    }
    let окно = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 640, height: 360),
                        styleMask: [.titled], backing: .buffered, defer: false)
    ПаузаЭфира.разместить(кнопка, в: окно)
    #expect(кнопка.window === окно)
    let часы = ContinuousClock()
    let начало = часы.now
    try #require(кнопка.sendAction(кнопка.action, to: кнопка.target))
    let граница = часы.now
    let (после, вход, выход) = try await замерОтказа(журнал, граф)
    let конец = часы.now
    print("MOV pause closed", начало.duration(to: try #require(закрытие)), "dispatch", начало.duration(to: граница),
          "schedule", граница.duration(to: вход), "gate", вход.duration(to: выход),
          "return", выход.duration(to: конец), "total", начало.duration(to: конец))
    _ = кнопка.sendAction(кнопка.action, to: кнопка.target)
    #expect(закрыто)
    #expect(!после)
    #expect(!кнопка.isEnabled && вызовы == 1)
    let записи = события.withLock { $0 }
    try #require(записи.count == 1)
    let данные = try JSONEncoder().encode(записи)
    let повтор = try JSONDecoder().decode([ПриёмЭфира.МеткаПаузы].self, from: данные)[0]
    #expect(повтор.время == 5 && повтор.шкала == 48000)
    #expect(повтор.открытие == 1 && повтор.экземпляр == "A")
    let ответ = try выполнитьГраф("граница-записи.fuma", входные: повтор.входГраницы(прошлое: 2, сцена: "диалог"))
    let состояние = try JSONSerialization.jsonObject(with: ответ) as! NSArray
    #expect(состояние.isEqual(to: [5, 0, "пауза", ""] as [Any]))
}

@available(macOS 26, *)
private func замерОтказа(_ журнал: ЖурналВыдачи, _ граф: ДопускЭфира) async throws
    -> (Bool, ContinuousClock.Instant, ContinuousClock.Instant) {
    let вход = ContinuousClock.now
    let принято = try await журнал.передать(граф) { true }
    return (принято, вход, .now)
}

@available(macOS 26, *)
@Test func закрытыйКаналБезВычисления() async throws {
    let чужойГраф = try ДопускЭфира(выпуск: вызватьКонструктор("выпустить-план", "граница-записи.fuma", Data()))
    let буферы = try БуферыЭфира(глубина: 1)
    let журнал = ЖурналВыдачи(.init(выбор: (1,"A"), сейчас: (1,"A"), начало: 2, конец: 8,
                                   подтверждено: 8, учтено: 0, издано: 0, изменения: []),
                              буферы: буферы, команды: КомандыЭфира())
    await #expect(throws: (any Error).self) { try await журнал.передать(чужойГраф) { true } }
    буферы.закрыть()
    let принято = try await журнал.передать(чужойГраф) { true }
    #expect(!принято)
}

let кодДоставки = Result { try вызватьКонструктор("выпустить-план", "граница-доставки.fuma", Data()) }
let кодГотовности = Result { try вызватьКонструктор("выпустить-план", "готовность-кадра.fuma", Data()) }
let кодМикрофона = Result { try вызватьКонструктор("выпустить-план", "стык-микрофона.fuma", Data()) }
let кодСтыков = Result { try вызватьКонструктор("выпустить-план", "стыки-архива.fuma", Data()) }
let кодРазмера = Result { try вызватьКонструктор("выпустить-план", "размер-архива.fuma", Data()) }
let кодШкалы = Result { try вызватьКонструктор("выпустить-план", "шкала-повтора.fuma", Data()) }

let выпускРазмера = Result {
    try ВыпускЭфира(выпуск: кодРазмера.get())
}

let выпускЧасов = Result {
    try ВыпускЭфира(выпуск: вызватьКонструктор("выпустить-план", "кадр-по-звуку.fuma", Data()))
}

let выпускШкалы = Result {
    try ВыпускЭфира(выпуск: кодШкалы.get())
}

let выпускМеток = Result {
    try ВыпускЭфира(выпуск: вызватьКонструктор("выпустить-план", "отклонение-меток.fuma", Data()))
}

@available(macOS 26, *)
let выпускСреза = Result {
    try РасчётСреза(выпуск: вызватьКонструктор("выпустить-план", "срез-потока.fuma", Data()))
}

@available(macOS 26, *)
@Test func адресаСреза() throws {
    let расчёт = try выпускСреза.get()
    let кадр = ПорцияЭфира.Ссылка(время: 3200, открытие: 1600, экземпляр: "A", номер: 11)
    let звук = ПорцияЭфира.Ссылка(время: 3200, открытие: 1600, экземпляр: "A", номер: 12)
    let срез = try расчёт.выполнить(начало: 3200, выбор: (1600, "A"), сцена: "диалог", кадр: кадр,
                                    звук: звук, отсчётов: 1600, подтверждено: 4800, события: [(3933, "пауза")])
    #expect(срез.номерКадра == 11)
    #expect(срез.звук.номер == 12)
}

@available(macOS 26, *)
@MainActor @Test func выборОдногоОкна() throws {
    let настройки = ВыборОкна.настройки()
    #expect(настройки.allowedPickerModes == .singleWindow)
    #expect(!настройки.allowsChangingSelectedContent)
    var отмены = 0
    let запрос = ВыборОкна { ответ in
        if case .success(nil) = ответ { отмены += 1 }
        else { Issue.record("Получен ответ после отмены") }
    }
    запрос.завершить(.success(nil))
    запрос.завершить(.failure(ИсточникЭфира.Ошибка.подмена))
    #expect(отмены == 1)
}

@available(macOS 26, *)
@MainActor @Test func менюВыбораОкна() throws {
    _ = NSApplication.shared
    var запросы = [ВыборОкна]()
    let команда = ОкноРепетиции(выбрать: { Issue.record("Открыт архив"); return nil },
        показать: { _ in Issue.record("Запущен повтор") }, предложить: { запросы.append($0) })
    let меню = NSMenu()
    команда.подключить(в: меню, русский: true)
    let индекс = меню.indexOfItem(withTitle: "Выбрать окно для репетиции…")
    try #require(индекс >= 0)
    меню.performActionForItem(at: индекс)
    меню.performActionForItem(at: индекс)
    try #require(запросы.count == 1)
    запросы[0].завершить(.success(nil))
    меню.performActionForItem(at: индекс)
    try #require(запросы.count == 2)
    запросы[1].завершить(.success(nil))
    #expect(команда.источник == nil && команда.показ == nil)
}

@available(macOS 26, *)
@MainActor @Test func менюМикрофона() throws {
    _ = NSApplication.shared
    final class Стенд {
        var входы = [("a", "USB"), ("b", "USB")]
        var чтений = 0
    }
    let стенд = Стенд()
    let команда = ОкноРепетиции(выбрать: { nil }, показать: { _ in Issue.record("Запущен повтор") },
        устройства: { стенд.чтений += 1; return стенд.входы })
    let меню = NSMenu()
    команда.подключить(в: меню, русский: true)
    #expect(стенд.чтений == 0)
    let звук = try #require(меню.item(withTitle: "Микрофон для репетиции")?.submenu)
    команда.menuNeedsUpdate(звук)
    try #require(звук.items.count == 3)
    #expect(звук.items[1].title != звук.items[2].title)
    звук.performActionForItem(at: 2)
    #expect(команда.микрофон == "b")
    стенд.входы.reverse()
    команда.menuNeedsUpdate(звук)
    #expect(звук.items[1].state == .on)
    стенд.входы.removeFirst()
    #expect(команда.микрофон == nil)
    звук.performActionForItem(at: 1)
    #expect(команда.микрофон == nil)
    команда.menuNeedsUpdate(звук)
    звук.performActionForItem(at: 1)
    #expect(команда.микрофон == "a")
    звук.performActionForItem(at: 0)
    #expect(команда.микрофон == nil)
}

@available(macOS 26, *)
@MainActor @Test func разрешениеРепетиции() async throws {
    let окно = ВыборИсточника.Окно(номер: 31, процесс: 42, экземпляр: "A")
    let другое = ВыборИсточника.Окно(номер: 31, процесс: 42, экземпляр: "B")
    let граф = try ВыборИсточника(выпуск: вызватьКонструктор("выпустить-план", "источник-окна.fuma", Data()))
    for (после, звук, доступ, успех) in [(окно, "é", true, true), (другое, "é", true, false),
        (окно, "e\u{301}", true, false), (окно, "", true, false), (окно, "é", false, false)] {
        var запросов = 0
        do {
            let результат = try await ОкноРепетиции.разрешить(граф, окно: окно, микрофон: "é",
                ширина: 640, высота: 360, частота: 30,
                доступ: { запросов += 1; return доступ }, сейчас: { (после, звук) })
            #expect(успех)
            #expect(результат.настройки().microphoneCaptureDeviceID == "é")
        } catch ИсточникЭфира.Ошибка.отказ {
            #expect(!успех)
        }
        #expect(запросов == 1)
    }
}

@available(macOS 26, *)
@Test func готовностьКадра() throws {
    let граф = try ГотовностьКадра(выпуск: кодГотовности.get())
    let память = try БуферыЭфира(глубина: 2)
    let снимок = СнимокУправления(выбор: (1,"A"), сейчас: (1,"A"), начало: 1600, конец: 3200,
        подтверждено: 3200, учтено: 1, издано: 1, изменения: [])
    #expect(try граф.решить(снимок, память, окноДо: 3200, звукДо: 3199) == .ожидание)
    #expect(try граф.решить(снимок, память, окноДо: 3200, звукДо: 3200) == .сборка)
    #expect(try граф.решить(снимок, память, окноДо: -1, звукДо: 3200) == .ошибка)
    память.закрыть()
    #expect(try граф.решить(снимок, память, окноДо: 3200, звукДо: 3200) == .замена)
}

@available(macOS 26, *)
@Test func доставкаКадра() throws {
    let граф = try ГотовностьКадра(выпуск: кодГотовности.get())
    let выпуск = try кодДоставки.get()
    var каналы = try ДоставкаКадра(выпуск: выпуск, начало: 1600)
    let поздние = try ДоставкаКадра(выпуск: выпуск, начало: 3200)
    let память = try БуферыЭфира(глубина: 2)
    let снимок = СнимокУправления(выбор: (1,"A"), сейчас: (1,"A"), начало: 1600, конец: 3200,
        подтверждено: 3200, учтено: 1, издано: 1, изменения: [])
    #expect(try поздние.решить(граф, снимок, память) == .ошибка)
    try каналы.принять(окно: [.данные(1600..<3200)], звук: [.данные(1600..<2624)])
    #expect(try каналы.решить(граф, снимок, память) == .ожидание)
    #expect(throws: ДоставкаКадра.Ошибка.разрыв) {
        try каналы.принять(окно: [.данные(3200..<4800)], звук: [.данные(2625..<3649)])
    }
    #expect(try каналы.решить(граф, снимок, память) == .ожидание)
    try каналы.принять(окно: [.данные(3200..<4800)], звук: [.пропуск(2624..<2625), .данные(2625..<3649)])
    #expect(try каналы.решить(граф, снимок, память) == .сборка)
    память.закрыть()
    #expect(try каналы.решить(граф, снимок, память) == .замена)
}

@available(macOS 26, *)
@MainActor @Test func отменаПроверкиЗаписи() async throws {
    _ = NSApplication.shared
    var вызовов = 0
    var ответ: CheckedContinuation<Void, Never>?
    let (начало, сигнал) = AsyncStream<Void>.makeStream()
    var успехов = 0
    let команда = ОкноРепетиции(выбрать: { nil }, показать: { _ in Issue.record("Открыт архив") },
        проверка: { _ in
            вызовов += 1
            if вызовов == 1 { await withCheckedContinuation { ответ = $0; сигнал.yield(()); сигнал.finish() } }
        }, сообщить: { успехов += 1 })
    let меню = NSMenu()
    команда.подключить(в: меню, русский: true)
    let пуск = меню.indexOfItem(withTitle: "Проверить источники записи…")
    let стоп = меню.indexOfItem(withTitle: "Отменить проверку источников")
    try #require(пуск >= 0 && стоп >= 0)
    меню.performActionForItem(at: пуск)
    let первая = try #require(команда.проверкаЗаписи)
    for await _ in начало { break }
    меню.performActionForItem(at: пуск)
    меню.performActionForItem(at: стоп)
    #expect(первая.isCancelled)
    try #require(ответ).resume()
    await первая.value
    #expect(вызовов == 1 && успехов == 0)
    меню.performActionForItem(at: пуск)
    let вторая = try #require(команда.проверкаЗаписи)
    await вторая.value
    #expect(вызовов == 2 && успехов == 1 && команда.проверкаЗаписи == nil)
}

@available(macOS 26, *)
@MainActor @Test func остановкаВоВремяПуска() async throws {
    let источник = try JSONDecoder().decode(ИсточникЭфира.self,
        from: Data(#"[true,31,42,"A","fixture",64,64,30]"#.utf8))
    let выход = try ПриёмЭфира(источник: источник, открытие: 1, шкала: 48000) { _ in }
    let (начало, сигнал) = AsyncStream<Void>.makeStream()
    let (ожидание, разрешить) = AsyncStream<Void>.makeStream()
    var след: [String] = []
    let сеанс = СеансЭфира(приём: выход, пуск: {
        сигнал.finish()
        for await _ in ожидание {}
        след.append("открыт")
    }, стоп: { след.append("остановлен") })
    let пуск = Task { try await сеанс.начать() }
    for await _ in начало {}
    let стоп = Task { try await сеанс.остановить() }
    while !выход.буферы.закрыто { await Task.yield() }
    #expect(след.isEmpty)
    разрешить.finish()
    await #expect(throws: БуферыЭфира.Ошибка.закрыто) { try await пуск.value }
    try await стоп.value
    try await сеанс.остановить()
    #expect(след == ["открыт", "остановлен"])
}

@available(macOS 26, *)
@Test func ресурсыЗаписи() async throws {
    let каталог = ProcessInfo.processInfo.environment["FUMA_REHEARSAL_RESOURCES"]
    var ресурсы: [String] = []
    var кэш = [String: Data]()
    func загрузить(_ имя: String) throws -> Data {
        ресурсы.append(имя)
        if let данные = кэш[имя] { return данные }
        let данные = try каталог.map {
            try Data(contentsOf: URL(fileURLWithPath: $0).appendingPathComponent(имя + ".json"))
        } ?? вызватьКонструктор("выпустить-план", имя + ".fuma", Data())
        кэш[имя] = данные
        return данные
    }
    let пакет = try ГрафыЗаписи(открытие: 1600, читать: загрузить)
    let снимок = СнимокУправления(выбор: (1600,"A"), сейчас: (1600,"A"), начало: 3200, конец: 4800,
        подтверждено: 4800, учтено: 1, издано: 1, изменения: [])
    #expect(try пакет.допуск.проверить(снимок))
    #expect(ресурсы.contains("граница-записи"))
    #expect(ресурсы.contains("стык-сцен"))
    #expect(ресурсы.contains("место-архива"))
    let папка = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    var записьЧастей = try ЧастиРепетиции(каталог: папка)
    defer { try? FileManager.default.removeItem(at: папка) }
    let пауза = try пакет.заставка(0..<733, ширина: 64, высота: 64, частота: 48000)
    записьЧастей.свободно = { _ in 1 }
    #expect {
        try записьЧастей.добавитьСцену(пауза, ноль: 0, от: 0, до: 733, графы: пакет)
    } throws: { ($0 as? CocoaError)?.code == .fileWriteOutOfSpace }
    #expect(try FileManager.default.contentsOfDirectory(atPath: папка.path).isEmpty)
    записьЧастей.свободно = { _ in Int64.max }
    try записьЧастей.добавитьСцену(пауза, ноль: 0, от: 0, до: 733, графы: пакет)
    #expect(try FileManager.default.contentsOfDirectory(atPath: папка.path) == ["0.plist"])
    let стык = try пакет.совместить(ноль: 3200, было: 4800, от: 5533, до: 7133)
    #expect(ресурсы.contains("порция-паузы"))
    try записьЧастей.добавитьСцену(пауза, ноль: 0, от: 48734, до: 49467, графы: пакет)
    #expect(try FileManager.default.contentsOfDirectory(atPath: папка.path).sorted() ==
        ["0.plist", "1.plist", "2.plist", "3.plist"])
    let стыкиЧастей = try загрузить("стыки-архива")
    try записьЧастей.завершить(конец: 49467, выпуск: стыкиЧастей)
    var начала = [Int64]()
    try ЧастиРепетиции.воспроизвести(из: папка, стыки: стыкиЧастей,
        шкала: загрузить("шкала-повтора"), размер: загрузить("размер-архива")) { часть in
        начала.append(часть.метка.value)
        #expect(часть.звук == Data(count: часть.звук.count))
    }
    #expect(начала == [0, 733, 48733, 48734])
    let прервано = папка.appendingPathComponent("процесс")
    let планы = кэш
    try await #require(processExitsWith: .signal(SIGKILL)) { [прервано = прервано as URL, планы = планы as [String: Data]] in
        guard ExitTest.current != nil else { throw CocoaError(.coderInvalidValue) }
        let графы = try ГрафыЗаписи(открытие: 1600) { имя in
            guard let план = планы[имя] else { throw CocoaError(.fileReadNoSuchFile) }
            return план
        }
        let сборка = try СборкаРепетиции(каталог: прервано)
        let часть = try графы.заставка(0..<733, ширина: 64, высота: 64, частота: 48000)
        try await сборка.добавить(часть, от: 100, до: 833, графы: графы)
        let хвост = try графы.заставка(733..<800, ширина: 64, высота: 64, частота: 48000)
        try await сборка.добавить(хвост, от: 833, до: 900, графы: графы)
        raise(SIGKILL)
    }
    #expect(!FileManager.default.fileExists(atPath: прервано.appendingPathComponent("опись.plist").path))
    var восстановлено = [Int64]()
    try ЧастиРепетиции.воспроизвести(из: прервано, стыки: стыкиЧастей,
        шкала: загрузить("шкала-повтора"), размер: загрузить("размер-архива")) { часть in
        восстановлено.append(часть.метка.value)
        let длина: Int64 = часть.метка.value == 0 ? 733 : 67
        #expect(часть.длительность == CMTime(value: длина, timescale: 48000))
        #expect(часть.звук == Data(count: Int(длина) * 2))
        #expect(часть.кадр == Data(Array(repeating: [UInt8(0),0,0,255], count: 4096).joined()))
    }
    #expect(восстановлено == [0, 733])
    let подкаталог = папка.appendingPathComponent("прерывание")
    let сборка = try СборкаРепетиции(каталог: подкаталог)
    try await сборка.добавить(пауза, от: 100, до: 833, графы: пакет)
    let занято = подкаталог.appendingPathComponent("2.plist")
    try Data([77]).write(to: занято, options: .withoutOverwriting)
    await #expect {
        try await сборка.добавить(пауза, от: 48834, до: 49567, графы: пакет)
    } throws: { ($0 as? CocoaError)?.code == .fileWriteFileExists }
    let опись = подкаталог.appendingPathComponent("опись.plist")
    func прочитатьДоЗавершения() throws -> [Int] {
        var размеры = [Int]()
        try ЧастиРепетиции.воспроизвести(из: подкаталог, стыки: стыкиЧастей,
            шкала: загрузить("шкала-повтора"), размер: загрузить("размер-архива")) { часть in
            размеры.append(часть.звук.count)
        }
        return размеры
    }
    #expect(try прочитатьДоЗавершения() == [1466, 96000])
    #expect(!FileManager.default.fileExists(atPath: опись.path))
    let журнал = подкаталог.appendingPathComponent("части.bin")
    let след = try Data(contentsOf: журнал)
    #expect(след.count == 160)
    try след.dropLast().write(to: журнал, options: .atomic)
    #expect(try прочитатьДоЗавершения() == [1466])
    var повреждение = след
    повреждение[0] ^= 1
    try повреждение.write(to: журнал, options: .atomic)
    #expect(throws: CocoaError.self) { _ = try прочитатьДоЗавершения() }
    try след.write(to: журнал, options: .atomic)
    try await сборка.завершить(стыкиЧастей)
    #expect(try Data(contentsOf: занято) == Data([77]))
    var длины = [Int]()
    try ЧастиРепетиции.воспроизвести(из: подкаталог, стыки: стыкиЧастей,
        шкала: загрузить("шкала-повтора"), размер: загрузить("размер-архива")) { часть in
        длины.append(часть.звук.count)
    }
    #expect(длины == [1466, 96000])
    try Data([0]).write(to: опись, options: .atomic)
    #expect(throws: (any Error).self) { _ = try прочитатьДоЗавершения() }
    #expect(стык.пауза == 1600..<2333 && стык.часть == 2333..<3933)
    #expect(throws: CocoaError.self) { _ = try пакет.совместить(ноль: 3200, было: 4800, от: 4799, до: 6400) }
    let архив = try ВыпускЭфира(выпуск: стыкиЧастей)
    let части = [0..<1600, стык.пауза, стык.часть].map { [$0.lowerBound, $0.upperBound] }
    let непрерывно: Bool = try архив.исполнить(JSONSerialization.data(withJSONObject: [3933, части] as [Any]))
    #expect(непрерывно)
    let старт = try пакет.перейти(из: nil, время: 1600, команды: ["диалог"], окно: "A")
    let холст = try пакет.перейти(из: старт, время: 3200, команды: ["холст"], окно: "A")
    #expect(холст.открытие == 3200 && холст.сцена == "холст")
    let повтор = try пакет.перейти(из: холст, время: 3200, команды: ["диалог"], окно: "A")
    #expect(повтор.сцена == "пауза" && повтор.открытие == 0 && повтор.окно.isEmpty)
    let старые = try пакет.срез.выполнить(начало: 4800, выбор: (холст.открытие, холст.окно), сцена: холст.сцена,
        кадр: .init(время: 4800, открытие: старт.открытие, экземпляр: "A", номер: 11),
        звук: .init(время: 4800, открытие: старт.открытие, экземпляр: "A", номер: 12),
        отсчётов: 1600, подтверждено: 6400, события: [])
    #expect(старые.номерКадра == 0 && старые.звук.копировать == 0)
    let срез = try пакет.срез.выполнить(начало: 3200, выбор: (1600,"A"), сцена: "диалог",
        кадр: .init(время: 3200, открытие: 1600, экземпляр: "A", номер: 11),
        звук: .init(время: 3200, открытие: 1600, экземпляр: "A", номер: 12),
        отсчётов: 1600, подтверждено: 4800, события: [])
    #expect(срез.номерКадра == 11 && срез.звук.номер == 12)
}

let графыВыдачи = Result {
    try ГрафыВыдачи(источник: выпускДопуска.get(),
        пара: ВыпускЭфира(выпуск: вызватьКонструктор("выпустить-план", "выдача-пары.fuma", Data())),
        право: ВыпускЭфира(выпуск: вызватьКонструктор("выпустить-план", "право-выдачи.fuma", Data())),
        продвижение: ВыпускЭфира(выпуск: вызватьКонструктор("выпустить-план", "продвижение-очереди.fuma", Data())))
}

@available(macOS 26, *)
@Test func выдачаВЭфир() async throws {
    let графы = try графыВыдачи.get()
    let снимок = СнимокУправления(выбор: (1,"A"), сейчас: (1,"A"), начало: 2, конец: 8,
                                  подтверждено: 8, учтено: 3, издано: 3, изменения: [])
    let журнал = try ЖурналВыдачи(снимок, буферы: БуферыЭфира(глубина: 1), команды: КомандыЭфира())
    let ключ: [Int64] = [1,2,3,4,2,8]
    func голова(_ эфир: Bool = true, _ разрешение: Bool = true, команды: КомандыЭфира = КомандыЭфира()) throws -> ГоловаЭфира {
        try ГоловаЭфира(журнал: ЖурналВыдачи(снимок, буферы: БуферыЭфира(глубина: 1), команды: команды), графы: графы, сцена: 2, подключение: 3, номер: 4, данные: Data([77,11]), живойЭфир: эфир, разрешено: разрешение)
    }
    let очередь = try голова()
    let вызовы = Mutex<[Data]>([])
    try await withThrowingTaskGroup(of: Void.self) { группа in
        for номер: Int64 in [1,2] {
            группа.addTask {
                try await очередь.передать(ключ, попытка: номер) { данные in
                    вызовы.withLock { $0.append(данные) }
                    return .принято
                }
            }
        }
        try await группа.waitForAll()
    }
    #expect(вызовы.withLock { $0 } == [Data([77,11])])
    let повтор = try голова()
    var номера = [Int]()
    try await повтор.передать(ключ, попытка: 1) { _ in номера.append(1); return .отказ }
    try await повтор.передать(ключ, попытка: 1) { _ in номера.append(2); return .принято }
    try await повтор.передать(ключ, попытка: 2) { _ in номера.append(3); return .частично }
    try await повтор.передать(ключ, попытка: 3) { _ in номера.append(4); return .принято }
    #expect(номера == [1,3])
    let обрыв = try голова()
    await #expect(throws: CocoaError.self) {
        try await обрыв.передать(ключ, попытка: 1) { _ in throw CocoaError(.fileWriteUnknown) }
    }
    let закрытый = try голова()
    закрытый.отозватьВыход()
    for запрет in try [обрыв, закрытый, голова(false), голова(true, false)] {
        try await запрет.передать(ключ, попытка: 2) { _ in Issue.record("Закрытый выход"); return .принято }
    }
    let отзыв = try голова(команды: журнал.команды)
    try await отзыв.передать([1,2,3,4,2,9], попытка: 1) { _ in Issue.record("Подмена конца"); return .принято }
    журнал.команды.опубликовать(номер: 4, время: 7, сейчас: (1,"A"))
    try await отзыв.передать(ключ, попытка: 2) { _ in Issue.record("Выдача после отзыва"); return .принято }
}

@available(macOS 26, *)
@Test func выдачаВЭфирПоОчереди() async throws {
    let графы = try графыВыдачи.get()
    let буферы = try БуферыЭфира(глубина: 1)
    let команды = КомандыЭфира()
    func журнал(_ от: Int64, _ до: Int64) -> ЖурналВыдачи {
        ЖурналВыдачи(.init(выбор: (1,"A"), сейчас: (1,"A"), начало: от, конец: до,
            подтверждено: до, учтено: 1, издано: 1, изменения: []), буферы: буферы, команды: команды)
    }
    let очередь = try ГоловаЭфира(журнал: журнал(2,8), графы: графы, сцена: 2, подключение: 3,
                               номер: 4, данные: Data([4]), живойЭфир: true, разрешено: true)
    let следующий = журнал(8,11)
    #expect(try !очередь.продвинуть(следующий, номер: 5, данные: Data()))
    var выход = [Data]()
    try await очередь.передать([1,2,3,4,2,8], попытка: 1) { выход.append($0); return .принято }
    let победители = try await withThrowingTaskGroup(of: UInt8?.self) { группа in
        for метка: UInt8 in [51,52] {
            группа.addTask {
                try очередь.продвинуть(следующий, номер: 5, данные: Data([метка])) ? метка : nil
            }
        }
        var приняты = [UInt8]()
        for try await результат in группа {
            if let результат { приняты.append(результат) }
        }
        return приняты
    }
    try #require(победители.count == 1)
    try await очередь.передать([1,2,3,4,2,8], попытка: 2) { _ in Issue.record("Старая пара"); return .принято }
    try await очередь.передать([1,2,3,5,8,11], попытка: 1) { выход.append($0); return .принято }
    #expect(выход == [Data([4]), Data(победители)])
    #expect(try !очередь.продвинуть(следующий, номер: 5, данные: Data()))
    очередь.отозватьВыход()
    #expect(try !очередь.продвинуть(журнал(11,12), номер: 6, данные: Data()))
}

@available(macOS 26, *)
@Test func выдачаВЭфирОдинВладелец() async throws {
    let графы = try графыВыдачи.get()
    let буферы = try БуферыЭфира(глубина: 1)
    let команды = КомандыЭфира()
    let снимок = СнимокУправления(выбор: (1,"A"), сейчас: (1,"A"), начало: 2, конец: 8,
                                  подтверждено: 8, учтено: 1, издано: 1, изменения: [])
    @Sendable func открыть() throws -> ГоловаЭфира {
        try ГоловаЭфира(журнал: ЖурналВыдачи(снимок, буферы: буферы, команды: команды),
            графы: графы, сцена: 2, подключение: 3, номер: 4, данные: Data([77]), живойЭфир: true, разрешено: true)
    }
    let владельцы = await withTaskGroup(of: ГоловаЭфира?.self) { группа in
        for _ in 0..<2 { группа.addTask { try? открыть() } }
        var все = [ГоловаЭфира]()
        for await ответ in группа { if let ответ { все.append(ответ) } }
        return все
    }
    try #require(владельцы.count == 1)
    владельцы[0].отозватьВыход()
    #expect(throws: ГоловаЭфира.Ошибка.выходЗанят) { try открыть() }
}
