import Darwin
import Dispatch
import Foundation
import Testing
import FUMStructuringOperatorMemory
import КонтейнерНаблюдений
@testable import ИсторияВерсий

@Test func пределПересчётаВыбираетИнтервал() throws {
    typealias Режим = ИсторияПарногоУзлаFUMA.Хранение
    #expect(throws: ОтказИстории.неверныйВход) { try Режим.приПределеПересчёта(-1) }
    #expect(try Режим.приПределеПересчёта(0) == .снимки)
    #expect(try Режим.приПределеПересчёта(1) == .каждые(2))
    #expect(try Режим.приПределеПересчёта(8) == .каждые(9))
    #expect(try Режим.приПределеПересчёта(Int.max) == .входы)
}

@Test(arguments: [0, Int.max, 1])
func парныйУзелВосстанавливаетОбеВетви(предел: Int) throws {
    let хранение = try ИсторияПарногоУзлаFUMA.Хранение.приПределеПересчёта(предел)
    var корень = URL(fileURLWithPath: #filePath)
    for _ in 0..<7 { корень.deleteLastPathComponent() }
    let пакеты = корень.appendingPathComponent("fuma/packages")
    func определение(_ путь: String) throws -> Data {
        try Data(contentsOf: пакеты.appendingPathComponent(путь))
    }
    let каталог = корень.appendingPathComponent("Приложения/FUMA/Packages/ИсторияВерсий/.build/узел-\(UUID())")
    try FileManager.default.createDirectory(at: каталог, withIntermediateDirectories: false,
        attributes: [.posixPermissions: 0o700])
    defer { try? FileManager.default.removeItem(at: каталог) }
    let начало = ПамятьПарногоУзла.Снимок(версия: "курс-м/1", такт: 4, момент: 10, значение: 100)
    let входы = try определение("парный-узел/эпизод-истории.json")
    let такты = try JSONSerialization.jsonObject(with: входы) as? [[String: Any]]
    let вход = try #require(такты).map { try JSONSerialization.data(withJSONObject: $0, options: [.sortedKeys]) }
    try #require(вход.count == 3)
    let стоТри = ПамятьПарногоУзла.Снимок(версия: "курс-м/1", такт: 5, момент: 20, значение: 103)
    let стоОдин = ПамятьПарногоУзла.Снимок(версия: "курс-м/1", такт: 6, момент: 30, значение: 101)
    let стоСемь = ПамятьПарногоУзла.Снимок(версия: "курс-м/1", такт: 6, момент: 30, значение: 107)

    let часы = ContinuousClock()
    if хранение == .снимки {
        // Контейнер корректен, но первый переход приписывает себе результат другой ветви.
        let другой = каталог.appendingPathComponent("расхождение")
        try FileManager.default.createDirectory(at: другой, withIntermediateDirectories: false,
            attributes: [.posixPermissions: 0o700])
        let план = try определение("история-версий/переход.json")
        let основа = try ИсторияПарногоУзлаFUMA.Основание(план: план,
            решение: определение("парный-узел/определение.json"),
            переход: определение("парный-узел/переход.json"), снимок: начало, хранение: хранение)
        do {
            let история = try ХранилищеВерсийFUMA<ИсторияПарногоУзлаFUMA.Запись>(
                программа: .разобрать(план), основание: .основание(основа),
                профиль: ИсторияПарногоУзлаFUMA.профиль, каталог: другой)
            try история.выполнить(.сохранить, снимок: .шаг(вход: вход[0], снимок: стоСемь))
        }
        let узел = try ИсторияПарногоУзлаFUMA(открыть: другой)
        #expect(try узел.снимок() == стоСемь)
        #expect(throws: ОтказИстории.невернаяЗапись(1)) { try узел.повторитьПуть() }
    }
    do {
        let узел = try ИсторияПарногоУзлаFUMA(каталог: каталог, начало: начало,
            план: определение("история-версий/переход.json"),
            решение: определение("парный-узел/определение.json"),
            переход: определение("парный-узел/переход.json"), хранение: хранение)
        #expect(try узел.снимок() == начало)
        #expect(try узел.принять(вход[0]).память == стоТри)
        #expect(try узел.принять(вход[0]).статус == "другой контекст")
        #expect(try узел.принять(вход[1]).память == стоОдин)
        #expect(try узел.перейти(.отменить) == .отменено)
        #expect(try узел.снимок() == стоТри)
    }
    let программаПроверки = каталог.deletingLastPathComponent().appendingPathComponent("debug/проверка-повтора-узла")
    let процесс = Process()
    процесс.executableURL = программаПроверки
    процесс.currentDirectoryURL = каталог
    процесс.arguments = ["."]
    процесс.environment = [:]
    let источник = Pipe(), приёмник = Pipe()
    процесс.standardInput = источник
    процесс.standardOutput = приёмник
    let завершился = DispatchSemaphore(value: 0)
    процесс.terminationHandler = { _ in завершился.signal() }
    try процесс.run()
    try источник.fileHandleForWriting.write(contentsOf: вход[2])
    try источник.fileHandleForWriting.close()
    if завершился.wait(timeout: .now() + .seconds(5)) == .timedOut {
        kill(процесс.processIdentifier, SIGKILL)
        процесс.waitUntilExit()
        Issue.record("Повтор в отдельном процессе превысил 5 секунд")
        return
    }
    try #require(процесс.terminationReason == .exit && процесс.terminationStatus == 0)
    let результат = try приёмник.fileHandleForReading.readToEnd() ?? Data()
    let снимки = try JSONDecoder().decode([ПамятьПарногоУзла.Снимок].self, from: результат)
    #expect(снимки == [начало, стоТри, стоСемь])
    do {
        let узел = try ИсторияПарногоУзлаFUMA(открыть: каталог)
        #expect(try узел.снимок() == стоСемь)
        #expect(try узел.перейти(.отменить) == .отменено)
        #expect(try узел.снимок() == стоТри)
        let началоЗамера = часы.now
        let ветви = try узел.продолжения()
        let время = началоЗамера.duration(to: часы.now)
        let размер = try каталог.appendingPathComponent("сегмент.fumobs")
            .resourceValues(forKeys: [.fileSizeKey]).fileSize
        print("Парный узел \(хранение.rawValue): \(размер ?? -1) байт, обе ветви \(время)")
        #expect(ветви.map(\.снимок) == [стоОдин, стоСемь])
        #expect(ветви.map(\.вход) == [вход[1], вход[2]])
        let общий = try узел.объём()
        let левая = try узел.объём(к: ветви[0].номер)
        let правая = try узел.объём(к: ветви[1].номер)
        #expect(общий.переходов == 1 && левая.переходов == 2 && правая.переходов == 2)
        #expect(левая.ветвь == общий.ветвь + правая.прочиеВетви)
        #expect(правая.ветвь == общий.ветвь + левая.прочиеВетви)
        #expect(try узел.объём() == общий)
        let файл = каталог.appendingPathComponent("сегмент.fumobs")
        let до = try Data(contentsOf: файл)
        for (ветвь, конец) in zip(ветви, [стоОдин, стоСемь]) {
            #expect(try узел.повторитьПуть(к: ветвь.номер) == [начало, стоТри, конец])
            let чтение = try узел.восстановление(к: ветвь.номер, предел: предел)
            #expect(чтение.снимок == конец)
            #expect(чтение.начало == (хранение == .входы ? 0 : ветвь.номер))
            #expect(чтение.вычислено == (хранение == .входы ? 2 : 0))
        }
        #expect(try узел.повторитьПуть(к: 0) == [начало])
        #expect(throws: ОтказИстории.невернаяЗапись(Int.max)) { try узел.повторитьПуть(к: Int.max) }
        #expect(try узел.снимок() == стоТри)
        #expect(try Data(contentsOf: файл) == до)
        #expect(try узел.перейти(.повторить, ветвь: ветви.first?.номер) == .повторено)
        #expect(try узел.снимок() == стоОдин)
    }
    let следующий = Data(String(decoding: вход[2], as: UTF8.self)
        .replacingOccurrences(of: #""такт":5"#, with: #""такт":6"#)
        .replacingOccurrences(of: #""от":20"#, with: #""от":30"#)
        .replacingOccurrences(of: #""до":30"#, with: #""до":40"#).utf8)
    do {
        let операции = ФайловыеОперации(запись: { _, _ in throw ОшибкаКонтейнера.система(ENOSPC) },
            синхронизация: ФайловыеОперации.системные.синхронизация)
        let узел = try ИсторияПарногоУзлаFUMA(открыть: каталог, операции: операции)
        #expect(throws: ОшибкаКонтейнера.система(ENOSPC)) { try узел.принять(следующий) }
        #expect(try узел.снимок() == стоОдин)
    }
    let стоПять = ПамятьПарногоУзла.Снимок(версия: "курс-м/1", такт: 7, момент: 40, значение: 105)
    do {
        let узел = try ИсторияПарногоУзлаFUMA(открыть: каталог)
        #expect(try узел.принять(следующий).память == стоПять)
        let доОткрытия = try узел.объём()
        #expect(доОткрытия.переходов == 3)
        #expect(доОткрытия.навигация > 0)
        #expect(доОткрытия.прочиеВетви > 0)
    }
    do {
        let узел = try ИсторияПарногоУзлаFUMA(открыть: каталог)
        #expect(try узел.повторитьПуть() == [начало, стоТри, стоОдин, стоПять])
        let чтение = try узел.восстановление()
        #expect(чтение.снимок == стоПять)
        #expect(try узел.восстановление(предел: чтение.вычислено).снимок == стоПять)
        #expect(throws: ОтказИстории.неверныйВход) { try узел.восстановление(предел: -1) }
        if чтение.вычислено > 0 {
            #expect(throws: ИсторияПарногоУзлаFUMA.ПревышениеПредела(требуется: чтение.вычислено)) {
                try узел.восстановление(предел: чтение.вычислено - 1)
            }
        }
        #expect(чтение.начало == (хранение == .входы ? 0 : хранение == .снимки ? 7 : 2))
        #expect(чтение.вычислено == (хранение == .входы ? 3 : хранение == .снимки ? 0 : 1))
        #expect(try узел.восстановление(к: 0).вычислено == 0)
        #expect(throws: ОтказИстории.невернаяЗапись(Int.max)) { try узел.восстановление(к: Int.max) }
        let путь = try узел.объём()
        let корень = try узел.объём(к: 0)
        #expect(корень.переходов == 0 && корень.ветвь == 0)
        #expect(корень.основание == путь.основание && путь.основание > 0)
        #expect(корень.навигация == путь.навигация)
        #expect(корень.прочиеВетви == путь.ветвь + путь.прочиеВетви)
        #expect(throws: ОтказИстории.невернаяЗапись(Int.max)) { try узел.объём(к: Int.max) }
        let файл = каталог.appendingPathComponent("сегмент.fumobs")
        #expect(try Data(contentsOf: файл).count == путь.всего)
        if хранение == .каждые(2) {
            #expect(путь.ветвь == 4996 && путь.прочиеВетви == 1732)
            #expect(путь.навигация == 3118 && путь.основание == 41860)
        }
        var замеры: [Duration] = []
        for _ in 0..<9 {
            let старт = часы.now
            let итог = try узел.снимок()
            замеры.append(старт.duration(to: часы.now))
            #expect(итог == стоПять)
        }
        let байты = try каталог.appendingPathComponent("сегмент.fumobs")
            .resourceValues(forKeys: [.fileSizeKey]).fileSize
        print("Третий шаг \(хранение.rawValue): \(байты ?? -1) байт, медиана \(замеры.sorted()[4])")
    }
    let носитель = try Сегмент(кореньДанных: каталог, запись: false)
    let размерСегмента = try каталог.appendingPathComponent("сегмент.fumobs")
        .resourceValues(forKeys: [.fileSizeKey]).fileSize
    #expect(носитель.рост.reduce(0) { $0 + $1.байт } == размерСегмента)
    print("Рост по записям \(хранение.rawValue) \(носитель.рост.map(\.байт))")
    let сохранённые = try носитель.записи.dropFirst().map {
        try носитель.извлечь($0.описание.идентификатор)
    }
    #expect(сохранённые.filter { String(decoding: $0, as: UTF8.self).contains("курс-м/1") }.count
            == (хранение == .снимки ? 4 : хранение == .входы ? 0 : 2))
}

@Test func форматПолитикиСнимков() throws {
    typealias Режим = ИсторияПарногоУзлаFUMA.Хранение
    for (режим, имя) in [(Режим.входы, "входы"), (.снимки, "снимки"), (.каждые(3), "каждые-3")] {
        let данные = Data("\"\(имя)\"".utf8)
        #expect(try JSONEncoder().encode(режим) == данные)
        #expect(try JSONDecoder().decode(Режим.self, from: данные) == режим)
    }
    #expect(Режим(rawValue: "каждые-0") == nil)
    #expect(Режим(rawValue: "каждые--1") == nil)
    #expect(throws: (any Error).self) { try JSONEncoder().encode(Режим.каждые(0)) }
}
