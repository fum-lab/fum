import AppKit
import SpriteKit
import SwiftUI
import CoreGraphics
import Darwin
import Foundation

func проверитьЦелые<T: FixedWidthInteger>(_ тип: T.Type, отказ: (String, [String:String]) throws -> Void,
                                                  _ вызвать: (String, [String: String]) throws -> String) throws -> Set<String> {
    let имя = String(describing: тип)
    let начало = "Swift." + имя + "."
    var ключи = Set<String>()
    func сверить(_ знак: String, _ вход: [String:String], _ ответ: String, изменение: Bool = false) throws {
        let ключ = начало + знак + "(" + имя + (вход["2"] == nil ? "" : "," + имя) + ")" + (изменение ? " mutating" : "")
        ключи.insert(ключ)
        guard try вызвать(ключ, вход) == ответ else { throw Отказ(причина: ключ) }
    }
    let обычные: [(String, (T,T) -> T, T, T)] = [
        ("+", { $0 + $1 }, T.max, 1), ("-", { $0 - $1 }, T.min, 1),
        ("*", { $0 * $1 }, T.max, 2), ("/", { $0 / $1 }, 1, 0), ("%", { $0 % $1 }, 1, 0)
    ]
    let пара = "(" + имя + "," + имя + ")"
    for (знак, действие, a, b) in обычные {
        let результат = String(действие(7, 3))
        try сверить(знак, ["1":"7","2":"3"], результат)
        try отказ(начало + знак + пара, ["1":String(a),"2":String(b),"сохранить":"целое"])
        try сверить("+", ["1":String(a), "сохранить":"целое"], #""@целое""#)
        try отказ(начало + знак + "=" + пара + " mutating", ["1":"@целое","2":String(b)])
        try сверить("+", ["1":"@целое"], String(a))
        _ = try вызвать("освободить-значение", ["имя":"целое"])
        try сверить("+", ["1":"7","сохранить":"целое"], #""@целое""#)
        try сверить(знак + "=", ["1":"@целое","2":"3"], "null", изменение: true)
        try сверить("+", ["1":"@целое"], результат)
        _ = try вызвать("освободить-значение", ["имя":"целое"])
    }
    if T.isSigned {
        try сверить("-", ["1":"7"], "-7")
        try отказ(начало + "-(" + имя + ")", ["1":String(T.min)])
        for знак in ["/","%"] {
            try отказ(начало + знак + пара, ["1":String(T.min),"2":"-1"])
        }
    }
    let операции: [(String, (T,T) -> T)] = [
        ("&+", { $0 &+ $1 }), ("&-", { $0 &- $1 }), ("&*", { $0 &* $1 }),
        ("&<<", { $0 &<< $1 }), ("&>>", { $0 &>> $1 }),
        ("&", { $0 & $1 }), ("|", { $0 | $1 }), ("^", { $0 ^ $1 })
    ]
    for (знак, действие) in операции {
        let левое = знак == "&-" ? T.min : T.max
        let правое = T(3)
        let результат = String(действие(левое, правое))
        try сверить(знак, ["1":String(левое), "2":String(правое)], результат)
        try сверить("&+", ["1":String(левое), "2":"0", "сохранить":"целое"], #""@целое""#)
        try сверить(знак + "=", ["1":"@целое", "2":String(правое)], "null", изменение: true)
        try сверить("&+", ["1":"@целое", "2":"0"], результат)
        _ = try вызвать("освободить-значение", ["имя":"целое"])
    }
    try сверить("~", ["1":String(T.max)], String(~T.max))
    for (a,b) in [(T.min,T.max), (T.max,T.min), (T.max,T.max)] {
        for (знак, результат) in [("==",a==b), ("!=",a != b), ("<",a<b), ("<=",a<=b), (">",a>b), (">=",a>=b)] {
            try сверить(знак, ["1":String(a),"2":String(b)], String(результат))
        }
    }
    return ключи
}

func проверитьФлаги(_ вызвать: (String, [String: String]) throws -> String) throws -> Set<String> {
    let флаги: [(String, [(String, Int)])] = [
        ("SpriteView.Options", [
            ("allowsTransparency", SpriteView.Options.allowsTransparency.rawValue),
            ("ignoresSiblingOrder", SpriteView.Options.ignoresSiblingOrder.rawValue),
            ("shouldCullNonVisibleNodes", SpriteView.Options.shouldCullNonVisibleNodes.rawValue)
        ]),
        ("SpriteView.DebugOptions", [
            ("showsDrawCount", SpriteView.DebugOptions.showsDrawCount.rawValue),
            ("showsFPS", SpriteView.DebugOptions.showsFPS.rawValue),
            ("showsFields", SpriteView.DebugOptions.showsFields.rawValue),
            ("showsNodeCount", SpriteView.DebugOptions.showsNodeCount.rawValue),
            ("showsPhysics", SpriteView.DebugOptions.showsPhysics.rawValue),
            ("showsQuadCount", SpriteView.DebugOptions.showsQuadCount.rawValue)
        ])
    ]
    var ключи: Set<String> = []
    for (тип, константы) in флаги {
        func сверить(_ операция: String, _ входы: [String:String], _ ответ: String) throws {
            let ключ = "SpriteKit." + тип + "." + операция
            ключи.insert(ключ)
            guard try вызвать(ключ, входы) == ответ else { throw Отказ(причина: ключ) }
        }
        func сверитьБиты(_ операция: String, _ входы: [String:String], _ биты: Int) throws {
            var запрос = входы
            запрос["сохранить"] = "маска"
            try сверить(операция, запрос, #""@маска""#)
            try сверить("rawValue(" + тип + ")", ["1":"@маска"], String(биты))
            try сверить("isEmpty(" + тип + ")", ["1":"@маска"], String(биты == 0))
            _ = try вызвать("освободить-значение", ["имя":"маска"])
        }
        for (имя, биты) in константы { try сверитьБиты(имя + "()", [:], биты) }
        try сверитьБиты("init()", [:], 0)
        try сверить("init(rawValue:Int)", ["1":"3","сохранить":"набор"], #""@набор""#)
        try сверить("init(rawValue:Int)", ["1":"1","сохранить":"бит"], #""@бит""#)
        let пара = "(" + тип + "," + тип + ")"
        let входы = ["1":"@набор","2":"@бит"]
        for (имя, биты) in [("intersection",1), ("union",3), ("subtracting",2), ("symmetricDifference",2)] {
            try сверитьБиты(имя + пара, входы, биты)
        }
        for (имя, ответ) in [("contains",true), ("isDisjoint",false), ("isStrictSubset",false),
                             ("isStrictSuperset",true), ("isSubset",false), ("isSuperset",true)] {
            try сверить(имя + пара, входы, String(ответ))
        }
        for имя in ["набор","бит"] { _ = try вызвать("освободить-значение", ["имя":имя]) }
    }
    return ключи
}

struct СбойAPI: Decodable, Equatable {
    let домен: String
    let код: Int
}

struct Ответ: Decodable {
    let сбой: СбойAPI?
    let id: String
    let процесс: Int32
    let результат: String?
    let ошибка: String?
}
struct Запись: Decodable {
    let операция: String
    let возвращает: String
    let ссылки: [Int]?
    let требуетСохранения: Bool?
    let главныйАктор: Bool?
    let начинаяСMacOS: String?
}
struct Страница: Decodable {
    let всего: Int
    let функции: [Запись]
    let далее: Int?
}
struct Отказ: Error { let причина: String }

func ширина(_ тип: String) -> Int {
    if тип.hasPrefix("SIMD") { return Int(тип.dropFirst(4).prefix(while: \.isNumber)) ?? 1 }
    if тип.hasPrefix("simd_") { return Int(тип.filter(\.isNumber)) ?? 1 }
    return 1
}

func сравнить(_ путь: String, запросы: Data, ответы: [Ответ], раздельно: Bool) throws {
    let файлы = FileManager.default
    let каталог = файлы.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    try файлы.createDirectory(at: каталог, withIntermediateDirectories: false, attributes: [.posixPermissions: 0o700])
    defer { try? файлы.removeItem(at: каталог) }
    let вход = каталог.appendingPathComponent("вход.jsonl")
    let исходник = каталог.appendingPathComponent("main.swift")
    let выход = каталог.appendingPathComponent("ответы.jsonl")
    let программа = каталог.appendingPathComponent("вызовы")
    try запросы.write(to: вход)

    @discardableResult
    func запустить(_ файл: URL, _ параметры: [String], запись: URL? = nil) throws -> Int32 {
        let процесс = Process()
        процесс.executableURL = файл
        процесс.arguments = параметры
        процесс.environment = ["PATH": "/usr/bin:/bin", "HOME": каталог.path, "TMPDIR": каталог.path]
        let источник = try FileHandle(forReadingFrom: вход)
        defer { try? источник.close() }
        процесс.standardInput = источник
        var приёмник: FileHandle?
        defer { try? приёмник?.close() }
        if let запись {
            try Data().write(to: запись)
            приёмник = try FileHandle(forWritingTo: запись)
            процесс.standardOutput = приёмник
        }
        try процесс.run()
        процесс.waitUntilExit()
        guard процесс.terminationReason == .exit, процесс.terminationStatus == 0
        else { throw Отказ(причина: "\(файл.lastPathComponent) завершился с кодом \(процесс.terminationStatus)") }
        return процесс.processIdentifier
    }

    var исходники = [исходник.path]
    if раздельно {
        let ответ = каталог.appendingPathComponent("файлы.json")
        try запустить(URL(fileURLWithPath: путь), ["--перевести-вызовы-в-swift", "--файлы"], запись: ответ)
        let набор = try JSONDecoder().decode([String:String].self, from: Data(contentsOf: ответ))
        let имена = ["main.swift"] + (0..<max(0, набор.count - 1)).map { "часть-\($0).swift" }
        guard набор.count > 1, Set(имена) == Set(набор.keys) else { throw Отказ(причина: "Состав исходников") }
        исходники = try имена.map { имя in
            let файл = каталог.appendingPathComponent(имя)
            try Data(набор[имя]!.utf8).write(to: файл, options: .withoutOverwriting)
            return файл.path
        }
    } else {
        try запустить(URL(fileURLWithPath: путь), ["--перевести-вызовы-в-swift"], запись: исходник)
    }
    try запустить(URL(fileURLWithPath: "/usr/bin/swiftc"),
                  ["-swift-version", "6", "-strict-concurrency=complete", "-warnings-as-errors",
                   "-target", "arm64-apple-macos14.0"] + исходники + ["-o", программа.path])
    let до = mach_continuous_time()
    let pid = try запустить(программа, [], запись: выход)
    let после = mach_continuous_time()
    let данные = try Data(contentsOf: выход)
    let строки = данные.split(separator: 10, omittingEmptySubsequences: false)
    guard строки.last?.isEmpty == true, строки.count == ответы.count + 1
    else { throw Отказ(причина: "Неверное число ответов или окончание потока") }
    var значения = 0, ошибки = 0
    for (индекс, ожидаемый) in ответы.enumerated() {
        let ответ = try JSONDecoder().decode(Ответ.self, from: Data(строки[индекс]))
        guard ответ.процесс == pid, ответ.id == ожидаемый.id, ответ.ошибка == ожидаемый.ошибка, ответ.сбой == ожидаемый.сбой
        else { throw Отказ(причина: "Неверный ответ \(ожидаемый.id)") }
        if индекс == 0 {
            guard let такты = UInt64(ответ.результат ?? ""), (до...после).contains(такты)
            else { throw Отказ(причина: "Часы вне интервала") }
        } else if индекс == 1 {
            guard ответ.результат == String(pid) else { throw Отказ(причина: "Darwin.getpid()") }
        } else {
            guard ответ.результат.map({ Data($0.utf8) }) == ожидаемый.результат.map({ Data($0.utf8) })
            else { throw Отказ(причина: "Различие результатов \(ответ.id)") }
            if ответ.ошибка == nil { значения += 1 } else { ошибки += 1 }
        }
    }
    print("Файлов Swift \(исходники.count), PID \(pid). Совпали значения \(значения), ошибки \(ошибки). PID подтверждён, часы в интервале.")
}

@MainActor func проверить(_ путь: String, режим: String?) throws {
    let перевод = режим != nil
    var запросы = Data()
    var ответы: [Ответ] = []
    let процесс = Process()
    let вход = Pipe(), выход = Pipe()
    процесс.executableURL = URL(fileURLWithPath: путь)
    процесс.arguments = ["--поток-нативных-вызовов"]
    процесс.environment = ["PATH": "/usr/bin:/bin"]
    процесс.standardInput = вход
    процесс.standardOutput = выход
    try процесс.run()
    defer { if процесс.isRunning { процесс.terminate() } }

    var номер = 0
    func вызов(_ имя: String, _ аргументы: [String: String] = [:], ошибка: String? = nil, сбой: СбойAPI? = nil) throws -> String {
        номер += 1
        let запрос: [String: Any] = ["id": String(номер), "операция": имя, "аргументы": аргументы]
        let данные = try JSONSerialization.data(withJSONObject: запрос)
        try вход.fileHandleForWriting.write(contentsOf: данные + Data([10]))
        let канал = выход.fileHandleForReading
        var строка = Data()
        var готовность = pollfd(fd: канал.fileDescriptor, events: Int16(POLLIN), revents: 0)
        repeat {
            guard poll(&готовность, 1, 10000) > 0 else { throw Отказ(причина: имя) }
            let часть = канал.availableData
            guard !часть.isEmpty, строка.count + часть.count <= 65536 else { throw Отказ(причина: имя) }
            строка.append(часть)
        } while строка.last != 10
        let ответ = try JSONDecoder().decode(Ответ.self, from: строка)
        guard ответ.id == String(номер), ответ.процесс == процесс.processIdentifier,
              ответ.ошибка == ошибка, ответ.сбой == сбой, (ответ.результат == nil) == (ошибка != nil)
        else { throw Отказ(причина: "\(имя) \(ответ.ошибка ?? "неожиданный ответ")") }
        if перевод && имя != "каталог-функций" {
            запросы.append(данные)
            запросы.append(10)
            ответы.append(ответ)
        }
        return ответ.результат ?? ""
    }

    if режим == "--сравнить-пять-модулей" {
        let до = mach_continuous_time()
        guard let такты = UInt64(try вызов("Darwin.mach_continuous_time()")),
              (до...mach_continuous_time()).contains(такты),
              try вызов("Darwin.getpid()") == String(процесс.processIdentifier)
        else { throw Отказ(причина: "PID или часы рантайма") }

        let умножить = "Swift.Int.*(Int,Int)"
        guard try вызов("AppKit.IndexPath.init(item:Int,section:Int)",
                       ["1":"4","2":"2","сохранить":"индекс"]) == #""@индекс""#,
              try вызов("AppKit.IndexPath.item(Foundation.IndexPath)",
                       ["1":"@индекс","сохранить":"число"]) == #""@число""#,
              try вызов("Foundation.NSNotFound() get", ["сохранить":"предел"]) == #""@предел""#
        else { throw Отказ(причина: "Индекс и предел") }
        _ = try вызов(умножить, ["1":"@число","2":"@предел","сохранить":"итог"], ошибка: "неверные-аргументы")
        guard try вызов(умножить, ["1":"@число","2":"3","сохранить":"итог"]) == #""@итог""#,
              try вызов("Swift.Int.description(Int)", ["1":"@итог","сохранить":"текст"]) == #""@текст""#,
              try вызов("UniformTypeIdentifiers.UTType.utf8PlainText()", ["сохранить":"тип"]) == #""@тип""#,
              try вызов("CoreTransferable.String.exported(String,UniformTypeIdentifiers.UTType?) async throws",
                       ["1":"@текст","2":"@?тип"]) == #""MTI=""#
        else { throw Отказ(причина: "Результат экспорта UTF-8") }
        try вход.fileHandleForWriting.close()
        процесс.waitUntilExit()
        guard процесс.terminationStatus == 0 else { throw Отказ(причина: "Завершение процесса") }
        for раздельно in [false, true] {
            try сравнить(путь, запросы: запросы, ответы: ответы, раздельно: раздельно)
        }
        return
    }

    var записи: [Запись] = []
    let передача: Int
    if #available(macOS 15.2, *) { передача = 4 } else { передача = 0 }
    let новых: Int
    if #available(macOS 15.0, *) { новых = 42 } else { новых = 0 }
    repeat {
        let текст = try вызов("каталог-функций", ["начало": String(записи.count), "набор":"основной"])
        let страница = try JSONDecoder().decode(Страница.self, from: Data(текст.utf8))
        записи += страница.функции
        guard страница.всего == 3072 + новых + передача, (1...32).contains(страница.функции.count),
              записи.count <= страница.всего,
              страница.далее == (записи.count < страница.всего ? записи.count : nil)
        else { throw Отказ(причина: "Состав каталога изменился") }
        if страница.далее == nil { break }
    } while true
    let ключи = записи.map(\.операция)
    let часы = "Darwin.mach_continuous_time()"
    guard ключи == Set(ключи).sorted(), ключи.contains(часы),
          ключи.contains("Darwin.getpid()"), ключи.contains("Darwin.getpagesize()"),
          ключи.filter({ $0.hasPrefix("simd.") }).count == 2005,
          ключи.filter({ $0.hasPrefix("Swift.") }).count == 825 + новых,
          ключи.filter({ $0.hasPrefix("CoreGraphics.") }).count == 92,
          ключи.filter({ $0.hasPrefix("Foundation.") }).count == 98,
          ключи.filter({ $0.hasPrefix("SwiftUICore.") }).count == 2
    else { throw Отказ(причина: "Неожиданная функция или порядок") }

    let до = mach_continuous_time()
    guard let такты = UInt64(try вызов(часы)), (до...mach_continuous_time()).contains(такты)
    else { throw Отказ(причина: часы) }

    guard try вызов("Darwin.getpid()") == String(процесс.processIdentifier),
          try вызов("Darwin.getpagesize()") == String(getpagesize())
    else { throw Отказ(причина: "Сведения о процессе") }

    let угол = "SwiftUICore.Angle.init(degrees:Double)"
    let радианы = "SwiftUICore.Angle.radians(Angle)"
    var соСсылкой: Set<String> = [угол, радианы]
    guard try вызов(угол, ["1":"180", "сохранить":"угол"]) == "\"@угол\"",
          Double(try вызов(радианы, ["1":"@угол"])) == Double.pi,
          try вызов("освободить-значение", ["имя":"угол"]) == "true",
          try вызов("Foundation.NSWidth(NSRect)", ["1":"[[1,2],[3,4]]"]) == "3"
    else { throw Отказ(причина: "Угол или ширина прямоугольника") }
    for (имя, тип, длина) in [("utf8", "UTF8View", "6"), ("utf16", "UTF16View", "3"),
                               ("unicodeScalars", "UnicodeScalarView", "2")] {
        let создать = "Swift.String.\(имя)(String)"
        let размер = "Swift.String.\(тип).count(String.\(тип))"
        let пусто = "Swift.String.\(тип).isEmpty(String.\(тип))"
        guard записи.first(where: { $0.операция == создать })?.требуетСохранения == true,
              записи.first(where: { $0.операция == размер })?.ссылки == [1],
              записи.first(where: { $0.операция == пусто })?.ссылки == [1] else { throw Отказ(причина: тип) }
        соСсылкой.formUnion([создать, размер, пусто])
        let данные = ["1": "\"ё😀\"", "сохранить": "вид"]
        guard try вызов(создать, данные) == "\"@вид\"",
              try вызов(размер, ["1":"@вид"]) == длина,
              try вызов(пусто, ["1":"@вид"]) == "false" else { throw Отказ(причина: тип) }
        if имя == "utf8" {
            _ = try вызов(создать, данные, ошибка: "имя-занято")
            _ = try вызов("Swift.String.count(String)", ["1":"@вид"], ошибка: "тип-ссылки")
            _ = try вызов(создать, ["1":"\"ё\""], ошибка: "нужно-сохранить")
        }
        guard try вызов("освободить-значение", ["имя":"вид"]) == "true" else { throw Отказ(причина: тип) }
        _ = try вызов(размер, ["1":"@вид"], ошибка: "неизвестная-ссылка")
    }

    for (правило, результат) in [("up", "3"), ("down", "2"), ("towardZero", "2"),
                                  ("awayFromZero", "3"), ("toNearestOrEven", "2"),
                                  ("toNearestOrAwayFromZero", "3")] {
        let создать = "Swift.FloatingPointRoundingRule.\(правило)()"
        соСсылкой.insert(создать)
        guard try вызов(создать, ["сохранить":"правило"]) == "\"@правило\"" else { throw Отказ(причина: правило) }
        for тип in ["Float16", "Float", "Double"] {
            let округлить = "Swift.\(тип).rounded(\(тип),FloatingPointRoundingRule)"
            соСсылкой.insert(округлить)
            guard try вызов(округлить, ["1":"2.5","2":"@правило"]) == результат
            else { throw Отказ(причина: округлить) }
        }
        _ = try вызов("освободить-значение", ["имя":"правило"])
    }
    var широкие: Set<String> = []
    if #available(macOS 15.0, *) {
        for (тип, минимум, максимум) in [
            ("Int128", "-170141183460469231731687303715884105728", "170141183460469231731687303715884105727"),
            ("UInt128", "0", "340282366920938463463374607431768211455")
        ] {
            let имя = "Swift.\(тип)."
            let описание = имя + "description(\(тип))"
            широкие.formUnion([имя + "bitWidth()", имя + "min()", имя + "max()", описание])
            guard try вызов(имя + "bitWidth()") == "128" else { throw Отказ(причина: тип) }
            let знаковый = тип == "Int128"
            let другой = знаковый ? "UInt128" : "Int128"
            let всеБиты = "340282366920938463463374607431768211455"
            let обратныйПорядок = "1329227995784915872903807060280344576"
            func проверитьЧисло(_ операция: String, _ вход: [String:String], _ ответ: String) throws {
                let ключ = имя + операция
                широкие.insert(ключ)
                guard try вызов(ключ, вход) == ответ else { throw Отказ(причина: ключ) }
            }
            for (операция, ответ) in [("init()", "0"), ("zero()", "0"), ("isSigned()", String(знаковый))] {
                try проверитьЧисло(операция, [:], ответ)
            }
            try проверитьЧисло("init(String)", ["1":"\"\(максимум)\""], максимум)
            try проверитьЧисло("init(String)", ["1":"\"\(максимум)0\""], "null")
            try проверитьЧисло("init(integerLiteral:\(тип))", ["1":максимум], максимум)
            try проверитьЧисло("init(bitPattern:\(другой))", ["1":знаковый ? всеБиты : "-1"],
                               знаковый ? "-1" : всеБиты)
            try проверитьЧисло("init(bigEndian:\(тип))", ["1":обратныйПорядок], "1")
            try проверитьЧисло("init(littleEndian:\(тип))", ["1":"1"], "1")
            try проверитьЧисло("isMultiple(\(тип),\(тип))", ["1":"21","2":"7"], "true")
            for (операция, ответ) in [
                ("bitWidth","128"), ("byteSwapped",обратныйПорядок), ("bigEndian",обратныйПорядок),
                ("littleEndian","1"), ("leadingZeroBitCount","127"), ("nonzeroBitCount","1"),
                ("signum","1"), ("trailingZeroBitCount","0")
            ] {
                try проверитьЧисло("\(операция)(\(тип))", ["1":"1"], ответ)
            }
            let внеДиапазона = знаковый ? "170141183460469231731687303715884105728"
                                        : "340282366920938463463374607431768211456"
            _ = try вызов(описание, ["1":внеДиапазона], ошибка:"неверные-аргументы")
            for (операция, число) in [("min()", минимум), ("max()", максимум)] {
                guard try вызов(имя + операция, ["сохранить":"число"]) == "\"@число\"",
                      try вызов(описание, ["1":"@число"]) == "\"\(число)\"",
                      try вызов("освободить-значение", ["имя":"число"]) == "true"
                else { throw Отказ(причина: тип + операция) }
            }
        }
    }
    guard широкие == Set(записи.filter { $0.начинаяСMacOS == "15.0" }.map(\.операция))
    else { throw Отказ(причина: "Версии каталога") }
    соСсылкой.formUnion(широкие)
    let константы = [
        "AppKit.NSCollectionView.elementKindSectionHeader()": NSCollectionView.elementKindSectionHeader,
        "AppKit.NSCollectionView.elementKindSectionFooter()": NSCollectionView.elementKindSectionFooter,
        "AppKit.NSCollectionView.elementKindInterItemGapIndicator()": NSCollectionView.elementKindInterItemGapIndicator
    ]
    let поток = "Foundation.InputStream.init(data:Data)"
    let доступ = "Foundation.InputStream.hasBytesAvailable(InputStream)"
    let орфография = "Foundation.NSOrthography.init(dominantScript:String,languageMap:[String : [String]])"
    let языки = "Foundation.NSOrthography.languages(NSOrthography,String)"
    let создатьДействие = "PDFKit.PDFActionURL.init(url:Foundation.URL)"
    let адресДействия = "PDFKit.PDFActionURL.url(PDFActionURL)"
    let ссылкаPDF = #""https://example.invalid/abc?q=test#anchor""#
    guard try вызов(создатьДействие, ["1":ссылкаPDF,"сохранить":"действие"]) == #""@действие""#,
          try вызов(адресДействия, ["1":"@действие"]) == ссылкаPDF
    else { throw Отказ(причина: "Адрес PDFActionURL") }
    _ = try вызов("освободить-значение", ["имя":"действие"])
    _ = try вызов(адресДействия, ["1":"@действие"], ошибка:"неизвестная-ссылка")
    let изолированные = Set(константы.keys).union([поток, доступ, орфография, языки, создатьДействие, адресДействия])
    guard Set(записи.filter { $0.главныйАктор == true }.map(\.операция)) == изолированные
    else { throw Отказ(причина: "Изоляция AppKit") }
    for ключ in константы.keys.sorted() {
        let значение = try вызов(ключ)
        guard try JSONDecoder().decode(String.self, from: Data(значение.utf8)) == константы[ключ]
        else { throw Отказ(причина: ключ) }
    }
    let данныеПотока = Data([1, 2, 3])
    let аргумент = "\"\(данныеПотока.base64EncodedString())\""
    let прямой = InputStream(data: данныеПотока)
    guard записи.first(where: { $0.операция == поток })?.требуетСохранения == true,
          записи.first(where: { $0.операция == доступ })?.ссылки == [1],
          try вызов(поток, ["1":аргумент,"сохранить":"поток"]) == "\"@поток\"",
          try вызов(доступ, ["1":"@поток"]) == String(прямой.hasBytesAvailable)
    else { throw Отказ(причина: "Объект InputStream") }
    _ = try вызов(поток, ["1":аргумент], ошибка:"нужно-сохранить")
    _ = try вызов("Swift.String.count(String)", ["1":"@поток"], ошибка:"тип-ссылки")
    _ = try вызов("освободить-значение", ["имя":"поток"])
    _ = try вызов(доступ, ["1":"@поток"], ошибка:"неизвестная-ссылка")
    соСсылкой.formUnion(изолированные)
    let соединитьПуть = "Foundation.NSString.path(withComponents:[String])"
    let параметрURL = "Foundation.URLQueryItem.init(name:String,value:String?)"
    let дополнитьURL = "Foundation.URL.appending(URL,[URLQueryItem])"
    соСсылкой.formUnion([орфография, языки, соединитьПуть, параметрURL, дополнитьURL])
    let адресДляЗапроса = #""https://example.invalid/""#
    guard try вызов(параметрURL, ["1":#""q""#, "2":#""a b""#, "сохранить":"поиск"]) == #""@поиск""#,
          try вызов(параметрURL, ["1":#""flag""#, "2":"null", "сохранить":"флаг"]) == #""@флаг""#,
          try вызов(дополнитьURL, ["1":адресДляЗапроса, "2":#"@["флаг","поиск","флаг"]"#]) ==
            #""https://example.invalid/?flag&q=a%20b&flag""#
    else { throw Отказ(причина: "Массив ссылок URLQueryItem") }
    _ = try вызов(дополнитьURL, ["1":адресДляЗапроса, "2":"@[3]"], ошибка:"неверные-аргументы")
    _ = try вызов("освободить-значение", ["имя":"поиск"])
    _ = try вызов(дополнитьURL, ["1":адресДляЗапроса, "2":#"@["поиск"]"#], ошибка:"неизвестная-ссылка")
    _ = try вызов("освободить-значение", ["имя":"флаг"])
    guard try вызов(соединитьПуть, ["1":#"["/","лес","ёлка"]"#]) == #""/лес/ёлка""#,
          try вызов(орфография, ["1":#""Cyrl""#, "2":#"{"Cyrl":["ru","uk"]}"#, "сохранить":"карта"]) == #""@карта""#,
          try вызов(языки, ["1":"@карта","2":#""Cyrl""#]) == #"["ru","uk"]"#,
          try вызов(языки, ["1":"@карта","2":#""Latn""#]) == "null",
          try вызов("освободить-значение", ["имя":"карта"]) == "true"
    else { throw Отказ(причина: "Коллекции Foundation") }
    _ = try вызов(соединитьПуть, ["1":"[1]"], ошибка:"неверные-аргументы")
    _ = try вызов(орфография, ["1":#""Cyrl""#, "2":#"{"Cyrl":"ru"}"#, "сохранить":"карта"], ошибка:"неверные-аргументы")
    let начало = "Swift.String.startIndex(String)"
    let конец = "Swift.String.endIndex(String)"
    let вперёд = "Swift.String.index(String,after:String.Index)"
    let назад = "Swift.String.index(String,before:String.Index)"
    let расстояние = "Swift.String.distance(String,String.Index,String.Index)"
    соСсылкой.formUnion([начало, конец, вперёд, назад, расстояние])
    let текст = "\"е\\u0308👩‍💻\""
    _ = try вызов(начало, ["1":текст,"сохранить":"начало"])
    _ = try вызов(конец, ["1":текст,"сохранить":"конец"])
    _ = try вызов(вперёд, ["1":текст,"2":"@начало","сохранить":"слева"])
    _ = try вызов(назад, ["1":текст,"2":"@конец","сохранить":"справа"])
    for (от, до, ответ) in [("начало","конец","2"), ("конец","начало","-2"),
                             ("начало","слева","1"), ("справа","конец","1"), ("слева","справа","0")] {
        guard try вызов(расстояние, ["1":текст,"2":"@"+от,"3":"@"+до]) == ответ
        else { throw Отказ(причина: расстояние) }
    }
    for (операция, индекс) in [(вперёд,"конец"), (назад,"начало")] {
        _ = try вызов(операция, ["1":текст,"2":"@"+индекс,"сохранить":"пусто"], ошибка:"неверные-аргументы")
    }
    _ = try вызов(вперёд, ["1":"\"ё👩‍💻\"","2":"@слева","сохранить":"пусто"], ошибка:"неверные-аргументы")
    _ = try вызов(начало, ["1":"\"\"","сохранить":"пусто"])
    _ = try вызов(назад, ["1":"\"\"","2":"@пусто","сохранить":"нет"], ошибка:"неверные-аргументы")
    _ = try вызов(расстояние, ["1":текст,"2":"@начало","3":"@пусто"], ошибка:"неверные-аргументы")
    for имя in ["начало","конец","слева","справа","пусто"] {
        _ = try вызов("освободить-значение", ["имя":имя])
    }
    let ничего = "Swift.Optional<Int?>.none()"
    let значение = "Swift.Optional<Int?>.some(Int?)"
    let описаниеОпции = "Swift.Optional<Int?>.debugDescription(Optional<Int?>)"
    соСсылкой.formUnion([ничего, значение, описаниеОпции])
    let варианты: [(String, [String:String], Int??)] = [
        (ничего, [:], .none), (значение, ["1":"null"], .some(nil)), (значение, ["1":"7"], .some(7))
    ]
    var описания = Set<String>()
    for (операция, вход, прямое) in варианты {
        var параметры = вход
        параметры["сохранить"] = "опция"
        _ = try вызов(операция, параметры)
        let текст = try вызов(описаниеОпции, ["1":"@опция"])
        let ответ = try JSONDecoder().decode(String.self, from: Data(текст.utf8))
        guard ответ == прямое.debugDescription else { throw Отказ(причина: описаниеОпции) }
        описания.insert(ответ)
        _ = try вызов("освободить-значение", ["имя":"опция"])
    }
    guard описания.count == 3 else { throw Отказ(причина: "Потеря уровня Optional") }
    if #available(macOS 15.2, *) {
        let текст = "UniformTypeIdentifiers.UTType.utf8PlainText()"
        let картинка = "UniformTypeIdentifiers.UTType.png()"
        let экспорт = "CoreTransferable.String.exported(String,UniformTypeIdentifiers.UTType?) async throws"
        let импорт = "CoreTransferable.String.init(importing:Foundation.Data,contentType:UniformTypeIdentifiers.UTType?) async throws"
        соСсылкой.formUnion([текст, картинка, экспорт, импорт])
        _ = try вызов(текст, ["сохранить":"формат"])
        _ = try вызов(картинка, ["сохранить":"изображение"])
        let слово = #""ёж""#
        _ = try вызов(экспорт, ["1":слово,"2":"@?изображение","сохранить":"передача"],
                      ошибка:"ошибка-api", сбой:СбойAPI(домен:"CoreTransferable.TransferableError", код:0))
        let байты = try вызов(экспорт, ["1":слово,"2":"@?формат"])
        guard try JSONDecoder().decode(Data.self, from: Data(байты.utf8)) == Data("ёж".utf8) else { throw Отказ(причина: экспорт) }
        _ = try вызов(экспорт, ["1":слово,"2":"@?формат","сохранить":"передача"])
        guard try вызов(импорт, ["1":"@передача","2":"@?формат"]) == слово else { throw Отказ(причина: импорт) }
        for имя in ["передача","формат","изображение"] { _ = try вызов("освободить-значение", ["имя":имя]) }
    }
    for (ключ, число) in [("CoreGraphics.kCGDisplayBlendNormal() get", kCGDisplayBlendNormal),
                            ("CoreGraphics.kCGDisplayBlendSolidColor() get", kCGDisplayBlendSolidColor)] {
        соСсылкой.insert(ключ)
        guard Double(try вызов(ключ)) == число else { throw Отказ(причина: ключ) }
    }
    let безРезультата = "Foundation.NSNotFound() get"
    соСсылкой.insert(безРезультата)
    guard Int(try вызов(безРезультата)) == NSNotFound else { throw Отказ(причина: безРезультата) }
    let типыЦелых: [any FixedWidthInteger.Type] = [
        Int.self, UInt.self, Int8.self, UInt8.self, Int16.self, UInt16.self, Int32.self, UInt32.self, Int64.self, UInt64.self
    ]
    for тип in типыЦелых {
        соСсылкой.formUnion(try проверитьЦелые(тип, отказ: { ключ, вход in
            _ = try вызов(ключ, вход, ошибка:"неверные-аргументы")
        }) { try вызов($0, $1) })
    }
    let индексКоллекции = "AppKit.IndexPath."
    let создатьИндекс = индексКоллекции + "init(item:Int,section:Int)"
    соСсылкой.insert(создатьИндекс)
    _ = try вызов(создатьИндекс, ["1":"4","2":"2","сохранить":"пункт"])
    let неполный = String(decoding: try JSONEncoder().encode(IndexPath(index: 1)), as: UTF8.self)
    for (имя, до, после) in [("item","4","8"),("section","2","3")] {
        let чтение = индексКоллекции + имя + "(Foundation.IndexPath)"
        let запись = индексКоллекции + имя + "(Foundation.IndexPath,Int) set"
        соСсылкой.formUnion([чтение, запись])
        _ = try вызов(чтение, ["1":неполный], ошибка:"неверные-аргументы")
        guard try вызов(чтение, ["1":"@пункт"]) == до,
              try вызов(запись, ["1":"@пункт","2":после]) == "null",
              try вызов(чтение, ["1":"@пункт"]) == после else { throw Отказ(причина: запись) }
    }
    guard try вызов(индексКоллекции + "item(Foundation.IndexPath)", ["1":"@пункт"]) == "8"
    else { throw Отказ(причина: "Потерян номер элемента") }
    _ = try вызов("освободить-значение", ["имя":"пункт"])
    let массив = "Swift.Array<Int>."
    let словарь = "Swift.Dictionary<String,Int>."
    func коллекция(_ ключ: String, _ входы: [String:String], _ ответ: String) throws {
        соСсылкой.insert(ключ)
        guard try вызов(ключ, входы) == ответ else { throw Отказ(причина: ключ) }
    }
    try коллекция(массив + "init()", [:], "[]")
    let добавитьВМассив = массив + "append(Array<Int>,Int) mutating"
    let убратьПоследний = массив + "popLast(Array<Int>) mutating"
    let ячейкаМассива = ["1":"@список"]
    _ = try вызов(массив + "init()", ["сохранить":"список"])
    for число in ["7", "3"] {
        try коллекция(добавитьВМассив, ["1":"@список","2":число], "null")
    }
    _ = try вызов(убратьПоследний, ["1":"[7,3]"], ошибка:"неверные-аргументы")
    _ = try вызов(убратьПоследний, ["1":"@список","сохранить":"список"], ошибка:"имя-занято")
    try коллекция(массив + "first(Array<Int>)", ячейкаМассива, "7")
    try коллекция(массив + "sort(Array<Int>) mutating", ячейкаМассива, "null")
    try коллекция(массив + "first(Array<Int>)", ячейкаМассива, "3")
    try коллекция(массив + "reverse(Array<Int>) mutating", ячейкаМассива, "null")
    for ответ in ["3", "7", "null"] {
        try коллекция(убратьПоследний, ячейкаМассива, ответ)
    }
    _ = try вызов("освободить-значение", ["имя":"список"])
    try коллекция(словарь + "init()", [:], "{}")
    let числа = "[7,-1,4]"
    for (имя, ответ) in [("first","7"), ("last","4"), ("min","-1"), ("max","7"),
                          ("count","3"), ("isEmpty","false"), ("sorted","[-1,4,7]")] {
        try коллекция(массив + имя + "(Array<Int>)", ["1":числа], ответ)
    }
    try коллекция(массив + "contains(Array<Int>,Int)", ["1":числа, "2":"4"], "true")
    try коллекция(массив + "first(Array<Int>)", ["1":"[]"], "null")
    let картаЧисел = #"{"ёлка":3}"#
    try коллекция(словарь + "count(Dictionary<String,Int>)", ["1":картаЧисел], "1")
    try коллекция(словарь + "isEmpty(Dictionary<String,Int>)", ["1":"{}"], "true")
    let поКлючу = словарь + "subscript(Dictionary<String,Int>,String)"
    try коллекция(поКлючу, ["1":картаЧисел, "2":#""ёлка""#], "3")
    try коллекция(поКлючу, ["1":картаЧисел, "2":#""дуб""#], "null")
    _ = try вызов(поКлючу, ["1":картаЧисел, "2":"3"], ошибка:"неверные-аргументы")
    let опцииВыражения = "Foundation.NSRegularExpression.Options.init()"
    let создатьВыражение = "Foundation.NSRegularExpression.init(pattern:String,options:NSRegularExpression.Options) throws"
    let группы = "Foundation.NSRegularExpression.numberOfCaptureGroups(NSRegularExpression)"
    let шаблон = "Foundation.NSRegularExpression.pattern(NSRegularExpression)"
    соСсылкой.formUnion([опцииВыражения, создатьВыражение, группы, шаблон])
    let ошибкаШаблона: СбойAPI
    do {
        _ = try NSRegularExpression(pattern: "[")
        throw Отказ(причина: "Недопустимый шаблон принят")
    } catch let отказ as Отказ {
        throw отказ
    } catch {
        let причина = error as NSError
        ошибкаШаблона = СбойAPI(домен: причина.domain, код: причина.code)
    }
    _ = try вызов(опцииВыражения, ["сохранить":"режим"])
    _ = try вызов(создатьВыражение, ["1":#""[""#,"2":"@режим","сохранить":"выражение"],
                  ошибка:"ошибка-api", сбой:ошибкаШаблона)
    _ = try вызов(группы, ["1":"@выражение"], ошибка:"неизвестная-ссылка")
    _ = try вызов(создатьВыражение, ["1":#""(а)(б)""#,"2":"@режим","сохранить":"выражение"])
    guard try вызов(группы, ["1":"@выражение"]) == "2",
          try вызов(шаблон, ["1":"@выражение"]) == #""(а)(б)""#
    else { throw Отказ(причина: "Поток после ошибки шаблона") }
    for имя in ["режим","выражение"] { _ = try вызов("освободить-значение", ["имя":имя]) }
    let прогресс = "Foundation.Progress."
    let создатьПрогресс = прогресс + "init(totalUnitCount:Int64)"
    let объект = ["1":"@процесс"]
    let пауза = прогресс + "pause(Progress)"
    let продолжить = прогресс + "resume(Progress)"
    let отменить = прогресс + "cancel(Progress)"
    let наПаузе = прогресс + "isPaused(Progress)"
    let отменён = прогресс + "isCancelled(Progress)"
    соСсылкой.formUnion([создатьПрогресс, пауза, продолжить, отменить, наПаузе, отменён])
    guard let записьПаузы = записи.first(where: { $0.операция == пауза }),
          записьПаузы.требуетСохранения != true, записьПаузы.возвращает == "Void",
          try вызов(создатьПрогресс, ["1":"10","сохранить":"процесс"]) == #""@процесс""#
    else { throw Отказ(причина: "Создание Progress") }
    let сделано = прогресс + "completedUnitCount(Progress)"
    let отметить = прогресс + "completedUnitCount(Progress,Int64) set"
    соСсылкой.formUnion([сделано, отметить])
    guard try вызов(сделано, объект) == "0",
          try вызов(отметить, ["1":"@процесс","2":"4"]) == "null"
    else { throw Отказ(причина: отметить) }
    _ = try вызов(отметить, ["1":"@процесс","2":"true"], ошибка:"неверные-аргументы")
    guard try вызов(сделано, объект) == "4" else { throw Отказ(причина: сделано) }
    _ = try вызов(пауза, ["1":"@процесс","сохранить":"лишнее"], ошибка:"неверные-аргументы")
    for (ключ, ответ) in [(наПаузе,"false"), (пауза,"null"), (наПаузе,"true"),
                          (продолжить,"null"), (наПаузе,"false"), (отменён,"false"),
                          (отменить,"null"), (отменён,"true")] {
        guard try вызов(ключ, объект) == ответ else { throw Отказ(причина: ключ) }
    }
    _ = try вызов("освободить-значение", ["имя":"процесс"])
    _ = try вызов(продолжить, объект, ошибка:"неизвестная-ссылка")
    let флаги = try проверитьФлаги { try вызов($0, $1) }
    guard флаги.count == 37, флаги == Set(ключи.filter { $0.hasPrefix("SpriteKit.") })
    else { throw Отказ(причина: "Неполная проверка SpriteKit") }
    соСсылкой.formUnion(флаги)
    guard соСсылкой.isSubset(of: Set(ключи)) else { throw Отказ(причина: "Неполный каталог ссылок") }

    for запись in записи where !запись.операция.hasPrefix("Darwin.") && !соСсылкой.contains(запись.операция) {
        let имя = запись.операция
        let типы = имя.drop(while: { $0 != "(" }).dropFirst().dropLast().split(separator: ",")
        var аргументы: [String: String] = [:]
        for (индекс, параметр) in типы.enumerated() {
            let тип = параметр.split(separator: ":").last ?? параметр
            let uuid = "\"00112233-4455-6677-8899-AABBCCDDEEFF\""
            let адрес = "\"https://example.org/a.txt?q=b#c\""
            if тип == "UUID" || (тип == "String" && имя.hasPrefix("Foundation.UUID.")) {
                аргументы[String(индекс + 1)] = uuid
                continue
            }
            if тип == "URL" || (тип == "String" && имя.hasPrefix("Foundation.URL.init(")) {
                аргументы[String(индекс + 1)] = адрес
                continue
            }
            if тип == "URL?" || тип == "Data" {
                аргументы[String(индекс + 1)] = тип == "URL?" ? "null" : "\"aHR0cHM6Ly9leGFtcGxlLm9yZw==\""
                continue
            }
            if тип == "String" {
                let строка = имя.hasPrefix("Swift.String.") ? "ёж \"да\"\n👩🏽‍💻" :
                    (имя == "Swift.Bool.init(String)" ? "true" : "42")
                аргументы[String(индекс + 1)] = String(decoding: try JSONEncoder().encode(строка), as: UTF8.self)
                continue
            }
            if тип == "Bool" {
                аргументы[String(индекс + 1)] = "true"
                continue
            }
            let фигуры = ["NSRect": "[[1,2],[3,4]]", "CGRect": "[[1,2],[3,4]]", "CGPoint": "[2,3]", "CGSize": "[3,4]",
                          "CGAffineTransform": "[1,0,0,1,2,3]"]
            if let фигура = фигуры[String(тип)] {
                аргументы[String(индекс + 1)] = фигура
                continue
            }
            let длина = ширина(String(тип))
            let дробь = ["float", "double", "half"].contains { тип.lowercased().contains($0) }
            let число = дробь && !имя.contains("acosh") ? String(Double(индекс + 1) / 8) : String(индекс + 2)
            аргументы[String(индекс + 1)] = длина == 1
                ? число : "[" + Array(repeating: число, count: длина).joined(separator: ",") + "]"
        }
        let текст = try вызов(имя, аргументы)
        let данные = Data(текст.utf8)
        if запись.возвращает.hasSuffix("?") && текст == "null" { continue }
        let типВыхода = запись.возвращает.trimmingCharacters(in: CharacterSet(charactersIn: "?"))
        switch типВыхода {
        case "UUID": _ = try JSONDecoder().decode(UUID.self, from: данные); continue
        case "URL": _ = try JSONDecoder().decode(URL.self, from: данные); continue
        case "Data": _ = try JSONDecoder().decode(Data.self, from: данные); continue
        case "Date": _ = try JSONDecoder().decode(Date.self, from: данные); continue
        case "Decimal": _ = try JSONDecoder().decode(Decimal.self, from: данные); continue
        case "String": _ = try JSONDecoder().decode(String.self, from: данные); continue
        case "CGVector": _ = try JSONDecoder().decode(CGVector.self, from: данные); continue
        case "NSRect", "CGRect": _ = try JSONDecoder().decode(CGRect.self, from: данные); continue
        case "NSPoint", "CGPoint": _ = try JSONDecoder().decode(CGPoint.self, from: данные); continue
        case "NSSize", "CGSize": _ = try JSONDecoder().decode(CGSize.self, from: данные); continue
        case "CGAffineTransform": _ = try JSONDecoder().decode(CGAffineTransform.self, from: данные); continue
        default: break
        }
        let значение = try JSONSerialization.jsonObject(with: данные, options: .fragmentsAllowed)
        let длина = ширина(запись.возвращает)
        guard длина == 1 ? значение is NSNumber : (значение as? [NSNumber])?.count == длина
        else { throw Отказ(причина: имя) }
    }
    if перевод {
        _ = try вызов("simd.log(simd_double2)", ["1":"[0,1]"], ошибка: "недопустимый-результат")
    }
    let изСтроки = "Swift.Int.init(String)"
    _ = try вызов(изСтроки, ["1": "42"], ошибка: "неверные-аргументы")
    guard try вызов(изСтроки, ["1": "\"42\""]) == "42",
          try вызов(изСтроки, ["1": "\"сорок два\""]) == "null",
          try вызов("Swift.String.count(String)", ["1":"\"ё👩🏽‍💻\""]) == "2"
    else { throw Отказ(причина: "Строки и Optional") }
    let скалярное = "simd.dot(SIMD3<Float>,SIMD3<Float>)"
    _ = try вызов(скалярное, ["1":"[1,2]", "2":"[4,5,6]"], ошибка: "неверные-аргументы")
    guard try вызов(скалярное, ["1":"[1,2,3]", "2":"[4,5,6]"]) == "32",
          try вызов("тип-содержимого", ["расширение":"png"]) == "image/png"
    else { throw Отказ(причина: "Контрольные значения") }
    try вход.fileHandleForWriting.close()
    процесс.waitUntilExit()
    guard процесс.terminationStatus == 0 else { throw Отказ(причина: "Завершение процесса") }
    let имена = Set(ключи.map { $0.prefix(while: { $0 != "(" }) })
    print("Сигнатур \(ключи.count), имён \(имена.count), ответов \(номер), PID \(процесс.processIdentifier)")
    if перевод {
        for раздельно in [false, true] {
            try сравнить(путь, запросы: запросы, ответы: ответы, раздельно: раздельно)
        }
    }
}

do {
    let режим = CommandLine.arguments.count == 3 ? CommandLine.arguments[2] : nil
    guard CommandLine.arguments.count == 2 || режим == "--сравнить" || режим == "--сравнить-пять-модулей" else {
        throw Отказ(причина: "Укажите путь к программе fum и необязательный флаг --сравнить или --сравнить-пять-модулей")
    }
    try проверить(CommandLine.arguments[1], режим: режим)
} catch {
    print(error)
    exit(1)
}
