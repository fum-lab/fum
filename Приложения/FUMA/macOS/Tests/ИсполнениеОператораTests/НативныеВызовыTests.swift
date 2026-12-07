import Foundation
import Testing
import AppKit
import os
import CryptoKit
@testable import ИсполнениеОператора

@Test func эффектыКаталогаПриИзмененииПривязки() {
    typealias Эффект = КаталогAPI.Эффект
    let имя = "Swift.Int.+(Int,Int)"
    let выражение = "{ $0 + $1 } as @Sendable (Int, Int) -> Int"
    #expect(Эффект.определить(имя, "Int", выражение, изменяет: false) == .арифметика)
    #expect(Эффект.определить("другая", "Int", выражение, изменяет: false) == .неизвестен)
    #expect(Эффект.определить(имя, "UInt", выражение, изменяет: false) == .неизвестен)
    #expect(Эффект.определить(имя, "Int", "другое", изменяет: false) == .неизвестен)
    #expect(Эффект.определить(имя, "Int", выражение, изменяет: true) == .изменение)
    var число = 0
    КаталогAPI.правилаДеления10001 { имя, тип, код, диапазон in
        число += 1
        #expect(Эффект.определить(имя, тип, код, изменяет: false) == .деление(возможенВыходЗаДиапазон: диапазон))
        #expect(Эффект.определить(имя, тип, код + " ", изменяет: false) == .неизвестен)
        #expect(Эффект.определить(имя, "Int", код, изменяет: false) == .неизвестен)
        #expect(Эффект.определить(имя, тип, код, изменяет: true) == .изменение)
    }
    #expect(число == 24)

    let пара = "(high: Int8, low: UInt8)"
    let поле = "FUMA.Tuple.low(\(пара))"
    let подмена = "{ $0.0 } as @MainActor @Sendable (\(пара)) -> UInt8"
    #expect(Эффект.определить(поле, "UInt8", подмена, изменяет: false) == .неизвестен)
    let чужойТип = "{ $0 < $1 } as @Sendable (Ключ, Ключ) -> Bool"
    #expect(Эффект.определить("Swift.Ключ.<(Ключ,Ключ)", "Bool", чужойТип, изменяет: false) == .неизвестен)
}

@Test @MainActor func разборЦелогоСОснованием() async throws {
    guard #available(macOS 15, *) else { return }
    let каталог = КаталогAPI.общий
    var память = ПамятьAPI()
    for основа in ["Int", "UInt"] {
        for ширина in ["", "8", "16", "32", "64", "128"] {
            let тип = основа + ширина
            let имя = "Swift.\(тип).init(String,radix:Int)"
            func разобрать(_ текст: String, _ основание: Int) async throws -> String {
                try await каталог.вызвать(имя, аргументы: ["1": "\"\(текст)\"", "2": String(основание)], память: &память)
            }
            #expect(try await разобрать("7F", 16) == "127")
            #expect(try await разобрать("2", 2) == "null")
            for основание in [Int.min, 1, 37, Int.max] {
                do {
                    _ = try await разобрать("", основание)
                    Issue.record("Принято недопустимое основание")
                } catch let сбой as ПамятьAPI.Сбой {
                    #expect(сбой.домен == NSPOSIXErrorDomain)
                    #expect(сбой.код == Int(EINVAL))
                }
            }
            let описание = try await каталог.вызвать("каталог-функций",
                аргументы: ["префикс": имя, "эффекты": "да", "отказы": "да"], память: &память)
            struct Страница: Decodable {
                struct Запись: Decodable {
                    let операция, возвращает: String
                    let эффекты, отказы: [String: String]
                }
                let функции: [Запись]
            }
            let страница = try JSONDecoder().decode(Страница.self, from: Data(описание.utf8))
            #expect(страница.функции.count == 1)
            let запись = try #require(страница.функции.first)
            #expect(запись.операция == имя)
            #expect(запись.возвращает == тип + "?")
            #expect(запись.эффекты["чистота"] == "чистая")
            #expect(запись.отказы == ["состояние": "проверка-основания", "EINVAL": "основание-вне-2…36"])
            let безПроверки = "{ \(тип)($0, radix: $1) } as @Sendable (String, Int) throws -> \(тип)?"
            #expect(КаталогAPI.Эффект.определить(имя, тип + "?", безПроверки, изменяет: false) == .неизвестен)
            let создать = "FUMA.Function.parse<\(тип)>(radix:Int)"
            let применить = "Swift.Optional.flatMap(String?,String->\(тип)?)"
            _ = try await каталог.вызвать(создать, аргументы: ["1": "16", "сохранить": "parse\(тип)"], память: &память)
            for текст in ["7f", "-80", "ff", "0x10", ""] {
                let ответ = try await каталог.вызвать(применить,
                    аргументы: ["1": "\"\(текст)\"", "2": "@parse\(тип)"], память: &память)
                #expect(try await разобрать(текст, 16) == ответ)
            }
            let собрать = "Swift.Sequence.compactMap([String],String->\(тип)?)"
            let массив = try await каталог.вызвать(собрать, аргументы: [
                "1": #"["7f","xyz","0","7F"]"#, "2": "@parse\(тип)"
            ], память: &память)
            #expect(массив == "[127,0,127]")
            var операции = [имя, создать, применить, собрать]
            for ключ in ["Int", "String"] {
                let операция = "Swift.Dictionary.compactMapValues([\(ключ):String],String->\(тип)?)"
                операции.append(операция)
                let a = ключ == "Int" ? "-7" : "ёж"
                let b = ключ == "Int" ? "12" : "нуль"
                func значения(_ вход: String) async throws -> [String: Int] {
                    let ответ = try await каталог.вызвать(операция,
                        аргументы: ["1": вход, "2": "@parse\(тип)"], память: &память)
                    return try JSONDecoder().decode([String: Int].self, from: Data(ответ.utf8))
                }
                let первый = "\"\(a)\":\"7f\""
                let второй = "\"\(b)\":\"0\""
                for пары in [[первый, второй], [второй, первый]] {
                    let вход = "{" + пары.joined(separator: ",") + ",\"9\":\"!\"}"
                    #expect(try await значения(вход) == [a: 127, b: 0])
                }
                #expect(try await значения("{}").isEmpty)
                #expect(try await значения(#"{"1":"!", "2":""}"#).isEmpty)
            }
            let перевод = try каталог.перевести(операции)
            if ширина == "128" {
                let условие = "if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *)"
                #expect(перевод.components(separatedBy: условие).count == операции.count + 1)
                for ключ in операции {
                    let описание = try await каталог.вызвать("каталог-функций",
                        аргументы: ["префикс": ключ], память: &память)
                    #expect(описание.contains(#""начинаяСMacOS":"15.0""#))
                }
            } else {
                #expect(!перевод.contains("visionOS 2.0"))
            }
        }
    }
}

@Test @MainActor func доступностьШирокихЦелых() throws {
    guard #available(macOS 15, *) else { return }
    let каталог = КаталогAPI.общий
    let условие = "if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *)"
    for ключ in ["Swift.Int128.bitWidth()", "Swift.UInt128.max()", "Swift.Int8.init(exactly:Int128)",
                 "FUMA.Tuple.high((high: Int128, low: UInt128))"] {
        #expect(try каталог.перевести([ключ]).contains(условие))
    }
    #expect(try !каталог.перевести(["Swift.Int8.init(exactly:Int8)"]).contains("visionOS 2.0"))
}

@Test @MainActor func ограничениеИОтсечениеЦелых() async throws {
    guard #available(macOS 15, *) else { return }
    let каталог = КаталогAPI.общий
    var память = ПамятьAPI()
    for (вход, точное, предел, биты) in [
        ("128", "null", "127", "-128"), ("-129", "null", "-128", "127"),
        ("257", "null", "127", "1"), ("-256", "null", "-128", "0"), ("-128", "-128", "-128", "-128")
    ] {
        for (метка, ожидается) in [("exactly", точное), ("clamping", предел), ("truncatingIfNeeded", биты)] {
            let имя = "Swift.Int8.init(\(метка):Int16)"
            let ответ = try await каталог.вызвать(имя, аргументы: ["1": вход], память: &память)
            #expect(ответ == ожидается)
        }
    }
    let имя = "Swift.Int8.init(clamping:Int16)"
    let код = "{ Int8(clamping: $0) } as @Sendable (Int16) -> Int8"
    typealias Эффект = КаталогAPI.Эффект
    #expect(Эффект.определить(имя, "Int8", код, изменяет: false) == .арифметика)
    #expect(Эффект.определить(имя, "Int8?", код, изменяет: false) == .неизвестен)
    #expect(Эффект.определить(имя, "Int8", код.replacingOccurrences(of: "clamping", with: "truncatingIfNeeded"),
                            изменяет: false) == .неизвестен)
}

@Test @MainActor func точноеПреобразованиеЦелых() async throws {
    guard #available(macOS 15, *) else { return }
    let каталог = КаталогAPI.общий
    var память = ПамятьAPI()
    let имя = "Swift.Int8.init(exactly:Int16)"
    for (вход, ожидается) in [("-129", "null"), ("-128", "-128"), ("127", "127"), ("128", "null")] {
        let ответ = try await каталог.вызвать(имя, аргументы: ["1": вход], память: &память)
        #expect(ответ == ожидается)
    }
    let описание = try await каталог.вызвать("каталог-функций",
        аргументы: ["префикс": имя, "эффекты": "да"], память: &память)
    #expect(описание.contains("Int8?"))
    #expect(описание.contains("чистая"))
    let прежний = try await каталог.вызвать("Swift.Int8.init(exactly:Double)", аргументы: ["1": "1.5"], память: &память)
    #expect(прежний == "null")
}

@Test @MainActor func отказыДеленияВКаталоге() async throws {
    guard #available(macOS 15, *) else { return }
    struct Страница: Decodable {
        struct Запись: Decodable {
            let операция: String
            let эффекты, отказы: [String: String]?
        }
        let функции: [Запись]
    }
    let каталог = КаталогAPI.общий
    var память = ПамятьAPI()
    func ответ(_ имя: String, _ режим: String?, _ эффекты: String = "нет") async throws -> String {
        var параметры = ["префикс": имя, "эффекты": эффекты]
        параметры["отказы"] = режим
        return try await каталог.вызвать("каталог-функций", аргументы: параметры, память: &память)
    }
    func запись(_ имя: String, _ режим: String?, _ эффекты: String = "нет") async throws -> Страница.Запись {
        let строка = try await ответ(имя, режим, эффекты)
        let страница = try JSONDecoder().decode(Страница.self, from: Data(строка.utf8))
        return try #require(страница.функции.first { $0.операция == имя })
    }
    let пример = "Swift.Int8.quotientAndRemainder(Int8,Int8)"
    let обычная = try await ответ(пример, nil)
    let без = try await ответ(пример, "нет")
    #expect(обычная == без)
    #expect(!обычная.contains("\"отказы\""))
    let отдельно = try await запись(пример, "да")
    #expect(отдельно.эффекты == nil)
    #expect(отдельно.отказы?["EDOM"] == "нулевой-делитель")
    let толькоЭффекты = try await запись(пример, nil, "да")
    #expect(толькоЭффекты.отказы == nil)
    for ширина in ["", "8", "16", "32", "64", "128"] {
        for тип in ["Int" + ширина, "UInt" + ширина] {
            let пара = "(high: \(тип), low: UInt\(ширина))"
            for (метод, широкий) in [("quotientAndRemainder(\(тип),\(тип))", false),
                                    ("dividingFullWidth(\(тип),\(пара))", true)] {
                let значение = try await запись("Swift.\(тип).\(метод)", "да", "да")
                #expect(значение.эффекты?["чистота"] == "чистая")
                var отказы = ["состояние": "проверки-деления", "EDOM": "нулевой-делитель"]
                if широкий || !тип.hasPrefix("U") { отказы["ERANGE"] = "частное-вне-диапазона" }
                #expect(значение.отказы == отказы)
            }
        }
    }
    let обычноеДеление = try await запись("Swift.Int./(Int,Int)", "да", "да")
    #expect(обычноеДеление.эффекты?["чистота"] == "чистая")
    #expect(обычноеДеление.отказы == ["состояние": "неизвестно"])
    await #expect(throws: ПамятьAPI.Отказ.self) { try await ответ(пример, "может") }
}

@Test @MainActor func эффектыКаталога() async throws {
    let каталог = КаталогAPI.общий
    var память = ПамятьAPI()
    func страница(_ имя: String, _ режим: String? = nil, _ начало: Int = 0) async throws -> String {
        var вход = ["префикс": имя, "начало": String(начало)]
        вход["эффекты"] = режим
        return try await каталог.вызвать("каталог-функций", аргументы: вход, память: &память)
    }
    struct Страница: Decodable {
        struct Эффекты: Decodable {
            let чистота, вводВывод, состояние, основание: String
        }
        struct Запись: Decodable { let операция: String; let эффекты: Эффекты? }
        let функции: [Запись]
        let всего: Int
        let далее: Int?
    }
    func прочесть(_ текст: String) throws -> Страница {
        try JSONDecoder().decode(Страница.self, from: Data(текст.utf8))
    }
    var случаи = [
        ("Swift.Int.+(Int,Int)", "чистая", "нет", "нет"),
        ("Swift.UInt8.&*(UInt8,UInt8)", "чистая", "нет", "нет"),
        ("Swift.Int8.<=(Int8,Int8)", "чистая", "нет", "нет"),
        ("Swift.UInt64.&>>(UInt64,UInt64)", "чистая", "нет", "нет"),
        ("Swift.Int32.~(Int32)", "чистая", "нет", "нет"),
        ("Swift.Int16.magnitude(Int16)", "чистая", "нет", "нет"),
        ("Swift.UInt.init(bitPattern:Int)", "чистая", "нет", "нет"),
        ("Swift.UInt32.isMultiple(UInt32,UInt32)", "чистая", "нет", "нет"),
        ("Swift.Int8.addingReportingOverflow(Int8,Int8)", "чистая", "нет", "нет"),
        ("Swift.UInt8.remainderReportingOverflow(UInt8,UInt8)", "чистая", "нет", "нет"),
        ("Swift.Int64.multipliedFullWidth(Int64,Int64)", "чистая", "нет", "нет"),
        ("FUMA.Tuple.low((high: Int8, low: UInt8))", "чистая", "нет", "нет"),
        ("FUMA.Tuple.overflow((partialValue: UInt16, overflow: Bool))", "чистая", "нет", "нет"),
        ("Swift.Int8.hashValue(Int8)", "неизвестно", "неизвестно", "неизвестно"),
        ("Swift.Int.negate(Int) mutating", "нечистая", "нет", "изменение-первого-аргумента"),
        ("Swift.Array<Bool>.append(Array<Bool>,Bool) mutating", "нечистая", "неизвестно", "изменение-первого-аргумента"),
        ("Foundation.FileManager.fileExists(FileManager,String)", "нечистая", "чтение-файловой-системы", "внешнее"),
        ("Foundation.FileManager.contentsOfDirectory(FileManager,String) throws", "нечистая", "чтение-файловой-системы", "внешнее"),
        ("Foundation.Date.init()", "нечистая", "чтение-часов", "внешнее"),
        ("Foundation.FileManager.default()", "неизвестно", "неизвестно", "неизвестно")
    ]
    if #available(macOS 15, *) {
        случаи.append(("Swift.Int128.magnitude(Int128)", "чистая", "нет", "нет"))
    }
    for (имя, чистота, вводВывод, состояние) in случаи {
        let обычная = try await страница(имя)
        #expect(!обычная.contains("\"эффекты\""))
        let без = try await страница(имя, "нет")
        #expect(обычная == без)
        let ответ = try прочесть(await страница(имя, "да"))
        let запись = try #require(ответ.функции.first { $0.операция == имя })
        let свойства = try #require(запись.эффекты)
        #expect(свойства.чистота == чистота)
        #expect(свойства.вводВывод == вводВывод)
        #expect(свойства.состояние == состояние)
        #expect(!свойства.основание.isEmpty)
    }
    let до = try прочесть(await страница("Swift.Int.", nil, 32))
    let после = try прочесть(await страница("Swift.Int.", "да", 32))
    #expect(до.функции.count == 32 && до.всего == после.всего && до.далее == после.далее)
    #expect(до.функции.map(\.операция) == после.функции.map(\.операция))
    #expect(после.функции.allSatisfy { $0.эффекты != nil })
    await #expect(throws: ПамятьAPI.Отказ.self) { try await страница("", "может") }
}

@Test @MainActor func границыСтрокиОграниченыДлинойUTF16() async throws {
    var память = ПамятьAPI()
    let операция = "FUMA.границыСтроки(String,Double)"
    let текст = String(repeating: "😀", count: 2048)
    let каталог = КаталогAPI.общий
    let ответ = try await каталог.вызвать(операция,
        аргументы: ["1": try ПамятьAPI.строка(текст), "2": "18"], память: &память)
    let границы = try JSONDecoder().decode([[Double]].self, from: Data(ответ.utf8))
    #expect(границы.count == 2049)
    #expect(границы.last?.first == 4096)
    do {
        _ = try await каталог.вызвать(операция,
            аргументы: ["1": try ПамятьAPI.строка(текст + "я"), "2": "18"], память: &память)
        Issue.record("Принята строка длиннее 4096 единиц UTF-16")
    } catch let ошибка as ПамятьAPI.Сбой {
        #expect(ошибка.домен == "FUMA.CTLine" && ошибка.код == 1)
    }
}

struct ОтветТеста: Decodable {
    let id: String?
    let процесс: Int32
    let результат: String?
    let ошибка: String?
}

@MainActor private func обработать(_ строки: String, параметры: [String]) async throws -> Data {
    let каталог = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    try FileManager.default.createDirectory(at: каталог, withIntermediateDirectories: false)
    defer { try? FileManager.default.removeItem(at: каталог) }
    let источник = каталог.appendingPathComponent("вход")
    let приёмник = каталог.appendingPathComponent("выход")
    try Data(строки.utf8).write(to: источник)
    try Data().write(to: приёмник)
    let вход = try FileHandle(forReadingFrom: источник)
    defer { try? вход.close() }
    let выход = try FileHandle(forWritingTo: приёмник)
    defer { try? выход.close() }
    try await ПотокНативныхВызовов.обслужить(аргументы: параметры, вход: вход, выход: выход)
    return try Data(contentsOf: приёмник)
}

@MainActor func обмен(_ строки: String, параметры: [String] = ["--поток-нативных-вызовов"]) async throws -> [ОтветТеста] {
    try await обработать(строки, параметры: параметры).split(separator: 10).map {
        try JSONDecoder().decode(ОтветТеста.self, from: Data($0))
    }
}

#if compiler(>=6.4) && canImport(AccessoryAccess) && arch(arm64)
// Начало подготовки двух ошибок для проверки обоих исполнителей.
@available(macOS 27.3, *)
@MainActor private func подготовитьОшибки(_ память: inout ПамятьAPI) throws -> [String] {
    let чтение = DecodingError.dataCorrupted(.init(codingPath: [], debugDescription: "чтение"))
    let запись = EncodingError.invalidValue(42, .init(codingPath: [], debugDescription: "запись"))
    _ = try память.вызвать(["сохранить": "DecodingError"], { чтение })
    _ = try память.вызвать(["сохранить": "EncodingError"], { запись })
    return try [чтение.debugDescription, запись.debugDescription].map { try ПамятьAPI.строка($0) }
}
// Конец подготовки двух ошибок.

@Test @MainActor func чтениеОписанийОшибок() async throws {
    guard #available(macOS 27.3, *) else { return }
    var память = ПамятьAPI()
    let ожидания = try подготовитьОшибки(&память)
    for (номер, тип) in ["DecodingError", "EncodingError"].enumerated() {
        let ответ = try await КаталогAPI.общий.вызвать("Swift.\(тип).debugDescription(\(тип))",
            аргументы: ["1": "@" + тип], память: &память)
        #expect(ответ == ожидания[номер])
    }
}

@Test @MainActor func доступностьИсполнителейЗадач() throws {
    guard #available(macOS 27.3, *) else { return }
    let каталог = КаталогAPI.общий
    for (ключ, версия) in [
        ("Swift.UnownedJob.runSynchronously(UnownedJob,UnownedTaskExecutor)", "18.0"),
        ("Swift.UnsafeCurrentTask.unownedTaskExecutor(UnsafeCurrentTask)", "18.0"),
        ("Swift.UnsafeCurrentTask.escalatePriority(UnsafeCurrentTask,TaskPriority)", "26.0"),
        ("Swift.UnsafeCurrentTask.name(UnsafeCurrentTask)", "27.0"),
        ("Swift.UnsafeCurrentTask.hasActiveCancellationShield(UnsafeCurrentTask)", "27.0"),
        ("Swift.UnownedTaskExecutor.hashValue(UnownedTaskExecutor)", "27.0")
    ] {
        let код = try каталог.перевести([ключ])
        #expect(код.contains("if #available(macOS 27.3, iOS \(версия),"), "\(ключ)")
    }
    let прежний = try каталог.перевести(["Swift.UnownedJob.runSynchronously(UnownedJob,UnownedSerialExecutor)"])
    #expect(!прежний.contains("iOS 18.0"))
}

@Test @MainActor func доступностьСвойствОшибок() throws {
    guard #available(macOS 27.3, *) else { return }
    let каталог = КаталогAPI.общий
    let версия = "if #available(macOS 27.3, iOS 26.4, tvOS 26.4, watchOS 26.4, visionOS 26.4, *)"
    for тип in ["DecodingError", "EncodingError"] {
        let перевод = try каталог.перевести(["Swift.\(тип).debugDescription(\(тип))"])
        #expect(перевод.contains(версия), "\(тип)")
        let контекст = try каталог.перевести(["Swift.\(тип).Context.debugDescription(\(тип).Context)"])
        #expect(!контекст.contains("iOS 26.4"))
    }
    let тип = "Unicode.UTF8.ValidationError.Kind"
    let перевод = try каталог.перевести(["Swift.\(тип).truncatedScalar()"])
    #expect(перевод.contains("if #available(macOS 27.3, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)"))
}

@Test @MainActor func доступностьСравненияПредставлений() throws {
    guard #available(macOS 27.3, *) else { return }
    let каталог = КаталогAPI.общий
    let условие = "if #available(macOS 27.3, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)"
    for основа in ["String", "Substring"] {
        for вид in ["", ".UTF8View", ".UTF16View", ".UnicodeScalarView"] {
            let тип = основа + вид
            let ключ = "Swift.\(тип).isTriviallyIdentical(\(тип),\(тип))"
            let перевод = try каталог.перевести([ключ])
            #expect(перевод.contains(условие), "\(ключ)")
        }
    }
    let массив = try каталог.перевести(["Swift.Array<Int>.isTriviallyIdentical(Array<Int>,Array<Int>)"])
    #expect(!массив.contains("iOS 27.0"))
}

@Test @MainActor func доступностьОбщихЦелых() throws {
    guard #available(macOS 27.3, *) else { return }
    let каталог = КаталогAPI.общий
    let условие = "if #available(macOS 27.3, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *)"
    for (ключ, версия) in [("Swift.ByteOrder.native()", 27), ("Swift.Mirror.DisplayStyle.foreignReference()", 26)] {
        let граница = "if #available(macOS 27.3, iOS \(версия).0, tvOS \(версия).0, watchOS \(версия).0, visionOS \(версия).0, *)"
        #expect(try каталог.перевести([ключ]).contains(граница))
    }
    for ключ in ["Swift.Int128.==(Int128,Int128)", "Swift.UInt128.%=(UInt128,UInt128) mutating",
                 "Swift.Duration.attoseconds(Duration)", "Swift.Duration.init(attoseconds:Int128)"] {
        #expect(try каталог.перевести([ключ]).contains(условие))
    }
}

@Test @MainActor func дополненияШтатногоКаталога() async throws {
    guard #available(macOS 27.3, *) else { return }
    struct Функция: Decodable { let операция: String; let начинаяСMacOS: String? }
    struct Страница: Decodable { let функции: [Функция]; let далее: Int? }
    var корень = URL(fileURLWithPath: #filePath)
    for _ in 0..<4 { корень.deleteLastPathComponent() }
    let база = корень.appendingPathComponent("Привязки")
    let цель = "arm64-apple-macos27.3"
    let данные = try Data(contentsOf: база.appendingPathComponent("дополнения-sdk.json"))
    let профиль = try JSONDecoder().decode([String: [String]].self, from: данные)
    let модули = try #require(профиль[цель])
    let каталог = КаталогAPI.общий
    var память = ПамятьAPI(), всего = 0
    for модуль in модули {
        let путь = база.appendingPathComponent(модуль).appendingPathComponent(цель)
        var ожидаемые = Set<String>()
        for имя in try FileManager.default.contentsOfDirectory(atPath: путь.path) where имя.hasPrefix("модуль-") && имя.hasSuffix(".swift") {
            let код = try String(contentsOf: путь.appendingPathComponent(имя), encoding: .utf8)
            for строка in код.split(separator: "\n") where строка.hasPrefix("        добавить") {
                let поля = строка.split(separator: "\"", maxSplits: 2)
                try #require(поля.count == 3)
                try #require(ожидаемые.insert(String(поля[1])).inserted)
            }
        }
        try #require(!ожидаемые.isEmpty)
        var найдены = Set<String>(), начало = 0
        while true {
            let ответ = try await каталог.вызвать("каталог-функций",
                аргументы: ["префикс": модуль + ".", "начало": String(начало)], память: &память)
            let страница = try JSONDecoder().decode(Страница.self, from: Data(ответ.utf8))
            for запись in страница.функции where ожидаемые.contains(запись.операция) {
                try #require(запись.начинаяСMacOS == "27.3")
                try #require(найдены.insert(запись.операция).inserted)
            }
            guard let далее = страница.далее else { break }
            try #require(далее > начало)
            начало = далее
        }
        try #require(найдены.count == ожидаемые.count, "Пропуски в \(модуль)")
        let файлы = try каталог.исходники(ожидаемые.sorted(), раздельно: true)
        let части = файлы.filter { $0.key.hasPrefix("часть-") }.values.joined(separator: "\n")
        #expect(части.components(separatedBy: "if #available(macOS 27.3, *)").count == ожидаемые.count + 1)
        всего += найдены.count
    }
    #expect(всего == 1167)
}

@Test @MainActor func доступностьПереводаVirtualization() throws {
    guard #available(macOS 27.3, *) else { return }
    let каталог = КаталогAPI.общий
    let поздний = "Virtualization.VZError.Code.deviceAlreadyAttached()"
    let текст = try каталог.перевести([поздний])
    #expect(текст.contains("if #available(macOS 27.3, *) {\n        try выполнить(&память, \"\(поздний)\""))
    for ключ in [
        "Virtualization.VZVirtualMachine.init(configuration:VZVirtualMachineConfiguration)",
        "Virtualization.VZVirtualMachine.isSupported()",
        "Virtualization.VZVirtualMachine.start(VZVirtualMachine) async throws",
        "Virtualization.VZVirtualMachine.stop(VZVirtualMachine) async throws",
        "Virtualization.VZVirtualMachineConfiguration.validate(VZVirtualMachineConfiguration) throws",
    ] {
        let основа = try каталог.перевести([ключ])
        #expect(!основа.contains("if #available(macOS 27.3, *)"))
    }
}

@Test @MainActor func отказАварийногоКонструктораAccelerate() async throws {
    guard #available(macOS 27.3, *) else { return }
    var каталог = КаталогAPI.общий
    let ключ = "Accelerate.vImage.BufferType.init(rawValue:Int)"
    #expect(throws: КаталогAPI.Отказ.имя) { try каталог.перевести([ключ]) }
    // Восстановленная старая часть может вновь предложить этот ключ.
    // Проверяем границу регистрации на безвредной функции.
    каталог.добавить(ключ, "Int", "{ $0 } as @MainActor @Sendable (Int) -> Int",
                     { $0 } as @MainActor @Sendable (Int) -> Int, главныйАктор: true)
    #expect(throws: КаталогAPI.Отказ.имя) { try каталог.перевести([ключ]) }
    var память = ПамятьAPI()
    do {
        _ = try await каталог.вызвать(ключ, аргументы: [:], память: &память)
        Issue.record("Аварийный конструктор остался доступен")
    } catch КаталогAPI.Отказ.имя {}
    // Сохраняем безопасное чтение существующего значения.
    _ = try каталог.перевести(["Accelerate.vImage.BufferType.rawValue(vImage.BufferType)"])
}

@Test @MainActor func доступностьПереводаMetal() throws {
    guard #available(macOS 27.3, *) else { return }
    let ключи = [
        "Metal.MTL4AlphaToCoverageState.disabled()",
        "Metal.MTL4AlphaToCoverageState.rawValue(MTL4AlphaToCoverageState)",
        "Metal.MTL4AlphaToCoverageState.init(rawValue:Int)",
    ]
    for ключ in ключи {
        let код = try КаталогAPI.общий.перевести([ключ])
        #expect(код.contains("if #available(macOS 27.3, *) {\n        try выполнить(&память, \"\(ключ)\""))
    }
}
#endif

/// Сверка полного набора опубликованных ключей, включая сигнатуры длиннее строки JSONL.
@Test @MainActor func сравнитьВыпускиЧерезМножества() async throws {
    var корень = URL(fileURLWithPath: #filePath)
    for _ in 0..<4 { корень.deleteLastPathComponent() }
    let база = корень.appendingPathComponent("Привязки/Библиотеки")
    let каталог = КаталогAPI.общий
    var память = ПамятьAPI()
    for (os, всего) in [("macos",204420), ("ios",166775)] {
        let список = база.appendingPathComponent("цели/arm64-apple-\(os)27.3.txt")
        var ключи: [String] = []
        for файл in try String(contentsOf: список, encoding: .utf8).split(separator: "\n") {
            if файл == "Основа.swift" || файл.hasPrefix("цели/") { continue }
            let путь = база.appendingPathComponent(String(файл)).resolvingSymlinksInPath()
            try #require(путь.path.hasPrefix(база.resolvingSymlinksInPath().path + "/"))
            let код = try String(contentsOf: путь, encoding: .utf8)
            for строка in код.split(separator: "\n") where строка.hasPrefix("        добавить") {
                let части = строка.split(separator: "\"", maxSplits: 2)
                guard части.count == 3, !части[1].contains("\\") else { throw POSIXError(.EINVAL) }
                ключи.append(String(части[1]))
            }
        }
        try #require(ключи.count == всего)
        let массив: @MainActor @Sendable () throws -> [String] = { [ключи] in ключи }
        _ = try память.вызвать(["сохранить":"list" + os], массив)
        _ = try await каталог.вызвать("Swift.Set.init([String])",
            аргументы:["1":"@list" + os, "сохранить":os], память:&память)
        let количество = try await каталог.вызвать("Swift.Set.count(Set<String>)",
            аргументы:["1":"@" + os], память:&память)
        try #require(количество == String(всего))
    }
    // SHA-256 отсортированных строк с завершающим LF получены независимо командой comm.
    for (метод, a, b, n, хеш) in [
        ("intersection","macos","ios",139806,"6a026edf02a41d7095399d45117b868ade51afdb453e9a635712751c7ddc3454"),
        ("subtracting","macos","ios",64614,"72a3d3496fb6599e1268ee10bf08101b6830efe84c59fc61c035ff572c0c5962"),
        ("subtracting","ios","macos",26969,"edd0ee84395e3d952dc202dffe98159276e57527cf169e18dd68a27370ee9867")
    ] {
        let имя = метод + a
        _ = try await каталог.вызвать("Swift.Set.\(метод)(Set<String>,Set<String>)",
            аргументы:["1":"@" + a,"2":"@" + b,"сохранить":имя], память:&память)
        _ = try await каталог.вызвать("Swift.Set.sorted(Set<String>)",
            аргументы:["1":"@" + имя,"сохранить":"list" + имя], память:&память)
        let сверка: @MainActor @Sendable ([String]) throws -> Bool = { строки in
            guard строки.count == n else { return false }
            let данные = Data((строки.joined(separator:"\n") + "\n").utf8)
            return SHA256.hash(data: данные).map { String(format:"%02x", $0) }.joined() == хеш
        }
        #expect(try память.вызвать(["1":"@list" + имя], сверка) == "true")
    }
}

@MainActor @Suite struct ПроверкиНативныхВызовов {
    @Test func отсутствующийРесурсДаётОтказДоЛитерала() async throws {
        guard #available(macOS 27.3, *) else { return }
        let каталог = КаталогAPI.общий
        let ключ = "Foundation.URL.init(fileReferenceLiteralResourceName:String)"
        for раздельно in [false, true] {
            let файлы = try каталог.исходники([ключ], раздельно: раздельно)
            let код = файлы.values.joined(separator: "\n")
            // До появления проверки не вызываем инициализатор с отсутствующим файлом.
            try #require(код.contains("Bundle.main.url(forResource:"))
            #expect(код.contains("URL(fileReferenceLiteralResourceName:"))
        }
        var память = ПамятьAPI()
        for имя in ["", "FUMA-missing-419cbb569.txt", "FUMA\\u0000.txt"] {
            do {
                _ = try await каталог.вызвать(ключ, аргументы: ["1": "\"\(имя)\"", "сохранить": "url"], память: &память)
                Issue.record("Ожидался отказ поиска ресурса")
            } catch let ошибка as ПамятьAPI.Сбой {
                #expect(ошибка.домен == "FUMA.Bundle" && ошибка.код == 1)
            }
        }
    }

    @Test func короткоеИмяПривязаноКПолнойСигнатуре() async throws {
        #if arch(arm64)
        guard #available(macOS 27.3, *) else { return }
        let каталог = КаталогAPI.общий
        var память = ПамятьAPI()
        let json = try await каталог.вызвать("каталог-функций",
            аргументы: ["префикс":"Darwin.tcpstat.init("], память: &память)
        struct Запись: Decodable { let операция: String; let короткоеИмя: String? }
        struct Страница: Decodable { let функции: [Запись] }
        let записи = try JSONDecoder().decode(Страница.self, from: Data(json.utf8)).функции
        let пустой = try #require(записи.first { $0.операция == "Darwin.tcpstat.init()" })
        #expect(пустой.короткоеИмя == nil)
        let длинная = try #require(записи.first { $0.операция.utf8.count > ПотокНативныхВызовов.пределСтроки })
        #expect(try каталог.разрешенияСеанса([длинная.операция]) == [длинная.операция])
        let ключ = try #require(длинная.короткоеИмя)
        #expect(try каталог.разрешенияСеанса([ключ]) == [длинная.операция])
        #expect(ключ == "sha256:ecab4ada15f3b243ea77151797402c0b247fd55f967057f822d6e3a2f8a1a16c")
        for раздельно in [false, true] {
            let файлы = try каталог.исходники([ключ, ключ], раздельно: раздельно)
            let ввод = try #require(файлы["main.swift"])
            #expect(ввод.components(separatedBy: ключ).count == 2)
            #expect(ввод.contains("полноеИмя(запрос.операция) == имя"))
            #expect(ввод.contains(длинная.операция))
        }
        for неверный in [String(ключ.dropLast()), ключ + "0", "sha256:" + String(repeating: "0", count: 64)] {
            #expect(throws: КаталогAPI.Отказ.имя) { try каталог.перевести([неверный]) }
            do {
                _ = try await каталог.вызвать(неверный, аргументы: [:], память: &память)
                Issue.record("Принято неизвестное короткое имя")
            } catch КаталогAPI.Отказ.имя {}
        }
        #endif
    }

    @Test func курсорПослеЗаменыЛежитНаБлижайшейГраницеСправа() throws {
        let части = ["", "е", "\u{308}", "👩", "\u{200d}", "💻", "\r", "\n", "🇺", "🇳"]
        let поле = NSObject()
        for a in части {
            for b in части {
                let текст = a + b
                let границы = Array(текст.indices) + [текст.endIndex]
                for i in границы {
                    for j in границы where i <= j {
                        let до = NSRange(i..<j, in: текст)
                        for вставка in части {
                            let данные = Array(текст[..<i].utf8) + Array(вставка.utf8) + Array(текст[j...].utf8)
                            let строка = String(decoding: данные, as: UTF8.self)
                            let цель = до.location + вставка.utf16.count
                            let позиции = строка.indices.map { $0.utf16Offset(in: строка) } + [строка.utf16.count]
                            let конец = try #require(позиции.first { $0 >= цель })
                            var факт = текст, курсор = до
                            let шаг = try ПравкаПредставленияAPI.заменить(поле, текст, до, вставка) {
                                факт = $0
                                курсор = $1
                            }
                            #expect(факт.utf8.elementsEqual(данные))
                            #expect(курсор == NSRange(location: конец, length: 0))
                            try шаг.применить(поле, факт, отмена: true) { факт = $0; курсор = $1 }
                            #expect(факт.utf8.elementsEqual(текст.utf8))
                            #expect(курсор == до)
                        }
                    }
                }
            }
        }
    }

    @Test func отказПравкиНеПишетВПоле() throws {
        let поле = NSObject()
        for (текст, начало, вставка) in [
            ("🙂", 1, "а"), ("е\u{308}", 1, ""),
            (String(repeating: "a", count: 65536), 0, "b"),
            ("", 0, String(repeating: "a", count: 65537))
        ] {
            let диапазон = NSRange(location: начало, length: 0)
            #expect(throws: POSIXError.self) {
                _ = try ПравкаПредставленияAPI.заменить(поле, текст, диапазон, вставка) { _, _ in
                    Issue.record("Запись до проверки границ")
                }
            }
        }
    }

    @Test func правкаИОбратнаяВосстанавливаютБайты() throws {
        let части = ["", "ё", "е\u{308}", "👩", "\u{200d}💻", "\r", "\n", "🇺", "🇳"]
        let тексты = части.flatMap { a in части.map { a + $0 } }
        for до in тексты {
            let a = try элементыПравки(до)
            #expect(a.flatMap { $0 }.elementsEqual(до.utf8))
            for после in тексты {
                let b = try элементыПравки(после)
                let шаг = try ПравкаAPI<String, [UInt8]>(a,b)
                let итог = try шаг.применить(a)
                let возврат = try шаг.обратная().применить(итог)
                #expect(итог.flatMap { $0 }.elementsEqual(после.utf8))
                #expect(возврат.flatMap { $0 }.elementsEqual(до.utf8))
            }
        }
    }

    @Test func отменаНесколькихПравокПроверяетПорядок() throws {
        typealias Шаг = ПравкаAPI<[Int], Int>
        let a = [1,2,3], b = [1,4,3], c = [1,4,5]
        let ab = try Шаг(a,b), bc = try Шаг(b,c)
        let итог = try bc.применить(ab.применить(a))
        let ba = try ab.обратная(), cb = try bc.обратная()
        #expect(throws: NSError.self) { try ba.применить(итог) }
        let возврат = try ba.применить(cb.применить(итог))
        #expect(возврат == a)
        #expect(try bc.применить(ab.применить(возврат)) == c)
        #expect(throws: NSError.self) { try bc.применить([1,4,6]) }
    }

    @Test func пределПравкиПрименимКРазличающейсяЧасти() throws {
        typealias Шаг = ПравкаAPI<[UInt8], UInt8>
        let исходник = [UInt8](repeating: 0, count: 65536)
        var новый = исходник
        новый[32768] = 1
        let правка = try Шаг(исходник, новый)
        #expect(правка.вставки == [32768])
        #expect(try правка.обратная().применить(новый) == исходник)
        #expect(throws: POSIXError.self) { try Шаг(исходник, новый + [0]) }
        let часы = ContinuousClock()
        let начало = часы.now
        let вставка = try Шаг([], новый)
        let создание = часы.now
        let итог = try вставка.применить([])
        let запись = часы.now
        let обратная = try вставка.обратная()
        let инверсия = часы.now
        let возврат = try обратная.применить(новый)
        let конец = часы.now
        print("Правка 65536: \(создание-начало), \(запись-создание), \(инверсия-запись), \(конец-инверсия)")
        #expect(итог == новый)
        #expect(возврат.isEmpty)
        let удаление = try Шаг(новый, [])
        #expect(try удаление.применить(новый).isEmpty)
        #expect(try удаление.обратная().применить([]) == новый)
        let середина = try Шаг([1,2,3,4], [1,4])
        #expect(середина.удаления == [1,2])
        #expect(try середина.обратная().вставки == [1,2])
        let строка = String(repeating: "🙂", count: 16384)
        #expect(try элементыПравки(строка).count == 16384)
        #expect(throws: POSIXError.self) { try элементыПравки(строка + "x") }
        #expect(throws: POSIXError.self) { try элементыПравки([строка, "x"]) }
    }

    @Test func ошибкаНаВторомКлючеСохраняетВесьСловарь() async throws {
        let каталог = КаталогAPI.общий
        var память = ПамятьAPI()
        let счётчик = OSAllocatedUnfairLock(initialState: 0)
        typealias Сведение = @Sendable (Int, Int) throws -> Int
        let функция: @MainActor @Sendable () throws -> Сведение = {
            return { a, b in
                let номер = счётчик.withLock { n in n += 1; return n }
                if номер == 2 { throw POSIXError(.ERANGE) }
                return a + b
            }
        }
        let создать: @MainActor @Sendable () throws -> [String:Int] = { ["a":1,"b":2] }
        _ = try память.вызвать(["сохранить":"f"], функция)
        _ = try память.вызвать(["сохранить":"d"], создать)
        let ключ = "Swift.Dictionary.merge([String:Int],[String:Int],uniquingKeysWith:(Int,Int)->Int) mutating"
        do {
            _ = try await каталог.вызвать(ключ, аргументы: ["1":"@d","2":"@d","3":"@f"], память: &память)
            Issue.record("Нет отказа на втором ключе")
        } catch let ошибка as ПамятьAPI.Сбой {
            #expect(ошибка.домен == NSPOSIXErrorDomain && ошибка.код == 34)
        }
        #expect(счётчик.withLock { $0 } == 2)
        let прочитать: @MainActor @Sendable ([String:Int]) throws -> [String:Int] = { $0 }
        #expect(try память.вызвать(["1":"@d"], прочитать) == #"{"a":1,"b":2}"#)
    }

    @Test func переводПоискаСодержитТипФункцииБезЕёКонструктора() throws {
        let каталог = КаталогAPI.общий
        for ключ in ["Swift.Collection.firstIndex([Int],where:Int->Bool)",
                     "Swift.Dictionary.init(grouping:[String],by:String->Int)",
                     "Swift.Dictionary.mapValues([Int:[String]],[String]->Int)",
                     "Swift.Optional.map(Int?,Int->Int)",
                     "Swift.Optional.flatMap(String?,String->Int?)",
                     "Swift.Dictionary.compactMapValues([String:String],String->Int?)",
                     "Swift.BidirectionalCollection.lastIndex([Int],where:Int->Bool)"] {
            for раздельно in [false, true] {
                let файлы = try каталог.исходники([ключ], раздельно: раздельно)
                let определение = файлы["main.swift"]?.contains("struct ФункцияAPI<") == true
                #expect(определение)
            }
        }
    }

    @Test func бинарныйУзелПрерываетВычислениеНаПервойОшибке() throws {
        let отказ = ФункцияAPI<Int, Int> { _ in throw POSIXError(.ERANGE) }
        let пропустить = ФункцияAPI<Int, Int> { _ in
            Issue.record("Правая ветвь исполнена после ошибки слева")
            return 0
        }
        let вход = ФункцияAPI<Int, Int> { $0 }
        for (левая, правая) in [(отказ, пропустить), (вход, отказ)] {
            let узел = try левая.объединить(правая) { _, _ in
                Issue.record("Сведение исполнено после ошибки в ветви")
                return 0
            }
            do {
                _ = try узел.вызов(1)
                Issue.record("Узел пропустил ошибку")
            } catch let ошибка as POSIXError {
                #expect(ошибка.code == .ERANGE)
            }
        }
    }

    @Test func бинарныйУзелУчитываетСведениеИПорядокВетвей() throws {
        let шаг = ФункцияAPI<Int, Int> { $0 + 1 }
        var цепочки = [шаг]
        for _ in 1..<63 { цепочки.append(try цепочки[цепочки.count - 1].затем(шаг)) }
        for n in 1...62 {
            let левая = цепочки[n - 1]
            let узел = try левая.объединить(цепочки[62 - n]) { $0 - $1 }
            #expect(try узел.вызов(0) == 2 * n - 63)
            do {
                _ = try левая.объединить(цепочки[63 - n]) { $0 - $1 }
                Issue.record("Допущен узел из 65 шагов")
            } catch let ошибка as POSIXError {
                #expect(ошибка.code == .E2BIG)
            }
        }
    }

    @Test func группировкаФункцийСохраняетПорядокИПервуюОшибку() throws {
        let длина = ФункцияAPI<String, Int> { $0.count }
        let сравнение = ФункцияAPI<Int, Bool> { $0 > 1 }
        let отрицание = ФункцияAPI<Bool, Bool> { !$0 }
        let слева = try длина.затем(сравнение).затем(отрицание)
        let справа = try длина.затем(сравнение.затем(отрицание))
        for текст in ["", "е\u{308}", "👩‍💻", "🇺🇳", "👍👍", "кот"] {
            let ожидается = текст.count <= 1
            #expect(try слева.вызов(текст) == ожидается)
            #expect(try справа.вызов(текст) == ожидается)
        }
        let первая = ФункцияAPI<Int, String> { _ in throw POSIXError(.ERANGE) }
        let вторая = ФункцияAPI<String, Bool> { _ in throw POSIXError(.EINVAL) }
        let пара = try первая.затем(вторая)
        do {
            _ = try пара.вызов(0)
            Issue.record("Пропущена ошибка первого шага")
        } catch let ошибка as POSIXError {
            #expect(ошибка.code == .ERANGE)
        }
    }

    @Test func длинаКомпозицииУчитываетОбеВетви() throws {
        let шаг = ФункцияAPI<Int, Int> { $0 + 1 }
        var цепочки = [шаг]
        for _ in 1..<64 { цепочки.append(try цепочки[цепочки.count - 1].затем(шаг)) }
        for n in 1...63 {
            let левая = цепочки[n - 1]
            let полная = try левая.затем(цепочки[63 - n])
            #expect(try полная.вызов(0) == 64)
            do {
                _ = try левая.затем(цепочки[64 - n])
                Issue.record("Допущена цепочка из 65 шагов")
            } catch let ошибка as POSIXError {
                #expect(ошибка.code == .E2BIG)
            }
        }
    }

    @Test func выделениеUTF16СовпадаетСГраницамиСимволов() throws {
        let текст = "е\u{308}👩‍💻🇷🇺\r\n!"
        let границы = [0, 2, 7, 11, 13, 14]
        for начало in 0...14 {
            for конец in начало...14 {
                let диапазон = NSRange(location: начало, length: конец - начало)
                if let a = границы.firstIndex(of: начало), let b = границы.firstIndex(of: конец) {
                    let выбор = try ДиапазонТекстаAPI(текст, utf16: диапазон)
                    #expect(выбор.lower == a && выбор.upper == b)
                    #expect(try выбор.nsRange(in: текст) == диапазон)
                } else {
                    #expect(throws: POSIXError.self) { try ДиапазонТекстаAPI(текст, utf16: диапазон) }
                }
            }
        }
        for диапазон in [NSRange(location: NSNotFound, length: 0), NSRange(location: 1, length: Int.max),
                         NSRange(location: -1, length: 1), NSRange(location: 0, length: -1)] {
            #expect(throws: POSIXError.self) { try ДиапазонТекстаAPI(текст, utf16: диапазон) }
        }
    }

    @Test func поискПоСимволамВОбеСтороны() throws {
        let строки = ["", "AB AC AB", "aaaa", "👩‍💻👩🏽‍💻🇷🇺🇺🇸", "ёе\u{308}Ё", "\r\n\n"]
        for текст in строки {
            let символы = Array(текст)
            for запрос in ["A", "AB", "AZ", "aa", "👩", "👩‍💻", "🇺🇸", "ё", "Ё", "\n", "\r\n"] {
                let образец = Array(запрос)
                let совпадения = символы.indices.filter { i in
                    i + образец.count <= символы.count &&
                        Array(символы[i..<(i + образец.count)]) == образец
                }
                for якорь in -1...символы.count {
                    for вперёд in [true, false] {
                        let начало = вперёд ? совпадения.first { $0 > якорь } : совпадения.last { $0 < якорь }
                        do {
                            let выбор = try ДиапазонТекстаAPI.leap(текст, запрос, якорь, вперёд)
                            #expect(выбор.lower == начало)
                            #expect(выбор.upper == выбор.lower + образец.count)
                            let диапазон = try выбор.indices(in: текст)
                            #expect(Array(текст[диапазон]) == образец)
                        } catch let ошибка as POSIXError {
                            #expect(начало == nil && ошибка.code == .ENOENT)
                        }
                    }
                }
            }
        }
    }

    @Test func двойнаяРазрядностьСовпадаетСШирокимЦелым() async throws {
        guard #available(macOS 15.0, *) else { return }
        let каталог = КаталогAPI.общий
        for x in -128...127 {
            for y in [-128, -1, 127] {
                var память = ПамятьAPI()
                let произведение = x * y
                _ = try await каталог.вызвать("Swift.Int8.multipliedFullWidth(Int8,Int8)",
                    аргументы: ["1": String(x), "2": String(y), "сохранить": "p"], память: &память)
                for d in [-128, -127, -1, 0, 1, 2, 127] {
                    let имя = "q" + String(d)
                    let отказ = d == 0 ? 33 : (Int8(exactly: произведение / d) == nil ? 34 : 0)
                    do {
                        _ = try await каталог.вызвать("Swift.Int8.dividingFullWidth(Int8,(high: Int8, low: UInt8))",
                            аргументы: ["1": String(d), "2": "@p", "сохранить": имя], память: &память)
                    } catch let ошибка as ПамятьAPI.Сбой {
                        try #require(отказ != 0 && ошибка.домен == NSPOSIXErrorDomain && ошибка.код == отказ)
                        continue
                    }
                    try #require(отказ == 0)
                    for (поле, значение) in [("quotient", произведение / d), ("remainder", произведение % d)] {
                        let ответ = try await каталог.вызвать("FUMA.Tuple." + поле + "((quotient: Int8, remainder: Int8))",
                            аргументы: ["1": "@" + имя], память: &память)
                        #expect(ответ == String(значение))
                    }
                }
            }
        }
    }

    @Test func гостьПодтверждаетОперациюИВыключение() throws {
        let ответ = #"{"операция":"Glibc.getppid()","процесс":23,"результат":"1"}"#
        let пакет = Data((ответ + "\r\nFUMA:OK\r\n").utf8)
        #expect(try ГостьLinux.разобрать(пакет, "getppid") == ответ)
        #expect(throws: (any Error).self) { try ГостьLinux.разобрать(пакет, "getpid") }
        #expect(throws: (any Error).self) { try ГостьLinux.разобрать(Data(ответ.utf8), "getppid") }
    }
    #if compiler(>=6.4) && canImport(AccessoryAccess)
    @Test func системныйШрифтИзВыпуска() async throws {
        guard #available(macOS 27.3, *) else { return }
        let каталог = КаталогAPI.общий
        var память = ПамятьAPI()
        let вид = "CoreText.CTFontUIFontType.system()"
        let создать = "CoreText.CTFontCreateUIFontForLanguage(CTFontUIFontType,CGFloat,CoreFoundation.CFString?)"
        let размер = "CoreText.CTFontGetSize(CTFont)"
        _ = try await каталог.вызвать(вид, аргументы: ["сохранить":"kind"], память: &память)
        _ = try await каталог.вызвать(создать, аргументы: ["1":"@kind","2":"18","3":"null","сохранить":"font"], память: &память)
        let ответ = try await каталог.вызвать(размер, аргументы: ["1":"@!font"], память: &память)
        #expect(Double(ответ) == 18)
        #expect(try каталог.перевести([вид,создать,размер]).contains("import CoreText"))
    }
    @Test func размерыMetalИзВыпуска() async throws {
        guard #available(macOS 27.3, *) else { return }
        let каталог = КаталогAPI.общий
        var память = ПамятьAPI()
        let ключ = "Metal.MTLSizeMake(Int,Int,Int)"
        _ = try await каталог.вызвать(ключ, аргументы: ["1":"960","2":"220","3":"1","сохранить":"grid"], память: &память)
        for (имя, ожидается) in [("width","960"),("height","220"),("depth","1")] {
            let поле = "Metal.MTLSize." + имя + "(MTLSize)"
            let значение = try await каталог.вызвать(поле, аргументы: ["1":"@grid"], память: &память)
            #expect(значение == ожидается)
            #expect(try каталог.перевести([ключ,поле]).contains("import Metal"))
        }
    }
    #endif

    @Test func растрВКаталогеИПереводе() async throws {
        let каталог = КаталогAPI.общий
        var память = ПамятьAPI()
        let имя = "FUMA.Metal.coverage(Paths,Int,Int)"
        let ответ = try await каталог.вызвать(имя, аргументы: [
            "1":"[[[0,0,0],[1,4,0],[1,4,4],[1,0,4],[3]]]", "2":"2","3":"2"
        ], память: &память)
        #expect(ответ == "[255,255,255,255]")
        var корень = URL(fileURLWithPath: #filePath)
        for _ in 0..<6 { корень.deleteLastPathComponent() }
        let адаптер = try String(contentsOf: корень.appendingPathComponent("Прототипы/память-структурирующих-операторов/Sources/FUMStructuringOperatorMemory/РастрMetal.swift"), encoding: .utf8)
        let шейдер = try String(contentsOf: корень.appendingPathComponent("fuma/packages/растр-metal/покрытие.metal"), encoding: .utf8)
        #expect(шейдерMetal == шейдер)
        #expect(try каталог.перевести([имя]).contains(адаптер))
    }

    @Test func браузерВКаталогеИПереводе() async throws {
        let ключи = ["create()", "open(Browser,String)", "page(Browser)", "follow(Browser,String)",
                     "back(Browser)", "close(Browser)"].map { "FUMA.Web." + $0 }
        let код = try КаталогAPI.общий.перевести(ключи)
        #expect(код.hasPrefix("// @generated FUMA"))
        let части = try КаталогAPI.общий.исходники(ключи, раздельно: true)
        #expect(части.count > 1 && части.values.allSatisfy { $0.hasPrefix("// @generated FUMA") })
        let путь = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .deletingLastPathComponent().appendingPathComponent("Sources/ИсполнениеОператора/Браузер.swift")
        let оригинал = try String(contentsOf: путь, encoding: .utf8)
        #expect(код.contains(оригинал))
        let сеанс = СеансFUMA()
        let создание = await сеанс.вызвать(ключи[0], аргументы: ["сохранить":"web"])
        #expect(!создание.ошибка)
        let отказ = await сеанс.вызвать(ключи[1], аргументы: ["1":"@web","2":#""file:///""#])
        #expect(отказ.ошибка)
        let конец = await сеанс.вызвать(ключи[5], аргументы: ["1":"@web"])
        #expect(!конец.ошибка)
    }
    @Test func файловаяСистемаИзКаталога() async throws {
        let каталог = КаталогAPI.общий
        var память = ПамятьAPI()
        _ = try await каталог.вызвать("Foundation.FileManager.default()", аргументы: ["сохранить":"fs"], память: &память)
        let есть = try await каталог.вызвать("Foundation.FileManager.fileExists(FileManager,String)", аргументы: ["1":"@fs","2":String(decoding: try JSONEncoder().encode(#filePath), as: UTF8.self)], память: &память)
        #expect(есть == "true")
        let папка = URL(fileURLWithPath: #filePath).deletingLastPathComponent().path
        let список = try await каталог.вызвать("Foundation.FileManager.contentsOfDirectory(FileManager,String) throws", аргументы: ["1":"@fs","2":String(decoding: try JSONEncoder().encode(папка), as: UTF8.self)], память: &память)
        #expect(try JSONDecoder().decode([String].self, from: Data(список.utf8)).contains(URL(fileURLWithPath: #filePath).lastPathComponent))
    }
    #if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
    @Test @available(macOS 27.3, *)
    func всеПринятыеНаследуемыеЕстьВРантайме() throws {
        var корень = URL(fileURLWithPath: #filePath)
        for _ in 0..<4 { корень.deleteLastPathComponent() }
        let файл = корень.appendingPathComponent("Привязки/Наследование/исходы.json")
        let группы = try JSONDecoder().decode([String: [String]].self, from: Data(contentsOf: файл))
        let обычные = try #require(группы["проверено без изоляции"])
        let главные = try #require(группы["проверено на MainActor"])
        let ключи = обычные + главные
        #expect(!ключи.isEmpty && Set(ключи).count == ключи.count)
        #expect(ключи.contains("AppKit.NSSlider.init(frame:Foundation.NSRect)"))
        #expect(ключи.contains("AppKit.NSSlider(NSSlider)->NSControl"))
        let каталог = КаталогAPI.общий
        let пропуски = ключи.filter { (try? каталог.ключВызова($0)) != $0 }
        let число = пропуски.count
        #expect(число == 0, "Первые пропуски \(пропуски.prefix(5))")
    }
    #endif

    @Test func общийКаталогMCPРазделяетПоискИДопуск() async throws {
        let сложение = "Swift.Int.+(Int,Int)"
        let вход = ["1":"17", "2":"25"]
        let разрешён = try СеансFUMA(разрешить: [сложение])
        let закрыт = try СеансFUMA(разрешить: [])
        let обычный = СеансFUMA()
        let ответ = await разрешён.вызвать(сложение, аргументы: вход)
        #expect(!ответ.ошибка && ответ.текст == "42")
        for сеанс in [обычный, закрыт] {
            let отказ = await сеанс.вызвать(сложение, аргументы: вход)
            #expect(отказ.ошибка && отказ.текст == "операция-недоступна")
        }
        let старый = await обычный.вызвать("каталог-функций", аргументы: [:])
        #expect(try JSONDecoder().decode([String].self, from: Data(старый.текст.utf8)) == СеансFUMA.операции)
        struct Запись: Decodable { let операция: String; let разрешена: Bool }
        struct Страница: Decodable { let функции: [Запись] }
        for (сеанс, допуск) in [(разрешён, true), (закрыт, false)] {
            let поиск = await сеанс.вызвать("каталог-функций", аргументы: ["префикс":сложение])
            let список = try JSONDecoder().decode(Страница.self, from: Data(поиск.текст.utf8))
            #expect(список.функции.count == 1)
            #expect(список.функции.first?.операция == сложение)
            #expect(список.функции.first?.разрешена == допуск)
        }
    }

    @Test func ссылкиДвухЖивыхСеансовMCPНезависимы() async throws {
        let создать = "AppKit.NSColor.init(srgbRed:CGFloat,green:CGFloat,blue:CGFloat,alpha:CGFloat)"
        let прочитать = "AppKit.NSColor.alphaComponent(NSColor)"
        let первый = try СеансFUMA(разрешить: [создать, прочитать])
        let второй = try СеансFUMA(разрешить: [создать, прочитать])
        for (сеанс, альфа) in [(первый, "0.25"), (второй, "0.75")] {
            let ответ = await сеанс.вызвать(создать, аргументы:
                ["1":"0", "2":"0", "3":"0", "4":альфа, "сохранить":"цвет"])
            #expect(!ответ.ошибка)
        }
        let вход = ["1":"@цвет"]
        let а = await первый.вызвать(прочитать, аргументы: вход)
        let б = await второй.вызвать(прочитать, аргументы: вход)
        #expect(а.текст == "0.25" && б.текст == "0.75")
        _ = await первый.вызвать("освободить-значение", аргументы: ["имя":"цвет"])
        let пропал = await первый.вызвать(прочитать, аргументы: вход)
        let остался = await второй.вызвать(прочитать, аргументы: вход)
        #expect(пропал.ошибка && пропал.текст == "неизвестная-ссылка")
        #expect(!остался.ошибка && остался.текст == "0.75")
    }

    @Test func виртуализацияИГраницаГостя() async {
        let сеанс = СеансFUMA()
        let поддержка = await сеанс.вызвать("Virtualization.VZVirtualMachine.isSupported()", аргументы: [:])
        #expect(!поддержка.ошибка && ["true","false"].contains(поддержка.текст))
        let отказ = await сеанс.вызвать("Linux.getppid()", аргументы: ["путь":"/"])
        #expect(отказ.ошибка && отказ.текст == "неверные-аргументы")
        let неизвестная = await сеанс.вызвать("Linux.execve()", аргументы: [:])
        #expect(неизвестная.ошибка && неизвестная.текст == "операция-недоступна")
    }
    @Test func размерТестовогоОкнаЧерезКаталог() async throws {
        _ = NSApplication.shared
        let окно = NSWindow(contentRect: CGRect(x: 0, y: 0, width: 400, height: 300),
                            styleMask: [.borderless], backing: .buffered, defer: true)
        let получить: @MainActor @Sendable () throws -> ОкноCodexAPI = {
            try ОкноCodexAPI(прочитать: { окно.frame }, установить: { размер in
                окно.setFrame(CGRect(origin: окно.frame.origin, size: размер), display: false)
            })
        }
        var память = ПамятьAPI()
        _ = try память.вызвать(["сохранить":"a"], получить)
        _ = try память.вызвать(["сохранить":"b"], получить)
        let ключ = "FUMA.Codex.resize(Window,Int,Int)"
        let ответ = try await КаталогAPI.общий.вызвать(ключ, аргументы:["1":"@a","2":"300","3":"200"], память:&память)
        #expect(окно.frame.size == CGSize(width: 300, height: 200))
        #expect(ответ.contains("совпало"))
        for имя in ["a", "b"] {
            do {
                _ = try await КаталогAPI.общий.вызвать(ключ, аргументы:["1":"@" + имя,"2":"222","3":"222"], память:&память)
                Issue.record("Повторная запись или устаревшая рамка")
            } catch let сбой as ПамятьAPI.Сбой {
                #expect(сбой.код == 5)
            }
        }
        #expect(окно.frame.size == CGSize(width: 300, height: 200))
    }

    @Test func привязкиОкнаДоступныБезЗапуска() throws {
        let ключи = ["FUMA.Codex.window()", "FUMA.Codex.frame(Window)", "FUMA.Codex.resize(Window,Int,Int)"]
        let исходник = try КаталогAPI.общий.перевести(ключи)
        #expect(исходник.contains("AXUIElementSetAttributeValue"))
        #expect(try !КаталогAPI.общий.перевести(["освободить-значение"]).contains("AXUIElement"))
    }

    @Test func дваИмениОдногоБлокаНеДопускаютПередачуСебе() throws {
        struct Блок: ~Copyable { let размер: Int }
        let общий = ВладелецAPI(Блок(размер: 2), длина: { $0.размер })
        let получить: @MainActor @Sendable () -> ВладелецAPI<Блок> = { общий }
        var память = ПамятьAPI()
        for имя in ["a", "b"] {
            _ = try память.вызвать(["сохранить": имя], получить)
        }
        let присоединить: @MainActor @Sendable (inout ВладелецAPI<Блок>, ВладелецAPI<Блок>) -> Void = { _, второй in
            _ = второй.передать()
        }
        let ключ = "CoreMedia.CMMutableDataBlockBuffer.+=(CMMutableDataBlockBuffer,CMMutableDataBlockBuffer) mutating"
        #expect(throws: ПамятьAPI.Отказ.аргументы) {
            try память.изменить(["1": "@a", "2": "@b"], присоединить, операция: ключ)
        }
        #expect(!общий.передано)
        #expect(общий.размер == 2)
    }

    @Test func передачаОтзываетСсылкуВКопииПамяти() throws {
        struct Ресурс: ~Copyable { let число: Int }
        var память = ПамятьAPI()
        let создать: @MainActor @Sendable () -> ВладелецAPI<Ресурс> = {
            ВладелецAPI(Ресурс(число: 7))
        }
        let взять: @MainActor @Sendable (ВладелецAPI<Ресурс>) -> Int = {
            $0.передать().число
        }
        _ = try память.вызвать(["сохранить": "a"], создать)
        var копия = память
        #expect(throws: ПамятьAPI.Отказ.занято) {
            try память.вызвать(["1": "@a", "сохранить": "a"], взять)
        }
        #expect(try память.вызвать(["1": "@a"], взять) == "7")
        _ = try память.вызвать(["сохранить": "a"], создать)
        #expect(throws: ПамятьAPI.Отказ.ссылка) {
            try копия.вызвать(["1": "@a"], взять)
        }
        #expect(try память.вызвать(["1": "@a"], взять) == "7")
    }

    @Test func некопируемыйРесурсОсвобождаетсяОдинРаз() throws {
        final class Счётчик { var освобождений = 0 }
        struct Ресурс: ~Copyable {
            let счётчик: Счётчик
            deinit { счётчик.освобождений += 1 }
        }
        var память = ПамятьAPI()
        let счётчик = Счётчик()
        let создать: @MainActor @Sendable () -> ВладелецAPI<Ресурс> = {
            ВладелецAPI(Ресурс(счётчик: счётчик))
        }
        _ = try память.вызвать(["сохранить": "buf"], создать)
        #expect(throws: ПамятьAPI.Отказ.занято) {
            try память.вызвать(["сохранить": "buf"], создать)
        }
        #expect(счётчик.освобождений == 0)
        _ = try память.освободить(["имя": "buf"])
        #expect(throws: ПамятьAPI.Отказ.ссылка) {
            try память.освободить(["имя": "buf"])
        }
        #expect(счётчик.освобождений == 1)
    }

    @Test func типыTransactionРазныхМодулей() throws {
        var каталог = КаталогAPI.общий
        let модули = ["StoreKit","SwiftUI"]
        // Изолированная проба компилятора. Операции магазина не вызываются.
        let выражение = "{ String(reflecting: Transaction.self) } as @Sendable () -> String"
        for модуль in модули {
            каталог.добавить(модуль + ".имя()", "String", выражение, { модуль })
        }
        let операции = модули.map { $0 + ".имя()" }
        let файлы = FileManager.default
        let папка = файлы.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try файлы.createDirectory(at: папка, withIntermediateDirectories: false)
        defer { try? файлы.removeItem(at: папка) }
        for режим in [false, true] {
            let набор = try каталог.исходники(операции, раздельно: режим)
            let пути = try набор.keys.sorted().map { имя in
                let файл = папка.appendingPathComponent(имя)
                try Data(набор[имя]!.utf8).write(to: файл)
                return файл.path
            }
            let компилятор = Process()
            компилятор.executableURL = URL(fileURLWithPath: "/usr/bin/swiftc")
            компилятор.arguments = ["-typecheck","-swift-version","6","-strict-concurrency=complete",
                                   "-warnings-as-errors"] + пути
            компилятор.environment = ["PATH":"/usr/bin:/bin","TMPDIR":папка.path,"HOME":папка.path]
            let поток = Pipe()
            компилятор.standardError = поток
            try компилятор.run()
            let ответ = String(decoding: поток.fileHandleForReading.readDataToEndOfFile(), as: UTF8.self)
            компилятор.waitUntilExit()
            #expect(компилятор.terminationReason == .exit)
            #expect(компилятор.terminationStatus == (режим ? 0 : 1))
            #expect(режим ? ответ.isEmpty : ответ.contains("ambiguous"))
        }
    }

    @Test func переводПоГруппамИмпортов() async throws {
        let флаг = #"{"id":"private","операция":"SpriteKit.SpriteView.DebugOptions.showsFPS()","аргументы":{"сохранить":"маска"}}"#
        let число = #"{"id":"2","операция":"Swift.Int.max()","аргументы":{}}"#
        let вход = [флаг, число, флаг, ""].joined(separator: "\n")
        let данные = try await обработать(вход, параметры: ["--перевести-вызовы-в-swift", "--файлы"])
        let файлы = try JSONDecoder().decode([String:String].self, from: данные)
        #expect(файлы.count == 3)
        let начало = try #require(файлы["main.swift"])
        #expect(!начало.contains("import SwiftUI"))
        #expect(начало.contains("try часть0(&память)\n    try часть1(&память)\n    try часть2(&память)"))
        let группа = try #require(файлы.values.first { $0.contains("import SpriteKit") })
        #expect(группа.contains("import SwiftUI"))
        #expect(группа.contains("func часть0") && группа.contains("func часть2"))
        #expect(!группа.contains("маска"))
    }

    @Test func переводСобытияСохраняетГраницыБезВходныхДанных() async throws {
        let вход = #"""
        {"событие":{"поля":{"значение":"81.12345"},"вызовы":[
          {"id":"пример-входа-6931","операция":"Swift.Double.squareRoot(Double)","аргументы":{"1":"$значение"}},
          {"id":"пример-ответа-6931","операция":"Swift.Double.squareRoot(Double)","аргументы":{"1":"$результат:1"}}
        ]}}
        """#.replacingOccurrences(of: "\n", with: "") + "\n"
        for варианты in [["--события"], ["--файлы", "--события"]] {
            let код = try await обработать(вход, параметры: ["--перевести-вызовы-в-swift"] + варианты)
            let исходники = варианты.contains("--файлы")
                ? try JSONDecoder().decode([String:String].self, from: код).values.joined(separator: "\n")
                : String(decoding: код, as: UTF8.self)
            #expect(исходники.contains("try начатьСобытие(&память"))
            #expect(исходники.contains("try закончитьСобытие(&память)"))
            #expect(!исходники.contains("81.12345"))
            #expect(!исходники.contains("пример-входа-6931"))
            #expect(!исходники.contains("пример-ответа-6931"))
        }
        let неверный = вход.replacingOccurrences(of: "$результат:1", with: "$результат:2")
        await #expect(throws: ПамятьAPI.Отказ.аргументы) {
            try await обработать(неверный, параметры: ["--перевести-вызовы-в-swift", "--события"])
        }
    }

    @Test func совместныеИмпортыПеревода() async throws {
        let запрос = #"{"id":"1","операция":"SpriteKit.SpriteView.DebugOptions.showsFPS()","аргументы":{"сохранить":"флаг"}}"#
        let код = String(decoding: try await обработать(запрос + "\n", параметры: ["--перевести-вызовы-в-swift"]), as: UTF8.self)
        for модуль in ["SpriteKit", "SwiftUI"] {
            #expect(код.components(separatedBy: "import " + модуль + "\n").count == 2)
        }
        #expect(!код.contains("import AppKit\n"))
    }

    @Test func переводИзСигнатур() async throws {
        let запрос = #"{"id":"private-id","операция":"simd.dot(SIMD3<Float>,SIMD3<Float>)","аргументы":{"1":"[1,2,3]","2":"[4,5,6]"}}"#
        let режим = ["--перевести-вызовы-в-swift"]
        let текст = String(decoding: try await обработать(запрос + "\n", параметры: режим), as: UTF8.self)
        #expect(текст.contains("simd.dot as @Sendable (SIMD3<Float>, SIMD3<Float>) -> Float"))
        #expect(!текст.contains("private-id"))
        #expect(!текст.contains("[1,2,3]"))
        for вход in ["", запрос, запрос + "\n{\n", запрос.replacingOccurrences(of: "simd.dot", with: "exit") + "\n"] {
            await #expect(throws: (any Error).self) { try await обработать(вход, параметры: режим) }
        }
    }

    @Test func освобождениеПамятиВнеАктораЗапрещеноКомпилятором() async throws {
        let запрос = #"{"id":"1","операция":"освободить-значение","аргументы":{"имя":"объект"}}"# + "\n"
        let код = try await обработать(запрос, параметры: ["--перевести-вызовы-в-swift"])
        let файлы = FileManager.default
        let папка = файлы.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try файлы.createDirectory(at: папка, withIntermediateDirectories: false)
        defer { try? файлы.removeItem(at: папка) }
        let исходник = папка.appendingPathComponent("main.swift")
        for режим in ["@MainActor", "nonisolated"] {
            let проба = """
            \(режим) func очистить(_ память: inout ПамятьAPI) throws {
                _ = try память.освободить(["имя":"объект"])
            }
            """
            try (код + Data(("\n" + проба).utf8)).write(to: исходник)
            let компилятор = Process()
            компилятор.executableURL = URL(fileURLWithPath: "/usr/bin/swiftc")
            компилятор.arguments = ["-typecheck", "-swift-version", "6", "-strict-concurrency=complete",
                                    "-warnings-as-errors", исходник.path]
            компилятор.environment = ["PATH":"/usr/bin:/bin", "HOME":папка.path, "TMPDIR":папка.path]
            let ошибки = Pipe()
            компилятор.standardError = ошибки
            try компилятор.run()
            let ответ = ошибки.fileHandleForReading.readDataToEndOfFile()
            компилятор.waitUntilExit()
            #expect(компилятор.terminationReason == .exit)
            if режим == "@MainActor" {
                #expect(компилятор.terminationStatus == 0 && ответ.isEmpty)
            } else {
                #expect(компилятор.terminationStatus == 1)
                let текст = String(decoding: ответ, as: UTF8.self)
                #expect(текст.contains("actor-isolated") && текст.contains("освободить"))
            }
        }
    }

    @Test func переводСохраняетПроверкуДоступности() async throws {
        let ключ = "Swift.Int128.max()"
        if #available(macOS 15.0, *) {
            let текст = try КаталогAPI.общий.перевести([ключ])
            #expect(текст.contains("if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *)"))
            #expect(текст.contains("try обработать(\"\(ключ)\") { _ in throw ПамятьAPI.Отказ.имя }"))
        } else {
            #expect(throws: (any Error).self) { try КаталогAPI.общий.перевести([ключ]) }
        }
    }

    @Test func изоляцияСохраняетсяПриПереводе() async throws {
        let запрос = #"{"id":"1","операция":"AppKit.NSCollectionView.elementKindSectionHeader()","аргументы":{}}"# + "\n"
        let код = try await обработать(запрос, параметры: ["--перевести-вызовы-в-swift"])
        let текст = String(decoding: код, as: UTF8.self)
        #expect(текст.contains("import AppKit"))
        #expect(текст.contains("@MainActor func часть0("))
        #expect(текст.contains("{ NSCollectionView.elementKindSectionHeader } as @MainActor @Sendable"))
        #expect(try await обмен(запрос).first?.результат != nil)
        var память = ПамятьAPI()
        let проверить: @MainActor @Sendable () -> Bool = {
            MainActor.preconditionIsolated()
            return true
        }
        #expect(try память.вызвать([:], проверить) == "true")
    }

    @Test func методыИСвойстваЧиселSwift() async throws {
        let ответы = try await обмен("""
        {"id":"1","операция":"Swift.Double.squareRoot(Double)","аргументы":{"1":"9"}}
        {"id":"2","операция":"Swift.Double.isLess(Double,Double)","аргументы":{"1":"4","2":"5"}}
        {"id":"3","операция":"Swift.UInt8.nonzeroBitCount(UInt8)","аргументы":{"1":"255"}}

        """)
        #expect(ответы.map(\.результат) == ["3", "true", "8"])
    }

    @Test func потокПослеОшибкиAPI() async throws {
        let запросы = #"""
        {"id":"1","операция":"Foundation.NSRegularExpression.Options.init()","аргументы":{"сохранить":"режим"}}
        {"id":"2","операция":"Foundation.NSRegularExpression.init(pattern:String,options:NSRegularExpression.Options) throws","аргументы":{"1":"\"[\"","2":"@режим","сохранить":"выражение"}}
        {"id":"3","операция":"Foundation.NSRegularExpression.numberOfCaptureGroups(NSRegularExpression)","аргументы":{"1":"@выражение"}}
        {"id":"4","операция":"Foundation.NSRegularExpression.init(pattern:String,options:NSRegularExpression.Options) throws","аргументы":{"1":"\"(а)(б)\"","2":"@режим","сохранить":"выражение"}}
        {"id":"5","операция":"Foundation.NSRegularExpression.numberOfCaptureGroups(NSRegularExpression)","аргументы":{"1":"@выражение"}}
        """# + "\n"
        let поток = try await обработать(запросы, параметры: ["--поток-нативных-вызовов"])
        let ответы = try поток.split(separator: 10).map { try JSONDecoder().decode(ОтветТеста.self, from: Data($0)) }
        try #require(ответы.count == 5)
        #expect(ответы[1].ошибка == "ошибка-api" && ответы[1].результат == nil)
        #expect(ответы[2].ошибка == "неизвестная-ссылка")
        #expect(ответы[3].ошибка == nil && ответы[4].результат == "2")
    }

    @Test func ожиданиеПроверяетАргументыИСохраняетРезультат() async throws {
        var память = ПамятьAPI()
        let удвоить: @MainActor @Sendable (Int) async throws -> Int = { число in
            await Task.yield()
            guard число >= 0 else { throw NSError(domain: "Тест", code: 7) }
            return число * 2
        }
        do {
            _ = try await память.ожидать(["1":"-1","сохранить":"число"], удвоить)
            Issue.record("Ожидался отказ асинхронной функции")
        } catch let сбой as ПамятьAPI.Сбой {
            #expect(сбой.домен == "Тест" && сбой.код == 7)
        }
        _ = try await память.ожидать(["1":"3","сохранить":"число"], удвоить)
        do {
            _ = try await память.ожидать(["1":"-1","сохранить":"число"], удвоить)
            Issue.record("Занятое имя должно остановить вызов до исполнения")
        } catch ПамятьAPI.Отказ.занято {}
        #expect(try await память.ожидать(["1":"@число"], удвоить) == "12")
    }

    @Test func арифметическиеОшибкиДоВызова() throws {
        var память = ПамятьAPI()
        // Безопасная подмена позволяет увидеть пропущенную проверку без аварии процесса.
        for (знак,a,b) in [("+",127,1),("-", -128,1),("*",100,2),("/",1,0),("%",1,0),("/",-128,-1),("%",-128,-1)] {
            #expect(throws: ПамятьAPI.Отказ.аргументы) {
                try память.вызвать(["1":String(a),"2":String(b)], { (a: Int8, _: Int8) in a },
                                   операция: "Swift.Int8." + знак + "(Int8,Int8)")
            }
        }
        #expect(throws: ПамятьAPI.Отказ.аргументы) {
            try память.вызвать(["1":"-128"], { (a: Int8) in a }, операция:"Swift.Int8.-(Int8)")
        }
    }

    @Test func чтениеНеобязательнойЯчейки() throws {
        var память = ПамятьAPI()
        _ = try память.вызвать(["сохранить":"есть"], { Optional(42) })
        _ = try память.вызвать(["сохранить":"нет"], { Int?.none })
        let число: @MainActor @Sendable (Int) -> Int = { $0 }
        #expect(try память.вызвать(["1":"@!есть"], число) == "42")
        #expect(throws: ПамятьAPI.Отказ.тип) { try память.вызвать(["1":"@есть"], число) }
        #expect(throws: ПамятьAPI.Отказ.тип) { try память.вызвать(["1":"@!есть"], { (x: UInt) in x }) }
        #expect(throws: ПамятьAPI.Отказ.ссылка) { try память.вызвать(["1":"@!чужое"], число) }
        #expect(throws: ПамятьAPI.Отказ.аргументы) { try память.вызвать(["1":"@!нет"], число) }
        #expect(throws: ПамятьAPI.Отказ.аргументы) {
            try память.изменить(["1":"@!есть"], { (x: inout Int) in x = 0 })
        }
        #expect(try память.вызвать(["1":"@!есть"], число) == "42")
    }

    @Test func байтыCoreFoundation() throws {
        var память = ПамятьAPI()
        let байты: @MainActor @Sendable (CFData) -> [UInt8] = { Array($0 as Data) }
        #expect(try память.вызвать(["1":#""AP8=""#], байты) == "[0,255]")
        #expect(try память.вызвать(["1":"\"\""], байты) == "[]")
        for текст in [#""%!?""#, "null", "[0,255]"] {
            #expect(throws: ПамятьAPI.Отказ.аргументы) { try память.вызвать(["1":текст], байты) }
        }
    }

    @Test func литералыCoreFoundation() throws {
        var память = ПамятьAPI()
        let размер: @MainActor @Sendable (CFDictionary) -> Int = { CFDictionaryGetCount($0) }
        #expect(try память.вызвать(["1":#"{"ширина":17,"высота":9}"#], размер) == "2")
        #expect(throws: ПамятьAPI.Отказ.аргументы) { try память.вызвать(["1":"[]"], размер) }
        #expect(try память.вызвать(["1":#""ёж""#], { (x: CFString) in x as String }) == #""ёж""#)
    }

    @Test func границыИДелителиВектора() throws {
        var память = ПамятьAPI()
        let чтение: @MainActor @Sendable (SIMD4<Int32>, Int) -> Int = { _, i in i }
        let индекс = "Swift.SIMD4<Int32>.subscript(SIMD4<Int32>,Int)"
        for i in [-1, 4] {
            #expect(throws: ПамятьAPI.Отказ.аргументы) {
                try память.вызвать(["1":"[1,2,3,4]","2":String(i)], чтение, операция:индекс)
            }
        }
        let ключ = "Swift.SIMD4<Int32>./(SIMD4<Int32>,SIMD4<Int32>)"
        let пара: @MainActor @Sendable (SIMD4<Int32>, SIMD4<Int32>) -> Bool = { _, _ in true }
        for правое in ["[1,1,1,0]", "[1,-1,1,1]"] {
            #expect(throws: ПамятьAPI.Отказ.аргументы) {
                try память.вызвать(["1":"[1,-2147483648,3,4]","2":правое], пара, операция:ключ)
            }
        }
        #expect(throws: ПамятьAPI.Отказ.аргументы) {
            try память.вызвать(["1":"5","2":"[1,0,3,4]"], { (_:Int32, _:SIMD4<Int32>) in true },
                               операция:"Swift.SIMD4<Int32>.%(Int32,SIMD4<Int32>)")
        }
        #expect(throws: ПамятьAPI.Отказ.аргументы) {
            try память.вызвать(["1":"[1,2,3,4]","2":"0"], { (_:SIMD4<Int32>, _:Int32) in true },
                               операция:"Swift.SIMD4<Int32>./(SIMD4<Int32>,Int32)")
        }
    }

    @Test func размерыЧастейИтератора() throws {
        var память = ПамятьAPI()
        typealias Шаги = IndexingIterator<[Int]>
        _ = try память.вызвать(["сохранить":"ход"], { [5,6].makeIterator() })
        let тип = "IndexingIterator<Array<Int>>"
        let начало = "Swift." + тип + "."
        for метод in ["suffix", "dropLast"] {
            #expect(throws: ПамятьAPI.Отказ.аргументы) {
                try память.вызвать(["1":"@ход","2":"-1"], { (_: Шаги, _: Int) in true },
                                   операция:начало + метод + "(" + тип + ",Int)")
            }
        }
        #expect(throws: ПамятьAPI.Отказ.аргументы) {
            try память.вызвать(["1":"@ход","2":"5","3":"-1","4":"true"],
                               { (_: Шаги, _: Int, _: Int, _: Bool) in true },
                               операция:начало + "split(" + тип + ",Int,Int,Bool)")
        }
    }

    @Test func перемещениеИУдалениеВСрезе() throws {
        var память = ПамятьAPI()
        _ = try память.вызвать(["сохранить":"часть"], { Slice(base: [7,8,9,10], bounds: 2..<4) })
        let тип = "Slice<Array<Int>>"
        let проверить: @MainActor @Sendable (Slice<[Int]>, Int) -> Bool = { _, _ in true }
        for (метод, аргумент, i) in [("index","after:Int",4), ("index","before:Int",2),
                                     ("removeFirst","Int",3), ("removeLast","Int",-1), ("remove","Int",1)] {
            #expect(throws: ПамятьAPI.Отказ.аргументы) {
                try память.вызвать(["1":"@часть","2":String(i)], проверить,
                                   операция:"Swift." + тип + "." + метод + "(" + тип + "," + аргумент + ")")
            }
        }
        let пара: @MainActor @Sendable (Slice<[Int]>, Int, Int) -> Bool = { _, _, _ in true }
        for (метод, i, j) in [("index",3,Int.max), ("distance",1,4), ("insert",7,5)] {
            #expect(throws: ПамятьAPI.Отказ.аргументы) {
                try память.вызвать(["1":"@часть","2":String(i),"3":String(j)], пара,
                                   операция:"Swift." + тип + "." + метод + "(" + тип + ",Int,Int)")
            }
        }
    }

    @Test func границыБазыИВложенногоСреза() throws {
        var память = ПамятьAPI()
        let база = [7, 8, 9, 10][1...]
        _ = try память.вызвать(["сохранить":"база"], { база })
        let ключ = "Swift.Slice<ArraySlice<Int>>.init(base:ArraySlice<Int>,bounds:Range<Int>)"
        let создать: @MainActor @Sendable (ArraySlice<Int>, Range<Int>) -> Bool = { _, _ in true }
        for границы in ["[0,2]", "[2,5]"] {
            #expect(throws: ПамятьAPI.Отказ.аргументы) {
                try память.вызвать(["1":"@база","2":границы], создать, операция:ключ)
            }
        }
        #expect(try память.вызвать(["1":"@база","2":"[4,4]"], создать, операция:ключ) == "true")
        _ = try память.вызвать(["сохранить":"часть"], { Slice(base: база, bounds: 2..<4) })
        #expect(throws: ПамятьAPI.Отказ.аргументы) {
            try память.вызвать(["1":"@часть","2":"1"], { (_: Slice<ArraySlice<Int>>, i: Int) in i },
                               операция:"Swift.Slice<ArraySlice<Int>>.subscript(Slice<ArraySlice<Int>>,Int)")
        }
    }

    @Test func границыСрезаПоИсходнымИндексам() throws {
        var память = ПамятьAPI()
        _ = try память.вызвать(["сохранить":"срез"], { [10, 20, 30, 40][2...] })
        // Заглушка позволяет проверить отказ до входа в функцию без аварии процесса.
        let вызов: @MainActor @Sendable (ArraySlice<Int>, Int) -> Int = { _, i in i }
        for (метод, аргумент, значение) in [
            ("subscript","Int",1), ("subscript","Int",4), ("prefix","through:Int",4),
            ("prefix","upTo:Int",1), ("suffix","from:Int",5),
            ("prefix","Int",-1), ("suffix","Int",-1), ("dropFirst","Int",-1), ("dropLast","Int",-1)
        ] {
            let ключ = "Swift.ArraySlice<Int>.\(метод)(ArraySlice<Int>,\(аргумент))"
            #expect(throws: ПамятьAPI.Отказ.аргументы) {
                try память.вызвать(["1":"@срез","2":String(значение)], вызов, операция: ключ)
            }
        }
        for метод in ["prefix(ArraySlice<Int>,upTo:Int)", "suffix(ArraySlice<Int>,from:Int)"] {
            #expect(try память.вызвать(["1":"@срез","2":"4"], вызов, операция:"Swift.ArraySlice<Int>." + метод) == "4")
        }
        #expect(throws: ПамятьAPI.Отказ.аргументы) {
            try память.вызвать(["1":"@срез","2":"[0,2]"], { (_: ArraySlice<Int>, _: Range<Int>) in false },
                               операция:"Swift.ArraySlice<Int>.subscript(ArraySlice<Int>,Range<Int>)")
        }
    }

    @Test func размерИндексаКоллекции() throws {
        var память = ПамятьAPI()
        _ = try память.вызвать(["сохранить":"один"], { IndexPath(index: 1) })
        for имя in ["item", "section"] {
            let ключ = "AppKit.IndexPath." + имя + "(Foundation.IndexPath)"
            #expect(throws: ПамятьAPI.Отказ.аргументы) {
                try память.вызвать(["1":"@один"], { (путь: IndexPath) in путь.count }, операция: ключ)
            }
        }
    }

    @Test func изменениеВЯчейке() throws {
        var память = ПамятьAPI()
        _ = try память.вызвать(["сохранить":"число"], { 3 })
        let прибавить: @MainActor @Sendable (inout Int, Int) -> Int = { число, слагаемое in
            число += слагаемое
            return число
        }
        for вход in [["1":"3","2":"1"],["1":"@число","2":"false"]] {
            #expect(throws: ПамятьAPI.Отказ.аргументы) { try память.изменить(вход, прибавить) }
        }
        #expect(throws: ПамятьAPI.Отказ.занято) {
            try память.изменить(["1":"@число","2":"1","сохранить":"число"], прибавить)
        }
        #expect(try память.изменить(["1":"@число","2":"4"], прибавить) == "7")
        let частичный: @MainActor @Sendable (inout Int) throws -> Void = { число in
            число += 1
            throw NSError(domain:"пример", code:7)
        }
        #expect(throws: ПамятьAPI.Сбой.self) { try память.изменить(["1":"@число"], частичный) }
        #expect(try память.вызвать(["1":"@число"], { (число: Int) in число }) == "8")
    }

    @Test func действиеБезРезультата() throws {
        var память = ПамятьAPI()
        var счёт = 0
        let выполнить: @MainActor @Sendable (Int) -> Void = { счёт += $0 }
        for вход in [["1":"1", "сохранить":"нет"], ["1":"false"], ["1":"1", "2":"0"]] {
            #expect(throws: ПамятьAPI.Отказ.аргументы) { try память.вызвать(вход, выполнить) }
        }
        #expect(счёт == 0)
        #expect(try память.вызвать(["1":"1"], выполнить) == "null")
        #expect(счёт == 1)
    }

    @Test func составныеСсылки() throws {
        struct Объект { let номер: Int }
        var память = ПамятьAPI()
        _ = try память.вызвать(["сохранить":"а"], { Объект(номер: 1) })
        _ = try память.вызвать(["сохранить":"б"], { Объект(номер: 2) })
        let номера: @Sendable ([Объект]) -> [Int] = { $0.map(\.номер) }
        #expect(try память.вызвать(["1":#"@["б","а","б"]"#], номера) == "[2,1,2]")
        #expect(try память.вызвать(["1":"@[]"], номера) == "[]")
        #expect(try память.вызвать(["1":#"@{"x":"б"}"#], { (словарь: [String:Объект]) in словарь["x"]?.номер }) == "2")
        let опция: @Sendable (Объект?) -> Int? = { $0?.номер }
        #expect(try память.вызвать(["1":"@?а"], опция) == "1")
        #expect(try память.вызвать(["1":"null"], опция) == "null")
        #expect(throws: ПамятьAPI.Отказ.тип) { try память.вызвать(["1":"@а"], опция) }
        #expect(throws: ПамятьAPI.Отказ.аргументы) { try память.вызвать(["1":"@[1]"], номера) }
        #expect(throws: ПамятьAPI.Отказ.ссылка) { try память.вызвать(["1":#"@["нет"]"#], номера) }
        #expect(throws: ПамятьAPI.Отказ.тип) {
            try память.вызвать(["1":#"@["а"]"#], { (числа: [Int]) in числа.count })
        }
    }

    @Test func пределИТипПамяти() throws {
        var память = ПамятьAPI()
        let число: @Sendable () -> Int = { 1 }
        for индекс in 0..<256 {
            _ = try память.вызвать(["сохранить": String(индекс)], число)
        }
        #expect(throws: ПамятьAPI.Отказ.предел) {
            try память.вызвать(["сохранить": "ещё"], число)
        }
        _ = try память.освободить(["имя": "0"])
        let пусто: @Sendable () -> String? = { nil }
        _ = try память.вызвать(["сохранить": "пусто"], пусто)
        let проверить: @Sendable (String?) -> Bool = { $0 == nil }
        #expect(try память.вызвать(["1": "@пусто"], проверить) == "true")
        #expect(throws: ПамятьAPI.Отказ.тип) {
            try память.вызвать(["1": "@пусто"], { (строка: String) in строка.count })
        }
    }

    @Test func памятьМеждуВызовами() async throws {
        let сохранить = #"{"id":"1","операция":"Swift.String.utf8(String)","аргументы":{"1":"\"ё😀\"","сохранить":"байты"}}"#
        let длина = #"{"id":"2","операция":"Swift.String.UTF8View.count(String.UTF8View)","аргументы":{"1":"@байты"}}"#
        let другой = длина.replacingOccurrences(of: "UTF8View", with: "UTF16View")
        let освободить = #"{"id":"3","операция":"освободить-значение","аргументы":{"имя":"байты"}}"#
        let строки = [сохранить, сохранить, другой, длина, освободить, длина, сохранить]
        let ответы = try await обмен(строки.joined(separator: "\n") + "\n")
        #expect(ответы.map(\.результат) == ["\"@байты\"", nil, nil, "6", "true", nil, "\"@байты\""])
        #expect(ответы.compactMap(\.ошибка) == ["имя-занято", "тип-ссылки", "неизвестная-ссылка"])
        #expect(try await обмен(длина + "\n").first?.ошибка == "неизвестная-ссылка")
        let безИмени = сохранить.replacingOccurrences(of: #","сохранить":"байты""#, with: "")
        #expect(try await обмен(безИмени + "\n").first?.ошибка == "нужно-сохранить")
    }

    @Test func значенияFoundation() async throws {
        let ответы = try await обмен(#"""
        {"id":"1","операция":"Foundation.Date.init(timeIntervalSince1970:TimeInterval)","аргументы":{"1":"978307200"}}
        {"id":"2","операция":"Foundation.Data.count(Data)","аргументы":{"1":"\"AQID\""}}
        {"id":"3","операция":"Foundation.UUID.init(uuidString:String)","аргументы":{"1":"\"xyz\""}}
        {"id":"4","операция":"Foundation.URL.init(string:String,relativeTo:URL?)","аргументы":{"1":"\"https://example.org/a\"","2":"null"}}

        """#)
        #expect(ответы.map(\.результат) == ["0", "3", "null", "\"https://example.org/a\""])
    }

    @Test func конструкторыИСтроки() async throws {
        let ответы = try await обмен(#"""
        {"id":"1","операция":"Swift.Int.init(String)","аргументы":{"1":"\"42\""}}
        {"id":"2","операция":"Swift.Int.init(String)","аргументы":{"1":"\"сорок два\""}}
        {"id":"3","операция":"Swift.Int.init(String)","аргументы":{"1":"42"}}
        {"id":"4","операция":"Swift.Int.init(exactly:Double)","аргументы":{"1":"1.25"}}
        {"id":"5","операция":"Swift.String.uppercased(String)","аргументы":{"1":"\"ёж\""}}
        {"id":"6","операция":"CoreGraphics.CGRect.init(x:Int,y:Int,width:Int,height:Int)","аргументы":{"1":"1","2":"2","3":"3","4":"4"}}

        """#)
        #expect(ответы.map(\.результат) == ["42", "null", nil, "null", "\"ЁЖ\"", "[[1,2],[3,4]]"])
        #expect(ответы[2].ошибка == "неверные-аргументы")
    }

    @Test func геометрияОкна() async throws {
        let ответы = try await обмен("""
        {"id":"1","операция":"CoreGraphics.CGRect.contains(CGRect,CGPoint)","аргументы":{"1":"[[1,2],[3,4]]","2":"[2,4]"}}
        {"id":"2","операция":"CoreGraphics.CGRect.offsetBy(CGRect,CGFloat,CGFloat)","аргументы":{"1":"[[1,2],[3,4]]","2":"8","3":"-1"}}
        {"id":"3","операция":"CoreGraphics.CGRect.width(CGRect)","аргументы":{"1":"[1,2]"}}

        """)
        #expect(ответы.map(\.результат) == ["true", "[[9,1],[3,4]]", nil])
        #expect(ответы.last?.ошибка == "неверные-аргументы")
    }

    @Test func сведенияОПроцессе() async throws {
        let ответы = try await обмен("""
        {"id":"1","операция":"Darwin.getpid()","аргументы":{}}
        {"id":"2","операция":"Darwin.getpagesize()","аргументы":{}}

        """)
        #expect(ответы.map(\.результат) == [String(getpid()), String(getpagesize())])
    }

    @Test func системныеЧасы() async throws {
        let до = mach_continuous_time()
        let ответы = try await обмен("""
        {"id":"1","операция":"Darwin.mach_continuous_time()","аргументы":{"1":"0"}}
        {"id":"2","операция":"Darwin.mach_continuous_time()","аргументы":{}}

        """)
        let после = mach_continuous_time()
        #expect(ответы.first?.ошибка == "неверные-аргументы")
        let такты = try #require(UInt64(ответы.last?.результат ?? ""))
        #expect((до...после).contains(такты))
    }

    @Test func каталогИВызовПривязки() async throws {
        let ответы = try await обмен("""
        {"id":"0","операция":"каталог-функций","аргументы":{"префикс":"simd.dot("}}
        {"id":"1","операция":"simd.dot(SIMD3<Float>,SIMD3<Float>)","аргументы":{"1":"[1,2]","2":"[4,5,6]"}}
        {"id":"2","операция":"simd.dot(SIMD3<Float>,SIMD3<Float>)","аргументы":{"1":"[1,2,3]","2":"[4,5,6]"}}
        {"id":"3","операция":"каталог-функций","аргументы":{"начало":"-1"}}

        """)
        #expect(ответы.map(\.id) == ["0", "1", "2", "3"])
        #expect(ответы.map(\.ошибка) == [nil, "неверные-аргументы", nil, "неверные-аргументы"])
        #expect(ответы.allSatisfy { $0.процесс == getpid() })
        #expect(ответы.first?.результат?.contains("simd.dot(SIMD3<Float>,SIMD3<Float>)") == true)
        #expect(ответы.first { $0.id == "2" }?.результат == "32")
    }

    let первый = #"{"id":"a","операция":"тип-содержимого","аргументы":{"расширение":"png"}}"#
    let второй = #"{"id":"b","операция":"тип-содержимого","аргументы":{"расширение":"jpg"}}"#

    @Test func переводТипаСодержимогоИспользуетОбщееОпределение() throws {
        let каталог = КаталогAPI.общий
        let min = "Swift.min<Int>(Int,Int)"
        for раздельно in [false, true] {
            let файлы = try каталог.исходники(["тип-содержимого", min, "тип-содержимого"], раздельно: раздельно)
            let исходник = try #require(файлы["main.swift"])
            #expect(исходник.components(separatedBy: текстТипаСодержимогоAPI).count == 2)
            let вызовы = файлы.values.joined().components(separatedBy: #"try обработать("тип-содержимого", определитьТипСодержимого)"#)
            #expect(вызовы.count == 3)
            let обычный = try каталог.исходники([min], раздельно: раздельно)
            #expect(обычный.values.allSatisfy { !$0.contains("ОтказТипаСодержимого") })
        }
    }

    @Test func дваВызоваВОдномПроцессе() async throws {
        let ответы = try await обмен(первый + "\n" + второй + "\n")
        #expect(ответы.map(\.id) == ["a", "b"])
        #expect(ответы.map(\.результат) == ["image/png", "image/jpeg"])
        #expect(ответы.map(\.процесс) == [getpid(), getpid()])
        #expect(ответы.allSatisfy { $0.ошибка == nil })
    }

    @Test func отказНеПрерываетПоток() async throws {
        let неизвестная = #"{"id":"x","операция":"другая","аргументы":{}}"#
        let неверные = #"{"id":"y","операция":"тип-содержимого","аргументы":{"путь":"a.png"}}"#
        let ответы = try await обмен([неизвестная, неверные, "{", String(repeating: "a", count: 8000), первый, второй].joined(separator: "\n"))
        #expect(ответы.map(\.id) == ["x", "y", nil, nil, "a", nil])
        #expect(ответы.map(\.ошибка) == ["неизвестная-операция", "неверные-аргументы", "неверный-запрос", "превышен-размер", nil, "незавершённый-запрос"])
        #expect(ответы.compactMap(\.результат) == ["image/png"])
    }

    @Test func неверныйОбычныйВызовНеПрерываетПотокСобытий() async throws {
        let число = "Swift.Double.squareRoot(Double)"
        let событие = """
        {"событие":{"поля":{},"вызовы":[{"id":"событие","операция":"\(число)","аргументы":{"1":"81"}}]}}
        """
        let длиннаяСтрока = String(repeating: "{", count: 4097)
        let вход = [первый, "{", #"{"id":"без-операции","аргументы":{}}"#, длиннаяСтрока,
                    событие, второй, ""].joined(separator: "\n")
        let режим = ["--поток-нативных-вызовов", "--события"]
        let ответы = try await обмен(вход, параметры: режим)
        #expect(ответы.map(\.id) == ["a", nil, nil, nil, "событие", "b"])
        #expect(ответы.map(\.ошибка) == [nil, "неверный-запрос", "неверный-запрос", "превышен-размер", nil, nil])
        #expect(ответы.map(\.результат) == ["image/png", nil, nil, nil, "9", "image/jpeg"])
        #expect(ответы.allSatisfy { $0.процесс == getpid() })

        let неверноеСобытие = "{\"событие\":null}\n" + второй + "\n"
        await #expect(throws: DecodingError.self) {
            try await обмен(неверноеСобытие, параметры: режим)
        }
        for флаги in [[], ["--файлы"]] {
            await #expect(throws: КаталогAPI.Отказ.аргументы) {
                try await обмен(вход, параметры: ["--перевести-вызовы-в-swift"] + флаги + ["--события"])
            }
        }
    }

    @Test func пустойПотокИСмешанныеРежимы() async throws {
        #expect(try await обмен("").isEmpty)
        await #expect(throws: ОшибкаКомандногоИсполнения.аргументы) {
            try await обмен("", параметры: ["--поток-нативных-вызовов", "--выполнить-оператор"])
        }
    }
}

@Test @MainActor func эталонТекстаВызоваКаталогаAPI() throws {
    var каталог = КаталогAPI.общий
    let выражение = "{ $0 } as @Sendable (Int) -> Int"
    каталог.добавить("Sample.read", "Int", выражение, { (значение: Int) in значение },
        импорт: "Dispatch", зависимости: ["Swift"])
    каталог.добавитьИзменение("Sample.change", "Int",
        "{ $0 += 1; return $0 } as @Sendable (inout Int) -> Int",
        { (значение: inout Int) in значение += 1; return значение })
    каталог.добавитьОжидание("Sample.wait", "Int", выражение,
        { (значение: Int) async in значение }, начинаяСMacOS: "27.3",
        условиеApple: "macOS 27.3, iOS 27.3")
    каталог.добавитьСПредставлением("Sample.view", "Int", выражение,
        { (значение: Int) in значение }, "{ String($0) }", { (значение: Int) in String(значение) })
    каталог.добавитьНедоступную("Sample.unavailable")
    let толькоЧтение = try каталог.перевести(["Sample.read"])
    let импорты = толькоЧтение.split(separator: "\n").prefix { !$0.hasPrefix("@MainActor") }
    #expect(импорты.contains("import Dispatch"))
    #expect(импорты.contains("import Swift"))
    #expect(!импорты.contains("import Sample"))
    let ключи = ["Sample.read", "Sample.change", "Sample.wait", "Sample.view", "Sample.unavailable"]
    let перевод = try каталог.перевести(ключи)
    guard let начало = перевод.range(of: "@MainActor func часть0(_ память: inout ПамятьAPI) async throws {"),
          let конец = перевод[начало.upperBound...].range(of: "\n}\n") else {
        Issue.record("В переводе отсутствует полное тело части")
        return
    }
    let ожидается = """
    @MainActor func часть0(_ память: inout ПамятьAPI) async throws {
        try выполнить(&память, "Sample.read", { $0 } as @Sendable (Int) -> Int)
        try выполнитьИзменение(&память, "Sample.change", { $0 += 1; return $0 } as @Sendable (inout Int) -> Int)
        if #available(macOS 27.3, iOS 27.3, *) {
            try await выполнитьОжидание(&память, "Sample.wait", { $0 } as @Sendable (Int) -> Int)
        } else {
            try обработать("Sample.wait") { _ in throw ПамятьAPI.Отказ.имя }
        }
        try обработать("Sample.view") { args in try вызватьСПредставлением(&память, "Sample.view", args, { $0 } as @Sendable (Int) -> Int, { String($0) }) }
        try обработать("Sample.unavailable") { _ in throw ПамятьAPI.Отказ.имя }
    }
    """
    #expect(Data(перевод[начало.lowerBound..<перевод.index(before: конец.upperBound)].utf8) == Data(ожидается.utf8))
    #expect(throws: КаталогAPI.Отказ.имя) { try каталог.перевести(["Sample.unknown"]) }
}
