import Foundation
import Testing
@testable import FUMConstructor

@Test func передачаСрезаСнимка() throws {
    let снимок = Data("abc".utf8)
    let адрес = "ungWv48Bz+pBQUDeXa4iI7ADYaOWF3qctBD/YfIAFa0="
    let читать = try Конструктор.читательСреза(снимок, адрес)
    #expect(try читать(1..<3, Data("bc".utf8)) == Data("bc".utf8))
    #expect(throws: Отказ.self) { try читать(1..<3, Data("bd".utf8)) }
    #expect(throws: Отказ.self) { try читать(1..<4, Data("bcd".utf8)) }
    #expect(throws: Отказ.self) { try читать(1..<3, Data("bcd".utf8)) }
    #expect(throws: Отказ.self) { _ = try Конструктор.читательСреза(Data("abd".utf8), адрес) }
}

@Test func байтыАргументовФиксации() throws {
    let сравнение = URL(fileURLWithPath: "/bin/test")
    #expect(try запускБезНормализации(сравнение, ["й ё", "!=", "и\u{306} е\u{308}"]))
    #expect(try !запускБезНормализации(сравнение, ["й ё", "!=", "й ё"]))
    #expect(throws: Отказ.self) { try запускБезНормализации(сравнение, ["а\0б"]) }
}

@Test func контрактСнимка() throws {
    let источник = try Data(contentsOf: URL(fileURLWithPath: "fuma/packages/внимание/допуск-связи.fuma"))
    let план = try планЗапроса(источник, .контракт)
    #expect(try планЗапроса(Data(repeating: 32, count: 262144) + источник, .контракт) == план)
    #expect(throws: Отказ.self) { try планЗапроса(источник + источник, .контракт) }
    #expect(throws: Отказ.self) { try планЗапроса(Data(), .контракт) }
    let объект = try #require(JSONSerialization.jsonObject(with: план) as? [String: Any])
    #expect(объект["preserveInputs"] as? Bool == true)
    let шаги = try #require(объект["steps"] as? [[[Any]]])
    #expect(шаги.count == 2)
    #expect(шаги.first?.first?.first as? String == "контракт")
    #expect(шаги.last?.first?.first as? String == "проверить")
    let тип = try #require(шаги.last?.first?.last as? [String: Any])
    #expect(тип["result"] as? String == "целое")
}

@Test func статическийПуть() throws {
    let проверка = Process()
    проверка.executableURL = URL(fileURLWithPath: "/usr/bin/jq")
    проверка.arguments = ["-en", "-L", "fuma", #"""
        include "вызовы";
         def kind: infer_kind({};true);
         ["массив",1,["массив",["ложь"],"текст"]] as $x |
         (["путь",$x,0]|kind=="целое") and
         (["путь",$x,1,1]|kind=="строка") and
         (["путь",$x,1,0]|kind=="логическое") and
         (["путь",$x,1]|kind==["массив",["логическое","строка"]]) and
         all((["путь",$x],["путь",$x,-1],["путь",$x,2],["путь",$x,0,0],
         ["путь",$x,1,2],["путь",$x,0.5],["путь",$x,"1"],["путь",$x,["сложить",0,2]],
         ["путь",$x,1,0,0],["путь",["массив"],0]); try (kind|false) catch true)
        """#]
    проверка.standardOutput = FileHandle.nullDevice
    try проверка.run()
    проверка.waitUntilExit()
    #expect(проверка.terminationStatus == 0)
}

@Test func однократноеДействие() throws {
    let журнал = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    defer { try? FileManager.default.removeItem(at: журнал) }
    let вход = [Data([1]), Data([2])]
    var число = 0
    try однократно(журнал, вход) { число += 1 }
    try однократно(журнал, вход) { число += 1 }
    #expect(throws: Error.self) { try однократно(журнал, вход.reversed()) { число += 1 } }
    let данные = try Data(contentsOf: журнал)
    try данные.prefix(through: #require(данные.firstIndex(of: 10))).write(to: журнал)
    #expect(throws: Error.self) { try однократно(журнал, вход) { число += 1 } }
    #expect(число == 1)
}

@Test func записьКопии() throws {
    let fm = FileManager.default
    let корень = fm.temporaryDirectory.appendingPathComponent(UUID().uuidString).resolvingSymlinksInPath()
    defer { try? fm.removeItem(at: корень) }
    let путь = "fuma/packages/пример/граф.fuma"
    let файл = корень.appendingPathComponent(путь)
    try fm.createDirectory(at: файл.deletingLastPathComponent(), withIntermediateDirectories: true)
    let снимок = Data("исходный".utf8)
    let итог = Data("новый".utf8)
    try снимок.write(to: файл)
    #expect(throws: Error.self) { try записать(корень, путь, итог, снимок) }
    #expect(throws: Error.self) { try записать(корень, путь, снимок, снимок) }
    let ссылка = файл.deletingLastPathComponent().appendingPathComponent("ссылка.fuma")
    try fm.createSymbolicLink(at: ссылка, withDestinationURL: файл)
    #expect(throws: Error.self) { try записать(корень, "fuma/packages/пример/ссылка.fuma", снимок, итог) }
    #expect(throws: Error.self) { try записать(корень, "fuma/packages/пример/../пример/граф.fuma", снимок, итог) }
    #expect(try Data(contentsOf: файл) == снимок)
    try записать(корень, путь, снимок, итог)
    #expect(try Data(contentsOf: файл) == итог)
}

@Test func значенияВнеРезультата() throws {
    let источник = try Data(contentsOf: URL(fileURLWithPath: "fuma/packages/внимание/сверить-повтор.fuma"))
    let план = try планЗапроса(источник, .внеРезультата)
    let объект = try #require(JSONSerialization.jsonObject(with: план) as? [String: Any])
    #expect(объект["preserveInputs"] as? Bool == true)
    let шаги = try #require(объект["steps"] as? [[[Any]]])
    #expect(шаги.count == 2)
    #expect(шаги.first?.first as? [String] == ["вне-результата"])
    #expect(шаги.last?.first?.first as? String == "проверить")
    #expect(шаги.last?.first?.last as? [String] == ["размер"])
}

@Test func однаСборкаПослеПринятия() throws {
    var число = 0
    func собрать() throws { число += 1 }
    try Конструктор.послеПриёмки({ _ in }, собрать: собрать)
    #expect(число == 0)
    try Конструктор.послеПриёмки({ принять in
        принять("fuma/packages/внимание/диапазон.fuma")
        принять("fuma/packages/внимание/диапазон.fuma")
        #expect(число == 0)
    }, собрать: собрать)
    #expect(число == 1)
    do {
        try Конструктор.послеПриёмки({ принять in
            принять("fuma/packages/внимание/диапазон.fuma")
            throw Отказ("Сбой последней проверки")
        }, собрать: собрать)
        Issue.record("Потерян отказ")
    } catch is Отказ {}
    #expect(число == 1)
}

@Test func типизацияБезСборкиПриложений() throws {
    let правило = "fuma/packages/типизация/допуск-длины.fuma"
    let лист = "fuma/packages/типизация-листа/пример.fuma"
    for (пути, ожидание) in [([правило], 0), ([правило, правило], 0),
                             ([лист], 1), ([лист, правило], 1), ([правило, лист], 1)] {
        var сборки = 0
        try Конструктор.послеПриёмки({ принять in
            for путь in пути { принять(путь) }
        }, собрать: { сборки += 1 })
        #expect(сборки == ожидание)
    }
}

@Test func блокировкаФайлаДоПереноса() throws {
    let фс = FileManager.default
    let папка = фс.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    try фс.createDirectory(at: папка, withIntermediateDirectories: false)
    defer { try? фс.removeItem(at: папка) }
    let файл = папка.appendingPathComponent("пример.fuma")
    try Data([1]).write(to: файл)
    try проверитьЗаменуФайла(файл)
    try фс.setAttributes([.immutable: true], ofItemAtPath: файл.path)
    defer { try? фс.setAttributes([.immutable: false], ofItemAtPath: файл.path) }
    #expect(throws: Отказ.self) { try проверитьЗаменуФайла(файл) }
    #expect(try Data(contentsOf: файл) == Data([1]))
}

@Test func снимкиПрерванногоПереноса() throws {
    let фс = FileManager.default
    let папка = фс.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    try фс.createDirectory(at: папка, withIntermediateDirectories: false)
    defer { try? фс.removeItem(at: папка) }
    let план = папка.appendingPathComponent("пример.json")
    let выпуск = папка.appendingPathComponent("пример.fuma")
    let а = Data([1]), б = Data([2]), в = Data([3])
    let пара = (план, выпуск, а, Optional(б), в)
    try а.write(to: план)
    #expect(try Конструктор.состояниеПары((план, выпуск, а, nil, а)) == 0)
    try б.write(to: выпуск)
    #expect(try Конструктор.состояниеПары(пара) == 0)
    try в.write(to: выпуск)
    #expect(try Конструктор.состояниеПары(пара) == 1)
    #expect(try Конструктор.состояниеПары((план, выпуск, а, б, а)) == -1)
    try фс.removeItem(at: план)
    #expect(try Конструктор.состояниеПары(пара) == 2)
    try б.write(to: выпуск)
    #expect(try Конструктор.состояниеПары(пара) == -1)
    try фс.createSymbolicLink(at: план, withDestinationURL: выпуск)
    #expect(throws: Отказ.self) { try Конструктор.состояниеПары(пара) }
}

@Test func чтениеСоседнегоСнимка() throws {
    let корень = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
        .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
    let путь = "fuma/packages/типизация/допуск-пути-вызова.fuma"
    let выпуск = Data(#"{"определения":[{"идентификатор":"пути-проверки-вызовов","версия":1,"граф":{}},{"идентификатор":"локальное-имя-пробы","версия":1,"граф":{}}]}"#.utf8)
    let ответ = try Конструктор.сверитьСнимки(корень, путь, выпуск)
    #expect(ответ == [["пути-проверки-вызовов", "отличается"], ["локальное-имя-пробы", "нет источника"]])
    let пустой = Data(#"{"определения":[]}"#.utf8)
    #expect(try Конструктор.сверитьСнимки(корень, путь, пустой).isEmpty)
}

@Test func обязательныеСнимки() throws {
    let корень = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
        .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
    let путь = "fuma/packages/типизация/допуск-пути-вызова.fuma"
    let пустой = Data(#"{"определения":[]}"#.utf8)
    #expect(throws: Отказ.self) { try Конструктор.показатьСверку(корень, путь, пустой) }
    try Конструктор.показатьСверку(корень, "fuma/packages/типизация/локальное.fuma", пустой)
}

@Test func подстановкаИсточникаВПотребители() throws {
    let корень = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
        .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
    let пакет = "fuma/packages/типизация/"
    let источник = пакет + "пути-проверки-вызовов.fuma"
    let пути = try Конструктор.зависимости(корень, источник, [])
    #expect(пути.count == 4)
    let путь = try #require(пути.first)
    let снимок = Data(#"{"определения":[{"идентификатор":"пути-проверки-вызовов","версия":1,"граф":{}}]}"#.utf8)
    let кандидат = Data(#"{"идентификатор":"пути-проверки-вызовов","версия":1,"шаги":[{"аргументы":{"граф":{}}}]}"#.utf8)
    let строки = try Конструктор.сверитьСнимки(корень, путь, снимок, кандидаты: [источник: кандидат])
    #expect(строки == [["пути-проверки-вызовов", "совпадает"]])
    #expect(throws: Отказ.self) { try Конструктор.показатьСверку(корень, источник, кандидат) }
}

@Test func возвратЗаписанногоПрефикса() throws {
    let корень = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    let каталог = "fuma/packages/проба/"
    try FileManager.default.createDirectory(at: корень.appendingPathComponent(каталог), withIntermediateDirectories: true)
    defer { try? FileManager.default.removeItem(at: корень) }
    let а = каталог + "а.fuma", б = каталог + "б.fuma"
    let до = Data("до".utf8), после = Data("после".utf8), чужое = Data("другая версия".utf8)
    try до.write(to: корень.appendingPathComponent(а))
    try чужое.write(to: корень.appendingPathComponent(б))
    #expect(throws: Отказ.self) { try Конструктор.записатьПакет(корень, [(а, до, после), (б, до, после)]) }
    #expect(try Data(contentsOf: корень.appendingPathComponent(а)) == до)
    #expect(try Data(contentsOf: корень.appendingPathComponent(б)) == чужое)
    try Конструктор.записатьПакет(корень, [(а, до, после), (б, чужое, после)])
    #expect(try Data(contentsOf: корень.appendingPathComponent(а)) == после)
    #expect(try Data(contentsOf: корень.appendingPathComponent(б)) == после)
}

@Test func снимокВыпущеннойПары() throws {
    let файл = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    defer { try? FileManager.default.removeItem(at: файл) }
    try Data(" { }".utf8).write(to: файл, options: .withoutOverwriting)
    let пара = try Конструктор.снимокПары(файл.path, файл.path) { _, _ in
        try Data("[]".utf8).write(to: файл, options: .atomic)
    }
    #expect(пара == Data("[ { },[]]".utf8))
    #expect(throws: Отказ.self) {
        try Конструктор.снимокПары(файл.path, файл.path) { _, _ in throw Отказ("Отказ выпуска") }
    }
}

@Test func таблицаВыпускаСвязанаСИсходниками() throws {
    let позднийОтказ = Data(#"{"шаги":[{"аргументы":{"граф":{}}}],"определения":[{"идентификатор":"А","версия":1,"граф":{}},{"идентификатор":"../Б","версия":1,"граф":{}}]}"#.utf8)
    var чтений = 0
    #expect(throws: Отказ.self) {
        try Конструктор.таблицаВыпуска(позднийОтказ, план: Data(#"{"contract":{}}"#.utf8), читать: { _ in
            чтений += 1
            throw Отказ("Раннее чтение")
        }) { _, _ in Issue.record("Передана неполная таблица") }
    }
    #expect(чтений == 0)
    let дваТела = Data(String(decoding: позднийОтказ, as: UTF8.self).replacingOccurrences(of: "../Б", with: "Б").utf8)
    let первый = Data(#"{"contract":{}}"#.utf8)
    #expect(throws: Отказ.self) {
        try Конструктор.таблицаВыпуска(дваТела, план: первый, читать: { имена in
            #expect(имена == ["А", "Б"])
            return [(первый, первый)]
        }) { _, _ in Issue.record("Передан только первый выпуск") }
    }
    func выпуск(_ имя: String) -> Data {
        Data(#"{"шаги":[{"аргументы":{"граф":{}}}],"определения":[{"идентификатор":"\#(имя)","версия":1,"граф":{"х":2}}]}"#.utf8)
    }
    let план = Data(#"{"contract":{}}"#.utf8)
    let тип = Data(#"{"contract":{  "х": 3  }}"#.utf8)
    let эталон = #"[["",0,{},{}],["Ф",1,{"х":2},{"х":3}]]"#
    var проверено = false
    let итог = try Конструктор.таблицаВыпуска(выпуск("Ф"), план: план, читать: {
        #expect($0 == ["Ф"])
        return [(тип, Data(#"{"contract":{  }}"#.utf8))]
    }) { запрос, источники in
        #expect(источники == #"[[{"версия":1,"граф":{"х":2},"идентификатор":"Ф"}],[[{"contract":{"х":3}},{"contract":{}},["Ф",1,{"х":2},{"х":3}]]]]"#)
        #expect(запрос.hasSuffix(#",{},[["Ф",{"х":3}]],"# + эталон + "]"))
        проверено = true
    }
    #expect(проверено)
    #expect(итог == Data(эталон.utf8))
    #expect(throws: Отказ.self) {
        try Конструктор.таблицаВыпуска(выпуск("Ф"), план: план, читать: { _ in [(тип, план)] }) { _, _ in throw Отказ("Отказ") }
    }
    #expect(throws: Отказ.self) {
        try Конструктор.таблицаВыпуска(выпуск("Ф"), план: план, читать: { _ in [] }) { _, _ in Issue.record("Пропущен выпуск") }
    }
    #expect(throws: Отказ.self) {
        try Конструктор.таблицаВыпуска(выпуск("Ф"), план: план, читать: { _ in [(Data("{}".utf8), план)] }) { _, _ in Issue.record("Нет контракта") }
    }
    #expect(throws: Отказ.self) {
        try Конструктор.таблицаВыпуска(выпуск("../Ф"), план: план, читать: { _ in
            Issue.record("Недопустимый путь передан читателю")
            return [(тип, план)]
        }) { _, _ in Issue.record("Нет источника") }
    }
}

@Test func параДиагностикПроверяетсяДоПередачи() throws {
    var снимки: [Data] = []
    let ответ = try Конструктор.диагностическаяПара(#"["{}","{ }"]"#) { _, данные in
        снимки.append(данные)
    }
    #expect(снимки == [Data("{}".utf8), Data("{ }".utf8)])
    #expect(ответ == Data("[{},{ }]".utf8))
    for вход in [#"["{}"]"#, #"["{}",""]"#, #"["{}","{}","{}"]"#] {
        #expect(throws: Отказ.self) {
            try Конструктор.диагностическаяПара(вход) { _, _ in Issue.record("Лишний выпуск") }
        }
    }
    #expect(throws: Отказ.self) {
        try Конструктор.диагностическаяПара(#"["{}","{ }"]"#) { _, данные in
            if данные == Data("{ }".utf8) { throw Отказ("Ошибка второго выпуска") }
        }
    }
}

@Test func профильВыпускаСохраняетПорядокИЦелые() throws {
    let данные = try Конструктор.данныеПрофиля([("я", 9_007_199_254_740_993), ("а", 0)], всего: 9_007_199_254_740_994)
    #expect(данные == Data(#"[9007199254740994,[["я",9007199254740993],["а",0]]]"#.utf8))
}

@Test func имяПланаВПакетеСовпадаетСОдиночным() {
    let каталог = "/tmp/е\u{308} с пробелом"
    let путь = каталог + "/све\u{308}ртка.fuma"
    let вход = Конструктор.входПакета([путь, "/tmp/два слова.fuma"], "suite")
    #expect(вход == Data("свёртка\0два слова\0suite".utf8))
}

@Test func страницыСледовГостя() throws {
    let диск = Data(repeating: 1, count: 4096) + Data(repeating: 2, count: 4096)
    #expect(try ПакетСледов.страница(диск, номер: 1, всего: 2) == Data(repeating: 2, count: 4096))
    #expect(throws: Отказ.self) { try ПакетСледов.страница(диск, номер: 2, всего: 2) }
    #expect(throws: Отказ.self) { try ПакетСледов.страница(диск, номер: 0, всего: 1) }
    #expect(throws: Отказ.self) { try ПакетСледов.страница(диск.dropLast(), номер: 0, всего: 2) }
}
