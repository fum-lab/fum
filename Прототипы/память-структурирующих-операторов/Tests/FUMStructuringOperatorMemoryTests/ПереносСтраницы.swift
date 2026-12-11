@testable import FUMStructuringOperatorMemory
import Foundation
import Testing

@Test func переводПроверкиСтраницыСовпадаетСГрафом() throws {
    let источник = try РесурсыОпределений.прочитать("выбор-восстановления-страницы")
    let определение = try ОпределениеОператора.разобрать(источник)
    let выход = try ПереводГрафаВSwift.исходник(определение)
        .replacingOccurrences(of: "import FUMStructuringOperatorMemory\n", with: "")
        .replacingOccurrences(of: "func выполнитьГраф(", with: "func выполнитьГрафПроверкиСтраницы(")
        .replacingOccurrences(of: "_ вход: String,", with: "_ вход: УзелОпределения,")
        .replacingOccurrences(of: ") throws -> String {", with: ") throws -> УзелОпределения {")
    let пакет = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
        .deletingLastPathComponent().deletingLastPathComponent()
    let файл = пакет.appending(path: "Sources/FUMStructuringOperatorMemory/ГрафПроверкиСтраницы.swift")
    #expect(try String(contentsOf: файл, encoding: .utf8) == выход)
    for (длина, фактический, ответ) in [(4096, "abc", "true"), (4095, "abc", "false"),
                                        (4096, "abd", "false"), (4095, "abd", "false")] {
        let вход = #"{"длина":\#(длина),"размерСтраницы":4096,"фактическийSHA256":"\#(фактический)","ожидаемыйSHA256":"abc"}"#
        let результат = try AutomationExecutor.выполнить(определение, вход: .текст(вход)).результат
        #expect(результат == .текст(ответ))
        let значения: УзелОпределения = .объект([
            "длина": .целое(длина), "размерСтраницы": .целое(4096),
            "фактическийSHA256": .строка(фактический), "ожидаемыйSHA256": .строка("abc"),
        ])
        #expect(try выполнитьГрафПроверкиСтраницы(значения) == .логическое(ответ == "true"))
    }
}

@Test func проверенныйПрофильПовторноЧитаетИПроверяетСтраницы() throws {
    let страница = Data(repeating: 0x37, count: 4096)
    let другойБайт = Data(repeating: 0x38, count: 4096)
    let хэш = String(sha256Digest(страница).dropFirst("sha256:".count))
    let профиль = try JSONSerialization.data(withJSONObject: [
        "схема": "fum.эталон-восстановления-страницы.2", "размерСтраницы": 4096, "рецепты": [],
        "наблюдения": [4096, 8192].map { ["адресРезультата": $0, "страницаSHA256": хэш] },
    ])
    let отпечаток = String(sha256Digest(профиль).dropFirst("sha256:".count))
    let читатель = try ВосстановлениеСтраницыFUMA.ЧитательПрофиля(профиль: профиль, отпечаток: отпечаток)
    #expect(throws: (any Error).self) {
        try ВосстановлениеСтраницыFUMA.ЧитательПрофиля(профиль: профиль, отпечаток: хэш)
    }
    for (адрес, байты) in [(4096 as UInt64, страница), (8192, другойБайт), (8192, страница)] {
        func прочитать() throws -> ВосстановлениеСтраницыFUMA.Результат {
            try читатель.прочитать(адрес: адрес, кэш: nil, прочитатьНаблюдение: {
                #expect($0 == хэш)
                return байты
            }, прочитатьГраф: { _ in throw CocoaError(.fileReadNoSuchFile) })
        }
        if байты == страница {
            let результат = try прочитать()
            #expect(результат.байты == страница)
            #expect(результат.прочитаноНаблюдений == 1)
        } else {
            #expect(throws: (any Error).self) { try прочитать() }
        }
    }
}

// Модель носителя. После сбоя видны только подтверждённые записи
// и явно подмешанные проверкой фрагменты оборванной записи.
private struct Носитель {
    var подтверждённые: [Int: Data] = [:]
    var ожидающие: [Int: Data] = [:]

    mutating func подтвердить() {
        подтверждённые.merge(ожидающие) { _, новые in новые }
        ожидающие.removeAll()
    }
}

@Test func восстановлениеВсехВерсийПослеПрерванногоПереносаСтраницы() throws {
    let проба = ПробаПереносаСтраницы()
    let до = проба.до, после = проба.после, общиеДанные = проба.общиеДанные
    let старыйКаталог = try проба.каталог(1, блокОбщейСтраницы: 4)
    let новыйКаталог = try проба.каталог(2, блокОбщейСтраницы: 5)
    let ожидаемые = проба.ожидаемые
    func восстановить(_ блоки: [Int: Data]) -> [ПробаПереносаСтраницы.АдресВерсии: Data]? {
        проба.восстановить { блоки[$0] }?.страницы
    }
    var диск = Носитель(подтверждённые: [
        0: старыйКаталог, 2: до, 3: после, 4: общиеДанные
    ])

    // RED-контроль. Если переиспользовать исходный блок до публикации,
    // даже одна оборванная запись лишает обе версии общей страницы.
    var раннееПереиспользование = диск.подтверждённые
    раннееПереиспользование[4] = Data(общиеДанные.prefix(2048))
    #expect(восстановить(раннееПереиспользование) == nil)

    диск.ожидающие[5] = общиеДанные
    var обрывКопирования = диск.подтверждённые
    обрывКопирования[5] = Data(общиеДанные.prefix(2048))
    #expect(восстановить(обрывКопирования) == ожидаемые)
    #expect(восстановить(диск.подтверждённые) == ожидаемые)

    диск.подтвердить()
    #expect(восстановить(диск.подтверждённые) == ожидаемые)

    диск.ожидающие[1] = новыйКаталог
    var обрывПубликации = диск.подтверждённые
    обрывПубликации[1] = Data(новыйКаталог.prefix(новыйКаталог.count / 2))
    #expect(восстановить(обрывПубликации) == ожидаемые)
    #expect(восстановить(диск.подтверждённые) == ожидаемые)

    диск.подтвердить()
    #expect(восстановить(диск.подтверждённые) == ожидаемые)

    // Оба слота должны указывать на новую копию до освобождения старой.
    диск.ожидающие[0] = новыйКаталог
    var обрывОбновленияРезерва = диск.подтверждённые
    обрывОбновленияРезерва[0] = Data(новыйКаталог.prefix(новыйКаталог.count / 2))
    #expect(восстановить(обрывОбновленияРезерва) == ожидаемые)
    диск.подтвердить()

    // Моделируем повторное использование SSD-блока. Восстановление видит
    // только сохранённые блоки, без физических страниц RAM и кэша.
    диск.ожидающие[4] = Data(repeating: 0x44, count: 4096)
    #expect(восстановить(диск.подтверждённые) == ожидаемые)
    диск.подтвердить()
    for слот in [0, 1] {
        var одинКаталог = диск.подтверждённые
        одинКаталог[слот] = nil
        #expect(восстановить(одинКаталог) == ожидаемые)
    }
}

private final class ПакетПроверкиПереноса: NSObject {}

@Test func файловыйПереносСтраницыМеждуПроцессами() throws {
    let инструмент = Bundle(for: ПакетПроверкиПереноса.self).bundleURL
        .deletingLastPathComponent().appendingPathComponent("FUMStructuringOperatorMemoryProbe")
    let папка = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    try FileManager.default.createDirectory(at: папка, withIntermediateDirectories: false)
    defer { try? FileManager.default.removeItem(at: папка) }

    for (точка, каталоги, байт) in [
        ("копия", [1, 0, 1], 0x33),
        ("обрыв-каталога", [1, 0, 1], 0x33),
        ("публикация", [2, 2, 1], 0x33),
        ("обрыв-резерва", [2, 2, 0], 0x33),
        ("переиспользование", [2, 2, 2], 0x44),
        ("ранняя-перезапись", [0, 0, 0], 0x44),
    ] {
        let файл = папка.appendingPathComponent(точка)
        let писатель = try ЗапускПроверки(инструмент, ["перенос-страницы", "прервать", файл.path, точка], папка: папка)
        try #require(писатель.код == 75, Comment(rawValue: точка))
        let образ = try Data(contentsOf: файл)
        try #require(образ.count == 6 * 4096)
        #expect(образ[4 * 4096 ..< 5 * 4096].allSatisfy { $0 == байт })
        for (выбор, поколение) in zip(["все", "новый", "резерв"], каталоги) {
            let читатель = try ЗапускПроверки(инструмент, ["перенос-страницы", "открыть", файл.path, выбор], папка: папка)
            #expect(читатель.код == (поколение == 0 ? 1 : 0), Comment(rawValue: "\(точка), \(выбор)"))
            let вывод = поколение == 0 ? "" : "\(поколение)\n"
            #expect(читатель.вывод == Data(вывод.utf8), Comment(rawValue: "\(точка), \(выбор)"))
        }
        #expect(try Data(contentsOf: файл) == образ)
    }
}

@Test func файловаяИсторияВосстанавливаетСтраницуИзОдногоСегмента() throws {
    let инструмент = Bundle(for: ПакетПроверкиПереноса.self).bundleURL
        .deletingLastPathComponent().appendingPathComponent("FUMStructuringOperatorMemoryProbe")
    var корень = URL(fileURLWithPath: #filePath)
    for _ in 0..<5 { корень.deleteLastPathComponent() }
    let папка = FileManager.default.temporaryDirectory.appendingPathComponent("fum-сегменты-\(UUID())")
    try FileManager.default.createDirectory(at: папка, withIntermediateDirectories: false)
    defer { try? FileManager.default.removeItem(at: папка) }
    let кэш = папка.appendingPathComponent("кэш")
    try FileManager.default.createDirectory(at: кэш, withIntermediateDirectories: false)
    let профиль = корень.appendingPathComponent("Приложения/FUMA/Симуляторы/ARM64/рецепты-страницы.json")
    let пример = try #require(JSONSerialization.jsonObject(with: Data(contentsOf: профиль)) as? [String: Any])
    let рецепты = try #require(пример["рецепты"] as? [[String: Any]])
    let имяГрафа = try #require(рецепты.first?["граф"] as? String)
    let граф = try String(contentsOf: корень.appendingPathComponent(имяГрафа), encoding: .utf8)
    let позднийГраф = Data(граф.replacingOccurrences(of: "\"сложить\"", with: "\"вычесть\"").utf8)
    try Data(граф.utf8).write(to: папка.appendingPathComponent("ранний.json"))
    try позднийГраф.write(to: папка.appendingPathComponent("поздний.json"))
    var эталонПозднего = Data()
    for сектор in 0..<8 {
        var слово = Int64(5 - 3 * (6 + сектор)).littleEndian
        withUnsafeBytes(of: &слово) { эталонПозднего.append(contentsOf: $0) }
        эталонПозднего.append(Data(repeating: UInt8(0x20 + сектор), count: 504))
    }
    let хэшПозднего = String(sha256Digest(эталонПозднего).dropFirst("sha256:".count))
    var сегменты: [[String: Any]] = []
    var пути: [URL] = []
    for (адрес, рецепт) in zip([4120, 8280, 12440], [рецепты[0], рецепты[0], рецепты[1]]) {
        var запись = рецепт
        запись["адресРезультата"] = адрес
        запись["граф"] = адрес == 12440 ? "поздний.json" : "ранний.json"
        if адрес == 12440 {
            запись["графSHA256"] = String(sha256Digest(позднийГраф).dropFirst("sha256:".count))
            запись["страницаSHA256"] = хэшПозднего
        }
        var сегмент = пример
        сегмент["рецепты"] = [запись]
        let байты = try JSONSerialization.data(withJSONObject: сегмент, options: [.sortedKeys])
        let хэш = String(sha256Digest(байты).dropFirst("sha256:".count))
        let путь = папка.appendingPathComponent(хэш + ".json")
        try байты.write(to: путь)
        пути.append(путь)
        сегменты.append(["начало": адрес, "конец": адрес, "sha256": хэш])
    }

    let каталог = папка.appendingPathComponent("каталог.json")
    func кодироватьКаталог(_ записи: [[String: Any]]) throws -> Data {
        try JSONSerialization.data(withJSONObject: [
            "схема": "fum.каталог-рецептов-страниц.1", "сегменты": записи,
        ], options: [.sortedKeys])
    }
    let данныеКаталога = try кодироватьКаталог(сегменты)
    try данныеКаталога.write(to: каталог)
    let хэшКаталога = String(sha256Digest(данныеКаталога).dropFirst("sha256:".count))
    // Три логические страницы превышают один кадр. Средний сегмент недоступен.
    let среднийПрофиль = try Data(contentsOf: пути[1])
    try FileManager.default.removeItem(at: пути[1])

    let прежний = try кодироватьКаталог(Array(сегменты.prefix(2)))
    let отпечатокПрежнего = String(sha256Digest(прежний).dropFirst("sha256:".count))
    func проверитьДополнение(_ записи: [[String: Any]], загрузить: (String) throws -> Data) throws {
        let новый = try кодироватьКаталог(записи)
        try ВосстановлениеСтраницыFUMA.проверитьДополнениеКаталога(
            прежний: прежний, отпечатокПрежнего: отпечатокПрежнего, новый: новый,
            отпечатокНового: String(sha256Digest(новый).dropFirst("sha256:".count)),
            прочитатьСегмент: загрузить)
    }
    var обращения: [String] = []
    try проверитьДополнение(сегменты) { хэш in
        обращения.append(хэш + ".json")
        return try Data(contentsOf: папка.appendingPathComponent(хэш + ".json"))
    }
    #expect(обращения == [пути[2].lastPathComponent])
    var замена = сегменты
    замена[0]["конец"] = 4121
    #expect(throws: (any Error).self) {
        try проверитьДополнение(замена) { _ in
            Issue.record("Переписанный префикс допущен к чтению сегмента")
            return Data()
        }
    }
    #expect(throws: (any Error).self) {
        try проверитьДополнение(сегменты) { _ in try Data(contentsOf: пути[0]) }
    }

    func прочитать(_ адрес: Int) throws -> ЗапускПроверки {
        try ЗапускПроверки(инструмент, ["восстановить-страницу-из-каталога", папка.path,
            каталог.path, хэшКаталога, кэш.path, String(адрес)], папка: папка)
    }
    let кандидат = папка.appendingPathComponent("кандидат.json")
    try данныеКаталога.write(to: кандидат)
    try прежний.write(to: каталог)
    func опубликовать(_ остановка: String? = nil) throws -> ЗапускПроверки {
        try ЗапускПроверки(инструмент, ["дописать-каталог-страниц", каталог.path,
            отпечатокПрежнего, кандидат.path, хэшКаталога] + [остановка].compactMap { $0 }, папка: папка)
    }
    let доЗамены = try опубликовать("--остановить-до-замены")
    try #require(доЗамены.код == 75)
    #expect(try Data(contentsOf: каталог) == прежний)
    let читательПрежнего = try ЗапускПроверки(инструмент, ["восстановить-страницу-из-каталога",
        папка.path, каталог.path, отпечатокПрежнего, кэш.path, "4120"], папка: папка)
    #expect(читательПрежнего.код == 0)
    try FileManager.default.removeItem(at: кэш.appendingPathComponent("4120.bin"))

    let послеЗамены = try опубликовать("--остановить-после-замены")
    try #require(послеЗамены.код == 75)
    #expect(try Data(contentsOf: каталог) == данныеКаталога)
    #expect(try опубликовать().код == 1)
    #expect(try Data(contentsOf: каталог) == данныеКаталога)

    let отдельныйКаталог = папка.appendingPathComponent("обычная-публикация.json")
    try прежний.write(to: отдельныйКаталог)
    let обычныйЗапуск = try ЗапускПроверки(инструмент, ["дописать-каталог-страниц",
        отдельныйКаталог.path, отпечатокПрежнего, кандидат.path, хэшКаталога], папка: папка)
    #expect(обычныйЗапуск.код == 0)
    #expect(try Data(contentsOf: отдельныйКаталог) == данныеКаталога)

    let ожидаемыеХэши = [рецепты[0]["страницаSHA256"] as? String, хэшПозднего]
    for (адрес, ожидаемый) in zip([4120, 12440], ожидаемыеХэши) {
        let ответ = try прочитать(адрес)
        try #require(ответ.код == 0)
        let отчёт = try #require(JSONSerialization.jsonObject(with: ответ.вывод) as? [String: Any])
        #expect(отчёт["вычислений"] as? Int == 8)
        #expect(отчёт["страницаSHA256"] as? String == ожидаемый)
    }
    #expect(try Data(contentsOf: кэш.appendingPathComponent("12440.bin")) == эталонПозднего)
    let индекс = папка.appendingPathComponent("индекс.json")
    let лист = try кодироватьКаталог([сегменты[2]])
    let хэшЛиста = String(sha256Digest(лист).dropFirst("sha256:".count))
    let путьЛиста = папка.appendingPathComponent(хэшЛиста + ".json")
    try лист.write(to: путьЛиста)
    let раннийЛист = try кодироватьКаталог([сегменты[0]])
    let хэшРаннегоЛиста = String(sha256Digest(раннийЛист).dropFirst("sha256:".count))
    try раннийЛист.write(to: папка.appendingPathComponent(хэшРаннегоЛиста + ".json"))
    let ссылкиИндекса: [[String: Any]] = [
        ["начало": 4120, "конец": 4120, "sha256": хэшРаннегоЛиста],
        ["начало": 8280, "конец": 8280, "sha256": String(repeating: "a", count: 64)],
        ["начало": 12440, "конец": 12440, "sha256": хэшЛиста],
    ]
    func кодироватьИндекс(_ ссылки: [[String: Any]]) throws -> Data {
        try JSONSerialization.data(withJSONObject: [
            "схема": "fum.индекс-рецептов-страниц.1", "сегменты": ссылки,
        ], options: [.sortedKeys])
    }
    let прежнийИндекс = try кодироватьИндекс(Array(ссылкиИндекса.prefix(2)))
    let кореньИндекса = try кодироватьИндекс(ссылкиИндекса)
    let хэшИндекса = String(sha256Digest(кореньИндекса).dropFirst("sha256:".count))
    try прежнийИндекс.write(to: индекс)
    try кореньИндекса.write(to: кандидат)
    let прежнийХэшИндекса = String(sha256Digest(прежнийИндекс).dropFirst("sha256:".count))
    func опубликоватьИндекс(_ остановка: String) throws -> ЗапускПроверки {
        try ЗапускПроверки(инструмент, ["дописать-каталог-страниц", индекс.path,
            прежнийХэшИндекса, кандидат.path, хэшИндекса, остановка], папка: папка)
    }
    try Data("{}".utf8).write(to: путьЛиста)
    #expect(try опубликоватьИндекс("--остановить-до-замены").код == 1)
    #expect(try Data(contentsOf: индекс) == прежнийИндекс)
    try лист.write(to: путьЛиста)
    try #require(try опубликоватьИндекс("--остановить-до-замены").код == 75)
    #expect(try Data(contentsOf: индекс) == прежнийИндекс)
    let раннийЧитатель = try ЗапускПроверки(инструмент, ["восстановить-страницу-из-каталога", папка.path,
        индекс.path, прежнийХэшИндекса, кэш.path, "4120"], папка: папка)
    #expect(раннийЧитатель.код == 0)
    try #require(try опубликоватьИндекс("--остановить-после-замены").код == 75)
    #expect(try Data(contentsOf: индекс) == кореньИндекса)
    let кэшИндекса = папка.appendingPathComponent("кэш-индекса")
    try FileManager.default.createDirectory(at: кэшИндекса, withIntermediateDirectories: false)
    func читатьИндекс(_ адрес: Int) throws -> ЗапускПроверки {
        try ЗапускПроверки(инструмент, ["восстановить-страницу-из-каталога", папка.path,
            индекс.path, хэшИндекса, кэшИндекса.path, String(адрес)], папка: папка)
    }
    let сИндексом = try читатьИндекс(12440)
    try #require(сИндексом.код == 0)
    #expect(try Data(contentsOf: кэшИндекса.appendingPathComponent("12440.bin")) == эталонПозднего)
    let проекция = папка.appendingPathComponent("индекс-apple-vm.raw")
    func вывестиПроекцию(_ хэш: String, в путь: URL) throws -> ЗапускПроверки {
        try ЗапускПроверки(инструмент, ["проекция-индекса-apple-vm", индекс.path,
            хэш, "12440", "1", путь.path], папка: папка)
    }
    try #require(try вывестиПроекцию(хэшИндекса, в: проекция).код == 0)
    let дискИндекса = try Data(contentsOf: проекция)
    #expect(дискИндекса.count == 128 * 512)
    #expect(Data(дискИндекса.dropFirst(84 * 512).prefix(8)) == Data("FUMIDX03".utf8))
    #expect(Data(дискИндекса.dropFirst(114 * 512).prefix(8)) == Data("FUMLEF02".utf8))
    #expect(дискИндекса.dropFirst(112 * 512).prefix(2 * 512).allSatisfy { $0 == 0 })
    let отказПроекции = папка.appendingPathComponent("неверный-индекс.raw")
    #expect(try вывестиПроекцию(прежнийХэшИндекса, в: отказПроекции).код == 1)
    #expect(!FileManager.default.fileExists(atPath: отказПроекции.path))

    let отказБанка = папка.appendingPathComponent("неверный-банк.raw")
    let неверныйБанк = try ЗапускПроверки(инструмент, ["проекция-индекса-apple-vm", индекс.path,
        хэшИндекса, "12440", "18", отказБанка.path], папка: папка)
    #expect(неверныйБанк.код == 1)
    #expect(!FileManager.default.fileExists(atPath: отказБанка.path))

    let полныйКорень = папка.appendingPathComponent("корень-полного-индекса.json")
    let байтыПолногоКорня = try кодироватьИндекс([ссылкиИндекса[0], ссылкиИндекса[2]])
    try байтыПолногоКорня.write(to: полныйКорень)
    let хэшПолногоКорня = String(sha256Digest(байтыПолногоКорня).dropFirst("sha256:".count))
    func вывестиПолныйИндекс(в путь: URL) throws -> ЗапускПроверки {
        try ЗапускПроверки(инструмент, ["полный-индекс-apple-vm", полныйКорень.path,
            хэшПолногоКорня, "4120", "12440", путь.path], папка: папка)
    }
    let полныйОбраз = папка.appendingPathComponent("полный-индекс.raw")
    try #require(try вывестиПолныйИндекс(в: полныйОбраз).код == 0)
    let полныйДиск = try Data(contentsOf: полныйОбраз)
    for (адрес, банк, сектор) in [("4120", "0", 112), ("12440", "1", 113)] {
        let путь = папка.appendingPathComponent("проекция-\(адрес).raw")
        let результат = try ЗапускПроверки(инструмент, ["проекция-индекса-apple-vm", полныйКорень.path,
            хэшПолногоКорня, адрес, банк, путь.path], папка: папка)
        try #require(результат.код == 0)
        let разреженный = try Data(contentsOf: путь)
        for общийСектор in [84, сектор] {
            let диапазон = (общийСектор * 512)..<((общийСектор + 1) * 512)
            #expect(разреженный[диапазон] == полныйДиск[диапазон])
        }
    }

    let нетЛиста = try читатьИндекс(8280)
    #expect(нетЛиста.код == 1)
    #expect(String(decoding: нетЛиста.вывод, as: UTF8.self).contains("недоступныйКаталог"))
    try Data("{}".utf8).write(to: путьЛиста)
    let отказПолногоИндекса = папка.appendingPathComponent("отказ-полного-индекса.raw")
    #expect(try вывестиПолныйИндекс(в: отказПолногоИндекса).код == 1)
    #expect(!FileManager.default.fileExists(atPath: отказПолногоИндекса.path))
    let подменаЛиста = try читатьИндекс(12440)
    #expect(подменаЛиста.код == 1)
    #expect(String(decoding: подменаЛиста.вывод, as: UTF8.self).contains("неверныйКаталог"))
    #expect(try Data(contentsOf: кэшИндекса.appendingPathComponent("12440.bin")) == эталонПозднего)

    let отсутствует = try прочитать(8280)
    #expect(отсутствует.код == 1)
    #expect(String(decoding: отсутствует.вывод, as: UTF8.self).contains("недоступныйСегмент(8280,"))
    try среднийПрофиль.write(to: пути[1])
    let кореньТрёх = папка.appendingPathComponent("корень-трёх.json")
    let среднийЛист = try кодироватьКаталог([сегменты[1]])
    let хэшСреднегоЛиста = String(sha256Digest(среднийЛист).dropFirst("sha256:".count))
    try среднийЛист.write(to: папка.appendingPathComponent(хэшСреднегоЛиста + ".json"))
    var ссылкиТрёх = ссылкиИндекса
    ссылкиТрёх[1]["sha256"] = хэшСреднегоЛиста
    let каталогТрёх = try кодироватьИндекс(ссылкиТрёх)
    try каталогТрёх.write(to: кореньТрёх)
    let хэшТрёх = String(sha256Digest(каталогТрёх).dropFirst("sha256:".count))
    func вывестиТриБанка(_ размещение: [String], в путь: URL) throws -> ЗапускПроверки {
        try ЗапускПроверки(инструмент, ["полный-индекс-apple-vm", кореньТрёх.path, хэшТрёх]
            + размещение + [путь.path], папка: папка)
    }
    try лист.write(to: путьЛиста)
    let триБанка = папка.appendingPathComponent("три-банка.raw")
    try #require(try вывестиТриБанка(["17:12440", "2:4120", "7:8280"], в: триБанка).код == 0)
    let дискТрёх = try Data(contentsOf: триБанка)
    for (сектор, банк) in [(112, 2), (113, 7), (114, 17)] {
        #expect(дискТрёх[сектор * 512 + 24] == UInt8(банк))
    }
    let повторБанка = папка.appendingPathComponent("повтор-банка.raw")
    #expect(try вывестиТриБанка(["17:12440", "2:4120", "2:8280"], в: повторБанка).код == 1)
    #expect(!FileManager.default.fileExists(atPath: повторБанка.path))

    let старыйКэш = кэш.appendingPathComponent("4120.bin")
    let сохранённая = try Data(contentsOf: старыйКэш)
    try Data("{}".utf8).write(to: пути[0])
    let подмена = try прочитать(4120)
    #expect(подмена.код == 1)
    #expect(String(decoding: подмена.вывод, as: UTF8.self).contains("неверныйПрофиль"))
    #expect(try Data(contentsOf: старыйКэш) == сохранённая)

    сегменты[0]["конец"] = 8280
    let пересечение = try JSONSerialization.data(withJSONObject: [
        "схема": "fum.каталог-рецептов-страниц.1", "сегменты": сегменты,
    ], options: [.sortedKeys])
    try пересечение.write(to: каталог)
    let хэшПересечения = String(sha256Digest(пересечение).dropFirst("sha256:".count))
    let отказ = try ЗапускПроверки(инструмент, ["восстановить-страницу-из-каталога", папка.path,
        каталог.path, хэшПересечения, кэш.path, "12440"], папка: папка)
    #expect(отказ.код == 1)
    #expect(String(decoding: отказ.вывод, as: UTF8.self).contains("неверныйКаталог"))
}

@Test func внешнееНаблюдениеЧитаетсяИзСегментаПослеПерезапуска() throws {
    let инструмент = Bundle(for: ПакетПроверкиПереноса.self).bundleURL
        .deletingLastPathComponent().appendingPathComponent("FUMStructuringOperatorMemoryProbe")
    let папка = FileManager.default.temporaryDirectory.appendingPathComponent("fum-наблюдение-\(UUID())")
    try FileManager.default.createDirectory(at: папка, withIntermediateDirectories: false)
    defer { try? FileManager.default.removeItem(at: папка) }
    let источник = папка.appendingPathComponent("внешний-источник")
    let байты = Data((0..<4096).map { UInt8(truncatingIfNeeded: $0) })
    try байты.write(to: источник)
    let захват = try ЗапускПроверки(URL(fileURLWithPath: "/bin/cat"), [источник.path], папка: папка)
    try #require(захват.код == 0)
    #expect(захват.вывод == байты)
    let хэш = String(sha256Digest(захват.вывод).dropFirst("sha256:".count))
    let запись = папка.appendingPathComponent(хэш + ".bin")
    try захват.вывод.write(to: запись)
    try FileManager.default.removeItem(at: источник)

    let профиль = try JSONSerialization.data(withJSONObject: [
        "схема": "fum.эталон-восстановления-страницы.2", "размерСтраницы": 4096,
        "рецепты": [], "наблюдения": [["адресРезультата": 4200, "страницаSHA256": хэш]],
    ], options: [.sortedKeys])
    let хэшПрофиля = String(sha256Digest(профиль).dropFirst("sha256:".count))
    try профиль.write(to: папка.appendingPathComponent(хэшПрофиля + ".json"))
    let байтыКаталога = try JSONSerialization.data(withJSONObject: [
        "схема": "fum.каталог-рецептов-страниц.1",
        "сегменты": [["начало": 4200, "конец": 4200, "sha256": хэшПрофиля]],
    ], options: [.sortedKeys])
    let каталог = папка.appendingPathComponent("каталог.json")
    try байтыКаталога.write(to: каталог)
    let хэшКаталога = String(sha256Digest(байтыКаталога).dropFirst("sha256:".count))

    let опубликованный = папка.appendingPathComponent("опубликованный.json")
    let исходныйКаталог = try JSONSerialization.data(withJSONObject: [
        "схема": "fum.каталог-рецептов-страниц.1", "сегменты": [],
    ], options: [.sortedKeys])
    try исходныйКаталог.write(to: опубликованный)
    let исходныйХэш = String(sha256Digest(исходныйКаталог).dropFirst("sha256:".count))
    func опубликовать() throws -> ЗапускПроверки {
        try ЗапускПроверки(инструмент, ["дописать-каталог-страниц", опубликованный.path,
            исходныйХэш, каталог.path, хэшКаталога], папка: папка)
    }
    try FileManager.default.removeItem(at: запись)
    #expect(try опубликовать().код == 1)
    #expect(try Data(contentsOf: опубликованный) == исходныйКаталог)
    try захват.вывод.write(to: запись)
    try #require(try опубликовать().код == 0)
    #expect(try Data(contentsOf: опубликованный) == байтыКаталога)

    func прочитать(в кэш: URL) throws -> ЗапускПроверки {
        try FileManager.default.createDirectory(at: кэш, withIntermediateDirectories: false)
        return try ЗапускПроверки(инструмент, ["восстановить-страницу-из-каталога", папка.path,
            опубликованный.path, хэшКаталога, кэш.path, "4200"], папка: папка)
    }
    let кэш = папка.appendingPathComponent("кэш")
    let результат = try прочитать(в: кэш)
    try #require(результат.код == 0)
    let отчёт = try #require(JSONSerialization.jsonObject(with: результат.вывод) as? [String: Any])
    #expect(отчёт["вычислений"] as? Int == 0)
    #expect(отчёт["прочитаноНаблюдений"] as? Int == 1)
    #expect(try Data(contentsOf: кэш.appendingPathComponent("4200.bin")) == байты)

    let новыйКэш = папка.appendingPathComponent("новый-кэш")
    try Data(repeating: 0, count: 4096).write(to: запись)
    let подмена = try прочитать(в: новыйКэш)
    #expect(подмена.код == 1)
    #expect(!FileManager.default.fileExists(atPath: новыйКэш.appendingPathComponent("4200.bin").path))
    try FileManager.default.removeItem(at: запись)
    let кэшОтказа = папка.appendingPathComponent("кэш-отказа")
    let отсутствует = try прочитать(в: кэшОтказа)
    #expect(отсутствует.код == 1)
    #expect(!FileManager.default.fileExists(atPath: кэшОтказа.appendingPathComponent("4200.bin").path))
}

@Test func представлениеЧитаетсяИзРазныхСегментовИстории() throws {
    let инструмент = Bundle(for: ПакетПроверкиПереноса.self).bundleURL
        .deletingLastPathComponent().appendingPathComponent("FUMStructuringOperatorMemoryProbe")
    let папка = FileManager.default.temporaryDirectory.appendingPathComponent("fum-представление-\(UUID())")
    try FileManager.default.createDirectory(at: папка, withIntermediateDirectories: false)
    defer { try? FileManager.default.removeItem(at: папка) }

    func хэш(_ байты: Data) -> String { String(sha256Digest(байты).dropFirst("sha256:".count)) }
    func сегмент(_ адрес: Int, _ поле: String, _ запись: [String: Any]) throws -> [String: Any] {
        let профиль = try JSONSerialization.data(withJSONObject: [
            "схема": "fum.эталон-восстановления-страницы.2", "размерСтраницы": 4096,
            "рецепты": [], поле: [запись],
        ], options: [.sortedKeys])
        try профиль.write(to: папка.appendingPathComponent(хэш(профиль) + ".json"))
        return ["начало": адрес, "конец": адрес, "sha256": хэш(профиль)]
    }
    let ранняя = Data((0..<4096).map { UInt8(truncatingIfNeeded: $0 / 16) })
    let поздняя = Data((0..<4096).map { UInt8(truncatingIfNeeded: 255 - $0 / 16) })
    let источники = try [(4120, ранняя), (8280, поздняя)].map { адрес, страница in
        let sha = хэш(страница)
        try страница.write(to: папка.appendingPathComponent(sha + ".bin"))
        return try сегмент(адрес, "наблюдения", ["адресРезультата": адрес, "страницаSHA256": sha])
    }
    let эталон = Data(поздняя[512..<2560]) + Data(ранняя[1024..<3072])
    let диапазоны = [
        ["адрес": 8280, "смещение": 512, "длина": 2048],
        ["адрес": 4120, "смещение": 1024, "длина": 2048],
    ]
    func кодироватьКаталог(_ сегменты: [[String: Any]]) throws -> Data {
        try JSONSerialization.data(withJSONObject: [
            "схема": "fum.каталог-рецептов-страниц.1", "сегменты": сегменты,
        ], options: [.sortedKeys])
    }
    func каталогСПредставлением(_ диапазоны: [[String: Int]]) throws -> Data {
        let вид = try сегмент(12440, "представления", [
            "адресРезультата": 12440, "страницаSHA256": хэш(эталон), "диапазоны": диапазоны,
        ])
        return try кодироватьКаталог(источники + [вид])
    }
    let каталог = папка.appendingPathComponent("каталог.json")
    let кандидат = папка.appendingPathComponent("кандидат.json")
    let прежний = try кодироватьКаталог(источники)
    try прежний.write(to: каталог)
    func опубликовать(_ диапазоны: [[String: Int]]) throws -> ЗапускПроверки {
        let данные = try каталогСПредставлением(диапазоны)
        try данные.write(to: кандидат)
        return try ЗапускПроверки(инструмент, ["дописать-каталог-страниц", каталог.path,
            хэш(прежний), кандидат.path, хэш(данные)], папка: папка)
    }
    var неизвестныйИсточник = диапазоны
    неизвестныйИсточник[0]["адрес"] = 4104
    try #require(try опубликовать(неизвестныйИсточник).код == 1)
    #expect(try Data(contentsOf: каталог) == прежний)
    let поздняяЗапись = папка.appendingPathComponent(хэш(поздняя) + ".bin")
    try FileManager.default.removeItem(at: поздняяЗапись)
    try #require(try опубликовать(диапазоны).код == 1)
    #expect(try Data(contentsOf: каталог) == прежний)
    try поздняя.write(to: поздняяЗапись)
    try #require(try опубликовать(диапазоны).код == 0)
    #expect(try Data(contentsOf: каталог) == каталогСПредставлением(диапазоны))

    func прочитать(_ диапазоны: [[String: Int]], кэш: URL) throws -> ЗапускПроверки {
        let данные = try каталогСПредставлением(диапазоны)
        try данные.write(to: каталог)
        try FileManager.default.createDirectory(at: кэш, withIntermediateDirectories: false)
        return try ЗапускПроверки(инструмент, ["восстановить-страницу-из-каталога", папка.path,
            каталог.path, хэш(данные), кэш.path, "12440"], папка: папка)
    }
    let кэш = папка.appendingPathComponent("кэш")
    let результат = try прочитать(диапазоны, кэш: кэш)
    try #require(результат.код == 0)
    #expect(try Data(contentsOf: кэш.appendingPathComponent("12440.bin")) == эталон)
    let отчёт = try #require(JSONSerialization.jsonObject(with: результат.вывод) as? [String: Any])
    #expect(отчёт["вычислений"] as? Int == 0)
    #expect(отчёт["прочитаноНаблюдений"] as? Int == 2)

    let вложенныйЭталон = Data(поздняя[1024..<2560]) + Data(ранняя[1024..<3584])
    let внешнийВид = try сегмент(16600, "представления", [
        "адресРезультата": 16600, "страницаSHA256": хэш(вложенныйЭталон), "диапазоны": [
            ["адрес": 12440, "смещение": 512, "длина": 1536],
            ["адрес": 4120, "смещение": 1024, "длина": 2560],
        ],
    ])
    let внутреннийВид = try сегмент(12440, "представления", [
        "адресРезультата": 12440, "страницаSHA256": хэш(эталон), "диапазоны": диапазоны,
    ])
    let вложенныйКаталог = try кодироватьКаталог(источники + [внутреннийВид, внешнийВид])
    let прежнийВложенныйКаталог = try кодироватьКаталог(источники + [внутреннийВид])
    try вложенныйКаталог.write(to: кандидат)
    func опубликоватьВложенный() throws -> ЗапускПроверки {
        try ЗапускПроверки(инструмент, ["дописать-каталог-страниц", каталог.path,
            хэш(прежнийВложенныйКаталог), кандидат.path, хэш(вложенныйКаталог)], папка: папка)
    }
    try FileManager.default.removeItem(at: поздняяЗапись)
    try #require(try опубликоватьВложенный().код == 1)
    #expect(try Data(contentsOf: каталог) == прежнийВложенныйКаталог)
    try поздняя.write(to: поздняяЗапись)
    try #require(try опубликоватьВложенный().код == 0)
    #expect(try Data(contentsOf: каталог) == вложенныйКаталог)
    let холодныйКэш = папка.appendingPathComponent("холодный-кэш")
    try FileManager.default.createDirectory(at: холодныйКэш, withIntermediateDirectories: false)
    let вложенныйРезультат = try ЗапускПроверки(инструмент, ["восстановить-страницу-из-каталога",
        папка.path, каталог.path, хэш(вложенныйКаталог), холодныйКэш.path, "16600"], папка: папка)
    try #require(вложенныйРезультат.код == 0)
    #expect(try Data(contentsOf: холодныйКэш.appendingPathComponent("16600.bin")) == вложенныйЭталон)

    let листья = try (источники + [внутреннийВид, внешнийВид]).map { запись in
        let лист = try кодироватьКаталог([запись])
        let sha = хэш(лист)
        try лист.write(to: папка.appendingPathComponent(sha + ".json"))
        var ссылка = запись
        ссылка["sha256"] = sha
        return ссылка
    }
    let кореньОбраза = try JSONSerialization.data(withJSONObject: [
        "схема": "fum.индекс-рецептов-страниц.1", "сегменты": листья,
    ], options: [.sortedKeys])
    let секторы = try ВосстановлениеСтраницыFUMA.полныйИндексAppleVM(
        каталог: кореньОбраза, отпечаток: хэш(кореньОбраза),
        размещение: [4120: 2, 8280: 3, 12440: 4, 16600: 5],
        прочитатьНаблюдение: { try Data(contentsOf: папка.appendingPathComponent($0 + ".bin")) },
        загрузить: { try Data(contentsOf: папка.appendingPathComponent($0 + ".json")) })
    let внешнийЗаголовок = try #require(секторы[163])
    #expect(внешнийЗаголовок.prefix(8) == Data("FUMVIE02".utf8))
    #expect(внешнийЗаголовок[32..<40].elementsEqual([152, 48, 0, 0, 0, 0, 0, 0]))
    #expect(внешнийЗаголовок[48..<56].elementsEqual([4, 0, 0, 0, 0, 0, 0, 0]))
    #expect(секторы[154]?.prefix(8) == Data("FUMVIE02".utf8))

    var обратный = диапазоны
    обратный[0]["адрес"] = 12440
    let отказ = папка.appendingPathComponent("отказ")
    #expect(try прочитать(обратный, кэш: отказ).код == 1)
    #expect(!FileManager.default.fileExists(atPath: отказ.appendingPathComponent("12440.bin").path))
    var выход = диапазоны
    выход[0]["смещение"] = 4095
    #expect(try прочитать(выход, кэш: папка.appendingPathComponent("выход")).код == 1)
    try FileManager.default.removeItem(at: папка.appendingPathComponent(хэш(поздняя) + ".bin"))
    #expect(try прочитать(диапазоны, кэш: папка.appendingPathComponent("нет-источника")).код == 1)
}
