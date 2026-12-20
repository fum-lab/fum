import Foundation
import Testing
@testable import FUMBindingGenerator

@Suite struct ПроверкиГенерации {
    private var методРазбора: String { #"""
        {"kind":{"identifier":"swift.init"},"pathComponents":["Int8","init(_:radix:)"],
         "identifier":{"precise":"метод"},
         "declarationFragments":[{"spelling":"init?<S>(_ text: "},{"kind":"typeIdentifier","spelling":"S"},{"spelling":", radix: "},
           {"kind":"typeIdentifier","spelling":"Int","preciseIdentifier":"s:Si"},
           {"spelling":" = 10) where "},{"kind":"typeIdentifier","spelling":"S"},{"spelling":" : "},{"kind":"typeIdentifier","spelling":"StringProtocol","preciseIdentifier":"s:Sy"}],
         "swiftGenerics":{"parameters":[{"name":"S","index":0,"depth":1}],
           "constraints":[{"kind":"conformance","lhs":"S","rhs":"StringProtocol","rhsPrecise":"s:Sy"}]},
         "functionSignature":{"parameters":[{"declarationFragments":[{"spelling":"text: "},{"kind":"typeIdentifier","spelling":"S"}]},
           {"declarationFragments":[{"spelling":"radix: "},{"kind":"typeIdentifier","spelling":"Int","preciseIdentifier":"s:Si"}]}]}}
        """#
    }

    @Test func контрольныеОтпечаткиSHA256() {
        #expect(ТочкаSIL.хэш(Data()) ==
                "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855")
        #expect(ТочкаSIL.хэш(Data("abc".utf8)) ==
                "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad")
        #expect(ТочкаSIL.хэш(Data((0..<256).map(UInt8.init))) ==
                "40aff2e9d2d8922e47afd4648e6967497158785fbd1da870e7110266bf944880")
    }

    @Test func разборСтрокиИзГрафа() throws {
        let версия = try ПлатформаApple("arm64-apple-macos15.0")
        let тип = #"{"kind":{"identifier":"swift.struct"},"identifier":{"precise":"тип"},"pathComponents":["Int8"]}"#
        let метод = методРазбора
        func выбрать(_ записи: [String]) throws -> [Привязка] {
            let граф = #"{"module":{"name":"Swift"},"symbols":["# + записи.joined(separator: ",") + "]}"
            return try СписокПривязок(разборЦелых: Data(граф.utf8), типы: ["Int8"], версия: версия).привязки
        }
        let список = try выбрать([тип, метод])
        #expect(список.map(\.ключ) == ["Swift.Int8.init(String,radix:Int)"])
        // Проверка должна сохраниться и при другом оформлении ключа.
        var запись = try #require(список.first)
        запись.указыватьВыход = true
        #expect(запись.вызов == список.first?.вызов)
        #expect(список.first?.вызов == "{ guard (2...36).contains($1) else { throw POSIXError(.EINVAL) }; return Int8($0, radix: $1) } as @Sendable (String, Int) throws -> Int8?")
        for записи in [[тип], [метод], [тип, метод, метод], [тип, тип, метод]] {
            #expect(throws: Отказ.self) { try выбрать(записи) }
        }
        let запрет = #""availability":[{"domain":"macOS","deprecated":{"major":27}}],"kind":{"#
        #expect(throws: Отказ.self) { try выбрать([тип.replacingOccurrences(of: #""kind":{"#, with: запрет), метод]) }
        for (до, после) in [("s:Si", "s:Su"), ("s:Sy", "другой"), ("text: ", "other: "),
                            ("init?<", "init<"), (" = 10)", " = 16)"), ("conformance", "sameType"),
                            (#""depth":1"#, #""depth":0"#), (#""kind":{"#, запрет)] {
            let подмена = метод.replacingOccurrences(of: до, with: после)
            #expect(подмена != метод)
            #expect(throws: Отказ.self) { try выбрать([тип, подмена]) }
        }
    }

    @Test func фабрикиНаТехЖеСтроках() throws {
        typealias Запрос = ПроверкаЦелых.Запрос
        func запросы(_ фабрики: Bool) throws -> [Запрос] {
            try ПроверкаЦелых.разбор("входы", фабрики: фабрики).split(separator: 10).map {
                try JSONDecoder().decode(Запрос.self, from: $0)
            }
        }
        let прямые = try запросы(false)
        let черезФункцию = try запросы(true)
        let ожидания = try ПроверкаЦелых.разбор("ожидания").split(separator: 10)
        let ответы = try ПроверкаЦелых.разбор("ожидания", фабрики: true).split(separator: 10)
        #expect(ответы.count == черезФункцию.count)
        var позиция = 0
        var массивы = Set<String>()
        for (номер, прямой) in прямые.enumerated() {
            let тип = прямой.операция.split(separator: ".")[1]
            let основание = try #require(прямой.аргументы["2"])
            let допустимо = (2...36).contains(try #require(Int(основание)))
            let пакет = допустимо && черезФункцию.indices.contains(позиция + 2)
                && черезФункцию[позиция + 2].операция.hasPrefix("Swift.Sequence.compactMap(")
            let конец = позиция + (допустимо ? (пакет ? 6 : 5) : 1)
            try #require(конец <= черезФункцию.count && конец <= ответы.count)
            let создать = черезФункцию[позиция]
            #expect(создать.операция == "FUMA.Function.parse<\(тип)>(radix:Int)")
            #expect(создать.аргументы == ["1": основание, "сохранить": "parse"])
            if допустимо {
                let применить = черезФункцию[позиция + 1]
                #expect(применить.операция == "Swift.Optional.flatMap(String?,String->\(тип)?)")
                #expect(применить.аргументы["1"] == прямой.аргументы["1"])
                #expect(применить.аргументы["2"] == "@parse")
                if пакет {
                    let собрать = черезФункцию[позиция + 2]
                    #expect(собрать.операция == "Swift.Sequence.compactMap([String],String->\(тип)?)")
                    #expect(собрать.аргументы["2"] == "@parse")
                    #expect(массивы.insert(String(тип)).inserted)
                }
                let эталон = try JSONDecoder().decode([String: String].self, from: ожидания[номер])
                let число = try #require(эталон["результат"])
                for (смещение, ключ) in ["Int", "String"].enumerated() {
                    let i = конец - 3 + смещение
                    let запрос = черезФункцию[i]
                    #expect(запрос.id == прямой.id + "-" + ключ)
                    #expect(запрос.операция == "Swift.Dictionary.compactMapValues([\(ключ):String],String->\(тип)?)")
                    #expect(запрос.аргументы["2"] == "@parse")
                    let вход = try #require(запрос.аргументы["1"])
                    let пары = try JSONDecoder().decode([String: String].self, from: Data(вход.utf8))
                    let строка = try #require(прямой.аргументы["1"])
                    let текст = try JSONDecoder().decode(String.self, from: Data(строка.utf8))
                    let (a,b,c) = ключ == "Int" ? ("1","2","3") : ("a","b","c")
                    #expect(пары == [a: текст, b: "!", c: "0"])
                    let итог = try JSONDecoder().decode([String: String].self, from: ответы[i])
                    let пара = число == "null" ? "" : "\"\(a)\":\(число),"
                    #expect(итог == ["id": запрос.id, "результат": "{\(пара)\"\(c)\":0}"])
                }
                #expect(черезФункцию[конец - 1].операция == "освободить-значение")
            }
            let итог = позиция + (допустимо ? 1 : 0)
            #expect(черезФункцию[итог].id == прямой.id)
            #expect(ответы[итог] == ожидания[номер])
            позиция = конец
        }
        #expect(массивы == Set(СписокПривязок.целые))
        #expect(позиция == черезФункцию.count)
        #expect(Set(черезФункцию.map(\.id)).count == позиция)
    }

    @Test func примерыРазбораСтрок() throws {
        let входы = try ПроверкаЦелых.разбор("входы").split(separator: 10)
        let ответы = try ПроверкаЦелых.разбор("ожидания").split(separator: 10)
        #expect(входы.count == ответы.count)
        var основания = [String: Set<Int>]()
        for (номер, пара) in zip(входы, ответы).enumerated() {
            let запрос = try JSONDecoder().decode(ПроверкаЦелых.Запрос.self, from: пара.0)
            let ответ = try #require(JSONSerialization.jsonObject(with: пара.1) as? [String: Any])
            #expect(запрос.id == String(номер))
            #expect(ответ["id"] as? String == запрос.id)
            let основание = try #require(Int(запрос.аргументы["2"] ?? ""))
            let строка = try JSONDecoder().decode(String.self, from: Data((запрос.аргументы["1"] ?? "").utf8))
            if !(2...36).contains(основание) {
                #expect((ответ["сбой"] as? [String: Any])?["код"] as? Int == 22)
                continue
            }
            основания[запрос.операция, default: []].insert(основание)
            if #available(macOS 15, *) {
                func проверить<T: FixedWidthInteger>(_ тип: T.Type) {
                    let значение = T(строка, radix: основание).map { String($0) } ?? "null"
                    #expect(ответ["результат"] as? String == значение)
                }
                switch запрос.операция.split(separator: ".")[1] {
                case "Int": проверить(Int.self)
                case "UInt": проверить(UInt.self)
                case "Int8": проверить(Int8.self)
                case "UInt8": проверить(UInt8.self)
                case "Int16": проверить(Int16.self)
                case "UInt16": проверить(UInt16.self)
                case "Int32": проверить(Int32.self)
                case "UInt32": проверить(UInt32.self)
                case "Int64": проверить(Int64.self)
                case "UInt64": проверить(UInt64.self)
                case "Int128": проверить(Int128.self)
                case "UInt128": проверить(UInt128.self)
                default: Issue.record("Неизвестная специализация")
                }
            }
        }
        #expect(основания.count == 12)
        #expect(основания.values.allSatisfy { $0 == Set(2...36) })
        #expect(throws: Отказ.self) { try ПроверкаЦелых.разбор("другое") }
    }

    private func широкийТип(_ тип: String) -> String {
        let версии = zip(["macOS", "iOS", "tvOS", "watchOS", "xrOS"], [15, 18, 18, 11, 2]).map {
            #"{"domain":"\#($0)","introduced":{"major":\#($1)}}"#
        }.joined(separator: ",")
        return #"{"kind":{"identifier":"swift.struct"},"identifier":{"precise":"s:s\#(тип.count)\#(тип)V"},"pathComponents":["\#(тип)"],"availability":[\#(версии)]}"#
    }

    @Test func точныеПреобразованияЦелых() throws {
        let версия = try ПлатформаApple("arm64-apple-macos15.0")
        func метод(_ глубина: Int) -> String {
            let лишнее = глубина == 1 ? #"{"kind":"conformance","lhs":"Self","rhs":"FixedWidthInteger","rhsPrecise":"s:s17FixedWidthIntegerP"},"# : ""
            return """
            {"kind":{"identifier":"swift.init"},"pathComponents":["Int8","init(exactly:)"],
             "identifier":{"precise":"метод\(глубина)"},
             "declarationFragments":[{"spelling":"init?<T>(exactly source: T) where T : "},
               {"kind":"typeIdentifier","spelling":"BinaryInteger","preciseIdentifier":"s:Sz"}],
             "swiftGenerics":{"parameters":[{"name":"T","depth":\(глубина),"index":0}],
               "constraints":[\(лишнее){"kind":"conformance","lhs":"T","rhs":"BinaryInteger","rhsPrecise":"s:Sz"}]},
             "functionSignature":{"parameters":[{"declarationFragments":[{"spelling":"source: T"}]}]}}
            """
        }
        func граф(_ методы: [String]) -> String {
            let тип = #"{"kind":{"identifier":"swift.struct"},"identifier":{"precise":"целое"},"pathComponents":["Int8"]}"#
            return #"{"module":{"name":"Swift"},"symbols":["# + ([тип] + методы).joined(separator: ",") + "]}"
        }
        func выбрать(_ текст: String) throws -> [Привязка] {
            try СписокПривязок(точныеЦелые: Data(текст.utf8), типы: ["Int8"], версия: версия).привязки
        }
        for методы in [[метод(0)], [метод(1)], [метод(0), метод(1)]] {
            let записи = try выбрать(граф(методы))
            #expect(записи.map(\.ключ) == ["Swift.Int8.init(exactly:Int8)"])
            #expect(записи.first?.вызов == "{ Int8(exactly: $0) } as @Sendable (Int8) -> Int8?")
        }
        #expect(throws: Отказ.self) { try выбрать(граф([метод(0), метод(0)])) }
        let один = граф([метод(0)])
        let другойТип = широкийТип("UInt128")
        let оба = [метод(0), метод(1)].map {
            $0.replacingOccurrences(of: "Int8", with: "UInt128")
                .replacingOccurrences(of: "метод", with: "широкий")
        }
        let вещественный = метод(0).replacingOccurrences(of: "BinaryInteger", with: "BinaryFloatingPoint")
            .replacingOccurrences(of: "s:Sz", with: "иной-протокол")
            .replacingOccurrences(of: "метод", with: "вещественный")
        let два = Data(граф([метод(1), вещественный, другойТип] + оба).utf8)
        let типы = ["Int8", "UInt128"]
        let матрица = try СписокПривязок(точныеЦелые: два, типы: типы, версия: версия)
        #expect(матрица.привязки.map(\.ключ) == [
            "Swift.Int8.init(exactly:Int8)", "Swift.Int8.init(exactly:UInt128)",
            "Swift.UInt128.init(exactly:Int8)", "Swift.UInt128.init(exactly:UInt128)"
        ])
        let код = try сгенерировать([матрица], номер: 1)
        let условие = "macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0"
        #expect(код.components(separatedBy: "if #available(\(условие), *)").count == 4)
        #expect(код.components(separatedBy: "условиеApple: \"\(условие)\"").count == 4)
        #expect(код.components(separatedBy: "if #available(macOS 15.0, *)").count == 2)
        // В расширении clamping параметр называется Other, у собственного метода — T.
        func обычный(_ метка: String, _ глубина: Int) -> String {
            let ограничение = #"{"kind":"conformance","lhs":"Self","rhs":"FixedWidthInteger","rhsPrecise":"s:s17FixedWidthIntegerP"},"#
            var текст = метод(глубина).replacingOccurrences(of: ограничение, with: "")
                .replacingOccurrences(of: "exactly", with: метка)
                .replacingOccurrences(of: "init?", with: "init")
                .replacingOccurrences(of: "метод", with: метка)
            if метка == "clamping" && глубина == 1 {
                текст = текст.replacingOccurrences(of: "T", with: "Other")
            }
            return текст
        }
        let расширение = обычный("clamping", 1)
        let отсечение = обычный("truncatingIfNeeded", 1)
        func все(_ методы: [String]) throws -> [Привязка] {
            try СписокПривязок(точныеЦелые: Data(граф([метод(1)] + методы).utf8),
                              типы: ["Int8"], версия: версия, всеПреобразования: true).привязки
        }
        let три = try все([расширение, отсечение, обычный("clamping", 0), обычный("truncatingIfNeeded", 0)])
        #expect(три.map(\.ключ) == ["Swift.Int8.init(exactly:Int8)", "Swift.Int8.init(clamping:Int8)",
                                    "Swift.Int8.init(truncatingIfNeeded:Int8)"])
        #expect(три.last?.вызов == "{ Int8(truncatingIfNeeded: $0) } as @Sendable (Int8) -> Int8")
        #expect(throws: Отказ.self) { try все([расширение]) }
        #expect(throws: Отказ.self) { try все([расширение, отсечение, отсечение]) }
        // Исправная собственная запись не должна скрыть повреждённую унаследованную.
        for подмена in [#""parameters":[]"#, #""parameters":[{"name":"T","depth":1,"index":0}]"#] {
            let повреждено = расширение.replacingOccurrences(
                of: #""parameters":[{"name":"Other","depth":1,"index":0}]"#, with: подмена)
            #expect(повреждено != расширение)
            #expect(throws: Отказ.self) { try все([повреждено, обычный("clamping", 0), отсечение]) }
        }
        for (до, после) in [("s:Sz", "иной"), ("source: Other", "source: T"), ("init<", "init?<"),
                            ("conformance", "sameType"), ("BinaryInteger", "BinaryFloatingPoint"),
                            (#""kind":{"identifier":"swift.init"}"#,
                             #""kind":{"identifier":"swift.init"},"availability":[{"domain":"macOS","deprecated":{"major":27}}]"#)] {
            #expect(throws: Отказ.self) { try все([расширение.replacingOccurrences(of: до, with: после), отсечение]) }
        }
        let раньше = try ПлатформаApple("arm64-apple-macos14.0")
        #expect(throws: Отказ.self) { try СписокПривязок(точныеЦелые: два, типы: типы, версия: раньше) }
        #expect(throws: Отказ.self) { try СписокПривязок(точныеЦелые: два, типы: типы + типы, версия: версия) }
        for (было, стало) in [("s:Sz", "иной"), ("BinaryInteger", "BinaryFloatingPoint"),
                              ("init?<", "init<"), ("source: T", "source: UInt"),
                              ("Swift", "Другое"), ("conformance", "sameType"),
                              (#""kind":{"identifier":"swift.init"}"#,
                               #""kind":{"identifier":"swift.init"},"availability":[{"domain":"macOS","deprecated":{"major":27}}]"#),
                              (#""kind":{"identifier":"swift.struct"}"#,
                               #""kind":{"identifier":"swift.struct"},"availability":[{"domain":"macOS","introduced":{"major":16}}]"#)] {
            let подмена = один.replacingOccurrences(of: было, with: стало)
            #expect(throws: Отказ.self) { try выбрать(подмена) }
        }
    }

    @Test func триПреобразованияНаОдномВходе() throws {
        let вход = try ПроверкаЦелых.преобразования("входы")
        let ответы = try ПроверкаЦелых.преобразования("ожидания")
        #expect(throws: Отказ.self) { try ПроверкаЦелых.преобразования("неизвестно") }
        let запросы = try вход.split(separator: 10).map { try JSONDecoder().decode(ПроверкаЦелых.Запрос.self, from: Data($0)) }
        let результаты = try ответы.split(separator: 10).map { try JSONDecoder().decode([String: String].self, from: Data($0)) }
        #expect(запросы.map(\.id) == результаты.compactMap { $0["id"] })
        #expect(Set(запросы.map(\.id)).count == запросы.count)
        #expect(Set(запросы.map(\.операция)).count == 432)
        var тройки: [String: [String]] = [:]
        try #require(запросы.count % 3 == 0)
        for i in stride(from: 0, to: запросы.count, by: 3) {
            let имя = запросы[i].операция
            let число = try #require(запросы[i].аргументы["1"])
            let ключ = имя + " " + число
            try #require(тройки[ключ] == nil)
            for (j, метка) in ["exactly", "clamping", "truncatingIfNeeded"].enumerated() {
                try #require(запросы[i+j].операция == имя.replacingOccurrences(of: "exactly", with: метка))
                try #require(запросы[i+j].аргументы == ["1": число])
                тройки[ключ, default: []].append(try #require(результаты[i+j]["результат"]))
            }
        }
        #expect(тройки["Swift.Int8.init(exactly:Int16) 128"] == ["null","127","-128"])
        #expect(тройки["Swift.Int8.init(exactly:Int16) 383"] == ["null","127","127"])
        #expect(тройки["Swift.Int8.init(exactly:Int16) -129"] == ["null","-128","127"])
        #expect(тройки["Swift.UInt8.init(exactly:Int16) -257"] == ["null","0","255"])
        #expect(тройки["Swift.Int8.init(exactly:UInt16) 256"] == ["null","127","0"])
        #expect(тройки["Swift.Int16.init(exactly:Int8) -128"] == ["-128","-128","-128"])
        let максимум = "340282366920938463463374607431768211455"
        #expect(тройки["Swift.Int128.init(exactly:UInt128) " + максимум] ==
                ["null","170141183460469231731687303715884105727","-1"])
        #expect(тройки["Swift.UInt128.init(exactly:Int128) -1"] == ["null","0",максимум])
        #expect(тройки["Swift.Int8.init(exactly:Int128) -170141183460469231731687303715884105728"] == ["null","-128","0"])
    }

    // Вторая модель использует битовые маски вместо десятичного деления генератора.
    @Test @available(macOS 15, *)
    func маскиВсехПреобразований() throws {
        struct Тип {
            let маска: UInt128
            let знак: UInt128
            var максимум: UInt128 { маска ^ знак }
            func текст(_ слово: UInt128) -> String {
                let биты = слово & маска
                if биты & знак == 0 { return String(биты) }
                return "-" + String((~биты & маска) + 1)
            }
        }
        var типы: [String: Тип] = [:]
        for ширина in [8, 16, 32, 64, 128] {
            let маска = UInt128.max >> (128 - ширина)
            типы["Int\(ширина)"] = Тип(маска: маска, знак: 1 << (ширина - 1))
            типы["UInt\(ширина)"] = Тип(маска: маска, знак: 0)
        }
        типы["Int"] = типы["Int64"]
        типы["UInt"] = типы["UInt64"]
        let входы = try ПроверкаЦелых.преобразования("входы").split(separator: 10)
        let ответы = try ПроверкаЦелых.преобразования("ожидания").split(separator: 10)
        try #require(входы.count == ответы.count)
        let декодер = JSONDecoder()
        var охват: [String: Set<String>] = [:]
        for (вход, ответ) in zip(входы, ответы) {
            let запрос = try декодер.decode(ПроверкаЦелых.Запрос.self, from: Data(вход))
            let итог = try декодер.decode([String: String].self, from: Data(ответ))
            let части = запрос.операция.components(separatedBy: CharacterSet(charactersIn: ".(:)"))
            try #require(части.count == 6 && части[0] == "Swift" && части[2] == "init" && части[5].isEmpty)
            let цель = try #require(типы[части[1]])
            let источник = try #require(типы[части[4]])
            let строка = try #require(запрос.аргументы["1"])
            let минус = строка.hasPrefix("-")
            let модуль = try #require(UInt128(минус ? String(строка.dropFirst()) : строка))
            let слово = минус ? 0 &- модуль : модуль
            try #require(источник.текст(слово) == строка)
            let вне = модуль > (минус ? цель.знак : цель.максимум)
            let эталон: String
            switch части[3] {
            case "exactly": эталон = вне ? "null" : строка
            case "clamping": эталон = вне ? цель.текст(минус ? цель.знак : цель.максимум) : строка
            case "truncatingIfNeeded": эталон = цель.текст(слово)
            default: throw Отказ("Лишнее преобразование")
            }
            #expect(итог == ["id": запрос.id, "результат": эталон], "\(запрос.операция) \(строка)")
            охват[запрос.операция, default: []].insert(строка)
        }
        // Проверка охвата обнаружит потерю входа, даже если пропадёт и соответствующий ответ.
        for (назначение, цель) in типы {
            for (начало, источник) in типы {
                var нужны: Set<String> = []
                for минус in [false, true] {
                    let вход = минус ? источник.знак : источник.максимум
                    let край = минус ? цель.знак : цель.максимум
                    var числа: Set<UInt128> = [0, 1, вход, край, 9_007_199_254_740_993]
                    if край > 0 { числа.insert(край - 1) }
                    if край < UInt128.max { числа.insert(край + 1) }
                    if цель.маска < UInt128.max { числа.formUnion([цель.маска, цель.маска + 1, цель.маска + 2]) }
                    for число in числа where число <= вход {
                        нужны.insert(минус && число != 0 ? "-\(число)" : String(число))
                    }
                }
                for режим in ["exactly", "clamping", "truncatingIfNeeded"] {
                    let ключ = "Swift.\(назначение).init(\(режим):\(начало))"
                    #expect(охват[ключ]?.isSuperset(of: нужны) == true, "\(ключ)")
                }
            }
        }
    }

    @Test func границыТочногоПреобразования() throws {
        let вход = try ПроверкаЦелых.точные("входы")
        let ответы = try ПроверкаЦелых.точные("ожидания")
        #expect(throws: Отказ.self) { try ПроверкаЦелых.точные("иначе") }
        let запросы = try вход.split(separator: 10).map { try JSONDecoder().decode(ПроверкаЦелых.Запрос.self, from: Data($0)) }
        let результаты = try ответы.split(separator: 10).map { try JSONDecoder().decode([String: String].self, from: Data($0)) }
        #expect(запросы.map(\.id) == результаты.compactMap { $0["id"] })
        #expect(Set(запросы.map(\.операция)).count == 144)
        #expect(Set(запросы.map(\.id)).count == запросы.count)
        func ответ(_ цель: String, _ источник: String, _ число: String) throws -> String {
            let имя = "Swift.\(цель).init(exactly:\(источник))"
            let номера = запросы.indices.filter { запросы[$0].операция == имя && запросы[$0].аргументы["1"] == число }
            try #require(номера.count == 1)
            return try #require(результаты[номера[0]]["результат"])
        }
        for (число, итог) in [("-129","null"), ("-128","-128"), ("-127","-127"), ("126","126"), ("127","127"), ("128","null")] {
            #expect(try ответ("Int8", "Int16", число) == итог)
        }
        #expect(try ответ("UInt128", "Int8", "-1") == "null")
        #expect(try ответ("UInt", "Int", "0") == "0")
        #expect(try ответ("Int128", "UInt128", "170141183460469231731687303715884105728") == "null")
        let максимум = "340282366920938463463374607431768211455"
        #expect(try ответ("UInt128", "UInt128", максимум) == максимум)
        let минимум = "-170141183460469231731687303715884105728"
        #expect(try ответ("Int128", "Int128", минимум) == минимум)
    }

    @Test func векторыЦелых() throws {
        let входы = try ПроверкаЦелых.поток("входы")
        let ответы = try ПроверкаЦелых.поток("ожидания")
        #expect(throws: Отказ.self) { try ПроверкаЦелых.поток("прочее") }
        #expect(входы.last == 10 && ответы.last == 10)
        let запросы = try входы.split(separator: 10).map {
            try JSONDecoder().decode(ПроверкаЦелых.Запрос.self, from: Data($0))
        }
        let результаты = try ответы.split(separator: 10).map {
            try JSONDecoder().decode([String: String].self, from: Data($0))
        }
        #expect(запросы.map(\.id) == результаты.compactMap { $0["id"] })
        #expect(Set(запросы.map(\.id)).count == запросы.count)
        #expect(Set(запросы.map(\.операция)).count == запросы.count)
        func ответ(_ имя: String) throws -> String {
            let индекс = try #require(запросы.firstIndex { $0.операция == имя })
            return try #require(результаты[индекс]["результат"])
        }
        #expect(try ответ("Swift.Int8.min()") == "-128")
        #expect(try ответ("Swift.UInt128.max()") == "340282366920938463463374607431768211455")
        #expect(try ответ("Swift.Int.bitWidth()") == "64")
        #expect(try ответ("Swift.UInt16.byteSwapped(UInt16)") == "256")
        #expect(try ответ("Swift.Int32.<(Int32,Int32)") == "false")
        #expect(!запросы.contains { $0.операция.contains("hashValue") })
    }

    @Test func обновлениеИсходниковSDK() throws {
        typealias Б = ПроверкаSDK.Библиотеки
        let а = Data((меткаПривязок + "\n// ё\n").utf8)
        let б = Data((меткаПривязок + "\n// е\u{308}\n").utf8)
        let ручной = Data("// ручная правка\n".utf8)
        #expect(try Б.изменённыеЧасти(["A.swift": а], [:]) == ["A.swift"])
        #expect(try Б.изменённыеЧасти(["A.swift": а], ["A.swift": а]).isEmpty)
        #expect(try Б.изменённыеЧасти(["A.swift": а], ["A.swift": б]) == ["A.swift"])
        #expect(throws: Отказ.self) { try Б.изменённыеЧасти(["A.swift": а], ["Лишний.swift": б]) }
        #expect(throws: Отказ.self) { try Б.изменённыеЧасти(["A.swift": а], ["A.swift": ручной]) }
        #expect(throws: Отказ.self) { try Б.изменённыеЧасти(["A.swift": ручной], [:]) }
        #expect(throws: Отказ.self) { try Б.изменённыеЧасти(["../A.swift": а], [:]) }
        #expect(throws: Отказ.self) { try Б.изменённыеЧасти(["A.swift": а, "a.swift": б], [:]) }
    }

    @Test func псевдонимыЧиселSDK() throws {
        typealias Б = ПроверкаSDK.Библиотеки
        func пара(_ модуль: String, _ тип: String, _ вход: String, _ выход: String) throws -> String? {
            let ключ = "\(модуль).\(тип).init(rawValue:\(вход))"
            let чтение = "\(модуль).\(тип).rawValue(\(тип))"
            let вызов = "{ \(тип)(rawValue: $0) } as @Sendable (\(вход)) -> \(тип)"
            let запись = Б.Запись(ключ: ключ, строка: "        добавить(\"\(ключ)\", \"\(тип)\", \"\(вызов)\", \(вызов))", импорты: ["import \(модуль)"])
            let свойство = Б.Запись(ключ: чтение, строка: "        добавить(\"\(чтение)\", \"\(выход)\", \"...\", ...)", импорты: запись.импорты)
            return try Б.остатокКодов(выход.isEmpty ? [ключ: запись] : [ключ: запись, чтение: свойство])[ключ]
        }
        #expect(try пара("AppleArchive", "ArchiveCompression", "UInt32", "ArchiveCompression.RawValue") == "уже есть")
        #expect(try пара("CoreHID", "HIDReportID", "UInt8", "HIDReportID.RawValue") == "уже есть")
        #expect(try пара("CoreHID", "HIDReportID", "UInt16", "HIDReportID.RawValue")?.hasPrefix("отказ") == true)
        #expect(try пара("Other", "HIDReportID", "UInt8", "HIDReportID.RawValue")?.hasPrefix("отказ") == true)
        #expect(try пара("CoreFoundation", "CFCalendarUnit", "CFOptionFlags", "") == "выводится")
        #expect(try пара("Other", "X", "CFOptionFlags", "") == "другая сигнатура")
        #expect(try пара("Other", "X", "X.RawValue", "X.RawValue") == "другая сигнатура")
        #expect(try пара("Other", "X", "String", "") == "выводится")
        #expect(try пара("Other", "X", "String", "String") == "уже есть")
        #expect(try пара("Other", "X", "String", "Int")?.hasPrefix("отказ") == true)
        #expect(try пара("Other", "X", "CFString", "") == "другая сигнатура")
        let ключ = "AVFAudio.X.init(rawValue:Darwin.OSStatus)"
        let вызов = "{ X(rawValue: $0) } as @Sendable (Darwin.OSStatus) -> X?"
        func состояние(_ зависимость: String) throws -> String? {
            let строка = "        добавить(\"\(ключ)\", \"X?\", \"\(вызов)\", \(вызов), зависимости: [\"\(зависимость)\"])"
            let запись = Б.Запись(ключ: ключ, строка: строка, импорты: ["import AVFAudio", "import Darwin"])
            return try Б.остатокКодов([ключ: запись])[ключ]
        }
        #expect(try состояние("Darwin") == "выводится")
        #expect(try состояние("Other")?.hasPrefix("отказ") == true)
    }

    @Test func эталоныЧтенийSDK() throws {
        typealias Б = ПроверкаSDK.Библиотеки
        var корень = URL(fileURLWithPath: #filePath)
        for _ in 0..<4 { корень.deleteLastPathComponent() }
        let база = корень.appendingPathComponent("Приложения/FUMA/Привязки")
        let каталог = база.appendingPathComponent("Библиотеки")
        let образец = try Б.образецКодов(каталог)
        #expect(образец["Metal.swift"]?.contains("MTLPixelFormat.") == true)
        #expect(образец["AppleArchive.swift"]?.contains("let _: UInt32.Type = ArchiveCompression.RawValue.self") == true)
        #expect(образец["CoreHID.swift"]?.contains("let _: UInt8.Type = HIDReportID.RawValue.self") == true)
        #expect(образец["CoreFoundation.swift"]?.contains("let _: UInt.Type = CFOptionFlags.self") == true)
        #expect(образец.values.allSatisfy { $0.hasPrefix("// @generated ") && !$0.contains("КаталогAPI") })
        func файл(_ имя: String) throws -> Data { try Data(contentsOf: база.appendingPathComponent("Коды/" + имя)) }
        let значения = try JSONDecoder().decode([String: String].self, from: файл("значения.json"))
        let карта = try JSONDecoder().decode([String: String].self, from: Б.остатокКодов(каталог))
        let недоступен = "Accelerate.vImage.BufferType.init(rawValue:Int)"
        let исходнаяКарта = try JSONDecoder().decode(
            [String: String].self,
            from: Data(contentsOf: база.appendingPathComponent("коды-исходного-выпуска.json"))
        )
        #expect(исходнаяКарта[недоступен] == "недоступен — SDK требует BufferType.init(bufferTypeCode:model:)")
        #expect(карта[недоступен] == nil)
        #expect(образец["Accelerate.swift"]?.contains(недоступен) == false)
        let ожидаемые = Set(карта.filter { ["выводится", "уже есть"].contains($0.value) }.keys)
        #expect(Set(значения.keys) == ожидаемые)
        let основа = try #require(образец["main.swift"])
        #expect(основа.contains("guard значения.count == \(ожидаемые.count) else"))
        #expect(!основа.contains("return \"?\""))
        let поток = try Б.проверкаКодов(каталог, значения)
        let вход = try файл("проверка.jsonl"), ожидание = try файл("ожидание.jsonl")
        #expect(вход == поток.вход)
        #expect(ожидание == поток.ожидание)
        let строки = вход.split(separator: 10)
        #expect(строки.count == ожидание.split(separator: 10).count)
        let метка = "Foundation.NSLinguisticTag.init(rawValue:String)"
        let значение = try #require(значения[метка])
        #expect(значение.utf8.elementsEqual("@!a/Ё🙂\n\"\\".utf8))
        let индекс = try #require(строки.firstIndex { String(decoding: $0, as: UTF8.self).contains(метка) })
        let запрос = try JSONSerialization.jsonObject(with: Data(строки[индекс])) as? [String: Any]
        let аргументы = try #require(запрос?["аргументы"] as? [String: String])
        let ответ = try JSONDecoder().decode([String: String].self, from: Data(ожидание.split(separator: 10)[индекс+1]))
        let литерал = try #require(аргументы["1"])
        #expect(литерал.first == "\"")
        #expect(try JSONDecoder().decode(String.self, from: Data(литерал.utf8)) == значение)
        #expect(ответ["результат"] == литерал)
        var плохие = значения
        плохие["Metal.MTLPixelFormat.init(rawValue:UInt)"] = "-1"
        #expect(throws: Отказ.self) { try Б.проверкаКодов(каталог, плохие) }
        #expect(throws: Отказ.self) { try Б.проверкаКодов(каталог, [:]) }
    }

    @Test func всеЧтенияSDK() throws {
        typealias Б = ПроверкаSDK.Библиотеки
        var корень = URL(fileURLWithPath: #filePath)
        for _ in 0..<4 { корень.deleteLastPathComponent() }
        let приложение = корень.appendingPathComponent("Приложения/FUMA")
        let база = приложение.appendingPathComponent("Привязки")
        let исходники = приложение.appendingPathComponent("macOS/Sources/ИсполнениеОператора")
        let файлы = try Б.файлыКодов(база.appendingPathComponent("Библиотеки"))
        let имена = try FileManager.default.contentsOfDirectory(atPath: исходники.path)
            .filter { $0.hasPrefix("Коды") && $0.hasSuffix(".swift") }
        #expect(Set(имена) == Set(файлы.keys))
        let карта = try JSONDecoder().decode([String: String].self, from:
            Data(contentsOf: база.appendingPathComponent("коды-исходного-выпуска.json")))
        let исключения = try JSONDecoder().decode([String: String].self, from:
            Data(contentsOf: база.appendingPathComponent("недоступные-символы-macOS.json")))
        let ожидаются = Set(карта.filter { $0.value == "выводится" && исключения[$0.key] == nil }.keys.map { ключ in
            let имя = String(ключ.prefix { $0 != "(" }.dropLast(5))
            return имя + ".rawValue(" + имя.drop { $0 != "." }.dropFirst() + ")"
        })
        var найдены = Set<String>()
        let список = try #require(файлы["КодыSDK.swift"])
        #expect(!файлы.values.contains { $0.contains("RenderLayer.rawValue(RenderLayer)") })
        #expect(карта["RealityFoundation.RenderLayer.init(rawValue:String)"] == "нет свойства rawValue в SDK 27.3")
        for (имя, текст) in файлы {
            let байты = try Data(contentsOf: исходники.appendingPathComponent(имя))
            #expect(байты.elementsEqual(текст.utf8), "\(имя)")
            guard имя != "КодыSDK.swift" else { continue }
            let метод = "подключить" + имя.dropLast(6) + "()"
            #expect(список.components(separatedBy: метод).count == 2)
            #expect(текст.contains("mutating func " + метод))
            for строка in текст.split(separator: "\n") where строка.hasPrefix("        добавить(") {
                let ключ = String(строка.split(separator: "\"")[1])
                try #require(найдены.insert(ключ).inserted)
            }
        }
        #expect(найдены == ожидаются)
    }

    @Test func выпускКодовSDK() throws {
        typealias Б = ПроверкаSDK.Библиотеки
        var корень = URL(fileURLWithPath: #filePath)
        for _ in 0..<4 { корень.deleteLastPathComponent() }
        let приложение = корень.appendingPathComponent("Приложения/FUMA")
        let база = приложение.appendingPathComponent("Привязки")
        let каталог = база.appendingPathComponent("Библиотеки")
        for модуль in ["Metal", "CoreGraphics", "CoreText", "ImageIO", "QuartzCore", "ModelIO", "SpriteKit"] {
            let папка = база.appendingPathComponent(модуль + "/RawValue")
            func файл(_ имя: String) throws -> Data { try Data(contentsOf: папка.appendingPathComponent(имя)) }
            let числа = try JSONDecoder().decode([String: String].self, from: файл("числа.json"))
            let набор = try Б.коды(каталог, модуль, числа)
            let путь = приложение.appendingPathComponent("macOS/Sources/ИсполнениеОператора/Коды\(модуль).swift")
            let код = try Data(contentsOf: путь), вход = try файл("проверка.jsonl")
            let ожидание = try файл("ожидание.jsonl"), охват = try файл("охват.json")
            #expect(код.elementsEqual(набор.код.utf8), "\(модуль), регистрации")
            #expect(вход.elementsEqual(набор.вход), "\(модуль), запросы")
            #expect(ожидание.elementsEqual(набор.ожидание), "\(модуль), ответы")
            #expect(охват.elementsEqual(набор.охват), "\(модуль), охват")
        }
    }

    @Test func кодПрофиляВидеоБезСменыЗнака() throws {
        typealias Б = ПроверкаSDK.Библиотеки
        var корень = URL(fileURLWithPath: #filePath)
        for _ in 0..<4 { корень.deleteLastPathComponent() }
        let база = корень.appendingPathComponent("Приложения/FUMA/Привязки/Библиотеки")
        let тип = "CMFormatDescription.Extensions.Value.MPEG2VideoProfile"
        let ключ = "CoreMedia.\(тип).rawValue(\(тип))"
        var вход = Data("{\"id\":\"1\",\"операция\":\"\(ключ)\",\"аргументы\":{}}\n".utf8)
        let код = try Б.регистрацииПотока(база, сКодами: true) {
            defer { вход.removeAll() }
            return вход.isEmpty ? nil : вход
        }
        #expect(код.contains("добавить(\"\(ключ)\", \"UInt32\","))
        #expect(код.contains("(\(тип)) -> UInt32"))
        #expect(throws: Отказ.self) { try Б.коды(база, "CoreMedia", [:]) }
    }

    @Test func остатокКодовSDK() throws {
        typealias Б = ПроверкаSDK.Библиотеки
        let ключ = "M.X.init(rawValue:Int)"
        let свойство = "M.X.rawValue(X)"
        let код = "{ X(rawValue: $0) } as @Sendable (Int) -> X?"
        let строка = "        добавить(\"\(ключ)\", \"X?\", \"\(код)\", \(код))"
        func запись(_ имя: String, _ текст: String) -> Б.Запись {
            Б.Запись(ключ: имя, строка: текст, импорты: ["import M"])
        }
        let обычная = запись(ключ, строка)
        let чтение = запись(свойство, "        добавить(\"\(свойство)\", \"Int\", \"...\", ...)")
        let другая = "M.Y.init(rawValue:String)"
        let исходное = try Б.остатокКодов([ключ: обычная, другая: запись(другая, "")])
        #expect(исходное[ключ] == "выводится")
        #expect(исходное[другая]?.hasPrefix("отказ") == true)
        #expect(try Б.остатокКодов([ключ: обычная, свойство: чтение]) == [ключ: "уже есть"])
        #expect(try Б.остатокКодов([ключ: запись(ключ, строка + " ?")])[ключ]?.hasPrefix("отказ") == true)
        let условие = запись(ключ, "        #if arch(arm64)\n\(строка)\n        #endif")
        #expect(try Б.остатокКодов([ключ: условие])[ключ] == "выводится")
    }

    @Test func отборКодовSDK() throws {
        typealias Б = ПроверкаSDK.Библиотеки
        var корень = URL(fileURLWithPath: #filePath)
        for _ in 0..<4 { корень.deleteLastPathComponent() }
        let база = корень.appendingPathComponent("Приложения/FUMA/Привязки/Библиотеки")
        let всё = try Б.коды(база, "QuartzCore", [:])
        func отбор(_ ключи: Set<String>) throws -> (Data, Data) {
            try Б.отобратьКоды(всё.вход, всё.ожидание, ключи)
        }
        let исходное = try отбор([])
        #expect(исходное.0 == всё.вход && исходное.1 == всё.ожидание)
        let меньше = try отбор(["QuartzCore.CAConstraintAttribute.rawValue(CAConstraintAttribute)"])
        let строки = String(decoding: меньше.0, as: UTF8.self)
        #expect(!строки.contains("CAConstraintAttribute") && строки.contains("CACornerMask"))
        #expect(меньше.0.split(separator: 10).count == меньше.1.split(separator: 10).count)
        #expect(throws: Отказ.self) { try отбор(["неизвестный"]) }
        #expect(throws: Отказ.self) { try отбор(["освободить-значение"]) }
        #expect(throws: Отказ.self) { try Б.отобратьКоды(всё.вход.dropLast(), всё.ожидание, []) }
        #expect(throws: Отказ.self) { try Б.отобратьКоды(всё.вход, всё.вход, []) }
    }

    @Test func целыеКодыSDK() throws {
        typealias Б = ПроверкаSDK.Библиотеки
        var корень = URL(fileURLWithPath: #filePath)
        for _ in 0..<4 { корень.deleteLastPathComponent() }
        let база = корень.appendingPathComponent("Приложения/FUMA/Привязки/Библиотеки")
        let ключ = "Metal.MTLPixelFormat.rawValue(MTLPixelFormat)"
        let имя = "Metal.MTLPixelFormat.bgra8Unorm()"
        let набор = try Б.коды(база, "Metal", [имя: "80"])
        #expect(набор.код.hasPrefix("// @generated "))
        #expect(набор.код.contains("добавить(\"\(ключ)\", \"UInt\","))
        #expect(набор.код.contains("{ $0.rawValue } as @Sendable (MTLPixelFormat) -> UInt"))
        #expect(набор.код.components(separatedBy: ключ).count == 2)
        let запросы = String(decoding: набор.вход, as: UTF8.self).components(separatedBy: "\n")
        let ответы = String(decoding: набор.ожидание, as: UTF8.self).components(separatedBy: "\n")
        #expect(запросы.count == ответы.count)
        let i = try #require(запросы.firstIndex { $0.contains(имя) })
        #expect(запросы[i + 1].contains(ключ) && ответы[i + 1].contains("\"результат\":\"80\""))
        #expect(запросы[i + 2].contains(ключ))
        #expect(запросы[i + 3].contains("Metal.MTLPixelFormat.init(rawValue:UInt)"))
        #expect(запросы[i + 4].contains("Metal.MTLPixelFormat.!="))
        #expect(ответы[i + 4].contains("\"результат\":\"false\""))
        #expect(запросы[i + 4].contains("\"2\":\"@!b\""))
        let глиф = "CoreGraphics.CGGlyphDeprecatedEnum.init(rawValue:Int32)"
        let старый = try Б.коды(база, "CoreGraphics", [глиф: "0"])
        #expect(String(decoding: старый.вход, as: UTF8.self).contains("\"1\":\"@!a\""))
        #expect(throws: Отказ.self) { try Б.коды(база, "CoreGraphics", [глиф: "2147483648"]) }
        let строка = "{\"id\":\"1\",\"операция\":\"\(ключ)\",\"аргументы\":{}}\n"
        func выбор(_ разрешены: Bool, _ имя: String) throws -> String {
            var данные: Data? = Data(строка.replacingOccurrences(of: ключ, with: имя).utf8)
            return try Б.регистрацииПотока(база, сКодами: разрешены) {
                defer { данные = nil }
                return данные
            }
        }
        #expect(throws: Отказ.self) { try выбор(false, ключ) }
        #expect(throws: Отказ.self) { try выбор(true, "Metal.MTLНет.rawValue(MTLНет)") }
        let выборка = try выбор(true, ключ)
        #expect(выборка.contains("import Metal\n") && выборка.contains(ключ))
        #expect(!выборка.contains("init(rawValue:"))
        #expect(!старый.код.contains("CGPathFillRule.rawValue"))
        #expect(String(decoding: старый.вход, as: UTF8.self).contains("CGPathFillRule.rawValue"))
        let шрифт = try Б.коды(база, "CoreText", [:])
        #expect(String(decoding: шрифт.вход, as: UTF8.self).contains("CTFontTableOptions.rawValue"))
        for модуль in ["", "../Metal", "Нет"] {
            #expect(throws: Отказ.self) { try Б.коды(база, модуль, [:]) }
        }
        for неверные in [[имя: "abc"], [имя: "-1"], [имя: "080"], [ключ: "80"]] {
            #expect(throws: Отказ.self) { try Б.коды(база, "Metal", неверные) }
        }
    }

    @Test func переносимыеМножестваВыводятсяИзСигнатур() throws {
        typealias Б = ПроверкаSDK.Библиотеки
        let а = "Foundation.X.f(items:Set<X.Name>)"
        let б = "Foundation.Y.g(Swift.Set<X.Name>,more:Set<UUID>)"
        let код = try Б.множества([а, б, "Foundation.X.h([String])"])
        let обратно = try Б.множества([б, а])
        #expect(код == обратно)
        #expect(код.components(separatedBy: "FUMA.Set.fromArray([X.Name])").count == 2)
        #expect(код.contains("FUMA.Set.fromArray([UUID])"))
        #expect(!код.contains("fromArray([String])"))
        #expect(throws: Отказ.self) { try Б.множества(["Foundation.X.h(NotSet<String>)"]) }
        #expect(throws: Отказ.self) { try Б.множества(["Foundation.X.h(Set<X..Name>)"]) }
    }

    @Test func переносимыеСловариВыводятсяИзСигнатур() throws {
        typealias Б = ПроверкаSDK.Библиотеки
        let а = "Foundation.X.f(items:[X.Name : X.Value])"
        let б = "Foundation.Y.g([X.Name:X.Value],more:[Int : UUID])"
        let код = try Б.словари([а, б, "Foundation.X.h([String])"])
        let перестановка = try Б.словари([б, а])
        #expect(код == перестановка)
        #expect(код.components(separatedBy: "FUMA.Dictionary.fromArrays([X.Name],[X.Value]) throws").count == 2)
        #expect(код.contains("FUMA.Dictionary.fromArrays([Int],[UUID]) throws"))
        #expect(throws: Отказ.self) { try Б.словари(["Foundation.X.h([String])"]) }
        #expect(throws: Отказ.self) { try Б.словари(["Foundation.X.h([X..Name : Value])"]) }
    }

    @Test func переносимыеОшибкиСвязаныСоСтрокамиРегистраций() throws {
        let код = """
        import Foundation
            добавить("Foundation.URL.a()", "Void", "{}", {})
            добавитьИзменение("Foundation.URL.b()", "Void", "{}", {})
        """
        func разобрать(_ текст: String) throws -> [String: String] {
            try ПроверкаSDK.Библиотеки.отказы(код, текст)
        }
        let первая = "Проба.swift:2:17: error: нет члена: a  "
        let отчёт = первая + "\n  контекст\nМодуль:1:1: note: тип\nПроба.swift:2:22: error: следствие\nПроба.swift:3:9: error: нет b"
        #expect(try разобрать(отчёт) == ["Foundation.URL.a()": "нет члена: a", "Foundation.URL.b()": "нет b"])
        let обратный = отчёт.components(separatedBy: "\n").reversed().joined(separator: "\n")
        #expect(try разобрать(обратный) == разобрать(отчёт))
        let равные = первая + "\nПроба.swift:2:17: error: a"
        #expect(try разобрать(равные)["Foundation.URL.a()"] == "a")
        for сбой in ["", "error: модуль", "иной.swift:2:1: error: x", "Проба.swift:0:1: error: x",
                     "Проба.swift:1:1: error: x", "Проба.swift:4:1: error: x", "Проба.swift:2:1: error:  ",
                     "Проба.swift:2:1: warning: x", "fatal error: сбой", "<unknown>:0: error: сбой"] {
            let текст = сбой.isEmpty ? "" : первая + "\n" + сбой
            #expect(throws: Отказ.self) { try разобрать(текст) }
        }
    }

    @Test func выборкаБиблиотекиSwiftДляLinux() throws {
        typealias Б = ПроверкаSDK.Библиотеки
        var корень = URL(fileURLWithPath: #filePath)
        for _ in 0..<4 { корень.deleteLastPathComponent() }
        let база = корень.appendingPathComponent("Приложения/FUMA/Привязки")
        let каталог = база.appendingPathComponent("Библиотеки")
        let выпуск = база.appendingPathComponent("Swift/Double-Linux-ARM64")
        let ключи = try ПроверкаSDK.прочитатьКлючи(выпуск.appendingPathComponent("ключи.json").path)
        let код = try Б.выборкаМодуля(каталог, модуль: "Swift", подключение: "подключитьDoubleLinux", ключи: ключи)
        let имя = "Double.swift"
        let суммы = try String(contentsOf: выпуск.appendingPathComponent("SHA256SUMS"), encoding: .utf8)
        let хэш = ТочкаSIL.хэш(Data(код.utf8))
        #expect(суммы.split(separator: "\n").contains(Substring("\(хэш)  \(имя)")))
        #expect(throws: Отказ.self) {
            try Б.выборкаМодуля(каталог, модуль: "Swift", подключение: "подключитьDoubleLinux",
                                 ключи: ключи.union(["Swift.Double.отсутствует()"]))
        }
    }

    @Test func выборкаUUIDСПрежнимиКлючамиLinux() throws {
        typealias Б = ПроверкаSDK.Библиотеки
        var корень = URL(fileURLWithPath: #filePath)
        for _ in 0..<4 { корень.deleteLastPathComponent() }
        let база = корень.appendingPathComponent("Приложения/FUMA/Привязки")
        let каталог = база.appendingPathComponent("Библиотеки")
        let выпуск = база.appendingPathComponent("Foundation/UUID-Linux-ARM64")
        let ключи = try ПроверкаSDK.прочитатьКлючи(выпуск.appendingPathComponent("ключи.json").path)
        let обычный = try Б.выборкаМодуля(каталог, модуль: "Foundation", подключение: "подключитьUUIDLinux", ключи: ключи)
        let дляLinux = try Б.выборкаМодуля(каталог, модуль: "Foundation", подключение: "подключитьUUIDLinux",
                                         ключи: ключи, пространствоКлючей: "FoundationEssentials")
        #expect(дляLinux == обычный.replacingOccurrences(of: #"добавить("Foundation.UUID."#,
                                                        with: #"добавить("FoundationEssentials.UUID."#))
        #expect(throws: Отказ.self) {
            try Б.выборкаМодуля(каталог, модуль: "Foundation", подключение: "подключитьUUIDLinux",
                                 ключи: ключи, пространствоКлючей: "Foundation.Other")
        }
    }

    @Test func сверкаДубликатовSDKРазличаетКлючИВыражение() throws {
        typealias Б = ПроверкаSDK.Библиотеки
        var корень = URL(fileURLWithPath: #filePath)
        for _ in 0..<4 { корень.deleteLastPathComponent() }
        let библиотека = корень.appendingPathComponent("Приложения/FUMA/Привязки/Библиотеки")
        let общийКлюч = "Foundation.UUID.uuidString(UUID)"
        let ключ = "FoundationEssentials.UUID.uuidString(UUID)"
        let код = try Б.выборкаМодуля(библиотека, модуль: "Foundation", подключение: "проба",
                                     ключи: [общийКлюч], пространствоКлючей: "FoundationEssentials")
        let файлы = FileManager.default
        let папка = файлы.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try файлы.createDirectory(at: папка, withIntermediateDirectories: false)
        defer { try? файлы.removeItem(at: папка) }
        let исходник = папка.appendingPathComponent("Проба.swift")
        let псевдонимы = ["FoundationEssentials": "Foundation"]
        try Data(код.utf8).write(to: исходник)
        let совпадение = try Б.сверитьДубликаты(библиотека, исходники: [исходник], модули: псевдонимы)
        #expect(совпадение.совпадают == [ключ])
        #expect(throws: Отказ.self) {
            try Б.сверитьДубликаты(библиотека, исходники: [исходник, исходник], модули: псевдонимы)
        }

        let другое = код.replacingOccurrences(of: "$0.uuidString", with: "$0.description")
        try Data(другое.utf8).write(to: исходник)
        let различие = try Б.сверитьДубликаты(библиотека, исходники: [исходник], модули: псевдонимы)
        #expect(различие.совпадают.isEmpty)
        #expect(различие.различаются == [ключ])

        let неизвестныйКлюч = "FoundationEssentials.UUID.отсутствует(UUID)"
        try Data(код.replacingOccurrences(of: ключ, with: неизвестныйКлюч).utf8).write(to: исходник)
        let отсутствует = try Б.сверитьДубликаты(библиотека, исходники: [исходник], модули: псевдонимы)
        #expect(отсутствует.нетВБиблиотеке == [неизвестныйКлюч])
    }

    @Test func регистрацииПотокаSDK() throws {
        typealias Б = ПроверкаSDK.Библиотеки
        var корень = URL(fileURLWithPath: #filePath)
        for _ in 0..<4 { корень.deleteLastPathComponent() }
        let каталог = корень.appendingPathComponent("Приложения/FUMA/Привязки/Библиотеки")
        func строка(_ ключ: String) -> String {
            "{\"id\":\"1\",\"операция\":\"\(ключ)\",\"аргументы\":{}}\n"
        }
        let а = строка("Swift.Int.==(Int,Int)")
        let б = строка("UniformTypeIdentifiers.UTType.png()")
        let удалить = строка("освободить-значение")
        func код(_ вход: String, недоступные: [String: String] = [:]) throws -> String {
            var байты = Data(вход.utf8)[...]
            return try Б.регистрацииПотока(каталог, недоступные: недоступные) {
                guard !байты.isEmpty else { return nil }
                let блок = байты.prefix(31)
                байты = байты.dropFirst(блок.count)
                return блок
            }
        }
        func отдельные(_ текст: String) throws -> [String: String] {
            var остаток: Data? = Data(текст.utf8)
            let данные = try Б.файлыПотока(каталог, сКодами: false) {
                defer { остаток = nil }
                return остаток
            }
            return try JSONDecoder().decode([String: String].self, from: данные)
        }
        let части = try отдельные(а + б + удалить + а)
        #expect(try отдельные(б + а) == части)
        #expect(Set(части.keys) == ["Основа.swift", "часть-0.swift", "часть-1.swift"])
        #expect(части.values.allSatisfy { $0.hasPrefix("// @generated ") })
        #expect(части["Основа.swift"]?.contains("модуль1()") == true)
        #expect(части.values.filter { $0.contains("UTType.png()") }.count == 1)
        #expect(!части.values.contains { $0.contains("UTType.png()") && $0.contains("Swift.Int.==") })
        let текст = try код(а + б + удалить + а)
        let обратно = try код(б + а)
        #expect(текст == обратно)
        #expect(текст.hasPrefix("// @generated "))
        #expect(текст.contains("import UniformTypeIdentifiers\n"))
        #expect(текст.contains("import Swift\n"))
        #expect(текст.contains("mutating func модуль1()"))
        #expect(текст.components(separatedBy: "добавить(\"Swift.Int.==(Int,Int)\"").count == 2)
        #expect(текст.contains("UTType.png()") && !текст.contains("UTType.jpeg()"))
        #expect(!текст.contains("освободить-значение"))
        let нет = ["UniformTypeIdentifiers.UTType.png()": "Член отсутствует в стандартной библиотеке цели"]
        let отказ = try код(а + б, недоступные: нет)
        #expect(отказ.contains("добавитьНедоступную(\"UniformTypeIdentifiers.UTType.png()\")"))
        #expect(!отказ.contains("import UniformTypeIdentifiers"))
        #expect(отказ.contains("добавить(\"Swift.Int.==(Int,Int)\""))
        #expect(throws: Отказ.self) { _ = try код(а, недоступные: нет) }
        #expect(throws: Отказ.self) { _ = try код(а + строка("Swift.нет()"), недоступные: ["Swift.нет()": "нет"]) }
        #expect(throws: Отказ.self) { _ = try код(а, недоступные: ["Swift.Int.==(Int,Int)": " "]) }
        let нетSwift = ["Swift.UnsafeCurrentTask.name(UnsafeCurrentTask)": "Нет члена на цели"]
        let профиль = try Б.регистрацииВыпускаSwift(каталог, недоступные: нетSwift)
        #expect(профиль.contains("добавитьНедоступную(\"Swift.UnsafeCurrentTask.name(UnsafeCurrentTask)\")"))
        #expect(!профиль.contains("добавить(\"Swift.UnsafeCurrentTask.name(UnsafeCurrentTask)\""))
        let число = профиль.split(separator: "\n").filter { $0.hasPrefix("        добавить") }.count
        #expect(try число == Б.регистрацииSwift(каталог).count)
        #expect(throws: Отказ.self) { _ = try Б.регистрацииВыпускаSwift(каталог, недоступные: нет) }
        let предел = а.dropLast() + String(repeating: " ", count: 4097 - а.utf8.count)
        let граничный = try код(String(предел) + "\n")
        #expect(try код(а) == граничный)
        for вход in ["", удалить, а + "\n", String(б.dropLast()), а + "null\n", а + строка("Swift.нет()"),
                     строка("../Swift.x"), а + "{\"операция\":\"Swift.Int.==(Int,Int)\"}\n",
                     а.replacingOccurrences(of: "\"1\"", with: "\"\""), String(предел) + " \n",
                     String(repeating: а, count: 65537)] {
            #expect(throws: Отказ.self) { _ = try код(вход) }
        }
    }

    @Test func регистрацииВыпускаSDKСИмпортамиЦели() throws {
        typealias Б = ПроверкаSDK.Библиотеки
        var корень = URL(fileURLWithPath: #filePath)
        for _ in 0..<4 { корень.deleteLastPathComponent() }
        let библиотека = корень.appendingPathComponent("Приложения/FUMA/Привязки/Библиотеки")
        let пример = "Foundation.NSCharacterSet.longCharacterIsMember(NSCharacterSet,Darwin.UTF32Char)"
        let отказ = "Foundation.URLRequest.allowsConstrainedNetworkAccess(URLRequest)"
        let рабочий = "Foundation.HTTPURLResponse.statusCode(HTTPURLResponse)"
        let импорты = Б.ИмпортыЦели(
            отсутствуют: ["Darwin", "ObjectiveC", "CoreServices", "System", "Security"],
            дополняют: ["FoundationXML", "FoundationNetworking"])
        let код = try Б.регистрацииВыпускаSDK(библиотека, "Foundation", импорты, недоступные: [отказ: "нет члена"])
        #expect(код.hasPrefix("// @generated "))
        #expect(!код.contains("import Darwin\n"))
        #expect(код.contains("import FoundationNetworking\n"))
        #expect(код.contains("сИмпортамиПереводаSDK([\"FoundationNetworking\", \"FoundationXML\"])"))
        #expect(код.contains("добавитьНедоступную(\"\(пример)\")"))
        #expect(код.contains("добавитьНедоступную(\"\(отказ)\")"))
        #expect(код.contains("добавить(\"\(рабочий)\","))
        #expect(throws: Отказ.self) {
            _ = try Б.регистрацииВыпускаSDK(библиотека, "Unknown", импорты, недоступные: [:])
        }
        #expect(throws: Отказ.self) {
            _ = try Б.регистрацииВыпускаSDK(библиотека, "Foundation", импорты, недоступные: [пример: "повтор причины"])
        }
        for неверные in [
            Б.ИмпортыЦели(отсутствуют: ["NoSuchImport"], дополняют: []),
            Б.ИмпортыЦели(отсутствуют: ["Darwin"], дополняют: ["Darwin"]),
            Б.ИмпортыЦели(отсутствуют: [], дополняют: ["import Foundation"])
        ] {
            #expect(throws: Отказ.self) {
                _ = try Б.регистрацииВыпускаSDK(библиотека, "Foundation", неверные, недоступные: [:])
            }
        }
    }

    @Test func отказыВыборкиSDK() throws {
        let код = """
        import Swift
                добавить("Swift.ByteOrder.bigEndian()", "ByteOrder", "{}", {})
        """
        let текст = "Проба.swift:2:12: error: нет ByteOrder"
        let отказ = try ПроверкаSDK.Библиотеки.отказы(код, текст, модуль: "Swift")
        #expect(отказ == ["Swift.ByteOrder.bigEndian()": "нет ByteOrder"])
        let вторая = "Проба.swift:2:9: error: не выведен тип"
        let все = try ПроверкаSDK.Библиотеки.всеОтказы(код, текст + "\n" + вторая + "\n" + текст, модуль: "Swift")
        #expect(все["Swift.ByteOrder.bigEndian()"] == ["не выведен тип", "нет ByteOrder"])
        #expect(throws: Отказ.self) { try ПроверкаSDK.Библиотеки.отказы(код, текст) }
        #expect(throws: Отказ.self) { try ПроверкаSDK.Библиотеки.отказы(код, текст, модуль: "Vision") }
    }

    @Test func сохранённыеПотокиЗначенийSDK() throws {
        typealias Б = ПроверкаSDK.Библиотеки
        struct Вызов: Decodable { let id: String; let операция: String; let аргументы: [String: String] }
        struct Ответ: Decodable { let id: String; let результат: String }
        var корень = URL(fileURLWithPath: #filePath)
        for _ in 0..<4 { корень.deleteLastPathComponent() }
        let база = корень.appendingPathComponent("Приложения/FUMA/Привязки")
        let декодер = JSONDecoder()
        let охват = ["Swift": 197, "Foundation": 769, "UniformTypeIdentifiers": 150, "Spatial": 134,
                     "Accelerate": 247, "CoreHID": 55, "Vision": 277]
        for (модуль, число) in охват.sorted(by: { $0.key < $1.key }) {
            let папка = база.appendingPathComponent(модуль + "/Values")
            func файл(_ имя: String) throws -> Data { try Data(contentsOf: папка.appendingPathComponent(имя)) }
            let типы = String(decoding: try файл("типы.txt"), as: UTF8.self).split(separator: "\n").map(String.init)
            let различие = try декодер.decode(Б.Различие.self, from: файл("различие.json"))
            let пара = try Б.сверкаЗначений(база.appendingPathComponent("Библиотеки"), модуль, типы, различие: различие)
            guard пара.вход == (try файл("проверка.jsonl")), пара.ожидание == (try файл("ожидание.jsonl"))
            else { throw Отказ("Изменился поток " + модуль) }
            let вход = пара.вход.split(separator: 10), выход = пара.ожидание.split(separator: 10)
            #expect(вход.count == выход.count)
            var память = Set<String>(), вызваны = Set<String>(), максимум = 0
            for (i, строки) in zip(вход, выход).enumerated() {
                let запрос = try декодер.decode(Вызов.self, from: строки.0)
                let ответ = try декодер.decode(Ответ.self, from: строки.1)
                let ключ = запрос.операция, поля = запрос.аргументы
                guard запрос.id == "constant\(i + 1)", ответ.id == запрос.id else { throw Отказ("Порядок " + модуль) }
                for ссылка in поля.values where ссылка.hasPrefix("@") {
                    guard память.contains(String(ссылка.dropFirst())) else { throw Отказ("Неизвестная ссылка " + ссылка) }
                }
                if ключ == "освободить-значение" {
                    guard let имя = поля["имя"], память.remove(имя) != nil, ответ.результат == "true"
                    else { throw Отказ("Освобождение " + запрос.id) }
                } else if let имя = поля["сохранить"] {
                    guard память.insert(имя).inserted, ответ.результат == "\"@\(имя)\""
                    else { throw Отказ("Сохранение " + запрос.id) }
                    максимум = max(максимум, память.count)
                }
                if ключ.hasPrefix(модуль + ".") { вызваны.insert(ключ) }
            }
            #expect(память.isEmpty && максимум == 4)
            #expect(вызваны.count == число)
        }
    }

    @Test func разныеЗначенияИзОдногоТипаSDK() throws {
        typealias Б = ПроверкаSDK.Библиотеки
        var корень = URL(fileURLWithPath: #filePath)
        for _ in 0..<4 { корень.deleteLastPathComponent() }
        let каталог = корень.appendingPathComponent("Приложения/FUMA/Привязки/Библиотеки")
        let тип = "Locale.Region"
        func поток(_ а: String, _ б: String, _ коды: [String]? = nil) throws -> (вход: Data, ожидание: Data) {
            let пара = Б.Различие(тип: тип, первое: а, второе: б, идентификаторы: коды)
            return try Б.сверкаЗначений(каталог, "Foundation", [тип], различие: пара)
        }
        let пара = try поток("canada", "unitedStates", ["CA", "US"])
        let вход = String(decoding: пара.вход, as: UTF8.self).split(separator: "\n").suffix(8)
        let выход = String(decoding: пара.ожидание, as: UTF8.self).split(separator: "\n").suffix(8)
        #expect(вход.first?.contains("Region.canada()") == true)
        #expect(вход.dropFirst().first?.contains("Region.unitedStates()") == true)
        struct Ответ: Decodable { let результат: String }
        let результаты = try выход.map { try JSONDecoder().decode(Ответ.self, from: Data($0.utf8)).результат }
        #expect(результаты == ["\"@a\"", "\"@b\"", "false", "true", "\"CA\"", "\"US\"", "true", "true"])
        #expect(throws: Отказ.self) { try поток("canada", "canada") }
        #expect(throws: Отказ.self) { try поток("canada", "нет") }
        #expect(throws: Отказ.self) { try поток("canada", "unitedStates", ["CA"]) }
    }

    @Test func сверкаЗначенийSDK() throws {
        typealias Б = ПроверкаSDK.Библиотеки
        var корень = URL(fileURLWithPath: #filePath)
        for _ in 0..<4 { корень.deleteLastPathComponent() }
        let каталог = корень.appendingPathComponent("Приложения/FUMA/Привязки/Библиотеки")
        let типы = ["FloatingPointSign", "Unicode.NumericType"]
        let пара = try Б.сверкаЗначений(каталог, "Swift", типы)
        let обратно = try Б.сверкаЗначений(каталог, "Swift", Array(типы.reversed()))
        #expect(пара.вход == обратно.вход && пара.ожидание == обратно.ожидание)
        let строки = String(decoding: пара.вход, as: UTF8.self).split(separator: "\n")
        let ответы = String(decoding: пара.ожидание, as: UTF8.self).split(separator: "\n")
        #expect(строки.count == 55 && ответы.count == 55)
        #expect(строки.filter { $0.contains("Swift.Int.==(Int,Int)") }.count == 5)
        #expect(строки.filter { $0.contains("освободить-значение") }.count == 20)
        #expect(ответы.filter { $0.contains("\"результат\":\"false\"") }.count == 5)
        let регионы = try Б.сверкаЗначений(каталог, "Foundation", ["Locale.Region"])
        let вход = String(decoding: регионы.вход, as: UTF8.self)
        #expect(вход.contains("Region.identifier(Locale.Region)"))
        #expect(вход.contains("Region.init(String)"))
        #expect(!вход.contains("Region.Category."))
        #expect(вход.split(separator: "\n").count == 250 * 13)
        for (модуль, имена) in [("../Swift", типы), ("Swift", []), ("Swift", типы + типы),
                                ("Foundation", ["Date.FormatStyle.Symbol"]), ("Нет", типы),
                                ("Swift", ["Unicode..NumericType"]), ("Swift", ["Int", "Нет"])] {
            #expect(throws: Отказ.self) { try Б.сверкаЗначений(каталог, модуль, имена) }
        }
    }

    @Test func потокКонстантFoundation() throws {
        typealias Б = ПроверкаSDK.Библиотеки
        var корень = URL(fileURLWithPath: #filePath)
        for _ in 0..<4 { корень.deleteLastPathComponent() }
        let каталог = корень.appendingPathComponent("Приложения/FUMA/Привязки/Библиотеки")
        let день = "Date.FormatStyle.Symbol.Day"
        let ширина = "Date.FormatStyle.Symbol.TimeZone.Width"
        let пара = try Б.проверкиКонстант(каталог, [ширина, день])
        let обратно = try Б.проверкиКонстант(каталог, [день, ширина])
        #expect(пара.вход == обратно.вход && пара.ожидание == обратно.ожидание)
        let вход = String(decoding: пара.вход, as: UTF8.self)
        let выход = String(decoding: пара.ожидание, as: UTF8.self)
        #expect(вход.split(separator: "\n").count == 12)
        #expect(выход.split(separator: "\n").count == 12)
        #expect(вход.contains("Symbol.Day.twoDigits()"))
        #expect(!вход.contains("julianModified") && !вход.contains("DayOfYear"))
        #expect(выход.contains("\"результат\":\"true\"") && выход.contains("\"результат\":\"false\""))
        for типы in [[], [день, день], ["Date.FormatStyle.Symbol"], ["Date..X"], ["Нет"]] {
            #expect(throws: Отказ.self) { try Б.проверкиКонстант(каталог, типы) }
        }
    }

    @Test func точныйВладелецFoundation() throws {
        typealias Б = ПроверкаSDK.Библиотеки
        var корень = URL(fileURLWithPath: #filePath)
        for _ in 0..<4 { корень.deleteLastPathComponent() }
        let каталог = корень.appendingPathComponent("Приложения/FUMA/Привязки/Библиотеки")
        let семья = try Б.типыВыпуска(каталог, ["Date", "DateInterval"], исключения: [])
        #expect(семья.ключи.count == 522)
        let типы = ["точно:Date", "DateInterval", "точно:Date.FormatStyle.DateStyle"]
        let набор = try Б.типыВыпуска(каталог, типы, исключения: [])
        #expect(набор.ключи.count == 64)
        #expect(набор.ключи.contains("Foundation.Date.ISO8601Format(Date,Date.ISO8601FormatStyle)"))
        #expect(набор.ключи.contains("Foundation.Date.FormatStyle.DateStyle.==(Date.FormatStyle.DateStyle,Date.FormatStyle.DateStyle)"))
        let вложенный = "Foundation.Date.ISO8601FormatStyle.iso8601()"
        #expect(!набор.ключи.contains(вложенный))
        #expect(throws: Отказ.self) { try Б.типыВыпуска(каталог, типы, исключения: [вложенный]) }
        for неверные in [["Date", "точно:Date.FormatStyle.DateStyle"], ["точно:"], ["точно:Date."],
                         ["точно:Date..FormatStyle"], ["Date.FormatStyle"], ["точно:Date.Нет"],
                         ["точно:Date", "точно:Date"], ["точно:Date.init()"]] {
            #expect(throws: Отказ.self) { try Б.типыВыпуска(каталог, неверные, исключения: []) }
        }
    }

    @Test func переносимыеТипыПроверяютсяПоВсемуВыпуску() throws {
        typealias Б = ПроверкаSDK.Библиотеки
        var корень = URL(fileURLWithPath: #filePath)
        for _ in 0..<4 { корень.deleteLastPathComponent() }
        let каталог = корень.appendingPathComponent("Приложения/FUMA/Привязки/Библиотеки")
        let типы = ["URL", "URLQueryItem", "URLComponents", "UUID"]
        let все = try Б.типыВыпуска(каталог, типы, исключения: [])
        #expect(все.ключи.count == 220)
        #expect(все.ключи.contains("Foundation.URL.Template.init(String)"))
        let первый = try #require(все.ключи.first)
        let часть = try Б.типыВыпуска(каталог, типы.reversed(), исключения: [первый])
        #expect(часть.ключи == Array(все.ключи.dropFirst()))
        #expect(часть.sha256 != все.sha256)
        #expect(throws: Отказ.self) { try Б.типыВыпуска(каталог, ["URL", "URL"], исключения: []) }
        #expect(throws: Отказ.self) { try Б.типыВыпуска(каталог, ["URL", "НетТипа"], исключения: []) }
        #expect(throws: Отказ.self) { try Б.типыВыпуска(каталог, типы, исключения: ["Foundation.Other.x()"]) }
    }

    @Test func переносимыеВызовыТребуютТочногоСовпаденияВТрёхИсточниках() throws {
        let вход = """
        {"module":{"name":"Foundation"},"symbols":[
          {"identifier":{"precise":"s:URL"},"kind":{"identifier":"swift.struct"},"pathComponents":["URL"],"declarationFragments":[{"spelling":"struct URL"}]},
          {"kind":{"identifier":"swift.property"},"pathComponents":["URL","absoluteString"],"declarationFragments":[{"spelling":"var absoluteString: String { get }"}]},
          {"kind":{"identifier":"swift.property"},"pathComponents":["URL","port"],"declarationFragments":[{"spelling":"var port: Int? { get }"}]}]}
        """
        let linux = вход.replacingOccurrences(of: "Foundation", with: "FoundationEssentials")
            .replacingOccurrences(of: "Int?", with: "String?")
        let а = try кандидатыFoundation(Data(вход.utf8), модуль: "Foundation", типы: ["URL"])
        let б = try кандидатыFoundation(Data(linux.utf8), модуль: "FoundationEssentials", типы: ["URL"])
        let ключ = "Foundation.URL.absoluteString(URL)"
        #expect(а.count == 2 && б.count == 2)
        #expect(а[ключ] == б[ключ])
        #expect(throws: Отказ.self) { try кандидатыFoundation(Data(вход.utf8), модуль: "FoundationEssentials", типы: ["URL"]) }
        typealias Б = ПроверкаSDK.Библиотеки
        let набор = try Б.совпадения(а, б, библиотека: а)
        #expect(набор.ключи == [ключ])
        let код = try набор.восстановить(а)
        let строка = try #require(а[ключ])
        #expect(код.contains(строка))
        #expect(!код.contains("Foundation.URL.port"))
        #expect(throws: Отказ.self) { try Б.совпадения(а, б, библиотека: [:]) }
        #expect(throws: Отказ.self) { try набор.восстановить([:]) }
        #expect(throws: Отказ.self) { try набор.восстановить([ключ: "изменено"]) }
        #expect(throws: Отказ.self) { try Б.совпадения(а, б, библиотека: [ключ: "изменено"]) }
        #expect(throws: Отказ.self) { try Б.ПереносимыйНабор(ключи: [ключ, ключ], sha256: набор.sha256).восстановить(а) }
        #expect(throws: Отказ.self) { try кандидатыFoundation(Data(вход.utf8), модуль: "Foundation", типы: ["URL", "URL"]) }
        let безТипа = вход.replacingOccurrences(of: "URL", with: "Other")
        #expect(throws: Отказ.self) { try кандидатыFoundation(Data(безТипа.utf8), модуль: "Foundation", типы: ["URL"]) }
    }

    @Test func сверкаГрафовFoundationLinuxРазличаетНаличиеИДоступность() throws {
        let вход = """
        {"metadata":{"generator":"Swift version 6.2.4 (swift-6.2.4-RELEASE)"},
         "module":{"name":"FoundationEssentials","platform":{"architecture":"aarch64","operatingSystem":{"name":"linux"}}},
         "symbols":[
           {"identifier":{"precise":"s:URL"},"kind":{"identifier":"swift.struct"},"pathComponents":["URL"],"declarationFragments":[{"spelling":"struct URL"}]},
           {"kind":{"identifier":"swift.property"},"pathComponents":["URL","absoluteString"],"declarationFragments":[{"spelling":"var absoluteString: String { get }"}]},
           {"kind":{"identifier":"swift.property"},"pathComponents":["URL","linuxOnly"],"declarationFragments":[{"spelling":"var linuxOnly: Int { get }"}],
            "availability":[{"domain":"macOS","isUnconditionallyUnavailable":true},{"domain":"Swift","introduced":{"major":6,"minor":2}}]},
           {"kind":{"identifier":"swift.property"},"pathComponents":["URL","expired"],"declarationFragments":[{"spelling":"var expired: String { get }"}],
            "availability":[{"domain":"*","isUnconditionallyDeprecated":true}]}]}
        """
        let имя = "FoundationEssentials.symbols.json"
        let выпуск = Set(["Foundation.URL.absoluteString(FoundationEssentials.URL)"])
        let новый = "Foundation.URL.linuxOnly(URL)"
        let данные = Data(вход.utf8)
        let сверка = try СверкаFoundationLinux([имя: данные], выпуск: выпуск)
        #expect(сверка.отчёт.точныхСовпадений == 0)
        #expect(сверка.отчёт.совпалоПослеСнятияКвалификаторов == 1)
        #expect(сверка.отчёт.дополнения == [новый])
        #expect(сверка.отчёт.графы[0].пропуски["deprecated"] == 1)
        let расширение = try СверкаFoundationLinux(["FoundationEssentials@_StringProcessing.symbols.json": данные], выпуск: выпуск)
        #expect(расширение.отчёт.дополнения == [новый])
        let код = try сверка.код([новый])
        #expect(код.contains("import Foundation\n"))
        #expect(код.contains("импорт: \"Foundation\""))
        #expect(код.contains("добавить(\"\(новый)\","))
        let изолированный = try сверка.код([новый], главныйАктор: [новый])
        #expect(изолированный.contains("@MainActor @Sendable (URL) -> Int"))
        #expect(изолированный.contains("главныйАктор: true"))
        #expect(throws: Отказ.self) { _ = try сверка.код([новый], главныйАктор: [новый, новый]) }
        #expect(throws: Отказ.self) { _ = try сверка.код([новый], главныйАктор: ["Foundation.NoSuchKey()"]) }
        #expect(throws: Отказ.self) { _ = try сверка.код([новый, новый]) }
        #expect(throws: Отказ.self) { _ = try сверка.код(["Foundation.URL.absoluteString(URL)"]) }
        let другой = вход.replacingOccurrences(of: "FoundationEssentials", with: "Foundation")
            .replacingOccurrences(of: "linuxOnly: Int", with: "linuxOnly: String")
        let коллизия = try СверкаFoundationLinux([имя: данные, "Foundation.symbols.json": Data(другой.utf8)], выпуск: выпуск)
        #expect(коллизия.отчёт.неоднозначные == [новый])
        #expect(throws: Отказ.self) { _ = try коллизия.код([новый]) }
        for неверный in [вход.replacingOccurrences(of: "aarch64", with: "x86_64"),
                         вход.replacingOccurrences(of: #""name":"linux""#, with: #""name":"macosx""#),
                         вход.replacingOccurrences(of: "version 6.2.4", with: "version 6.2.3")] {
            #expect(throws: Отказ.self) { _ = try СверкаFoundationLinux([имя: Data(неверный.utf8)], выпуск: выпуск) }
        }
        #expect(throws: Отказ.self) {
            _ = try СверкаFoundationLinux(["FoundationEssentials@../Swift.symbols.json": данные], выпуск: выпуск)
        }
    }

    @Test func сверкаFoundationNetworkingДобавляетОднозначноеПриведениеКБазе() throws {
        let граф = #"""
        {"metadata":{"generator":"Swift version 6.2.4 (swift-6.2.4-RELEASE)"},
         "module":{"name":"FoundationNetworking","platform":{"architecture":"aarch64","operatingSystem":{"name":"linux"}}},
         "symbols":[
           {"identifier":{"precise":"s:URLSessionTask"},"kind":{"identifier":"swift.class"},"pathComponents":["URLSessionTask"],"declarationFragments":[{"spelling":"class URLSessionTask"}]},
           {"identifier":{"precise":"s:URLSessionDataTask"},"kind":{"identifier":"swift.class"},"pathComponents":["URLSessionDataTask"],"declarationFragments":[{"spelling":"class URLSessionDataTask"}]},
           {"identifier":{"precise":"s:OtherTask"},"kind":{"identifier":"swift.class"},"pathComponents":["OtherTask"],"declarationFragments":[{"spelling":"class OtherTask"}]}],
         "relationships":[{"kind":"inheritsFrom","source":"s:URLSessionDataTask","target":"s:URLSessionTask"}]}
        """#
        let ключ = "Foundation.URLSessionDataTask(URLSessionDataTask)->URLSessionTask"
        let файл = "FoundationNetworking.symbols.json"
        let выпуск: Set<String> = ["Foundation.Other.value()"]
        let сверка = try СверкаFoundationLinux([файл: Data(граф.utf8)], выпуск: выпуск)
        #expect(сверка.отчёт.дополнения == [ключ])
        let исходник = try сверка.код([ключ])
        #expect(исходник.contains("{ $0 as URLSessionTask } as @Sendable (URLSessionDataTask) -> URLSessionTask"))
        #expect(исходник.contains("импорт: \"FoundationNetworking\""))

        let неоднозначный = граф.replacingOccurrences(of: #""target":"s:URLSessionTask"}]"#,
            with: #""target":"s:URLSessionTask"},{"kind":"inheritsFrom","source":"s:URLSessionDataTask","target":"s:OtherTask"}]"#)
        #expect(try СверкаFoundationLinux([файл: Data(неоднозначный.utf8)], выпуск: выпуск).отчёт.дополнения.isEmpty)
    }

    @Test func сверкаFoundationLinuxСохраняетЭкранированиеИмениМетода() throws {
        let граф = Data(#"""
        {"module":{"name":"Foundation"},"symbols":[
          {"identifier":{"precise":"s:RootClass"},"kind":{"identifier":"swift.class"},"pathComponents":["NSObject"],"declarationFragments":[{"spelling":"class NSObject"}]},
          {"kind":{"identifier":"swift.method"},"pathComponents":["NSObject","self()"],
           "declarationFragments":[{"kind":"keyword","spelling":"func"},{"kind":"identifier","spelling":"`self`"}],
           "functionSignature":{"returns":[{"spelling":"Self"}]}}]}
        """#.utf8)
        let записи = try кандидатыГрафа(граф, количество: 2)
        let метод = try #require(записи.first { $0.ключ == "Foundation.NSObject.self(NSObject)" })
        #expect(метод.выражение == "{ $0.`self`() }")
    }

    @Test func сверкаFoundationLinuxРазличаетДоступЗаписиИЧтения() throws {
        let граф = Data(#"""
        {"metadata":{"generator":"Swift version 6.2.4 (swift-6.2.4-RELEASE)"},
         "module":{"name":"FoundationEssentials","platform":{"architecture":"aarch64","operatingSystem":{"name":"linux"}}},
         "symbols":[
           {"identifier":{"precise":"s:RecordV"},"kind":{"identifier":"swift.struct"},"pathComponents":["Record"],"declarationFragments":[{"spelling":"struct Record"}]},
           {"identifier":{"precise":"s:Locked"},"kind":{"identifier":"swift.property"},"pathComponents":["Record","locked"],"declarationFragments":[{"spelling":"var locked: Int { get set }"}]},
           {"identifier":{"precise":"s:Writable"},"kind":{"identifier":"swift.property"},"pathComponents":["Record","writable"],"declarationFragments":[{"spelling":"var writable: Int { get set }"}]}]}
        """#.utf8)
        let сведения = #"{"схема":"fum.foundation-доступ-записи-linux.1","цель":"aarch64-unknown-linux-gnu","компилятор":"Swift version 6.2.4 (swift-6.2.4-RELEASE)","закрытыеСеттеры":["s:Locked"]}"#
        let файл = "FoundationEssentials.symbols.json"
        let выпуск: Set<String> = ["Foundation.Record.other(Record)"]
        let отказ = "Foundation.Record.locked(Record,Int) set"
        let запись = "Foundation.Record.writable(Record,Int) set"
        let чтение = "Foundation.Record.locked(Record)"
        let прежняя = try СверкаFoundationLinux([файл: граф], выпуск: выпуск)
        #expect(прежняя.отчёт.дополнения.contains(отказ))
        let сверка = try СверкаFoundationLinux([файл: граф, "доступ-записи.json": Data(сведения.utf8)], выпуск: выпуск)
        #expect(!сверка.отчёт.дополнения.contains(отказ))
        #expect(сверка.отчёт.дополнения.contains(запись))
        #expect(сверка.отчёт.дополнения.contains(чтение))
        #expect(try сверка.выбрать([отказ]).map(\.строка) == ["        добавитьНедоступную(\"\(отказ)\")"])
        for подмена in [сведения.replacingOccurrences(of: "6.2.4", with: "6.3.0"),
                        сведения.replacingOccurrences(of: "\"s:Locked\"", with: "\"s:Locked\",\"s:Locked\"")] {
            #expect(throws: Отказ.self) {
                try СверкаFoundationLinux([файл: граф, "доступ-записи.json": Data(подмена.utf8)], выпуск: выпуск)
            }
        }
    }

    @Test func общийВыпускFoundationСохраняетБазуФайловогоURL() throws {
        typealias Б = ПроверкаSDK.Библиотеки
        let ключ = "Foundation.NSURL.fileURL(withPath:String,relativeTo:URL?)"
        let старый = "{ NSURL.fileURL(withPath: $0, relativeTo: $1) } as @Sendable (String, URL?) -> URL"
        let строка = "        добавить(\"\(ключ)\", \"URL\", \(String(reflecting: старый)), \(старый))"
        let запись = ПроверкаSDK.Регистрация(ключ: ключ, строка: строка, импорты: ["import Foundation"])
        let перенос = try Б.перенестиВызовLinux(запись)
        #expect(перенос.ключ == ключ)
        #expect(перенос.импорты == запись.импорты)
        #expect(перенос.строка.contains("guard !$0.isEmpty else { throw CocoaError(.fileReadInvalidFileName) }"))
        #expect(перенос.строка.contains("NSURL(fileURLWithPath: $0, relativeTo: $1).hasDirectoryPath"))
        #expect(перенос.строка.contains("return URL(fileURLWithPath: $0, isDirectory: каталог, relativeTo: $1)"))
        #expect(перенос.строка.contains("as @Sendable (String, URL?) throws -> URL"))
        #expect(throws: Отказ.self) {
            try Б.перенестиВызовLinux(.init(ключ: ключ, строка: строка.replacingOccurrences(of: "-> URL", with: "-> URL?"), импорты: запись.импорты))
        }
    }

    @Test func общийВыпускFoundationОтказываетДоНепредставимогоПреобразованияURL() throws {
        let ключ = "Foundation.NSURL.absoluteURL(withDataRepresentation:Data,relativeTo:URL?)"
        let старый = "{ NSURL.absoluteURL(withDataRepresentation: $0, relativeTo: $1) } as @Sendable (Data, URL?) -> URL"
        let строка = "        добавить(\"\(ключ)\", \"URL\", \(String(reflecting: старый)), \(старый))"
        let запись = ПроверкаSDK.Регистрация(ключ: ключ, строка: строка, импорты: ["import Foundation"])
        let перенос = try ПроверкаSDK.Библиотеки.перенестиВызовLinux(запись)
        #expect(перенос.ключ == ключ)
        #expect(перенос.строка.contains("guard !объект.absoluteString.isEmpty else { throw CocoaError(.coderInvalidValue) }; return объект as URL"))
        #expect(перенос.строка.contains("as @Sendable (Data, URL?) throws -> URL"))
    }

    @Test func общийВыпускFoundationСохраняетОжиданиеИАргументыОбратногоВызова() throws {
        typealias Б = ПроверкаSDK.Библиотеки
        let пробы = [
            ("Foundation.URLSession.reset(URLSession) async", "Void",
             "await $0.reset()", "@Sendable (URLSession) async -> Void",
             "await withCheckedContinuation { [получатель = $0] продолжение in получатель.reset { продолжение.resume() } }"),
            ("Foundation.URLCache.cachedResponse(URLCache,URLSessionDataTask) async", "CachedURLResponse?",
             "await $0.cachedResponse(for: $1)", "@Sendable (URLCache, URLSessionDataTask) async -> CachedURLResponse?",
             "await withCheckedContinuation { [получатель = $0, аргумент1 = $1] продолжение in получатель.getCachedResponse(for: аргумент1) { значение in продолжение.resume(returning: значение) } }"),
            ("Foundation.URLCredentialStorage.credentials(URLCredentialStorage,URLProtectionSpace,URLSessionTask) async", "[String : URLCredential]?",
             "await $0.credentials(for: $1, task: $2)",
             "@Sendable (URLCredentialStorage, URLProtectionSpace, URLSessionTask) async -> [String : URLCredential]?",
             "await withCheckedContinuation { [получатель = $0, аргумент1 = $1, аргумент2 = $2] продолжение in получатель.getCredentials(for: аргумент1, task: аргумент2) { значение in продолжение.resume(returning: значение) } }")
        ]
        for (ключ, тип, исходный, сигнатура, ожидание) in пробы {
            let вызов = "{ \(исходный) } as \(сигнатура)"
            let строка = "        добавитьОжидание(\"\(ключ)\", \"\(тип)\", \(String(reflecting: вызов)), \(вызов))"
            let запись = ПроверкаSDK.Регистрация(ключ: ключ, строка: строка, импорты: ["import Foundation"])
            let перенос = try Б.перенестиВызовLinux(запись)
            let переносВызова = "{ \(ожидание) } as \(сигнатура)"
            #expect(перенос.ключ == ключ)
            #expect(перенос.импорты == запись.импорты)
            #expect(перенос.строка == "        добавитьОжидание(\"\(ключ)\", \"\(тип)\", \(String(reflecting: переносВызова)), \(переносВызова))")
            #expect(throws: Отказ.self) {
                try Б.перенестиВызовLinux(.init(ключ: ключ, строка: строка.replacingOccurrences(of: "добавитьОжидание", with: "добавить"), импорты: запись.импорты))
            }
        }
    }

    @Test func выпускFoundationПроверяетХостДоИзмененияИСохраняетТипКомпонентов() throws {
        typealias Б = ПроверкаSDK.Библиотеки
        let пробы = [
            ("Foundation.NSURLComponents.init(string:String,encodingInvalidCharacters:Bool)", "NSURLComponents?",
             "добавить", "{ NSURLComponents(string: $0, encodingInvalidCharacters: $1) } as @MainActor @Sendable (String, Bool) -> NSURLComponents?",
             ", главныйАктор: true", "URLComponents(string: $0, encodingInvalidCharacters: $1).map { $0 as NSURLComponents }"),
            ("Foundation.NSURLComponents.encodedHost(NSURLComponents,String?) set", "Void",
             "добавитьИзменение", "{ $0.encodedHost = $1 } as @MainActor @Sendable (inout NSURLComponents, String?) -> Void",
             ", главныйАктор: true", "$0.percentEncodedHost = $1"),
            ("Foundation.URLComponents.encodedHost(URLComponents,String?) set", "Void",
             "добавитьИзменение", "{ $0.encodedHost = $1 } as @Sendable (inout URLComponents, String?) -> Void",
             "", "$0.encodedHost = $1")
        ]
        for (ключ, тип, метод, вызов, изоляция, замена) in пробы {
            let строка = "        \(метод)(\"\(ключ)\", \"\(тип)\", \(String(reflecting: вызов)), \(вызов)\(изоляция))"
            let запись = ПроверкаSDK.Регистрация(ключ: ключ, строка: строка, импорты: ["import Foundation"])
            let перенос = try Б.перенестиВызовLinux(запись)
            #expect(перенос.ключ == ключ)
            #expect(перенос.строка.contains(замена))
            #expect(перенос.строка.hasPrefix("        " + метод + "("))
            #expect(перенос.строка.hasSuffix(изоляция + ")"))
            if тип == "Void" {
                let проверка = try #require(перенос.строка.range(of: "throw CocoaError(.coderInvalidValue)"))
                let запись = try #require(перенос.строка.range(of: замена))
                #expect(проверка.lowerBound < запись.lowerBound)
                #expect(перенос.строка.contains(" throws -> Void"))
                #expect(перенос.строка.contains(#"URLComponents(string: \"//\" +"#))
            }
        }
    }

    @Test func выпускFoundationПроверяетНаблюдаемуюСемантикуКалендаря() throws {
        typealias Б = ПроверкаSDK.Библиотеки
        let профиль = Б.ПроверкаКалендарей(моменты: [1_767_484_800],
            компоненты: ["gregorian": [[2026, 1, 4, 0]], "bangla": [[1432, 9, 19, 0]]])
        let ключ = "Foundation.Calendar.init(identifier:Calendar.Identifier)"
        let вызов = "{ Calendar(identifier: $0) } as @Sendable (Calendar.Identifier) -> Calendar"
        let строка = "        добавить(\"\(ключ)\", \"Calendar\", \(String(reflecting: вызов)), \(вызов))"
        let запись = ПроверкаSDK.Регистрация(ключ: ключ, строка: строка, импорты: ["import Foundation"])
        let имена: Set<String> = ["bangla", "gregorian"]
        let проверка = try Б.проверитьКалендарьLinux(запись, профиль, имена)
        #expect(проверка.ключ == ключ)
        #expect(проверка.импорты == запись.импорты)
        #expect(проверка.строка.contains("case .bangla: ожидается = [[1432, 9, 19, 0]]"))
        #expect(проверка.строка.contains("guard фактические == ожидается else { throw CocoaError(.featureUnsupported) }"))
        #expect(проверка.строка.contains("as @Sendable (Calendar.Identifier) throws -> Calendar"))
        #expect(throws: Отказ.self) { try Б.проверитьКалендарьLinux(запись, профиль, ["gregorian"]) }
        let неверный = Б.ПроверкаКалендарей(моменты: [100],
            компоненты: ["gregorian": [[2026, 13, 1, 0]], "bangla": [[1400, 1, 1]]])
        #expect(throws: Отказ.self) { try Б.проверитьКалендарьLinux(запись, неверный, имена) }
        #expect(throws: Отказ.self) {
            try Б.проверитьКалендарьLinux(.init(ключ: ключ, строка: строка + " ", импорты: запись.импорты), профиль, имена)
        }
    }

    @Test func общийВыпускFoundationСохраняетТипыNSLocaleЧерезПубличноеЧтение() throws {
        typealias Б = ПроверкаSDK.Библиотеки
        func запись(_ ключ: String, _ тип: String, _ вызов: String) -> ПроверкаSDK.Регистрация {
            let строка = "        добавить(\"\(ключ)\", \"\(тип)\", \(String(reflecting: вызов)), \(вызов))"
            return .init(ключ: ключ, строка: строка, импорты: ["import Foundation"])
        }
        let валюта = "Foundation.NSLocale.currencyCode(NSLocale)"
        let исходник = запись(валюта, "String?", "{ $0.currencyCode } as @Sendable (NSLocale) -> String?")
        let публичный = try Б.перенестиЛокальLinux(исходник, .init(свойство: "currencyCode", тип: "String?"))
        #expect(публичный == запись(валюта, "String?", "{ $0.object(forKey: .currencyCode) as? String } as @Sendable (NSLocale) -> String?"))

        let имя = "Foundation.NSLocale.localizedString(NSLocale,forLocaleIdentifier:String)"
        let метод = запись(имя, "String", "{ $0.localizedString(forLocaleIdentifier: $1) } as @Sendable (NSLocale, String) -> String")
        let название = try Б.перенестиЛокальLinux(метод, .init(свойство: "identifier", тип: "String"))
        #expect(название == запись(имя, "String", "{ $0.displayName(forKey: .identifier, value: $1) ?? String() } as @Sendable (NSLocale, String) -> String"))
        #expect(throws: Отказ.self) { try Б.перенестиЛокальLinux(исходник, .init(свойство: "currencyCode", тип: "String")) }
        #expect(throws: Отказ.self) { try Б.перенестиЛокальLinux(исходник, .init(свойство: "Locale.currencyCode", тип: "String?")) }
    }

    @Test func общийВыпускFoundationСохраняетЧисловойКодКодировки() throws {
        typealias Б = ПроверкаSDK.Библиотеки
        let ключ = "Foundation.NSUTF8StringEncoding() get"
        let вызов = "{ Foundation.NSUTF8StringEncoding } as @Sendable () -> UInt"
        let исходник = "        добавить(\"\(ключ)\", \"UInt\", \(String(reflecting: вызов)), \(вызов))"
        let запись = ПроверкаSDK.Регистрация(ключ: ключ, строка: исходник, импорты: ["import Foundation"])
        let перенос = try Б.перенестиКодировкуLinux(запись, "String.Encoding.utf8")
        let ожидается = "{ String.Encoding.utf8.rawValue } as @Sendable () -> UInt"
        #expect(перенос.строка == "        добавить(\"\(ключ)\", \"UInt\", \(String(reflecting: ожидается)), \(ожидается))")
        #expect(перенос.ключ == ключ)
        #expect(перенос.импорты == запись.импорты)
        #expect(throws: Отказ.self) { try Б.перенестиКодировкуLinux(запись, "Foundation.utf8") }
        let другая = исходник.replacingOccurrences(of: "-> UInt", with: "-> Int")
        #expect(throws: Отказ.self) {
            try Б.перенестиКодировкуLinux(.init(ключ: ключ, строка: другая, импорты: запись.импорты), "String.Encoding.utf8")
        }
    }

    @Test func общийВыпускFoundationИзолируетОбеКопииВызова() throws {
        typealias Б = ПроверкаSDK.Библиотеки
        let ключ = "Foundation.NSTimeZone.name(NSTimeZone)"
        let вызов = "{ $0.name } as @Sendable (NSTimeZone) -> String"
        let строка = "        добавить(\"\(ключ)\", \"String\", \(String(reflecting: вызов)), \(вызов), импорт: \"Foundation\", начинаяСMacOS: \"14.0\")"
        let запись = ПроверкаSDK.Регистрация(ключ: ключ, строка: строка, импорты: ["import Foundation"])
        let изолированная = try Б.изолироватьНаГлавномАкторе(запись)
        let ожидается = вызов.replacingOccurrences(of: "as @Sendable", with: "as @MainActor @Sendable")
        #expect(изолированная.строка == "        добавить(\"\(ключ)\", \"String\", \(String(reflecting: ожидается)), \(ожидается), импорт: \"Foundation\", главныйАктор: true, начинаяСMacOS: \"14.0\")")
        #expect(изолированная.ключ == ключ)
        #expect(изолированная.импорты == запись.импорты)
        let другая = строка.replacingOccurrences(of: ", " + вызов, with: ", { $0.description } as @Sendable (NSTimeZone) -> String")
        #expect(throws: Отказ.self) {
            try Б.изолироватьНаГлавномАкторе(.init(ключ: ключ, строка: другая, импорты: запись.импорты))
        }
    }

    @Test func сверкаFoundationLinuxОтличаетПустойТипОтКлючаАтрибута() throws {
        let граф = Data(#"""
        {"metadata":{"generator":"Swift version 6.2.4 (swift-6.2.4-RELEASE)"},
         "module":{"name":"FoundationEssentials","platform":{"architecture":"aarch64","operatingSystem":{"name":"linux"}}},
         "symbols":[
           {"identifier":{"precise":"s:ScopeV"},"kind":{"identifier":"swift.struct"},"pathComponents":["Scope"],"declarationFragments":[{"spelling":"struct Scope"}]},
           {"identifier":{"precise":"s:TokenO"},"kind":{"identifier":"swift.enum"},"pathComponents":["Token"],"declarationFragments":[{"spelling":"@frozen"},{"spelling":" enum Token"}]},
           {"identifier":{"precise":"s:ChoiceO"},"kind":{"identifier":"swift.enum"},"pathComponents":["Choice"],"declarationFragments":[{"spelling":"@frozen"},{"spelling":" enum Choice"}]},
           {"identifier":{"precise":"s:ExtensibleO"},"kind":{"identifier":"swift.enum"},"pathComponents":["Extensible"],"declarationFragments":[{"spelling":"enum Extensible"}]},
           {"kind":{"identifier":"swift.enum.case"},"pathComponents":["Choice","present"],"declarationFragments":[{"spelling":"case present"}]},
           {"kind":{"identifier":"swift.property"},"pathComponents":["Scope","token"],"declarationFragments":[{"spelling":"var token: Token { get }"}]},
           {"kind":{"identifier":"swift.property"},"pathComponents":["Scope","optional"],"declarationFragments":[{"spelling":"var optional: Token? { get }"}]},
           {"kind":{"identifier":"swift.property"},"pathComponents":["Scope","extensible"],"declarationFragments":[{"spelling":"var extensible: Extensible { get }"}]},
           {"kind":{"identifier":"swift.property"},"pathComponents":["Token","description"],"declarationFragments":[{"spelling":"var description: String { get }"}]},
           {"kind":{"identifier":"swift.type.property"},"pathComponents":["Token","name"],"declarationFragments":[{"spelling":"static let name: String"}]}]}
        """#.utf8)
        let сведения = Data(#"{"схема":"fum.foundation-доступ-записи-linux.1","цель":"aarch64-unknown-linux-gnu","компилятор":"Swift version 6.2.4 (swift-6.2.4-RELEASE)","закрытыеСеттеры":[],"пустыеПеречисления":["s:TokenO","s:ChoiceO","s:ExtensibleO"]}"#.utf8)
        let отказ = "Foundation.Token.description(Token)"
        let общий = "Foundation.Scope.token(Scope)"
        let имя = "Foundation.Token.name()"
        let вход = ["FoundationEssentials.symbols.json": граф, "доступ-записи.json": сведения]
        let сверка = try СверкаFoundationLinux(вход, выпуск: [общий], результатыВыпуска: [общий: "Token"])
        #expect(!сверка.отчёт.дополнения.contains(отказ))
        #expect(сверка.отчёт.невозможныеВОбщемВыпуске == [общий])
        #expect(try СверкаFoundationLinux(вход, выпуск: [общий], результатыВыпуска: [общий: "Token?"])
            .отчёт.невозможныеВОбщемВыпуске.isEmpty)
        #expect(try сверка.выбрать([отказ]).map(\.строка) == ["        добавитьНедоступную(\"\(отказ)\")"])
        #expect(сверка.отчёт.дополнения.contains(имя))
        #expect(сверка.отчёт.дополнения.contains("Foundation.Choice.present()"))
        #expect(сверка.отчёт.дополнения.contains("Foundation.Scope.optional(Scope)"))
        #expect(сверка.отчёт.дополнения.contains("Foundation.Scope.extensible(Scope)"))
    }

    @Test func сверкаFoundationLinuxПроверяетРавенствоSelfВГрафе() throws {
        let данные = Data("""
        {"metadata":{"generator":"Swift version 6.2.4 (swift-6.2.4-RELEASE)"},
         "module":{"name":"FoundationInternationalization","platform":{"architecture":"aarch64","operatingSystem":{"name":"linux"}}},
         "symbols":[
           {"identifier":{"precise":"s:TestDateV"},"kind":{"identifier":"swift.struct"},"pathComponents":["Date"],"declarationFragments":[{"spelling":"struct Date"}]},
           {"identifier":{"precise":"s:TestDateFormatV"},"kind":{"identifier":"swift.struct"},"pathComponents":["Date","FormatStyle"],"declarationFragments":[{"spelling":"struct FormatStyle"}]},
           {"identifier":{"precise":"s:TestDateParseV"},"kind":{"identifier":"swift.struct"},"pathComponents":["Date","ParseStrategy"],"declarationFragments":[{"spelling":"struct ParseStrategy"}]},
           {"identifier":{"precise":"s:TestDateAlias"},"kind":{"identifier":"swift.typealias"},"pathComponents":["Date","Alias"],"declarationFragments":[{"spelling":"typealias Alias = Date.FormatStyle"}]},
           {"identifier":{"precise":"s:Fixed::SYNTHESIZED::s:TestDateFormatV"},
            "kind":{"identifier":"swift.type.method"},"pathComponents":["Date","FormatStyle","fixed()"],
            "functionSignature":{"returns":[{"spelling":"Self"}]},
            "swiftGenerics":{"constraints":[{"kind":"sameType","lhs":"Self","rhs":"Date.ParseStrategy","rhsPrecise":"s:TestDateParseV"}]}},
           {"identifier":{"precise":"s:Fixed::SYNTHESIZED::s:TestDateParseV"},
            "kind":{"identifier":"swift.type.method"},"pathComponents":["Date","ParseStrategy","fixed()"],
            "functionSignature":{"returns":[{"spelling":"Self"}]},
            "swiftGenerics":{"constraints":[{"kind":"sameType","lhs":"Self","rhs":"Date.ParseStrategy","rhsPrecise":"s:TestDateParseV"}]}},
           {"identifier":{"precise":"s:Alias::SYNTHESIZED::s:TestDateFormatV"},
            "kind":{"identifier":"swift.type.method"},"pathComponents":["Date","FormatStyle","viaAlias()"],
            "functionSignature":{"returns":[{"spelling":"Self"}]},
            "swiftGenerics":{"constraints":[{"kind":"sameType","lhs":"Self","rhs":"Date.Alias","rhsPrecise":"s:TestDateAlias"}]}}]}
        """.utf8)
        let сверка = try СверкаFoundationLinux(["FoundationInternationalization.symbols.json": данные],
                                              выпуск: ["Foundation.Date.now()"])
        let отказ = "Foundation.Date.FormatStyle.fixed()"
        #expect(!сверка.отчёт.дополнения.contains(отказ))
        #expect(сверка.отчёт.несовместимыеПолучатели == [отказ])
        #expect(try сверка.выбрать([отказ]).map(\.строка) == ["        добавитьНедоступную(\"\(отказ)\")"])
        #expect(throws: Отказ.self) { try сверка.выбрать([отказ], главныйАктор: [отказ]) }
        #expect(сверка.отчёт.дополнения.contains("Foundation.Date.ParseStrategy.fixed()"))
        #expect(сверка.отчёт.дополнения.contains("Foundation.Date.FormatStyle.viaAlias()"))
    }

    @Test func кодировкиСтрокПроверяютПротоколИСпециализациюБайтов() throws {
        let граф = """
        {"module":{"name":"Foundation"},"symbols":[
          {"kind":{"identifier":"swift.struct"},"pathComponents":["String","Encoding"],"declarationFragments":[{"spelling":"struct Encoding"}]},
          {"kind":{"identifier":"swift.type.property"},"pathComponents":["String","Encoding","utf8"],"declarationFragments":[{"spelling":"static let utf8: String.Encoding"}]},
          {"kind":{"identifier":"swift.init"},"pathComponents":["String","Encoding","init(rawValue:)"],"declarationFragments":[{"spelling":"init(rawValue: UInt)"}]},
          {"kind":{"identifier":"swift.property"},"pathComponents":["String","Encoding","rawValue"],"declarationFragments":[{"spelling":"var rawValue: UInt"}]},
          {"kind":{"identifier":"swift.method"},"pathComponents":["StringProtocol","data(using:allowLossyConversion:)"],"declarationFragments":[{"spelling":"func data(using encoding: String.Encoding, allowLossyConversion: Bool = false) -> Data?"}]},
          {"kind":{"identifier":"swift.init"},"pathComponents":["String","init(data:encoding:)"],"declarationFragments":[{"spelling":"init?(data: Data, encoding: String.Encoding)"}]},
          {"kind":{"identifier":"swift.init"},"pathComponents":["String","init(bytes:encoding:)"],"declarationFragments":[{"spelling":"init?<S>(bytes: S, encoding: String.Encoding) where S : Sequence, S.Element == UInt8"}]}]}
        """
        let код = try исходникКодировок(Data(граф.utf8))
        let linux = граф.replacingOccurrences(of: "\"Foundation\"", with: "\"FoundationEssentials\"")
        #expect(try исходникКодировок(Data(linux.utf8)) == код)
        let записи = try ПроверкаSDK.регистрации(код, "КодировкиСтрок.swift")
        #expect(записи.count == 8)
        #expect(записи.contains { $0.ключ == "Foundation.String.init(bytes:[UInt8],encoding:String.Encoding)" })
        #expect(записи.contains { $0.ключ == "Foundation.String.data(String,using:String.Encoding)" })
        for (до, после) in [
            ("\"Foundation\"", "\"Other\""), ("UInt8", "UInt16"), (" = false", " = true"),
            ("init?(data:", "init(data:"), ("StringProtocol", "Substring"),
            ("static let utf8:", "static var utf8:"), ("\"utf8\"", "\"ошибка()\""),
            ("\"swift.method\"}", "\"swift.method\"},\"availability\":[{\"domain\":\"macOS\",\"introduced\":{\"major\":99}}]")
        ] {
            let подмена = граф.replacingOccurrences(of: до, with: после)
            #expect(throws: Отказ.self) { try исходникКодировок(Data(подмена.utf8)) }
        }
    }

    @Test func дляBase64НужныЧетыреОднозначныхОбъявленияСУмолчаниями() throws {
        let граф = """
        {"module":{"name":"Foundation"},"symbols":[
          {"kind":{"identifier":"swift.method"},"pathComponents":["Data","base64EncodedData(options:)"],
           "declarationFragments":[{"spelling":"func base64EncodedData(options: Data.Base64EncodingOptions = []) -> Data"}]},
          {"kind":{"identifier":"swift.method"},"pathComponents":["Data","base64EncodedString(options:)"],
           "declarationFragments":[{"spelling":"func base64EncodedString(options: Data.Base64EncodingOptions = []) -> String"}]},
          {"kind":{"identifier":"swift.init"},"pathComponents":["Data","init(base64Encoded:options:)"],
           "declarationFragments":[{"spelling":"init?(base64Encoded base64String: String, options: Data.Base64DecodingOptions = [])"}]},
          {"kind":{"identifier":"swift.init"},"pathComponents":["Data","init(base64Encoded:options:)"],
           "declarationFragments":[{"spelling":"init?(base64Encoded base64Data: Data, options: Data.Base64DecodingOptions = [])"}]}]}
        """
        func сПараметрами(_ apple: Bool) throws -> String {
            guard var описание = try JSONSerialization.jsonObject(with: Data(граф.utf8)) as? [String: Any],
                  var символы = описание["symbols"] as? [[String: Any]] else { throw Отказ("Неверный тестовый граф") }
            let владелец = apple ? "NSData" : "Data"
            func символ(_ путь: [String], _ вид: String, _ текст: String) {
                символы.append(["kind": ["identifier": вид], "pathComponents": путь,
                                "declarationFragments": [["spelling": текст]]])
            }
            for (имя, свойства) in [
                ("Base64EncodingOptions", ["lineLength64Characters", "lineLength76Characters", "endLineWithCarriageReturn", "endLineWithLineFeed"]),
                ("Base64DecodingOptions", ["ignoreUnknownCharacters"])
            ] {
                let тип = владелец + "." + имя
                if apple { символ(["Data", имя], "swift.typealias", "typealias \(имя) = \(тип)") }
                символ([владелец, имя], "swift.struct", "struct " + имя)
                символ([владелец, имя, "init()"], "swift.init", "init()")
                символ([владелец, имя, "init(rawValue:)"], "swift.init", "init(rawValue: UInt)")
                символ([владелец, имя, "union(_:)"], "swift.method", "func union(_ other: Self) -> Self")
                for свойство in свойства {
                    let текст = apple ? "static var \(свойство): \(тип) { get }" : "static let \(свойство): \(тип)"
                    символ([владелец, имя, свойство], "swift.type.property", текст)
                }
            }
            описание["symbols"] = символы
            описание["module"] = ["name": apple ? "Foundation" : "FoundationEssentials"]
            return String(decoding: try JSONSerialization.data(withJSONObject: описание, options: [.sortedKeys]), as: UTF8.self)
        }
        let apple = try сПараметрами(true)
        let linux = try сПараметрами(false)
        let код = try исходникBase64(Data(apple.utf8))
        #expect(try исходникBase64(Data(linux.utf8)) == код)
        var корень = URL(fileURLWithPath: #filePath)
        for _ in 0..<4 { корень.deleteLastPathComponent() }
        let проект = корень.appendingPathComponent("Приложения/FUMA")
        let выпуск = проект.appendingPathComponent("macOS/Sources/ИсполнениеОператора/ДанныеBase64.swift")
        #expect(try Data(contentsOf: выпуск) == Data(код.utf8))
        for (до, после) in [(" = NSData.Base64EncodingOptions", " = NSData.Base64DecodingOptions"),
                            ("init(rawValue: UInt)", "init?(rawValue: Int)"), ("{ get }", "{ get set }"),
                            ("func union(_ other: Self) -> Self", "func union(_ other: Self) -> Bool")] {
            #expect(throws: Отказ.self) { try исходникBase64(Data(apple.replacingOccurrences(of: до, with: после).utf8)) }
        }
        for (до, после) in [("Foundation\"", "Other\""), (" = []", ""), ("init?(", "init("),
                            ("base64Data: Data", "base64String: String")] {
            let подмена = apple.replacingOccurrences(of: до, with: после)
            #expect(throws: Отказ.self) { try исходникBase64(Data(подмена.utf8)) }
        }
    }

    @Test func переносимыйВыпускВосстанавливаетсяИПроверяетКаждыйКлюч() throws {
        struct Вызов: Decodable { let id: String; let операция: String; let аргументы: [String: String] }
        struct Ответ: Decodable {
            let id: String
            let результат: String?
            let ошибка: String?
        }
        var корень = URL(fileURLWithPath: #filePath)
        for _ in 0..<4 { корень.deleteLastPathComponent() }
        let база = корень.appendingPathComponent("Приложения/FUMA/Привязки")
        let папка = база.appendingPathComponent("Foundation/Portable")
        let код = try ПроверкаSDK.Библиотеки.восстановитьТипы(
            база.appendingPathComponent("Библиотеки"), папка.appendingPathComponent("ключи.json"))
        let записи = try ПроверкаSDK.регистрации(String(decoding: код, as: UTF8.self), "Foundation")
        let ключи = Set(записи.map(\.ключ))
        #expect(записи.count == ключи.count)
        typealias Б = ПроверкаSDK.Библиотеки
        func причины(_ имя: String) throws -> Set<String> {
            let байты = try Data(contentsOf: папка.appendingPathComponent(имя))
            let словарь = try JSONDecoder().decode([String: String].self, from: байты)
            #expect(словарь.values.allSatisfy { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty })
            return Set(словарь.keys)
        }
        let отказ = try причины("отказы-linux.json")
        let отложено = try причины("отложено.json")
        let apple = try причины("отказы-ios.json")
        for цель in ["tvos", "xros", "watchos"] {
            let другие = try причины("отказы-\(цель).json")
            #expect(другие == apple)
        }
        #expect(отказ.count == 136 && apple.count == 5)
        let толькоMac = try причины("Время/отказы-linux.json")
        #expect(толькоMac.count == 29 && отложено.count == 3)
        let исключения = отказ.union(apple).union(отложено).union(толькоMac)
        #expect(исключения.count == отказ.count + apple.count + отложено.count + толькоMac.count)
        let владельцы = try String(contentsOf: папка.appendingPathComponent("Время/типы.txt"), encoding: .utf8)
            .split(separator: "\n").map(String.init)
        #expect(владельцы == ["Date", "DateInterval"])
        let библиотека = база.appendingPathComponent("Библиотеки")
        let даты = Set(try Б.типыВыпуска(библиотека, владельцы, исключения: толькоMac.union(отложено)).ключи)
        #expect(даты.count == 490 && даты.isSubset(of: ключи))
        let семействаДат = Set(try Б.типыВыпуска(библиотека, ["Date", "DateInterval"], исключения: []).ключи)
        let остаток = try JSONDecoder().decode([String].self,
            from: Data(contentsOf: папка.appendingPathComponent("Время/остаток.json")))
        #expect(даты.isSubset(of: семействаДат) && остаток.count == 32)
        #expect(остаток == семействаДат.subtracting(даты).sorted())
        #expect(ключи.isDisjoint(with: остаток))
        #expect(Set(остаток) == толькоMac.union(отложено))
        #expect(отложено.allSatisfy { $0.hasPrefix("Foundation.Date.FormatStyle.Symbol.") })
        let выпуск = try Б.типыВыпуска(библиотека,
            ["URL", "URLComponents", "URLQueryItem", "UUID", "URLResourceKey", "URLResourceValues"] + владельцы,
            исключения: исключения)
        let сохранённый = try JSONDecoder().decode(Б.ПереносимыйНабор.self,
            from: Data(contentsOf: папка.appendingPathComponent("ключи.json")))
        let основныеКлючи = Set(выпуск.ключи)
        #expect(основныеКлючи.count == 820 && основныеКлючи.isSubset(of: ключи))
        func строки<T: Decodable>(_ имя: String, _: T.Type) throws -> [T] {
            try Data(contentsOf: папка.appendingPathComponent(имя)).split(separator: 10).map {
                try JSONDecoder().decode(T.self, from: Data($0))
            }
        }
        let вход = try строки("проверка.jsonl", Вызов.self)
        let выход = try строки("ожидание.jsonl", Ответ.self)
        func операции(_ файл: String, _ собрать: ([String]) throws -> String) throws -> [String] {
            let данные = try Б.коллекцииТипов(база.appendingPathComponent("Библиотеки"),
                папка.appendingPathComponent("ключи.json"), собрать)
            let путь = корень.appendingPathComponent("Приложения/FUMA/macOS/Sources/ИсполнениеОператора/" + файл)
            let сохранённые = try Data(contentsOf: путь)
            #expect(данные == сохранённые)
            return String(decoding: данные, as: UTF8.self)
                .matches(of: #/добавить\("([^"]+)",/#).map { String($0.1) }
        }
        let сборки = try операции("СловариFoundation.swift", Б.словари) + операции("МножестваFoundation.swift", Б.множества)
        #expect(сборки == ["FUMA.Dictionary.fromArrays([URL.Template.VariableName],[URL.Template.Value]) throws", "FUMA.Set.fromArray([URLResourceKey])"])
        #expect(вход.count == 412)
        // Поток для минимального гостя не должен записывать свойства какого-либо пути.
        let запись = "Foundation.URL.setResourceValues(URL,URLResourceValues) mutating throws"
        let изменения = try строки("Запись/проверка.jsonl", Вызов.self)
        let ответы = try строки("Запись/ожидание.jsonl", Ответ.self)
        #expect(изменения.count == 13 && изменения.map(\.id) == ответы.map(\.id))
        #expect(Set(изменения.map(\.id)).count == изменения.count)
        #expect(изменения.filter { $0.операция == запись }.map(\.id) == ["9"])
        #expect(ответы.allSatisfy { $0.результат != nil && $0.ошибка == nil })
        #expect(Set(изменения.map(\.операция)).isSubset(of: ключи.union(сборки)))
        #expect(ключи.contains(запись))
        let ресурс = "Foundation.URL.init(fileReferenceLiteralResourceName:String)"
        let поиск = try строки("Ресурс/проверка.jsonl", Вызов.self)
        let итоги = try строки("Ресурс/ожидание.jsonl", Ответ.self)
        #expect(поиск.count == 16 && поиск.map(\.id) == итоги.map(\.id))
        #expect(Set(поиск.map(\.id)).count == поиск.count)
        #expect(итоги.prefix(3).allSatisfy { $0.ошибка == "ошибка-api" && $0.результат == nil })
        #expect(итоги.dropFirst(3).allSatisfy { $0.результат != nil && $0.ошибка == nil })
        #expect(поиск.filter { $0.операция == ресурс }.map(\.id) == ["1", "2", "3", "4", "9"])
        let файл = try Data(contentsOf: папка.appendingPathComponent("Ресурс/FUMA-resource-419c.txt"))
        #expect(итоги.last?.результат == String(файл.count))
        #expect(ключи.contains(ресурс))
        #expect(Set(поиск.map(\.операция)).isSubset(of: ключи.union(сборки)))
        let время = try строки("Время/проверка.jsonl", Вызов.self)
        let результаты = try строки("Время/ожидание.jsonl", Ответ.self)
        #expect(время.count == 707 && время.map(\.id) == результаты.map(\.id))
        #expect(Set(время.map(\.id)).count == время.count)
        #expect(результаты.allSatisfy { ($0.результат != nil) != ($0.ошибка != nil) })
        #expect(результаты.compactMap(\.ошибка) == ["тип-ссылки", "неизвестная-ссылка"])
        let успешныеДаты = Set(zip(время, результаты).compactMap { $1.ошибка == nil ? $0.операция : nil })
        let команды = даты.union(["освободить-значение"])
        #expect(успешныеДаты == команды && Set(время.map(\.операция)) == команды)
        let дополнительные = try строки("Время/macOS/проверка.jsonl", Вызов.self)
        let ответыMac = try строки("Время/macOS/ожидание.jsonl", Ответ.self)
        #expect(дополнительные.count == 31 && дополнительные.map(\.id) == ответыMac.map(\.id))
        #expect(Set(дополнительные.map(\.id)).count == дополнительные.count)
        #expect(ответыMac.allSatisfy { $0.результат != nil && $0.ошибка == nil })
        #expect(Set(дополнительные.map(\.операция)).subtracting(даты) == толькоMac)
        let имена = try String(contentsOf: папка.appendingPathComponent("Время/константы.txt"), encoding: .utf8)
            .split(separator: "\n").map(String.init)
        let пара = try Б.проверкиКонстант(библиотека, имена)
        for (имя, данные) in [("проверка", пара.вход), ("ожидание", пара.ожидание)] {
            let строки = try Data(contentsOf: папка.appendingPathComponent("Время/" + имя + ".jsonl"))
                .split(separator: 10).dropFirst(153).prefix(179)
            #expect(данные == Data(строки.joined(separator: [10])) + Data([10]))
        }
        var живые = Set<String>(), пик = 0, освобождено = 0
        for (вызов, ответ) in zip(время, результаты) where ответ.ошибка == nil {
            if вызов.операция == "освободить-значение" {
                let имя = try #require(вызов.аргументы["имя"])
                #expect(живые.remove(имя) != nil && ответ.результат == "true")
                освобождено += 1
            } else if let имя = вызов.аргументы["сохранить"] {
                #expect(живые.insert(имя).inserted)
                пик = max(пик, живые.count)
            }
        }
        #expect(освобождено == 175 && пик == 201 && живые.count == 165)
        #expect(Set(вход.map(\.операция)) == основныеКлючи.subtracting(даты).subtracting([запись, ресурс]).union(сборки))
        #expect(выход.allSatisfy { ($0.результат != nil) != ($0.ошибка != nil) })
        let успешные = zip(вход, выход).compactMap { вызов, ответ in
            ответ.результат == nil ? nil : вызов.операция
        }
        let покрытие = Set(успешные).union(изменения.map(\.операция)).union(поиск.dropFirst(3).map(\.операция))
        let служебные = Set(сборки + ["освободить-значение", "FUMA.URLError.Code.fromKnownRawValue(Int) throws"])
        var полноеПокрытие = покрытие.union(успешныеДаты)
        for группа in ["Индексы", "Ошибки-URL", "Наборы-символов", "Компоненты-даты", "Десятичные", "Пути-индексов"] {
            let запросы = try строки(группа + "/проверка.jsonl", Вызов.self)
            let ответы = try строки(группа + "/ожидание.jsonl", Ответ.self)
            #expect(запросы.map(\.id) == ответы.map(\.id))
            полноеПокрытие.formUnion(zip(запросы, ответы).compactMap { $1.результат == nil ? nil : $0.операция })
        }
        let изПотоков = try Б.выпускПоКлючамFoundation(библиотека, ключи: Array(полноеПокрытие.subtracting(служебные)))
        #expect(изПотоков.ключи == сохранённый.ключи && изПотоков.sha256 == сохранённый.sha256)
        #expect(Set(вход.map(\.id)).count == вход.count)
        #expect(вход.map(\.id) == выход.map(\.id))
    }

    @Test func потокиFoundationОхватываютВсеОбщиеКлючи() throws {
        struct Вызов: Decodable { let операция: String }
        var корень = URL(fileURLWithPath: #filePath)
        for _ in 0..<4 { корень.deleteLastPathComponent() }
        let проект = корень.appendingPathComponent("Приложения/FUMA")
        for (имя, каталог, начало, число) in [
            ("ДанныеBase64.swift", "Base64", "Foundation.Data.", 19),
            ("КодировкиСтрок.swift", "Encoding", "Foundation.String.", 30)
        ] {
            let выпуск = проект.appendingPathComponent("macOS/Sources/ИсполнениеОператора/" + имя)
            let код = try String(contentsOf: выпуск, encoding: .utf8)
            let записи = try ПроверкаSDK.регистрации(код, имя)
            let ключи = Set(записи.map(\.ключ))
            #expect(записи.count == число && ключи.count == число)
            let поток = проект.appendingPathComponent("Привязки/Foundation/\(каталог)/проверка.jsonl")
            let строки = try String(contentsOf: поток, encoding: .utf8).split(separator: "\n")
            let вызовы = try строки.map { try JSONDecoder().decode(Вызов.self, from: Data($0.utf8)).операция }
            #expect(Set(вызовы.filter { $0.hasPrefix(начало) }) == ключи)
        }
    }

    @Test func поставленныйПотокСовпадаетСИсходниками() throws {
        var корень = URL(fileURLWithPath: #filePath)
        for _ in 0..<4 { корень.deleteLastPathComponent() }
        let проект = корень.appendingPathComponent("Приложения/FUMA")
        func прочитать(_ путь: String) throws -> String {
            try String(contentsOf: проект.appendingPathComponent(путь), encoding: .utf8)
        }
        let поток = try прочитать("Протокол/ПотокНативныхВызовов.swift")
        let тип = try прочитать("Привязки/UniformTypeIdentifiers/ТипСодержимого.swift")
        let поставка = try прочитать("macOS/Sources/ИсполнениеОператора/ПотокНативныхВызовов.swift")
        let аргументы = try прочитать("Протокол/АргументыСобытия.swift")
        #expect(поставка.utf8.elementsEqual(исходникПотокаAPI(поток, типСодержимого: тип, аргументыСобытия: аргументы).utf8))
    }

    @Test func обратимыеПравкиТребуютТочныхСигнатур() throws {
        let граф = """
        {"module":{"name":"Swift"},"symbols":[
          {"kind":{"identifier":"swift.init"},"pathComponents":["CollectionDifference","init(_:)"],
           "declarationFragments":[{"spelling":"init?<Changes>(_ changes: Changes) where Changes : Collection, Changes.Element == CollectionDifference<ChangeElement>.Change"}]},
          {"kind":{"identifier":"swift.method"},"pathComponents":["Array","applying(_:)"],
           "declarationFragments":[{"spelling":"func applying(_ difference: CollectionDifference<Self.Element>) -> Self?"}]},
          {"kind":{"identifier":"swift.method"},"pathComponents":["Array","difference(from:)"],
           "declarationFragments":[{"spelling":"func difference<C>(from other: C) -> CollectionDifference<Self.Element> where C : BidirectionalCollection, Self.Element == C.Element"}]},
          {"kind":{"identifier":"swift.property"},"pathComponents":["CollectionDifference","insertions"],
           "declarationFragments":[{"spelling":"let insertions: [CollectionDifference<ChangeElement>.Change]"}]},
          {"kind":{"identifier":"swift.property"},"pathComponents":["CollectionDifference","removals"],
           "declarationFragments":[{"spelling":"let removals: [CollectionDifference<ChangeElement>.Change]"}]},
          {"kind":{"identifier":"swift.method"},"pathComponents":["CollectionDifference","inverse()"],
           "declarationFragments":[{"spelling":"func inverse() -> CollectionDifference<ChangeElement>"}]},
          {"kind":{"identifier":"swift.method"},"pathComponents":["CollectionDifference","inferringMoves()"],
           "declarationFragments":[{"spelling":"func inferringMoves() -> CollectionDifference<ChangeElement>"}]}
        ]}
        """
        let код = try правкиSwift(Data(граф.utf8))
        let ключи = код.split(separator: "\n").filter { $0.hasPrefix("        добавить") }.map { String($0.split(separator: "\"")[1]) }
        #expect(ключи.count == 91)
        #expect(Set(ключи).count == ключи.count)
        #expect(ключи.contains("FUMA.Edit.apply(String,Edit<String>) mutating"))
        #expect(ключи.contains("FUMA.Edit.inverse(Edit<[String]>)"))
        for (до, после) in [("Swift","Other"), ("Array","Set"), ("Self?","Self"),
                            ("init?<Changes>", "init<Changes>"),
                            ("inferringMoves()", "inverse()"), ("swift.property","swift.method")] {
            let данные = Data(граф.replacingOccurrences(of: до, with: после).utf8)
            #expect(throws: Отказ.self) { _ = try правкиSwift(данные) }
        }
    }

    private func ключиСУспешнымПримером() throws -> Set<String> {
        struct Вход: Decodable { let id: String; let операция: String }
        struct Выход: Decodable { let id: String; let результат: String?; let ошибка: String? }
        var корень = URL(fileURLWithPath: #filePath)
        for _ in 0..<4 { корень.deleteLastPathComponent() }
        let декодер = JSONDecoder()
        var проверены = Set<String>()
        for набор in ["Sequence", "Collection", "Dictionary", "Optional", "Mutation", "Set", "RadixFunctions"] {
            let папка = корень.appendingPathComponent("Приложения/FUMA/Привязки/Swift/" + набор)
            func прочитать<T: Decodable>(_ файл: String, _ тип: T.Type) throws -> [T] {
                let данные = try Data(contentsOf: папка.appendingPathComponent(файл + ".jsonl"))
                return try данные.split(separator: 10).map { try декодер.decode(тип, from: $0) }
            }
            let запросы = try прочитать("проверка", Вход.self)
            let ответы = try прочитать("ожидание", Выход.self)
            try #require(запросы.count == ответы.count)
            try #require(Set(запросы.map(\.id)).count == запросы.count)
            for (вход, выход) in zip(запросы, ответы) {
                try #require(вход.id == выход.id)
                try #require((выход.результат != nil) != (выход.ошибка != nil))
                if выход.результат != nil { проверены.insert(вход.операция) }
            }
        }
        return проверены
    }

    @Test func последовательностиТребуютТочныхСигнатур() throws {
        let граф = """
        {"module":{"name":"Swift"},"symbols":[
          {"kind":{"identifier":"swift.method"},"pathComponents":["Collection","drop(while:)"],
           "declarationFragments":[{"spelling":"func drop(while predicate: (Self.Element) throws -> Bool) rethrows -> Self.SubSequence"}]},
          {"kind":{"identifier":"swift.method"},"pathComponents":["Collection","prefix(while:)"],
           "declarationFragments":[{"spelling":"func prefix(while predicate: (Self.Element) throws -> Bool) rethrows -> Self.SubSequence"}]},
          {"kind":{"identifier":"swift.method"},"pathComponents":["Collection","split(maxSplits:omittingEmptySubsequences:whereSeparator:)"],
           "declarationFragments":[{"spelling":"func split(maxSplits: Int = Int.max, omittingEmptySubsequences: Bool = true, whereSeparator isSeparator: (Self.Element) throws -> Bool) rethrows -> [Self.SubSequence]"}]},
          {"kind":{"identifier":"swift.method"},"pathComponents":["Collection","firstIndex(where:)"],
           "declarationFragments":[{"spelling":"func firstIndex(where predicate: (Self.Element) throws -> Bool) rethrows -> Self.Index?"}]},
          {"kind":{"identifier":"swift.method"},"pathComponents":["BidirectionalCollection","last(where:)"],
           "declarationFragments":[{"spelling":"func last(where predicate: (Self.Element) throws -> Bool) rethrows -> Self.Element?"}]},
          {"kind":{"identifier":"swift.method"},"pathComponents":["BidirectionalCollection","lastIndex(where:)"],
           "declarationFragments":[{"spelling":"func lastIndex(where predicate: (Self.Element) throws -> Bool) rethrows -> Self.Index?"}]},
          {"kind":{"identifier":"swift.method"},"pathComponents":["Sequence","min(by:)"],
           "declarationFragments":[{"spelling":"@warn_unqualified_access func min(by areInIncreasingOrder: (Self.Element, Self.Element) throws -> Bool) rethrows -> Self.Element?"}]},
          {"kind":{"identifier":"swift.method"},"pathComponents":["Sequence","max(by:)"],
           "declarationFragments":[{"spelling":"@warn_unqualified_access func max(by areInIncreasingOrder: (Self.Element, Self.Element) throws -> Bool) rethrows -> Self.Element?"}]},
          {"kind":{"identifier":"swift.method"},"pathComponents":["Sequence","starts(with:by:)"],
           "declarationFragments":[{"spelling":"func starts<PossiblePrefix>(with possiblePrefix: PossiblePrefix, by areEquivalent: (Self.Element, PossiblePrefix.Element) throws -> Bool) rethrows -> Bool where PossiblePrefix : Sequence"}]},
          {"kind":{"identifier":"swift.method"},"pathComponents":["Sequence","elementsEqual(_:by:)"],
           "declarationFragments":[{"spelling":"func elementsEqual<OtherSequence>(_ other: OtherSequence, by areEquivalent: (Self.Element, OtherSequence.Element) throws -> Bool) rethrows -> Bool where OtherSequence : Sequence"}]},
          {"kind":{"identifier":"swift.method"},"pathComponents":["Sequence","lexicographicallyPrecedes(_:by:)"],
           "declarationFragments":[{"spelling":"func lexicographicallyPrecedes<OtherSequence>(_ other: OtherSequence, by areInIncreasingOrder: (Self.Element, Self.Element) throws -> Bool) rethrows -> Bool where OtherSequence : Sequence, Self.Element == OtherSequence.Element"}]},
          {"kind":{"identifier":"swift.method"},"pathComponents":["Sequence","count(where:)"],
           "declarationFragments":[{"spelling":"func count<E>(where predicate: (Self.Element) throws(E) -> Bool) throws(E) -> Int where E : Error"}]},
          {"kind":{"identifier":"swift.method"},"pathComponents":["Sequence","map(_:)"],
           "declarationFragments":[{"spelling":"func map<T, E>(_ transform: (Self.Element) throws(E) -> T) throws(E) -> [T] where E : Error"}]},
          {"kind":{"identifier":"swift.init"},"pathComponents":["Dictionary","init(grouping:by:)"],
           "declarationFragments":[{"spelling":"init<S, E>(grouping values: S, by keyForValue: (S.Element) throws(E) -> Key) throws(E) where Value == [S.Element], S : Sequence, E : Error"}]},
          {"kind":{"identifier":"swift.method"},"pathComponents":["Dictionary","mapValues(_:)"],
           "declarationFragments":[{"spelling":"func mapValues<T, E>(_ transform: (Value) throws(E) -> T) throws(E) -> Dictionary<Key, T> where E : Error"}]},
          {"kind":{"identifier":"swift.method"},"pathComponents":["Dictionary","merging(_:uniquingKeysWith:)"],
           "declarationFragments":[{"spelling":"func merging<S, E>(_ other: S, uniquingKeysWith combine: (Value, Value) throws(E) -> Value) throws(E) -> [Key : Value] where S : Sequence, E : Error, S.Element == (Key, Value)"}]},
          {"kind":{"identifier":"swift.method"},"pathComponents":["Dictionary","merging(_:uniquingKeysWith:)"],
           "declarationFragments":[{"spelling":"func merging<E>(_ other: [Key : Value], uniquingKeysWith combine: (Value, Value) throws(E) -> Value) throws(E) -> [Key : Value] where E : Error"}]},
          {"kind":{"identifier":"swift.subscript"},"pathComponents":["Dictionary","subscript(_:)"],
           "declarationFragments":[{"spelling":"subscript(key: Key) -> Value? { get set }"}]},
          {"kind":{"identifier":"swift.subscript"},"pathComponents":["Dictionary","subscript(_:default:)"],
           "declarationFragments":[{"spelling":"subscript(key: Key, default defaultValue: @autoclosure () -> Value) -> Value { get set }"}]},
          {"kind":{"identifier":"swift.method"},"pathComponents":["Dictionary","compactMapValues(_:)"],
           "declarationFragments":[{"spelling":"func compactMapValues<T>(_ transform: (Value) throws -> T?) rethrows -> Dictionary<Key, T>"}]},
          {"kind":{"identifier":"swift.method"},"pathComponents":["Optional","map(_:)"],
           "declarationFragments":[{"spelling":"func map<E, U>(_ transform: (Wrapped) throws(E) -> U) throws(E) -> U? where E : Error, U : ~Copyable"}]},
          {"kind":{"identifier":"swift.method"},"pathComponents":["Optional","flatMap(_:)"],
           "declarationFragments":[{"spelling":"func flatMap<E, U>(_ transform: (Wrapped) throws(E) -> U?) throws(E) -> U? where E : Error, U : ~Copyable"}]},
          {"kind":{"identifier":"swift.method"},"pathComponents":["Sequence","compactMap(_:)"],
           "declarationFragments":[{"spelling":"func compactMap<ElementOfResult>(_ transform: (Self.Element) throws -> ElementOfResult?) rethrows -> [ElementOfResult]"}]},
          {"kind":{"identifier":"swift.init"},"pathComponents":["FixedWidthInteger","init(_:radix:)"],
           "declarationFragments":[{"spelling":"init?<S>(_ text: S, radix: Int = 10) where S : StringProtocol"}]},
          {"kind":{"identifier":"swift.method"},"pathComponents":["Dictionary","updateValue(_:forKey:)"],
           "declarationFragments":[{"spelling":"@discardableResult mutating func updateValue(_ value: Value, forKey key: Key) -> Value?"}]},
          {"kind":{"identifier":"swift.method"},"pathComponents":["Dictionary","merge(_:uniquingKeysWith:)"],
           "declarationFragments":[{"spelling":"mutating func merge<E>(_ other: [Key : Value], uniquingKeysWith combine: (Value, Value) throws(E) -> Value) throws(E) where E : Error"}]},
          {"kind":{"identifier":"swift.method"},"pathComponents":["Dictionary","removeValue(forKey:)"],
           "declarationFragments":[{"spelling":"@discardableResult mutating func removeValue(forKey key: Key) -> Value?"}]},
          {"kind":{"identifier":"swift.method"},"pathComponents":["Dictionary","removeAll(keepingCapacity:)"],
           "declarationFragments":[{"spelling":"mutating func removeAll(keepingCapacity keepCapacity: Bool = false)"}]},
          {"kind":{"identifier":"swift.init"},"pathComponents":["Dictionary","init()"],
           "declarationFragments":[{"spelling":"init()"}]},
          {"kind":{"identifier":"swift.method"},"pathComponents":["Set","sorted()"],
           "declarationFragments":[{"spelling":"func sorted() -> [Self.Element]"}]},
          {"kind":{"identifier":"swift.method"},"pathComponents":["Set","contains(_:)"],
           "declarationFragments":[{"spelling":"func contains(_ member: Element) -> Bool"}]},
          {"kind":{"identifier":"swift.property"},"pathComponents":["Set","count"],
           "declarationFragments":[{"spelling":"var count: Int { get }"}]},
          {"kind":{"identifier":"swift.property"},"pathComponents":["Set","isEmpty"],
           "declarationFragments":[{"spelling":"var isEmpty: Bool { get }"}]},
          {"kind":{"identifier":"swift.method"},"pathComponents":["Set","insert(_:)"],
           "declarationFragments":[{"spelling":"@discardableResult mutating func insert(_ newMember: Element) -> (inserted: Bool, memberAfterInsert: Element)"}]},
          {"kind":{"identifier":"swift.method"},"pathComponents":["Set","update(with:)"],
           "declarationFragments":[{"spelling":"@discardableResult mutating func update(with newMember: Element) -> Element?"}]},
          {"kind":{"identifier":"swift.method"},"pathComponents":["Set","remove(_:)"],
           "declarationFragments":[{"spelling":"@discardableResult mutating func remove(_ member: Element) -> Element?"}]},
          {"kind":{"identifier":"swift.method"},"pathComponents":["Set","removeAll(keepingCapacity:)"],
           "declarationFragments":[{"spelling":"mutating func removeAll(keepingCapacity keepCapacity: Bool = false)"}]},
          {"kind":{"identifier":"swift.init"},"pathComponents":["Set","init(_:)"],
           "declarationFragments":[{"spelling":"init<Source>(_ sequence: Source) where Element == Source.Element, Source : Sequence"}]},
          {"kind":{"identifier":"swift.method"},"pathComponents":["Set","isSubset(of:)"],
           "declarationFragments":[{"spelling":"func isSubset<S>(of possibleSuperset: S) -> Bool where Element == S.Element, S : Sequence"}]},
          {"kind":{"identifier":"swift.method"},"pathComponents":["Set","isStrictSubset(of:)"],
           "declarationFragments":[{"spelling":"func isStrictSubset<S>(of possibleStrictSuperset: S) -> Bool where Element == S.Element, S : Sequence"}]},
          {"kind":{"identifier":"swift.method"},"pathComponents":["Set","isSuperset(of:)"],
           "declarationFragments":[{"spelling":"func isSuperset<S>(of possibleSubset: S) -> Bool where Element == S.Element, S : Sequence"}]},
          {"kind":{"identifier":"swift.method"},"pathComponents":["Set","isStrictSuperset(of:)"],
           "declarationFragments":[{"spelling":"func isStrictSuperset<S>(of possibleStrictSubset: S) -> Bool where Element == S.Element, S : Sequence"}]},
          {"kind":{"identifier":"swift.method"},"pathComponents":["Set","isDisjoint(with:)"],
           "declarationFragments":[{"spelling":"func isDisjoint<S>(with other: S) -> Bool where Element == S.Element, S : Sequence"}]},
          {"kind":{"identifier":"swift.method"},"pathComponents":["Set","union(_:)"],
           "declarationFragments":[{"spelling":"func union<S>(_ other: S) -> Set<Element> where Element == S.Element, S : Sequence"}]},
          {"kind":{"identifier":"swift.method"},"pathComponents":["Set","formUnion(_:)"],
           "declarationFragments":[{"spelling":"mutating func formUnion<S>(_ other: S) where Element == S.Element, S : Sequence"}]},
          {"kind":{"identifier":"swift.method"},"pathComponents":["Set","subtracting(_:)"],
           "declarationFragments":[{"spelling":"func subtracting<S>(_ other: S) -> Set<Element> where Element == S.Element, S : Sequence"}]},
          {"kind":{"identifier":"swift.method"},"pathComponents":["Set","subtract(_:)"],
           "declarationFragments":[{"spelling":"mutating func subtract<S>(_ other: S) where Element == S.Element, S : Sequence"}]},
          {"kind":{"identifier":"swift.method"},"pathComponents":["Set","intersection(_:)"],
           "declarationFragments":[{"spelling":"func intersection<S>(_ other: S) -> Set<Element> where Element == S.Element, S : Sequence"}]},
          {"kind":{"identifier":"swift.method"},"pathComponents":["Set","formIntersection(_:)"],
           "declarationFragments":[{"spelling":"mutating func formIntersection<S>(_ other: S) where Element == S.Element, S : Sequence"}]},
          {"kind":{"identifier":"swift.method"},"pathComponents":["Set","symmetricDifference(_:)"],
           "declarationFragments":[{"spelling":"func symmetricDifference<S>(_ other: S) -> Set<Element> where Element == S.Element, S : Sequence"}]},
          {"kind":{"identifier":"swift.method"},"pathComponents":["Set","formSymmetricDifference(_:)"],
           "declarationFragments":[{"spelling":"mutating func formSymmetricDifference<S>(_ other: S) where Element == S.Element, S : Sequence"}]},
          {"kind":{"identifier":"swift.method"},"pathComponents":["Set","subtract(_:)"],
           "declarationFragments":[{"spelling":"mutating func subtract(_ other: Set<Element>)"}]},
          {"kind":{"identifier":"swift.method"},"pathComponents":["Set","isSubset(of:)"],
           "declarationFragments":[{"spelling":"func isSubset(of other: Set<Element>) -> Bool"}]},
          {"kind":{"identifier":"swift.method"},"pathComponents":["Set","isSuperset(of:)"],
           "declarationFragments":[{"spelling":"func isSuperset(of other: Set<Element>) -> Bool"}]},
          {"kind":{"identifier":"swift.method"},"pathComponents":["Set","isDisjoint(with:)"],
           "declarationFragments":[{"spelling":"func isDisjoint(with other: Set<Element>) -> Bool"}]},
          {"kind":{"identifier":"swift.method"},"pathComponents":["Set","subtracting(_:)"],
           "declarationFragments":[{"spelling":"func subtracting(_ other: Set<Element>) -> Set<Element>"}]},
          {"kind":{"identifier":"swift.method"},"pathComponents":["Set","isStrictSuperset(of:)"],
           "declarationFragments":[{"spelling":"func isStrictSuperset(of other: Set<Element>) -> Bool"}]},
          {"kind":{"identifier":"swift.method"},"pathComponents":["Set","isStrictSubset(of:)"],
           "declarationFragments":[{"spelling":"func isStrictSubset(of other: Set<Element>) -> Bool"}]},
          {"kind":{"identifier":"swift.method"},"pathComponents":["Set","intersection(_:)"],
           "declarationFragments":[{"spelling":"func intersection(_ other: Set<Element>) -> Set<Element>"}]},
          {"kind":{"identifier":"swift.method"},"pathComponents":["Set","formSymmetricDifference(_:)"],
           "declarationFragments":[{"spelling":"mutating func formSymmetricDifference(_ other: Set<Element>)"}]},
          {"kind":{"identifier":"swift.method"},"pathComponents":["Set","sorted(by:)"],
           "declarationFragments":[{"spelling":"func sorted(by areInIncreasingOrder: (Self.Element, Self.Element) throws -> Bool) rethrows -> [Self.Element]"}]},
          {"kind":{"identifier":"swift.method"},"pathComponents":["SetAlgebra","union(_:)"],
           "declarationFragments":[{"spelling":"func union(_ other: Self) -> Self"}]},
          {"kind":{"identifier":"swift.method"},"pathComponents":["SetAlgebra","symmetricDifference(_:)"],
           "declarationFragments":[{"spelling":"func symmetricDifference(_ other: Self) -> Self"}]},
          {"kind":{"identifier":"swift.method"},"pathComponents":["SetAlgebra","formUnion(_:)"],
           "declarationFragments":[{"spelling":"mutating func formUnion(_ other: Self)"}]},
          {"kind":{"identifier":"swift.method"},"pathComponents":["SetAlgebra","formIntersection(_:)"],
           "declarationFragments":[{"spelling":"mutating func formIntersection(_ other: Self)"}]},
          {"kind":{"identifier":"swift.method"},"pathComponents":["Sequence","filter(_:)"],
           "declarationFragments":[{"spelling":"func filter<E>(_ isIncluded: (Self.Element) throws(E) -> Bool) throws(E) -> [Self.Element] where E : Error"}]},
          {"kind":{"identifier":"swift.method"},"pathComponents":["Sequence","first(where:)"],
           "declarationFragments":[{"spelling":"func first(where predicate: (Self.Element) throws -> Bool) rethrows -> Self.Element?"}]},
          {"kind":{"identifier":"swift.method"},"pathComponents":["Sequence","contains(where:)"],
           "declarationFragments":[{"spelling":"func contains(where predicate: (Self.Element) throws -> Bool) rethrows -> Bool"}]},
          {"kind":{"identifier":"swift.method"},"pathComponents":["Sequence","allSatisfy(_:)"],
           "declarationFragments":[{"spelling":"func allSatisfy(_ predicate: (Self.Element) throws -> Bool) rethrows -> Bool"}]},
          {"kind":{"identifier":"swift.method"},"pathComponents":["Sequence","reduce(_:_:)"],
           "declarationFragments":[{"spelling":"func reduce<Result>(_ initialResult: Result, _ nextPartialResult: (Result, Self.Element) throws -> Result) rethrows -> Result"}]},
          {"kind":{"identifier":"swift.method"},"pathComponents":["Sequence","sorted(by:)"],
           "declarationFragments":[{"spelling":"func sorted(by areInIncreasingOrder: (Self.Element, Self.Element) throws -> Bool) rethrows -> [Self.Element]"}]}
        ]}
        """
        let имена = ["macOS", "iOS", "tvOS", "watchOS", "visionOS"]
        let доступность = zip(имена, [15, 18, 18, 11, 2]).map {
            #"{"domain":"\#($0)","introduced":{"major":\#($1)}}"#
        }.joined(separator: ",")
        let дополнения = [("Int128", "s:s6Int128V"), ("UInt128", "s:s7UInt128V")].flatMap { тип, номер in
            [#"{"kind":{"identifier":"swift.struct"},"identifier":{"precise":"\#(номер)"},"pathComponents":["\#(тип)"],"availability":[\#(доступность)]}"#,
             методРазбора.replacingOccurrences(of: "Int8", with: тип)]
        }
        let полный = граф.replacingOccurrences(of: #""symbols":["#, with: #""symbols":["# + дополнения.joined(separator: ",") + ",")
        #expect(throws: Отказ.self) { try последовательностиSwift(Data(граф.utf8)) }
        let код = try последовательностиSwift(Data(полный.utf8))
        let условие = "macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0"
        #expect(код.contains("if #available(" + условие + ", *) {"))
        let прежний = try последовательностиSwift(Data(граф.utf8), широкие: false)
        #expect(!прежний.contains("Int128"))
        for (до, после) in [(#""major":11"#, #""major":12"#), ("visionOS", "other"),
                            ("s:s7UInt128V", "s:s6Int128V"), ("s:Sy", "другой"),
                            (#""pathComponents":["Dictionary","compactMapValues(_:)"]"#,
                             #""availability":[{"domain":"watchOS","introduced":{"major":12}}],"pathComponents":["Dictionary","compactMapValues(_:)"]"#),
                            (#""pathComponents":["Dictionary","compactMapValues(_:)"]"#,
                             #""availability":[{"domain":"iOS","deprecated":{"major":22}}],"pathComponents":["Dictionary","compactMapValues(_:)"]"#),
                            (#""pathComponents":["Optional","flatMap(_:)"]"#,
                             #""availability":[{"domain":"tvOS","deprecated":{"major":19}}],"pathComponents":["Optional","flatMap(_:)"]"#)] {
            let подмена = полный.replacingOccurrences(of: до, with: после)
            #expect(подмена != полный)
            #expect(throws: Отказ.self) { try последовательностиSwift(Data(подмена.utf8)) }
        }
        func содержит(_ фрагмент: String) -> Bool { код.contains(фрагмент) }
        #expect(содержит("Swift.Sequence.map([Int8],Int8->Int8)"))
        #expect(содержит("FUMA.Function.scale(UInt64)"))
        #expect(содержит("@escaping (@Sendable (Int8, Int8) throws -> Int8)"))
        #expect(содержит("FUMA.Function.then(String->Int,Int->Bool)"))
        #expect(содержит("FUMA.Function.then(UInt8->Int,Int->String)"))
        #expect(!содержит("FUMA.Function.then(String->Int,Int8->Bool)"))
        #expect(содержит("Swift.Sequence.map([UInt8],UInt8->Int)"))
        let ключи = код.split(separator: "\n").filter { $0.hasPrefix("        добавить") }.map { $0.split(separator: "\"")[1] }
        #expect(ключи.count == 1838)
        for ключ in ["Int", "String"] {
            for тип in ["Int128", "UInt128"] {
                let имя = "Swift.Dictionary.compactMapValues([\(ключ):String],String->\(тип)?)"
                #expect(ключи.filter { $0 == имя }.count == 1)
                #expect(!прежний.contains(имя))
            }
        }
        #expect(!содержит("((inserted:Bool,memberAfterInsert:Bool)) throws ->"))
        for имя in ["Swift.Set.init([String])", "Swift.Set.subtracting(Set<Int>,Set<Int>)",
                    "Swift.Set.formIntersection(Set<String>,[String]) mutating",
                    "Swift.Set.insert(Set<UInt64>,UInt64) mutating", "FUMA.Set.ordered(Set<Bool>)"] {
            #expect(содержит(имя))
        }
        for имя in ["Swift.Dictionary.init<[String:Int]>()",
                    "Swift.Dictionary.updateValue([Int:[String]],[String],forKey:Int) mutating",
                    "Swift.Dictionary.subscript([String:Int],String,Int?) set",
                    "Swift.Dictionary.merge([String:Int],[String:Int],uniquingKeysWith:(Int,Int)->Int) mutating",
                    "FUMA.Function.concat<[String]>()"] {
            #expect(содержит(имя))
        }
        let проверены = try ключиСУспешнымПримером()
        let безПримера = Set(ключи.map(String.init)).subtracting(проверены)
        #expect(безПримера.isEmpty)
        for имя in ["Swift.Optional.map(Int8?,Int8->String)", "Swift.Optional.flatMap(String?,String->Int8?)",
                    "Swift.Sequence.compactMap([Int?],Int?->Int?)",
                    "Swift.Dictionary.compactMapValues([String:String],String->Int?)",
                    "Swift.Dictionary.subscript([String:Int],String,default:Int)",
                    "FUMA.Function.lookup([Int:Bool])", "FUMA.Function.parse<Int8>(radix:Int)"] {
            #expect(содержит(имя))
        }
        #expect(содержит("Swift.Dictionary.init(grouping:[String],by:String->Int)"))
        #expect(содержит("Swift.Dictionary.mapValues([Int:[String]],[String]->Int)"))
        #expect(содержит("Swift.Dictionary.merging([String:Int],[String:Int],uniquingKeysWith:(Int,Int)->Int)"))
        #expect(содержит("FUMA.Function.count<[String]>()"))
        #expect(!содержит("Swift.Dictionary.init(grouping:[Int],by:Int->Bool)"))
        #expect(содержит("Swift.Collection.firstIndex([Int8],where:Int8->Bool)"))
        #expect(содержит("Swift.BidirectionalCollection.last([String],where:String->Bool)"))
        #expect(содержит("Swift.Sequence.count([Bool],where:Bool->Bool)"))
        #expect(содержит("FUMA.Function.join(String->Int,String->Int,(Int,Int)->Bool)"))
        #expect(содержит("FUMA.Function.apply((Int,Int)->Int,Int,Int)"))
        #expect(содержит("FUMA.Function.agree<String>()"))
        #expect(!содержит("FUMA.Function.join(Int->Bool,String->Bool,"))
        #expect(Set(ключи).count == ключи.count)
        for (было, стало) in [("Swift", "Other"), ("Sequence", "Other"), ("rethrows", "throws"),
                              ("SetAlgebra", "Other"), ("memberAfterInsert:", "other:"),
                              ("func union<S>", "func union<T>"), ("isStrictSubset(of:)", "isSubset(of:)"),
                              ("mutating func merge<E>", "func merge<E>"), ("removeValue(forKey:)", "remove(_:)"),
                              ("flatMap(_:)", "map(_:)"), ("swift.subscript", "swift.method"),
                              ("compactMapValues(_:)", "other(_:)"), ("radix: Int", "radix: UInt"),
                              ("Dictionary", "Other"), ("merging<E>", "merging<S>"),
                              ("swift.init", "swift.method"), ("mapValues<T, E>", "mapValues<T>"),
                              ("BidirectionalCollection", "Collection"), ("maxSplits: Int", "maxSplits: UInt"),
                              ("filter(_:)", "map(_:)"), ("Self.Element?", "Self.Element")] {
            let данные = Data(полный.replacingOccurrences(of: было, with: стало).utf8)
            #expect(throws: Отказ.self) { _ = try последовательностиSwift(данные) }
        }
    }

    @Test func выделениеТребуетСигнатурUIKit() throws {
        let граф = """
        {"module":{"name":"UIKit"},"symbols":[
          {"kind":{"identifier":"swift.init"},"pathComponents":["UITextView","init(usingTextLayoutManager:)"],
           "declarationFragments":[{"spelling":"convenience init(usingTextLayoutManager: Bool)"}]},
          {"kind":{"identifier":"swift.property"},"pathComponents":["UITextView","textLayoutManager"],
           "declarationFragments":[{"spelling":"var textLayoutManager: NSTextLayoutManager? { get }"}]},
          {"kind":{"identifier":"swift.property"},"pathComponents":["UITextView","text"],
           "declarationFragments":[{"spelling":"var text: String! { get set }"}]},
          {"kind":{"identifier":"swift.property"},"pathComponents":["UITextView","selectedRanges"],
           "availability":[{"domain":"tvOS","introduced":{"major":26}}],
           "declarationFragments":[{"spelling":"@MainActor @preconcurrency var selectedRanges: [NSRange] { get set }"}]}
        ]}
        """
        let код = try выделениеUIKit(Data(граф.utf8))
        for операция in ["replaceSelection(UITextView,String)", "undo(UITextView,ViewEdit)", "redo(UITextView,ViewEdit)"] {
            #expect(код.contains("FUMA.Editor." + операция))
        }
        #expect(код.contains("FUMA.Text.select(UITextView,TextRange)"))
        for (было, стало) in [("UIKit", "Other"), ("get set", "get"), ("[NSRange]", "NSRange"),
                              ("26", "27"), ("Bool", "Int"), ("swift.property", "swift.type.property"),
                              ("selectedRanges", "text")] {
            let данные = Data(граф.replacingOccurrences(of: было, with: стало).utf8)
            #expect(throws: Отказ.self) { try выделениеUIKit(данные) }
        }
    }

    @Test func выделениеТребуетСигнатурAppKit() throws {
        let граф = """
        {"module":{"name":"AppKit"},"symbols":[
          {"kind":{"identifier":"swift.property"},"pathComponents":["NSTextView","selectedRanges"],
           "declarationFragments":[{"spelling":"var selectedRanges: [NSValue] { get set }"}]},
          {"kind":{"identifier":"swift.property"},"pathComponents":["NSText","string"],
           "declarationFragments":[{"spelling":"var string: String { get set }"}]},
          {"kind":{"identifier":"swift.method"},"pathComponents":["NSTextView","setSelectedRange(_:)"],
           "functionSignature":{"parameters":[{"declarationFragments":[{"spelling":"bounds: NSRange"}]}],"returns":[{"spelling":"Void"}]}},
          {"kind":{"identifier":"swift.method"},"pathComponents":["NSTextInputClient","selectedRange()"],
           "functionSignature":{"returns":[{"spelling":"NSRange"}]}}
        ]}
        """
        let код = try выделениеAppKit(Data(граф.utf8))
        #expect(код.contains("FUMA.Text.utf16Location(NSRange)"))
        #expect(код.contains("FUMA.Text.utf16Length(NSRange)"))
        #expect(код.contains("FUMA.Text.fromUTF16(String,Int,Int)"))
        for операция in ["replaceSelection(NSTextView,String)", "undo(NSTextView,ViewEdit)", "redo(NSTextView,ViewEdit)"] {
            #expect(код.contains("FUMA.Editor." + операция))
        }
        #expect(код.contains("AppKit.NSTextView.setSelectedRange(NSTextView,NSRange)"))
        for (было, стало) in [("NSRange", "Int"), ("AppKit", "Other"), ("get set", "get"),
                              ("NSValue", "NSRange"), ("NSTextInputClient", "NSText"), ("swift.method", "swift.type.method")] {
            let данные = Data(граф.replacingOccurrences(of: было, with: стало).utf8)
            #expect(throws: Отказ.self) { try выделениеAppKit(данные) }
        }
    }

    @Test func диапазоныТекстаТребуютТрёхТочныхСигнатур() throws {
        func символ(_ имя: String, _ чтение: Bool, _ замена: Bool) -> [String: Any] {
            let типы = ["Range<String.Index>"] + (замена ? ["C"] : [])
            return ["kind": ["identifier": чтение ? "swift.subscript" : "swift.method"],
                    "pathComponents": ["String", имя],
                    "declarationFragments": [["spelling": чтение ? "subscript" : "mutating"]],
                    "functionSignature": [
                        "parameters": типы.map { ["declarationFragments": [["spelling": "x: " + $0]]] },
                        "returns": [["spelling": чтение ? "Substring" : "()"]]]]
        }
        let записи = [символ("subscript(_:)", true, false), символ("removeSubrange(_:)", false, false),
                      символ("replaceSubrange(_:with:)", false, true)]
        func создать(_ символы: [[String: Any]], _ модуль: String = "Swift") throws -> String {
            let данные = try JSONSerialization.data(withJSONObject: ["module": ["name": модуль], "symbols": символы])
            return try диапазоныТекста(данные)
        }
        let код = try создать(записи)
        #expect(код.contains("Swift.String.replaceSubrange(String,Range<String.Index>,String) mutating"))
        #expect(код.contains(#"добавить("FUMA.Text.utf16Count(String)", "Int", "{ $0.utf16.count }"#))
        #expect(код.contains("utf8.elementsEqual"))
        #expect(try создать(записи.reversed()) == код)
        #expect(throws: Отказ.self) { try создать(записи, "Other") }
        #expect(throws: Отказ.self) { try создать(записи + [записи[1]]) }
        #expect(throws: Отказ.self) { try создать(Array(записи.dropLast())) }
    }

    @Test func модульЦелогоВОтдельномСвойстве() throws {
        let карточка = """
        ```json
        {"модуль":"Swift","сигнатуры":["Swift.Int128.magnitude(Int128)"],"начинаяСMacOS":"15.0"}
        ```
        """
        for тип in ["Int128.Magnitude", "Self.Magnitude"] {
            let граф = """
            {"module":{"name":"Swift"},"symbols":[
              \(широкийТип("Int128")), \(широкийТип("UInt128")),
              {"kind":{"identifier":"swift.property"},"pathComponents":["Int128","magnitude"],
               "declarationFragments":[{"spelling":"var magnitude: \(тип) { get }"}]}]}
            """
            let набор = try СписокПривязок(карточка: карточка, граф: Data(граф.utf8))
            #expect(набор.привязки.map(\.выход) == ["UInt128"])
            #expect(набор.привязки.first?.начинаяСMacOS == "15.0")
            let поздняя = карточка.replacingOccurrences(of: "15.0", with: "16.1")
            let выбор = try СписокПривязок(карточка: поздняя, граф: Data(граф.utf8))
            let код = try сгенерировать([выбор])
            #expect(код.contains("if #available(macOS 16.1, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *)"))
            for (до, после) in [("xrOS", "другое"), ("s:s6Int128V", "иной"), (#""major":11"#, #""major":12"#)] {
                let неверный = граф.replacingOccurrences(of: до, with: после)
                #expect(неверный != граф)
                #expect(throws: Отказ.self) { try СписокПривязок(карточка: карточка, граф: Data(неверный.utf8)) }
            }
            // Общий выпуск и дополнение не должны регистрировать один ключ дважды.
            let общий = try охват(Data(граф.utf8))
            #expect(!общий.contains("Swift.Int128.magnitude(Int128)"))
        }
    }

    @Test func кортежНаВходеДеления() throws {
        let граф = #"{"module":{"name":"Swift"},"symbols":[{"kind":{"identifier":"swift.method"},"pathComponents":["Int8","dividingFullWidth(_:)"],"functionSignature":{"parameters":[{"declarationFragments":[{"spelling":"dividend: (high: Self, low: Self.Magnitude)"}]}],"returns":[{"spelling":"(quotient: Self, remainder: Self)"}]}}]}"#
        let набор = try СписокПривязок(кортежи: Data(граф.utf8), окончание: "FullWidth", версия: .исходная)
        let метод = try #require(набор.привязки.first { $0.имя.hasPrefix("Swift.") })
        #expect(метод.ключ == "Swift.Int8.dividingFullWidth(Int8,(high: Int8, low: UInt8))")
        #expect(метод.выход == "(quotient: Int8, remainder: Int8)")
        #expect(метод.главныйАктор)
        #expect(метод.вызов.contains("POSIXError(.ERANGE)"))
        let код = try сгенерировать([набор], номер: 42)
        #expect(код.contains("static func правилаДеления42("))
        #expect(код.contains("правило(\"\(метод.ключ)\", \"\(метод.выход)\", "))
        #expect(!код.contains("правило(\"FUMA.Tuple."))
        let подмена = Привязка(имя: метод.имя, выражение: "{ неизвестная($0, $1) }",
                              входы: метод.входы, выход: метод.выход, главныйАктор: true)
        #expect(подмена.правилоДеления == nil)
        for тип in ["Self.Other", "Other.Magnitude", "Self.Magnitude?", "Selfish"] {
            let данные = Data(граф.replacingOccurrences(of: "Self.Magnitude", with: тип).utf8)
            #expect(throws: Отказ.self) {
                try СписокПривязок(кортежи: данные, окончание: "FullWidth", версия: .исходная)
            }
        }
    }

    @Test func именованныйКортежСохраняетОбаПоля() throws {
        let метод = #"{"kind":{"identifier":"swift.method"},"pathComponents":["Int8","plus(_:)"],"functionSignature":{"parameters":[{"declarationFragments":[{"spelling":"x: Int8"}]}],"returns":[{"spelling":"(value: Int8, flag: Bool)"}]}}"#
        let граф = #"{"module":{"name":"Swift"},"symbols":[\#(метод),\#(метод.replacingOccurrences(of: "plus", with: "minus"))]}"#
        let набор = try СписокПривязок(кортежи: Data(граф.utf8), окончание: "s", версия: .исходная)
        #expect(Set(набор.привязки.map(\.ключ)) == [
            "Swift.Int8.plus(Int8,Int8)", "Swift.Int8.minus(Int8,Int8)",
            "FUMA.Tuple.value((value: Int8, flag: Bool))", "FUMA.Tuple.flag((value: Int8, flag: Bool))"
        ])
        #expect(набор.привязки.count == 4)
        let исходник = try сгенерировать([набор], номер: 10001)
        #expect(исходник.components(separatedBy: #"импорт: "Swift""#).count == 3)
        #expect(набор.привязки.filter(\.главныйАктор).count == 2)
        for тип in ["(Int8, Bool)", "(a: Int8)", "(a: Int8, a: Bool)", "(a: Int8, b: T)",
                    "(a: Int8, b: (x: Int, y: Int))", "(a: Int8, b: Bool,)", "(a: Int8, b: Bool)?"] {
            let данные = Data(граф.replacingOccurrences(of: "(value: Int8, flag: Bool)", with: тип).utf8)
            #expect(throws: Отказ.self) {
                try СписокПривязок(кортежи: данные, окончание: "s", версия: .исходная)
            }
        }
    }

    @Test func воспроизводимоеПодключениеSDK() throws {
        var корень = URL(fileURLWithPath: #filePath)
        for _ in 0..<4 { корень.deleteLastPathComponent() }
        let выпуск = корень.appendingPathComponent("Приложения/FUMA/Привязки/arm64-apple-macos27.3")
        let данные = try Data(contentsOf: корень.appendingPathComponent("Приложения/FUMA/Привязки/подключение-macOS.json"))
        let выбор = try JSONDecoder().decode([String:[Int]].self, from: данные)
        let код = try ПроверкаSDK.подключение(выпуск, выбор: выбор)
        let файл = try Data(contentsOf: корень.appendingPathComponent("Приложения/FUMA/macOS/Sources/ИсполнениеОператора/ПодключениеSDK.swift"))
        #expect(Data(код.utf8) == файл)
        for части in [[197], [198,198], [513], []] {
            #expect(throws: (any Error).self) {
                try ПроверкаSDK.подключение(выпуск, выбор: ["CoreText":части])
            }
        }
    }

    @Test func развёрнутыйДокументБезПотериЦелых() throws {
        let вход = ["числа": [Int64.min, Int64.max]]
        let данные = try документJSON(вход)
        let текст = String(decoding: данные, as: UTF8.self)
        #expect(текст.hasPrefix("{\n  \"") && текст.hasSuffix("\n"))
        #expect(текст.contains("\n    9223372036854775807\n"))
        #expect(try JSONDecoder().decode([String: [Int64]].self, from: данные) == вход)
    }

    func вход(_ имена: [String], _ типы: [String]) throws -> СписокПривязок {
        let описание = try JSONSerialization.data(withJSONObject: ["модуль": "simd", "функции": имена])
        let символы: [[String: Any]] = типы.map { тип in
            ["kind": ["identifier": "swift.func"], "pathComponents": ["abs(_:)"],
             "functionSignature": [
                "parameters": [["declarationFragments": [["spelling": "x: "], ["spelling": тип]]]],
                "returns": [["spelling": тип]]
             ]]
        }
        let граф = try JSONSerialization.data(withJSONObject: ["module": ["name": "simd"], "symbols": символы])
        let рамка = String(repeating: "\u{60}", count: 3)
        return try СписокПривязок(карточка: рамка + "json\n" + String(decoding: описание, as: UTF8.self) + "\n" + рамка,
                                  граф: граф)
    }

    @Test func учётМодулейИПовтор() throws {
        let файлы = FileManager.default
        let основа = файлы.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? файлы.removeItem(at: основа) }
        let sdk = основа.appendingPathComponent("SDK")
        let выход = основа.appendingPathComponent("графы")
        for путь in ["usr/include", "usr/lib/swift/A.swiftmodule", "System/Library/Frameworks/A.framework"] {
            try файлы.createDirectory(at: sdk.appendingPathComponent(путь), withIntermediateDirectories: true)
        }
        let карта = """
        // module Fake {}
        extern module A "a.modulemap"
        module _B [system] { module C { header "}.h" } }
        module D {}
        """
        try Data(карта.utf8).write(to: sdk.appendingPathComponent("usr/include/module.modulemap"))
        var вызовы: [String] = []
        func извлечь(_ имя: String, _ папка: URL) throws -> Int32 {
            вызовы.append(имя)
            if имя == "_B" { return 2 }
            let граф = #"{"symbols":[{},{}]}"#
            try Data((имя == "D" ? #"{"symbols":[]}"# : граф).utf8)
                .write(to: папка.appendingPathComponent(имя + ".symbols.json"))
            if имя == "A" {
                try Data(граф.utf8).write(to: папка.appendingPathComponent("A@Swift.symbols.json"))
            }
            return 0
        }
        func обход(_ выбор: [String]) throws -> РеестрSDK {
            try РеестрSDK.обойти(sdk, цель: "arm64-apple-macos14.0", версия: "1", выпускSDK: "27.3", выход: выход,
                                 выбор: выбор, извлечь: извлечь)
        }
        let начало = try обход(["A"])
        #expect(начало.выпускSDK == "27.3")
        #expect(throws: (any Error).self) {
            try РеестрSDK.обойти(sdk, цель: начало.цель, версия: "1", выпускSDK: "27.2",
                                 выход: выход, выбор: ["A"], извлечь: извлечь)
        }
        #expect(начало.модули.map(\.имя) == ["A", "D", "_B"])
        #expect(начало.модули[0].источники.count == 3)
        #expect(начало.модули[0].графы["A@Swift.symbols.json"] == 2)
        let итог = try обход(["--все"])
        #expect(итог.модули.map(\.статус) == ["получен", "пусто", "ошибка"])
        #expect(вызовы == ["A", "D", "_B"])
        #expect(throws: (any Error).self) { try обход(["../A"]) }
        let другая = основа.appendingPathComponent("второй")
        try Data("module a {}".utf8).write(to: sdk.appendingPathComponent("usr/include/а.modulemap"))
        var папки = Set<String>()
        _ = try РеестрSDK.обойти(sdk, цель: "тест", версия: "1", выход: другая, выбор: ["A", "a"]) { имя, папка in
            папки.insert(папка.lastPathComponent.lowercased())
            return try извлечь(имя, папка)
        }
        #expect(папки.count == 2)
    }

    @Test func числаCИУказатель() throws {
        let граф = """
        {"module":{"name":"Darwin"},"symbols":[{"kind":{"identifier":"c.func"},
        "pathComponents":["пример"],"functionSignature":{"parameters":[{"declarationFragments":[
        {"kind":"typeIdentifier","spelling":"int"},{"kind":"text","spelling":" "},
        {"kind":"internalParam","spelling":"x"}]}],"returns":[{"spelling":"pid_t"}]}}]}
        """.replacingOccurrences(of: "пример", with: "sample")
        #expect(try охват(Data(граф.utf8)).contains("Darwin.sample(Int32)"))
        let указатель = граф.replacingOccurrences(of: "\"int\"", with: "\"int *\"")
        #expect(try охват(Data(указатель.utf8)).contains("тип-входа"))
    }

    @Test func вложенныйПсевдонимРезультатаLinux() throws {
        let граф = #"""
        {"module":{"name":"Swift","platform":{"architecture":"aarch64","operatingSystem":{"name":"linux"}}},"symbols":[
          {"kind":{"identifier":"swift.struct"},"identifier":{"precise":"s:s6Int128V"},"pathComponents":["Int128"]},
          {"kind":{"identifier":"swift.struct"},"identifier":{"precise":"s:s7UInt128V"},"pathComponents":["UInt128"]},
          {"kind":{"identifier":"swift.typealias"},"identifier":{"precise":"s:s6Int128V9Magnitudea"},"pathComponents":["Int128","Magnitude"],
           "declarationFragments":[{"kind":"text","spelling":"typealias Magnitude = "},{"kind":"typeIdentifier","spelling":"UInt128","preciseIdentifier":"s:s7UInt128V"}]},
          {"kind":{"identifier":"swift.property"},"pathComponents":["Int128","magnitude"],
           "declarationFragments":[{"kind":"text","spelling":"var magnitude: "},{"kind":"typeIdentifier","spelling":"Int128","preciseIdentifier":"s:s6Int128V"},
           {"kind":"text","spelling":"."},{"kind":"typeIdentifier","spelling":"Magnitude","preciseIdentifier":"s:s6Int128V9Magnitudea"},{"kind":"text","spelling":" { get }"}]}
        ]}
        """#
        #expect(try кандидатыПрофиляLinux(Data(граф.utf8)).записи.map(\.выход) == ["UInt128"])
        let подмена = граф.replacingOccurrences(of: #""spelling":"Magnitude","preciseIdentifier":"s:s6Int128V9Magnitudea""#,
                                                 with: #""spelling":"Magnitude","preciseIdentifier":"s:other""#)
        #expect(try кандидатыПрофиляLinux(Data(подмена.utf8)).записи.isEmpty)
    }

    @Test func охватУчитываетВерсиюSwiftИзПрофиляLinux() throws {
        let граф = #"""
        {"module":{"name":"Glibc","platform":{"architecture":"aarch64","environment":"gnu","operatingSystem":{"name":"linux"}}},"symbols":[
          {"kind":{"identifier":"c.func"},"pathComponents":["getpid"],
           "availability":[{"domain":"Swift","introduced":{"major":6,"minor":2,"patch":4}},{"domain":"macOS","isUnconditionallyUnavailable":true}],
           "functionSignature":{"returns":[{"kind":"typeIdentifier","spelling":"__pid_t","preciseIdentifier":"c:@T@__pid_t"}]}},
          {"kind":{"identifier":"c.func"},"pathComponents":["getuid"],
           "availability":[{"domain":"Linux","isUnconditionallyUnavailable":true}],
           "functionSignature":{"returns":[{"kind":"typeIdentifier","spelling":"__uid_t","preciseIdentifier":"c:@T@__uid_t"}]}}
        ]}
        """#
        let отчёт = try охват(Data(граф.utf8)).split(separator: "\n").map {
            try JSONDecoder().decode([String: String].self, from: Data($0.utf8))
        }
        #expect(отчёт.compactMap { $0["кандидат"] } == ["Glibc.getpid()"])
    }

    @Test func алиасыСистемныхТиповGlibcARM64() throws {
        let граф = #"""
        {"module":{"name":"Glibc","platform":{"architecture":"aarch64","environment":"gnu","operatingSystem":{"name":"linux"}}},"symbols":[
          {"kind":{"identifier":"c.func"},"pathComponents":["getpid"],"functionSignature":{"returns":[{"kind":"typeIdentifier","spelling":"__pid_t","preciseIdentifier":"c:@T@__pid_t"}]}},
          {"kind":{"identifier":"c.func"},"pathComponents":["getuid"],"functionSignature":{"returns":[{"kind":"typeIdentifier","spelling":"__uid_t","preciseIdentifier":"c:@T@__uid_t"}]}},
          {"kind":{"identifier":"c.func"},"pathComponents":["getgid"],"functionSignature":{"returns":[{"kind":"typeIdentifier","spelling":"__gid_t","preciseIdentifier":"c:@T@__gid_t"}]}}
        ]}
        """#
        let вызовы = try кандидатыГрафа(Data(граф.utf8), количество: 3)
        #expect(вызовы.map(\.выход) == ["Int32", "UInt32", "UInt32"])
        #expect(вызовы.map(\.ключ) == ["Glibc.getpid()", "Glibc.getuid()", "Glibc.getgid()"])
        let чужаяЦель = граф.replacingOccurrences(of: "aarch64", with: "x86_64")
        #expect(try кандидатыГрафа(Data(чужаяЦель.utf8), количество: 3).isEmpty)
        let чужойТип = граф.replacingOccurrences(of: "c:@T@__uid_t", with: "c:@T@Other")
        #expect(try кандидатыГрафа(Data(чужойТип.utf8), количество: 3).map(\.ключ) == ["Glibc.getpid()", "Glibc.getgid()"])
    }

    @Test func версияЦелиОграничиваетТипИЧленНезависимо() throws {
        let граф = Data("""
        {"module":{"name":"Library"},"symbols":[
          {"kind":{"identifier":"swift.struct"},"identifier":{"precise":"record"},"pathComponents":["Record"],
           "availability":[{"domain":"macOS","introduced":{"major":15,"minor":1}}]},
          {"kind":{"identifier":"swift.property"},"pathComponents":["Record","value"],
           "availability":[{"domain":"macOS","introduced":{"major":15,"minor":1,"patch":2}}],
           "declarationFragments":[{"spelling":"var value: String { get }"}]},
          {"kind":{"identifier":"swift.property"},"pathComponents":["Record","old"],
           "declarationFragments":[{"spelling":"var old: String { get }"}]}]}
        """.utf8)
        let ключ = "Library.Record.value(Record)"
        let старая = try ПлатформаApple("x86_64-apple-macosx15.1.1")
        let новая = try ПлатформаApple("arm64-apple-macos15.1.2")
        #expect(try итогГрафа(граф).кандидаты.isEmpty)
        #expect(try итогГрафа(граф, версия: старая).кандидаты == ["Library.Record.old(Record)"])
        #expect(try итогГрафа(граф, версия: новая).кандидаты.contains(ключ))
        #expect(try охват(граф, версия: новая).contains(ключ))
        #expect(try кандидатыГрафа(граф, количество: 3, версия: новая).map(\.ключ).contains(ключ))
        let рамка = String(repeating: "\u{60}", count: 3)
        let выбор = рамка + "json\n{\"модуль\":\"Library\",\"сигнатуры\":[\"\(ключ)\"]}\n" + рамка
        #expect(throws: (any Error).self) { try СписокПривязок(карточка: выбор, граф: граф, версия: старая) }
        #expect(try СписокПривязок(карточка: выбор, граф: граф, версия: новая).привязки.count == 1)
        func карточка(_ версия: String) -> String {
            выбор.replacingOccurrences(of: "\"сигнатуры\":", with: "\"начинаяСMacOS\":\"\(версия)\",\"сигнатуры\":")
        }
        let код = try сгенерировать([СписокПривязок(карточка: карточка("15.1.2"), граф: граф)])
        #expect(код.hasPrefix("// @generated фум-привязки"))
        #expect(код.contains("if #available(macOS 15.1.2, *)"))
        #expect(код.contains("начинаяСMacOS: \"15.1.2\""))
        for значение in ["15.1.1", "15.1.2, *) {}", "x15.1.2", ""] {
            #expect(throws: (any Error).self) { try СписокПривязок(карточка: карточка(значение), граф: граф) }
        }
        for (платформа, домен) in [("ios","iOS"),("xros","visionOS"),("tvos","tvOS"),("watchos","watchOS")] {
            let мобильный = Data(String(decoding: граф, as: UTF8.self)
                .replacingOccurrences(of: "macOS", with: домен).utf8)
            for среда in ["", "-simulator"] {
                let цель = "arm64-apple-" + платформа
                let до = try ПлатформаApple(цель + "15.1.1" + среда)
                let после = try ПлатформаApple(цель + "15.1.2" + среда)
                let сосед = try ПлатформаApple(цель + "15.1.2" + (среда.isEmpty ? "-simulator" : ""))
                let настройки = try JSONSerialization.data(withJSONObject: ["SupportedTargets": [после.sdk: [:]]])
                try после.проверитьSDK(настройки)
                #expect(throws: (any Error).self) { try сосед.проверитьSDK(настройки) }
                #expect(try !итогГрафа(мобильный, версия: до).кандидаты.contains(ключ))
                #expect(try итогГрафа(мобильный, версия: после).кандидаты.contains(ключ))
                #expect(throws: (any Error).self) {
                    try СписокПривязок(карточка: карточка("15.1.2"), граф: мобильный, версия: после)
                }
            }
        }
        for цель in ["", "arm64-apple-ios15-macabi", "arm64-apple-macos", "arm64-apple-macos15.",
                     "arm64-apple-macos0", "arm64-apple-macos15.2.3.4", "arm64-apple-macos27.3-simulator"] {
            #expect(throws: (any Error).self) { try ПлатформаApple(цель) }
        }
    }

    @Test func чтениеПоКлючу() throws {
        let граф = Data(#"{"module":{"name":"Swift"},"symbols":[{"kind":{"identifier":"swift.struct"},"pathComponents":["Dictionary"],"swiftGenerics":{"parameters":[{"name":"Value","index":1,"depth":0},{"name":"Key","index":0,"depth":0}]}},{"kind":{"identifier":"swift.subscript"},"pathComponents":["Dictionary","subscript(_:)"],"functionSignature":{"parameters":[{"declarationFragments":[{"spelling":"key: Key"}]}],"returns":[{"spelling":"Value?"}]}}]}"#.utf8)
        let выбор = Специализация(тип: "Dictionary", аргументы: ["String","Int"])
        let другой = Специализация(тип: "Dictionary", аргументы: ["Int","Double"])
        let пакет = try кандидатыГрафа(граф, количество: 2, специализации: [выбор, другой])
        #expect(пакет.map(\.выход) == ["Int?", "Double?"])
        #expect(пакет.map(\.специализация) == [выбор, другой])
        #expect(throws: (any Error).self) {
            try кандидатыГрафа(граф, количество: 2, специализации: [выбор, выбор])
        }
        let список = try охват(граф, специализация: выбор)
        #expect(список.contains("Swift.Dictionary<String,Int>.subscript(Dictionary<String,Int>,String)"))
        #expect(список.contains("Int?"))
    }

    @Test func специализацияИзОбъявления() throws {
        let граф = Data(#"{"module":{"name":"Swift"},"symbols":[{"kind":{"identifier":"swift.struct"},"pathComponents":["Array"],"swiftGenerics":{"parameters":[{"name":"Element","index":0,"depth":0}]},"declarationFragments":[{"spelling":"struct Array<Element>"}]},{"kind":{"identifier":"swift.property"},"pathComponents":["Array","first"],"declarationFragments":[{"spelling":"var first: Self.Element? { get }"}]},{"kind":{"identifier":"swift.property"},"pathComponents":["Array","other"],"declarationFragments":[{"spelling":"var other: Other.Element { get }"}]}]}"#.utf8)
        let карточка = """
        ```json
        {"модуль":"Swift","специализация":{"тип":"Array","аргументы":["Int"]},"сигнатуры":["Swift.Array<Int>.first(Array<Int>)"]}
        ```
        """
        let список = try СписокПривязок(карточка: карточка, граф: граф)
        #expect(список.привязки.first?.вызов == "{ $0.first } as @Sendable (Array<Int>) -> Int?")
        for правка in [карточка.replacingOccurrences(of: "first", with: "other"),
                       карточка.replacingOccurrences(of: "Int", with: "Int>;exit(0)"),
                       карточка.replacingOccurrences(of: #"["Int"]"#, with: "[]"),
                       карточка.replacingOccurrences(of: "Array", with: "Unknown")] {
            #expect(throws: (any Error).self) { try СписокПривязок(карточка: правка, граф: граф) }
        }
    }

    @Test func специализацияSwiftAndroidARM64() throws {
        let граф = #"""
        {"module":{"name":"Swift","platform":{"architecture":"aarch64","environment":"android23","operatingSystem":{"name":"linux"}}},"symbols":[
          {"kind":{"identifier":"swift.func"},"pathComponents":["min(_:_:)"],
           "availability":[{"domain":"Swift","introduced":{"major":6,"minor":4}},{"domain":"macOS","isUnconditionallyUnavailable":true}],
           "swiftGenerics":{"parameters":[{"name":"T","index":0,"depth":0}],"constraints":[{"kind":"conformance","lhs":"T","rhs":"Comparable"}]},
           "functionSignature":{"parameters":[{"name":"x","declarationFragments":[{"kind":"typeIdentifier","spelling":"T"}]},
                                                {"name":"y","declarationFragments":[{"kind":"typeIdentifier","spelling":"T"}]}],
                                "returns":[{"kind":"typeIdentifier","spelling":"T"}]}}
        ]}
        """#
        let запрос = Специализация(функция: "min(_:_:)", аргументы: ["Int"])
        let ключ = "Swift.min<Int>(Int,Int)"
        let карточка = """
        ```json
        {"модуль":"Swift","специализация":{"функция":"min(_:_:)","аргументы":["Int"]},"сигнатуры":["\(ключ)"]}
        ```
        """
        #expect(try охват(Data(граф.utf8), специализация: запрос).contains(ключ))
        let список = try СписокПривязок(карточка: карточка, граф: Data(граф.utf8))
        #expect(список.привязки.map(\.вызов) == ["{ Swift.min($0, $1) } as @Sendable (Int, Int) -> Int"])
        for (исходное, чужое) in [("android23", "gnu"), ("android23", "android23x"), ("aarch64", "x86_64"),
                                  (#""name":"Swift""#, #""name":"Other""#)] {
            let другой = граф.replacingOccurrences(of: исходное, with: чужое)
            #expect(throws: Отказ.self) { try охват(Data(другой.utf8), специализация: запрос) }
        }
    }

    @Test func владелецИмпортированногоТипаЗависитОтЦелевогоSDK() throws {
        func проверить(_ модуль: String, _ тип: String, _ ключ: String, _ цель: String) throws -> String? {
            let граф = """
            {"module":{"name":"\(модуль)"},"symbols":[
              {"kind":{"identifier":"swift.func"},"pathComponents":["sample()"],
               "functionSignature":{"returns":[{"kind":"typeIdentifier","spelling":"\(тип)","preciseIdentifier":"\(ключ)"}]}}
            ]}
            """
            return try кандидатыГрафа(Data(граф.utf8), количество: 1, версия: ПлатформаApple(цель)).first?.выход
        }
        for цель in ["arm64-apple-ios27.3", "arm64-apple-ios27.3-simulator"] {
            #expect(try проверить("UIKit", "NSTextAttachment", "c:objc(cs)NSTextAttachment", цель) == "UIKit.NSTextAttachment")
            for тип in ["GLint", "GLuint", "GLenum"] {
                #expect(try проверить("GLKit", тип, "c:@T@" + тип, цель) == "OpenGLES." + тип)
            }
            #expect(try проверить("GLKit", "GLint", "c:@T@Other", цель) == nil)
        }
        let секция = "NSCollectionLayoutSection", usr = "c:objc(cs)NSCollectionLayoutSection"
        for цель in ["arm64-apple-tvos27.3", "arm64-apple-tvos27.3-simulator"] {
            #expect(try проверить("TVUIKit", секция, usr, цель) == "UIKit." + секция)
        }
        #expect(try проверить("Library", секция, usr, "arm64-apple-macos27.3") == "AppKit." + секция)
        #expect(try проверить("GLKit", "GLint", "c:@T@GLint", "arm64-apple-macos27.3") == "OpenGL.GLint")
        #expect(try проверить("Library", "NSTextAttachment", "c:objc(cs)NSTextAttachment", "arm64-apple-macos27.3") == "AppKit.NSTextAttachment")
    }

    @Test func внешниеТипыПоТочнымИдентификаторам() throws {
        let граф = """
        {"module":{"name":"Library"},"symbols":[
          {"kind":{"identifier":"swift.func"},"pathComponents":["sample(_:)"],
           "functionSignature":{"parameters":[{"declarationFragments":[{"spelling":"x: ["},
             {"kind":"typeIdentifier","spelling":"URL","preciseIdentifier":"s:10Foundation3URLV"},{"spelling":"]"}]}],
             "returns":[{"kind":"typeIdentifier","spelling":"Record","preciseIdentifier":"s:6Values6RecordO"},{"spelling":"?"}]}}
        ]}
        """
        let запись = try #require(кандидатыГрафа(Data(граф.utf8), количество: 1).first)
        #expect(запись.ключ == "Library.sample([Foundation.URL])")
        #expect(запись.выход == "Values.Record?")
        #expect(запись.зависимости == ["Values"])
        let вложенный = Data(#"{"module":{"name":"Library"},"symbols":[{"kind":{"identifier":"swift.struct"},"identifier":{"precise":"local"},"pathComponents":["Outer","Nested"]},{"kind":{"identifier":"swift.func"},"pathComponents":["nested()"],"functionSignature":{"returns":[{"kind":"typeIdentifier","spelling":"Outer","preciseIdentifier":"s:6Values5OuterV"},{"spelling":"."},{"spelling":"Nested"}]}}]}"#.utf8)
        #expect(try кандидатыГрафа(вложенный, количество: 2).first?.выход == "Outer.Nested")
        for подмена in ["s:9Foundation3URLV", "s:10Foundation3BADV", "s:10Foundation3URLP",
                        "s:10Foundation3URLV4NameV","s:7Library3URLV","s:3a;b3URLV"] {
            let данные = Data(граф.replacingOccurrences(of: "s:10Foundation3URLV", with: подмена).utf8)
            #expect(try кандидатыГрафа(данные, количество: 1).isEmpty)
        }
    }

    @Test func продолжениеСверяетВходИПолныйОтчёт() throws {
        let папка = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: папка, withIntermediateDirectories: false)
        defer { try? FileManager.default.removeItem(at: папка) }
        let точка = ТочкаSIL(контекст: "iOS", вход: Data([1]))
        let файл = папка.appendingPathComponent("модуль-0.json")
        let отчёт = Data([2])
        try отчёт.write(to: файл)
        #expect(try точка.прочитать(файл) == nil)
        try точка.закрепить(файл, отчёт)
        #expect(try точка.прочитать(файл) == отчёт)
        #expect(throws: Отказ.self) { try ТочкаSIL(контекст: "sim", вход: Data([1])).прочитать(файл) }
        #expect(throws: Отказ.self) { try ТочкаSIL(контекст: "iOS", вход: Data([3])).прочитать(файл) }
        try Data([4]).write(to: файл)
        #expect(throws: Отказ.self) { try точка.прочитать(файл) }
    }

    @Test func проверкаТочныхКлючейДоЗаписиОтчёта() throws {
        let файлы = FileManager.default
        let папка = файлы.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try файлы.createDirectory(at: папка, withIntermediateDirectories: false)
        defer { try? файлы.removeItem(at: папка) }
        let реестр = #"{"цель":"arm64-apple-macos14.0","версия":"e9ed4b251d0ad35a085b1abbd6015a716a216478469f4b761cf70814908da4d5","модули":[]}"#
        for путь in ["System/Library/Frameworks", "usr/lib/swift", "usr/include"] {
            try файлы.createDirectory(at: папка.appendingPathComponent(путь), withIntermediateDirectories: true)
        }
        try Data(реестр.utf8).write(to: папка.appendingPathComponent("реестр.json"))
        try Data(#"{"SupportedTargets":{"macosx":{}}}"#.utf8).write(to: папка.appendingPathComponent("SDKSettings.json"))
        let ключи = папка.appendingPathComponent("ключи.json")
        let выход = папка.appendingPathComponent("проверка")
        for (выбор, причина) in [(["Swift.a()"],"Не найден ключ Swift.a()"),
                                  (["a","a"],"Пустая выборка или повтор ключа"),
                                  ([],"Пустая выборка или повтор ключа")] {
            try JSONEncoder().encode(выбор).write(to: ключи)
            do {
                try ПроверкаSDK.выполнить(["--проверить-ключи",папка.path,папка.path,выход.path,ключи.path])
                Issue.record("Недопустимая выборка")
            } catch let отказ as Отказ {
                #expect(отказ.description == причина)
            }
            #expect(!файлы.fileExists(atPath: выход.path))
        }
    }

    @Test func выборкаИзДвухОтчётовМодуля() throws {
        let файлы = FileManager.default
        let папка = файлы.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try файлы.createDirectory(at: папка, withIntermediateDirectories: false)
        defer { try? файлы.removeItem(at: папка) }
        func записать(_ имя: String, _ текст: String) throws {
            try Data(текст.utf8).write(to: папка.appendingPathComponent(имя))
        }
        let реестр = #"{"цель":"arm64-apple-macos14.0","версия":"1","модули":[]}"#
        try записать("реестр.json", реестр)
        for имя in ["a","b"] {
            try файлы.createDirectory(at: папка.appendingPathComponent(имя), withIntermediateDirectories: false)
            try записать(имя+"/реестр.json", реестр)
            try записать(имя+"/карточки.json", #"{"модуль-0-0.md":"\#(имя).json"}"#)
            let рамка = String(repeating: "\u{60}", count: 3)
            try записать(имя+"/модуль-0-0.md", рамка+"json\n"+#"{"модуль":"Swift","сигнатуры":["Swift.\#(имя)()"]}"#+"\n"+рамка)
            try записать(имя+".json", #"{"module":{"name":"Swift"},"symbols":[{"kind":{"identifier":"swift.func"},"pathComponents":["\#(имя)()"],"functionSignature":{"returns":[{"spelling":"Int"}]}}]}"#)
            try записать(имя+"/модуль-0.json", #"{"Swift.\#(имя)()":{"граф":"\#(имя).json","вызов":"Swift.\#(имя) as @Sendable () -> Int","исход":{"статус":"проверено"}}}"#)
        }
        try записать("ключи.json", #"["Swift.a()","Swift.b()"]"#)
        func собрать(_ выход: String, _ ещё: [String] = []) throws {
            let пути = (["a",выход,"ключи.json","b"] + ещё).map { папка.appendingPathComponent($0).path }
            try ПроверкаSDK.собратьКаталог(["--собрать-sdk", папка.path] + пути)
        }
        let корень = папка.resolvingSymlinksInPath()
        let выпуск = "Приложения/FUMA/Привязки/arm64-apple-macos14.0"
        for имя in [".git", "Приложения/FUMA/Привязки"] {
            try файлы.createDirectory(at: корень.appendingPathComponent(имя), withIntermediateDirectories: true)
        }
        func выпустить(_ адрес: String) throws {
            try ПроверкаSDK.собратьКаталог(["--выпустить-sdk", корень.path,
                корень.appendingPathComponent("a").path, корень.appendingPathComponent(адрес).path,
                корень.appendingPathComponent("b").path])
        }
        #expect(throws: (any Error).self) { try выпустить(выпуск) }
        for имя in ["a", "b"] { try записать(имя + "/стадия.txt", "-emit-sil\n") }
        #expect(throws: (any Error).self) { try выпустить("мимо") }
        try выпустить(выпуск)
        let суммы = try String(contentsOf: корень.appendingPathComponent(выпуск + "/SHA256SUMS"), encoding: .utf8)
        #expect(суммы.split(separator: "\n").count == 4)
        let адрес = корень.appendingPathComponent(выпуск)
        let другой = корень.appendingPathComponent("графы-пары")
        try файлы.createDirectory(at: другой, withIntermediateDirectories: false)
        for имя in ["реестр.json", "a", "b", "a.json", "b.json"] {
            try файлы.copyItem(at: корень.appendingPathComponent(имя), to: другой.appendingPathComponent(имя))
        }
        for имя in ["b.json", "b/модуль-0.json"] {
            let текст = try String(contentsOf: другой.appendingPathComponent(имя), encoding: .utf8)
            try записать("графы-пары/" + имя, текст.replacingOccurrences(of: "Int", with: "Double"))
        }
        let второй = корень.appendingPathComponent(выпуск + "-второй")
        func пара(_ выход: URL) throws {
            try ПроверкаSDK.выпуститьПару(["--выпустить-пару-sdk",
                корень.path, корень.appendingPathComponent("a").path, адрес.path, корень.appendingPathComponent("b").path,
                другой.path, другой.appendingPathComponent("b").path, выход.path, другой.appendingPathComponent("a").path])
        }
        #expect(throws: (any Error).self) { try пара(адрес) }
        try пара(второй)
        try пара(второй)
        let общая = try Data(contentsOf: адрес.appendingPathComponent("модуль-0.swift"))
        #expect(try Data(contentsOf: второй.appendingPathComponent("модуль-0.swift")) == общая)
        #expect(try ПроверкаSDK.изВыпуска(второй, ключи: ["Swift.b()"]).contains("Double"))
        let выбранное = try ПроверкаSDK.изВыпуска(адрес, ключи: ["Swift.b()"])
        #expect(выбранное.hasPrefix(меткаПривязок))
        #expect(выбранное.contains("Swift.b()"))
        #expect(!выбранное.contains("Swift.a()"))
        #expect(throws: (any Error).self) { try ПроверкаSDK.изВыпуска(адрес, ключи: []) }
        #expect(throws: (any Error).self) { try ПроверкаSDK.изВыпуска(адрес, ключи: ["Swift.c()"]) }
        let список = адрес.appendingPathComponent("SHA256SUMS")
        try Data((суммы + суммы).utf8).write(to: список)
        #expect(throws: (any Error).self) { try ПроверкаSDK.изВыпуска(адрес, ключи: ["Swift.a()"]) }
        try Data(суммы.utf8).write(to: список)
        try выпустить(выпуск)
        let имяЧасти = "модуль-1.swift"
        let часть = try String(contentsOf: адрес.appendingPathComponent(имяЧасти), encoding: .utf8)
        let вызов = try #require(часть.components(separatedBy: "\n").first { $0.hasPrefix("        добавить") })
        let блок = "        #if arch(arm64)\n" + вызов + "\n        #endif"
        func заменить(_ код: String) throws {
            try записать(выпуск + "/" + имяЧасти, код)
            let новые = суммы.replacingOccurrences(of: ТочкаSIL.хэш(Data(часть.utf8)),
                                                   with: ТочкаSIL.хэш(Data(код.utf8)))
            try Data(новые.utf8).write(to: список)
        }
        let копия = папка.appendingPathComponent("другая-цель")
        try файлы.copyItem(at: адрес, to: копия)
        func общий() throws -> String {
            try ПроверкаSDK.общие([адрес, копия], ключи: ["Swift.b()"])
        }
        #expect(try общий() == выбранное)
        #expect(throws: Отказ.self) { try ПроверкаSDK.общие([адрес, адрес], ключи: ["Swift.b()"]) }
        #expect(throws: Отказ.self) { try ПроверкаSDK.общие([адрес, копия], ключи: ["Swift.x()"]) }
        for изменение in [блок, вызов + " // другая регистрация"] {
            try заменить(часть.replacingOccurrences(of: вызов, with: изменение))
            #expect(throws: Отказ.self) { try общий() }
        }
        try заменить(часть.replacingOccurrences(of: "import Foundation", with: "import Other"))
        #expect(throws: Отказ.self) { try общий() }
        try заменить(часть.replacingOccurrences(of: вызов, with: блок))
        #expect(try ПроверкаSDK.изВыпуска(адрес, ключи: ["Swift.b()"]).contains(блок))
        try заменить(часть.replacingOccurrences(of: вызов, with: "        #if arch(arm64)\n" + вызов))
        #expect(throws: Отказ.self) { try ПроверкаSDK.изВыпуска(адрес, ключи: ["Swift.b()"]) }
        try заменить(часть)
        try записать(выпуск + "/модуль-0.swift", "изменён")
        #expect(throws: (any Error).self) { try ПроверкаSDK.изВыпуска(адрес, ключи: ["Swift.b()"]) }
        #expect(throws: (any Error).self) { try выпустить(выпуск) }
        #expect(try String(contentsOf: корень.appendingPathComponent(выпуск + "/модуль-0.swift"), encoding: .utf8) == "изменён")
        try собрать("код")
        let таблица = try String(contentsOf: папка.appendingPathComponent("код/охват.tsv"), encoding: .utf8)
        #expect(таблица.hasSuffix("\nSwift\t2\t0\t0\t0\n"))
        try файлы.copyItem(at: папка.appendingPathComponent("a"), to: папка.appendingPathComponent("c"))
        #expect(throws: (any Error).self) { try собрать("повтор", ["c"]) }
        #expect(!файлы.fileExists(atPath: папка.appendingPathComponent("повтор/ПривязкиAPI.swift").path))
        try записать("b/реестр.json", реестр + "\n")
        #expect(throws: (any Error).self) { try собрать("другой") }
        #expect(!файлы.fileExists(atPath: папка.appendingPathComponent("другой").path))
    }

    @Test func точнаяВыборкаSDK() throws {
        let файлы = FileManager.default
        let папка = файлы.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try файлы.createDirectory(at: папка, withIntermediateDirectories: false)
        defer { try? файлы.removeItem(at: папка) }
        func записать(_ имя: String, _ текст: String) throws {
            try Data(текст.utf8).write(to: папка.appendingPathComponent(имя))
        }
        let чтение = "Swift.Int.value(Int)"
        let запись = "Swift.Int.value(Int,Int) set"
        let граф = #"{"module":{"name":"Swift"},"symbols":[{"kind":{"identifier":"swift.property"},"pathComponents":["Int","value"],"declarationFragments":[{"spelling":"var value: Int { get set }"}]}]}"#
        try записать("реестр.json", #"{"цель":"arm64-apple-macos14.0","версия":"1","модули":[]}"#)
        try записать("карточки.json", #"{"модуль-0-0.md":"граф.json"}"#)
        try записать("граф.json", граф)
        let рамка = String(repeating: "\u{60}", count: 3)
        try записать("модуль-0-0.md", рамка + "json\n" + #"{"модуль":"Swift","сигнатуры":["\#(чтение)","\#(запись)"]}"# + "\n" + рамка)
        var отчёт: [String: Any] = [:]
        for операция in try кандидатыГрафа(Data(граф.utf8), количество: 1) {
            отчёт[операция.ключ] = ["граф":"граф.json","вызов":операция.вызов,"исход":["статус":"проверено"]]
        }
        try JSONSerialization.data(withJSONObject: отчёт).write(to: папка.appendingPathComponent("модуль-0.json"))
        func выпустить(_ ключи: [String], _ имя: String) throws {
            let выбор = папка.appendingPathComponent("выбор.json")
            try JSONEncoder().encode(ключи).write(to: выбор)
            try ПроверкаSDK.собратьКаталог(["--собрать-sdk", папка.path, папка.path, папка.appendingPathComponent(имя).path, выбор.path])
        }
        try выпустить([запись], "одна")
        // Новая версия графа больше не выпускает один из двух ключей карточки.
        try записать("граф.json", граф.replacingOccurrences(of: "{ get set }", with: "{ get }"))
        try выпустить([чтение], "прежнее-чтение")
        #expect(throws: (any Error).self) { try выпустить([запись], "прежняя-запись") }
        #expect(throws: (any Error).self) {
            try ПроверкаSDK.собратьКаталог(["--собрать-sdk", папка.path, папка.path,
                                            папка.appendingPathComponent("вся-прежняя").path])
        }
        try записать("граф.json", граф)
        let файлОтчёта = папка.appendingPathComponent("модуль-0.json")
        let исходный = try Data(contentsOf: файлОтчёта)
        for статус in ["проверено", "отклонено", "неизвестно", "коллизия"] {
            отчёт[запись] = ["граф":"граф.json","вызов":"подмена","исход":["статус":статус]]
            try JSONSerialization.data(withJSONObject: отчёт).write(to: файлОтчёта)
            #expect(throws: (any Error).self) { try выпустить([запись], статус) }
            #expect(!файлы.fileExists(atPath: папка.appendingPathComponent(статус + "/ПривязкиAPI.swift").path))
        }
        try исходный.write(to: файлОтчёта)
        let код = try String(contentsOf: папка.appendingPathComponent("одна/модуль-0.swift"), encoding: .utf8)
        #expect(код.contains(запись) && !код.contains(чтение))
        for (i, ключи) in [[], [чтение, чтение], [запись, "нет"]].enumerated() {
            #expect(throws: (any Error).self) { try выпустить(ключи, "ошибка\(i)") }
            #expect(!файлы.fileExists(atPath: папка.appendingPathComponent("ошибка\(i)/ПривязкиAPI.swift").path))
        }
    }

    @Test func маскаВектораИзГрафа() throws {
        let граф = Data(#"""
        {"module":{"name":"Swift"},"symbols":[
          {"kind":{"identifier":"swift.struct"},"pathComponents":["SIMD4"],"swiftGenerics":{"parameters":[{"name":"Scalar","depth":0,"index":0}]}},
          {"kind":{"identifier":"swift.typealias"},"pathComponents":["SIMD4","MaskStorage"],"declarationFragments":[{"spelling":"typealias MaskStorage = SIMD4<Scalar.SIMDMaskScalar>"}]},
          {"kind":{"identifier":"swift.func.op"},"pathComponents":["SIMD4",".<(_:_:)"],"functionSignature":{"parameters":[{"declarationFragments":[{"spelling":"Self"}]},{"declarationFragments":[{"spelling":"Scalar"}]}],"returns":[{"spelling":"SIMDMask<SIMD4<Scalar>.MaskStorage>"}]}},
          {"kind":{"identifier":"swift.method"},"pathComponents":["SIMD4","read(_:)"],"functionSignature":{"parameters":[{"declarationFragments":[{"spelling":"SIMDMask<Self.MaskStorage>"}]}],"returns":[{"spelling":"Int"}]}},
          {"kind":{"identifier":"swift.property"},"pathComponents":["SIMD4","bad"],"declarationFragments":[{"spelling":"var bad: SIMDMask<Foreign.MaskStorage> { get }"}]}
        ]}
        """#.utf8)
        let вызовы = try кандидатыГрафа(граф, количество: 5,
            специализации: [Специализация(тип:"SIMD4", аргументы:["Float"])])
        #expect(вызовы.count == 2)
        let сравнение = try #require(вызовы.first { $0.выражение == "{ $0 .< $1 }" })
        #expect(сравнение.выход == "SIMDMask<SIMD4<Float>.MaskStorage>")
        #expect(вызовы.contains { $0.входы.last == сравнение.выход })
    }

    @Test func следующийЭлементИтератораСреза() throws {
        let граф = Data(#"""
        {"module":{"name":"Swift"},"symbols":[
          {"kind":{"identifier":"swift.struct"},"pathComponents":["Array"],"swiftGenerics":{"parameters":[{"name":"Element","depth":0,"index":0}]}},
          {"kind":{"identifier":"swift.struct"},"pathComponents":["Slice"],"swiftGenerics":{"parameters":[{"name":"Base","depth":0,"index":0}]}},
          {"kind":{"identifier":"swift.typealias"},"pathComponents":["Slice","Element"],"declarationFragments":[{"spelling":"typealias Element = Base.Element"}]},
          {"kind":{"identifier":"swift.struct"},"pathComponents":["IndexingIterator"],"swiftGenerics":{"parameters":[{"name":"Elements","depth":0,"index":0}]}},
          {"kind":{"identifier":"swift.method"},"pathComponents":["IndexingIterator","next()"],"declarationFragments":[{"spelling":"mutating"}],"functionSignature":{"returns":[{"spelling":"Elements.Element?"}]}},
          {"kind":{"identifier":"swift.method"},"pathComponents":["IndexingIterator","foreign()"],"functionSignature":{"returns":[{"spelling":"Other.Elements.Element?"}]}}
        ]}
        """#.utf8)
        for тип in ["Array<String>", "Slice<Array<String>>"] {
            let запрос = Специализация(тип: "IndexingIterator", аргументы: [тип])
            let вызовы = try кандидатыГрафа(граф, количество: 6, специализации: [запрос])
            let владелец = "IndexingIterator<" + тип + ">"
            #expect(вызовы.map(\.ключ) == ["Swift." + владелец + ".next(" + владелец + ") mutating"])
            #expect(вызовы.map(\.выход) == ["String?"])
        }
    }

    @Test func связанныйТипБазовойКоллекцииСреза() throws {
        func тип(_ имя: String, _ параметр: String) -> String {
            #"{"kind":{"identifier":"swift.struct"},"pathComponents":["\#(имя)"],"swiftGenerics":{"parameters":[{"name":"\#(параметр)","depth":0,"index":0}]}}"#
        }
        func индекс(_ имя: String, _ значение: String) -> String {
            #"{"kind":{"identifier":"swift.typealias"},"pathComponents":["\#(имя)","Index"],"declarationFragments":[{"spelling":"typealias Index = \#(значение)"}]}"#
        }
        func свойство(_ имя: String, _ тип: String) -> String {
            #"{"kind":{"identifier":"swift.property"},"pathComponents":["Slice","\#(имя)"],"declarationFragments":[{"spelling":"var \#(имя): \#(тип) { get }"}]}"#
        }
        func результаты(_ база: String, _ ещё: [String] = []) throws -> [String] {
            let символы = [тип("Array", "Element"), тип("Slice", "Base"), индекс("Array", "Int"),
                           индекс("Slice", "Base.Index"), свойство("startIndex", "Slice<Base>.Index"),
                           свойство("first", "Base.Element?"), свойство("bad", "Other.Slice<Base>.Index"),
                           свойство("count", "Int")] + ещё
            let граф = Data(#"{"module":{"name":"Swift"},"symbols":[\#(символы.joined(separator: ","))]}"#.utf8)
            return try кандидатыГрафа(граф, количество: символы.count,
                специализации: [Специализация(тип:"Slice", аргументы:[база])]).map(\.выход).sorted()
        }
        #expect(try результаты("Array<String>") == ["Int", "Int", "String?"])
        #expect(try результаты("[String]") == ["Int", "Int", "String?"])
        #expect(try результаты("Array<String>", [индекс("Array", "UInt")]) == ["Int", "String?"])
        #expect(try результаты("[String:Int]") == ["Int"])
    }

    @Test func ограниченияБазыИПодпоследовательностиСреза() throws {
        let граф = Data(#"""
        {"module":{"name":"Swift"},"symbols":[
          {"kind":{"identifier":"swift.struct"},"identifier":{"precise":"s:Sw"},"pathComponents":["UnsafeMutableRawBufferPointer"]},
          {"kind":{"identifier":"swift.struct"},"pathComponents":["Array"],"swiftGenerics":{"parameters":[{"name":"Element","depth":0,"index":0}]}},
          {"kind":{"identifier":"swift.struct"},"pathComponents":["Slice"],"swiftGenerics":{"parameters":[{"name":"Base","depth":0,"index":0}]}},
          {"kind":{"identifier":"swift.typealias"},"pathComponents":["Slice","SubSequence"],"declarationFragments":[{"spelling":"typealias SubSequence = Slice<Base>"}]},
          {"kind":{"identifier":"swift.method"},"identifier":{"precise":"s:s5SliceV12deinitializeSwySryqd__GRszlF"},"pathComponents":["Slice","deinitialize()"],"declarationFragments":[{"spelling":"@discardableResult func deinitialize<Element>() -> UnsafeMutableRawBufferPointer where Base == UnsafeMutableBufferPointer<Element>"}],"functionSignature":{"returns":[{"spelling":"UnsafeMutableRawBufferPointer","preciseIdentifier":"s:Sw"}]},"swiftGenerics":{"parameters":[{"name":"Base","index":0,"depth":0},{"name":"Element","index":0,"depth":1}],"constraints":[{"kind":"sameType","lhs":"Base","rhs":"UnsafeMutableBufferPointer<Element>","rhsPrecise":"s:Sr"}]}},
          {"kind":{"identifier":"swift.property"},"identifier":{"precise":"s:s20LazySequenceProtocolPs8ElementsQzRszrlE8elementsxvp::SYNTHESIZED::s:s5SliceV"},"pathComponents":["Slice","elements"],"declarationFragments":[{"spelling":"var elements: Self { get }"}]},
          {"kind":{"identifier":"swift.subscript"},"identifier":{"precise":"s:Slss5SliceVyxG11SubSequenceRtzrlEyACSny5IndexQzGcip::SYNTHESIZED::s:s5SliceV"},"pathComponents":["Slice","subscript(_:)"],"functionSignature":{"parameters":[{"declarationFragments":[{"spelling":"bounds: Range<Int>"}]}],"returns":[{"spelling":"Slice<Self>"}]},"swiftGenerics":{"constraints":[{"kind":"sameType","lhs":"Self.SubSequence","rhs":"Slice<Self>","rhsPrecise":"s:s5SliceV"}]}},
          {"kind":{"identifier":"swift.subscript"},"identifier":{"precise":"s:s5SliceVyAByxGSny5IndexQzGcip"},"pathComponents":["Slice","subscript(_:)"],"functionSignature":{"parameters":[{"declarationFragments":[{"spelling":"bounds: Range<Int>"}]}],"returns":[{"spelling":"Slice<Base>"}]}}
        ]}
        """#.utf8)
        var отсев: [ОтсевСпециализации] = []
        let вызовы = try кандидатыГрафа(граф, количество: 8,
            специализации: [Специализация(тип: "Slice", аргументы: ["Array<String>"])],
            исключить: { отсев.append($0) })
        #expect(отсев.count == 3)
        #expect(вызовы.map(\.выход) == ["Slice<Array<String>>"])
    }

    @Test func псевдонимыКоллекцииИзЕёГрафа() throws {
        let массив = #"{"kind":{"identifier":"swift.struct"},"pathComponents":["Array"],"swiftGenerics":{"parameters":[{"name":"Element","depth":0,"index":0}]}}"#
        let метод = #"{"kind":{"identifier":"swift.method"},"pathComponents":["Array","prefix(upTo:)"],"functionSignature":{"parameters":[{"declarationFragments":[{"spelling":"end: Self.Index"}]}],"returns":[{"spelling":"Self.SubSequence"}]}}"#
        func псевдоним(_ имя: String, _ тип: String, _ владелец: String = "Array") -> String {
            #"{"kind":{"identifier":"swift.typealias"},"pathComponents":["\#(владелец)","\#(имя)"],"declarationFragments":[{"spelling":"typealias \#(имя) = \#(тип)"}]}"#
        }
        func операции(_ ещё: [String]) throws -> [Привязка] {
            let размер = #"{"kind":{"identifier":"swift.property"},"pathComponents":["Array","count"],"declarationFragments":[{"spelling":"var count: Int { get }"}]}"#
            let символы = [массив, размер, метод, псевдоним("Index", "Int")] + ещё
            let граф = Data(#"{"module":{"name":"Swift"},"symbols":[\#(символы.joined(separator: ","))]}"#.utf8)
            return try кандидатыГрафа(граф, количество: символы.count,
                                      специализации: [Специализация(тип:"Array", аргументы:["String"])])
                .filter { $0.ключ.contains(".prefix(") }
        }
        let срез = псевдоним("SubSequence", "ArraySlice<Element>")
        #expect(try операции([псевдоним("SubSequence", "Int", "Other")]).isEmpty)
        #expect(try операции([срез, псевдоним("SubSequence", "Int")]).isEmpty)
        for тип in ["Self.SubSequence", "Other.Element", "ArraySlice<Element, Int>", "UnsafePointer<Element>", "Int;exit(0)"] {
            #expect(try операции([псевдоним("SubSequence", тип)]).isEmpty)
        }
        let вызов = try #require(операции([срез]).first)
        #expect(вызов.ключ == "Swift.Array<String>.prefix(Array<String>,Int)")
        #expect(вызов.выражение == "{ $0.prefix(upTo: $1) }")
        #expect(вызов.выход == "ArraySlice<String>")
    }

    @Test func специализацияСвободнойФункции() throws {
        let шаблон = #"{"kind":{"identifier":"swift.func"},"pathComponents":["min(_:_:)"],"swiftGenerics":{"parameters":[{"name":"T","depth":0,"index":0}]},"functionSignature":{"parameters":[{"declarationFragments":[{"spelling":"a: T"}]},{"declarationFragments":[{"spelling":"b: T"}]}],"returns":[{"spelling":"T"}]}}"#
        func граф(_ символы: String) -> Data {
            Data(#"{"module":{"name":"Swift"},"symbols":[\#(символы)]}"#.utf8)
        }
        let выбор = #"{"функция":"min(_:_:)","аргументы":["Int"]}"#
        let запрос = try JSONDecoder().decode(Специализация.self, from: Data(выбор.utf8))
        for неверный in [
            Специализация(тип:"Int", функция:"min(_:_:)", аргументы:["Int"]),
            Специализация(аргументы:["Int"]),
            Специализация(функция:"min(_:_:)", аргументы:["Int;exit(0)"]),
            Специализация(функция:"min(_:)", аргументы:["Int"])
        ] {
            #expect(throws: (any Error).self) {
                try кандидатыГрафа(граф(шаблон), количество: 1, специализации:[неверный])
            }
        }
        let запись = try #require(кандидатыГрафа(граф(шаблон), количество: 1, специализации:[запрос]).first)
        #expect(запись.ключ == "Swift.min<Int>(Int,Int)")
        #expect(запись.вызов == "{ Swift.min($0, $1) } as @Sendable (Int, Int) -> Int")
        let символ = шаблон.replacingOccurrences(of: #""swiftGenerics":"#, with: #""identifier":{"precise":"min"},"swiftGenerics":"#)
        let профиль = try ДоступностьSwift(данные: профильSwift(Data(графДоступности().utf8)))
        let строка = "        добавить(\"\(запись.ключ)\", \"Int\", \"\(запись.вызов)\", \(запись.вызов))"
        let регистрации = try ПроверкаSDK.регистрации(строка, "тест")
        let сверка = try сверитьМетодыSwift(граф(символ), профиль, регистрации, nil, специализации: [запрос])
        #expect(сверка.ключи == ["Swift.min<Int>(Int,Int)": ["min"]])
        #expect(сверка.объявлений == 1)
        #expect(сверка.послеПодстановки == 1)
        #expect(throws: Отказ.self) {
            try сверитьМетодыSwift(граф(символ), профиль, регистрации, nil, специализации: [запрос, запрос])
        }
        #expect(throws: (any Error).self) {
            try кандидатыГрафа(граф(шаблон + "," + шаблон), количество: 2, специализации:[запрос])
        }
        let рамка = String(repeating: "\u{60}", count: 3)
        let описание = #"{"модуль":"Swift","специализация":\#(выбор),"сигнатуры":["Swift.min<Int>(Int,Int)"]}"#
        let список = try СписокПривязок(карточка: рамка + "json\n" + описание + "\n" + рамка, граф: граф(шаблон))
        #expect(список.привязки == [запись])
    }

    @Test func операторыИнфиксныеИПрисваивание() throws {
        func разобрать(_ знак: String, _ изменение: Bool = false) throws -> [Привязка] {
            let текст = #"{"module":{"name":"Swift"},"symbols":[{"kind":{"identifier":"swift.func.op"},"pathComponents":["Int","\#(знак)(_:_:)"],"declarationFragments":[{"spelling":"\#(изменение ? "inout" : "static")"}],"functionSignature":{"parameters":[{"declarationFragments":[{"spelling":"lhs: Self"}]},{"declarationFragments":[{"spelling":"rhs: Int"}]}],"returns":[{"spelling":"\#(изменение ? "()" : "Self")"}]}}]}"#
            return try кандидатыГрафа(Data(текст.utf8), количество: 1)
        }
        #expect(try разобрать("&+").first?.вызов == "{ $0 &+ $1 } as @Sendable (Int, Int) -> Int")
        let присваивание = try #require(разобрать("&+=", true).first)
        #expect(присваивание.ключ == "Swift.Int.&+=(Int,Int) mutating")
        #expect(присваивание.вызов == "{ $0 &+= $1 } as @Sendable (inout Int, Int) -> Void")
        for знак in ["+", "=", "==", "/*", ";", "+;exit"] {
            #expect(try разобрать(знак, true).isEmpty)
        }
        #expect(try разобрать("+=").isEmpty)
    }

    @Test func владелецПрофиляЦвета() throws {
        let граф = Data(#"{"module":{"name":"CoreGraphics"},"symbols":[{"kind":{"identifier":"swift.class"},"pathComponents":["ColorSyncProfile"],"identifier":{"precise":"c:@T@ColorSyncProfileRef"}},{"kind":{"identifier":"swift.property"},"pathComponents":["ColorSyncProfile","hashValue"],"declarationFragments":[{"spelling":"var hashValue: Int { get }"}]},{"kind":{"identifier":"swift.func"},"pathComponents":["read(_:)"],"functionSignature":{"parameters":[{"declarationFragments":[{"spelling":"ColorSyncProfile?"}]}],"returns":[{"spelling":"Int"}]}}]}"#.utf8)
        let операции = try кандидатыГрафа(граф, количество: 3)
        #expect(операции.count == 2)
        #expect(операции.allSatisfy { $0.зависимости == ["class ColorSync.ColorSyncProfile"] })
    }

    @Test func индексСсылокНеВыбираетПервыйИмпорт() throws {
        func граф(_ модуль: String) -> Data {
            Data(#"""
            {"module":{"name":"\#(модуль)"},"symbols":[
              {"kind":{"identifier":"swift.class"},"identifier":{"precise":"c:@T@ItemRef"},"pathComponents":["Item"]},
              {"kind":{"identifier":"swift.class"},"identifier":{"precise":"c:@T@OtherRef"},"pathComponents":["Wrong"]},
              {"kind":{"identifier":"swift.struct"},"identifier":{"precise":"c:@T@ValueRef"},"pathComponents":["Value"]}
            ]}
            """#.utf8)
        }
        var индекс = ИндексСсылокSDK()
        #expect(throws: (any Error).self) { try индекс.добавить(граф("First"), модуль:"Second", количество:3) }
        #expect(throws: (any Error).self) { try индекс.добавить(граф("First"), модуль:"First", количество:2) }
        try индекс.добавить(граф("First"), модуль:"First", количество:3)
        #expect(индекс.код.contains(#""Item": "First""#))
        #expect(!индекс.код.contains("Wrong") && !индекс.код.contains("Value"))
        try индекс.добавить(граф("Second"), модуль:"Second", количество:3)
        #expect(!индекс.код.contains(#""Item":"#))
        #expect(индекс.код.contains("Пропущен Item — First, Second."))
    }

    @Test func однозначныйИмпортИПрямойПсевдоним() throws {
        func граф(_ имя: String) -> Data {
            Data(#"""
            {"module":{"name":"\#(имя)"},"symbols":[
              {"kind":{"identifier":"swift.class"},"pathComponents":["Picture"],"identifier":{"precise":"c:objc(cs)Picture"}},
              {"kind":{"identifier":"swift.class"},"pathComponents":["Alias"],"identifier":{"precise":"c:objc(cs)Other"}},
              {"kind":{"identifier":"swift.typealias"},"pathComponents":["Extent"],"identifier":{"precise":"c:@T@Extent"},"declarationFragments":[{"spelling":"typealias Extent = CGSize"}]},
              {"kind":{"identifier":"swift.typealias"},"pathComponents":["Buffer"],"identifier":{"precise":"c:@T@Buffer"},"declarationFragments":[{"spelling":"typealias Buffer = UnsafePointer<Int>"}]}
            ]}
            """#.utf8)
        }
        var индекс = ИндексСсылокSDK()
        try индекс.добавить(граф("First"), модуль:"First", количество:4)
        #expect(индекс.кодИмпортов.contains("c:objc(cs)Picture First"))
        #expect(индекс.кодИмпортов.contains("c:@T@Extent First"))
        #expect(!индекс.кодИмпортов.contains("Other") && !индекс.кодИмпортов.contains("Buffer"))
        try индекс.добавить(граф("Second"), модуль:"Second", количество:4)
        #expect(!индекс.кодИмпортов.contains("Picture") && !индекс.кодИмпортов.contains("Extent"))
    }

    @Test func единственноеВладениеБуфером() {
        let имя = "CoreVideo.CVMutablePixelBuffer"
        let тип = "CVMutablePixelBuffer"
        let создать = Привязка(имя:имя+".init", выражение:"{ CVMutablePixelBuffer($0) }",
                               входы:["CVPixelBufferCreationAttributes"], выход:тип, возможнаОшибка:true)
        let читать = Привязка(имя:имя+".size", выражение:"{ $0.size }", входы:[тип], выход:"CVImageSize")
        #expect(создать.вызов.contains("{ try ВладелецAPI(CVMutablePixelBuffer($0)) }"))
        #expect(создать.вызов.hasSuffix("-> ВладелецAPI<CVMutablePixelBuffer>"))
        #expect(читать.вызов.contains("{ $0.значение.size }"))
        #expect(читать.ключ == "CoreVideo.CVMutablePixelBuffer.size(CVMutablePixelBuffer)")
        let отдать = Привязка(имя:"CoreVideo.CVReadOnlyPixelBuffer.init",
            выражение:"{ CVReadOnlyPixelBuffer($0) }", входы:[тип], выход:"CVReadOnlyPixelBuffer")
        #expect(отдать.вызов.contains("CVReadOnlyPixelBuffer($0.передать())"))
        #expect(отдать.вызов.contains("ВладелецAPI<CVMutablePixelBuffer>"))
        for функция in ["Other.CVMutablePixelBuffer.size", "CoreVideo.CVReadOnlyPixelBuffer.init"] {
            let другая = Привязка(имя:функция, выражение:"{ f($0) }", входы:[тип], выход:"Int")
            #expect(!другая.вызов.contains("ВладелецAPI"))
        }
    }

    @Test func владениеМеждуМодулями() {
        let тип = "CoreVideo.CVMutablePixelBuffer"
        let описание = Привязка(имя:"CoreMedia.CMFormatDescription.init",
            выражение:"{ CMFormatDescription(pixelBuffer: $0) }", входы:[тип], выход:"CMFormatDescription")
        let контекст = Привязка(имя:"AVFoundation.AVVideoCompositionRenderContext.makeMutablePixelBuffer",
            выражение:"{ $0.makeMutablePixelBuffer() }", входы:["AVVideoCompositionRenderContext"],
            выход:тип, возможнаОшибка:true)
        #expect(описание.вызов.contains("pixelBuffer: $0.значение"))
        #expect(контекст.вызов.contains("try ВладелецAPI($0.makeMutablePixelBuffer())"))
        #expect(контекст.вызов.hasSuffix("-> ВладелецAPI<CoreVideo.CVMutablePixelBuffer>"))
        let блок = "CMMutableDataBlockBuffer"
        let добавить = Привязка(имя:"CoreMedia." + блок + ".+=", выражение:"{ $0 += $1 }",
            входы:[блок, блок], выход:"Void", изменяет:true)
        #expect(добавить.вызов.contains("$0.значение += $1.передать()"))
        #expect(добавить.ключ == "CoreMedia.CMMutableDataBlockBuffer.+=(CMMutableDataBlockBuffer,CMMutableDataBlockBuffer) mutating")
    }

    @Test func типКодаФорматаCoreVideo() throws {
        let граф = Data(#"""
        {"module":{"name":"CoreVideo"},"symbols":[
          {"kind":{"identifier":"swift.func"},"pathComponents":["format()"],"functionSignature":{"returns":[{"kind":"typeIdentifier","spelling":"OSType","preciseIdentifier":"c:@T@OSType"}]}},
          {"kind":{"identifier":"swift.func"},"pathComponents":["other()"],"functionSignature":{"returns":[{"kind":"typeIdentifier","spelling":"OSType","preciseIdentifier":"c:@T@Other"}]}}
        ]}
        """#.utf8)
        let набор = try кандидатыГрафа(граф, количество: 2)
        #expect(набор.map(\.ключ) == ["CoreVideo.format()"])
        #expect(набор.first?.выход == "OSType")
    }

    @Test func затенениеВВыраженииНеМеняетИдентичностьТипа() {
        let вызов = Привязка(имя:"M.f", выражение:"M.f",
            входы:["IOSurface.IOSurface?", "[ObjectiveC.Protocol]", "Other.ObjectiveC.Protocol"],
            выход:"ObjectiveC.Protocol?")
        #expect(вызов.ключ == "M.f(IOSurface.IOSurface?,[ObjectiveC.Protocol],Other.ObjectiveC.Protocol)")
        #expect(вызов.вызов == "M.f as @Sendable (IOSurface?, [ObjectiveC.`Protocol`], Other.ObjectiveC.Protocol) -> ObjectiveC.`Protocol`?")
        let другой = Привязка(имя:"M.g", выражение:"M.g", входы:["IOSurface.IOSurfaceRef"], выход:"P.Protocol")
        #expect(другой.вызов == "M.g as @Sendable (IOSurface.IOSurfaceRef) -> P.Protocol")
    }

    @Test func миниатюраИзДругогоМодуля() throws {
        let граф = Data(#"""
        {"module":{"name":"Pages"},"symbols":[
          {"kind":{"identifier":"swift.func"},"pathComponents":["draw(_:)"],"functionSignature":{
            "parameters":[{"declarationFragments":[{"spelling":"size: "},{"kind":"typeIdentifier","spelling":"NSSize","preciseIdentifier":"c:@T@NSSize"}]}],
            "returns":[{"kind":"typeIdentifier","spelling":"NSImage","preciseIdentifier":"c:objc(cs)NSImage"}]}},
          {"kind":{"identifier":"swift.func"},"pathComponents":["wrong()"],"functionSignature":{
            "returns":[{"kind":"typeIdentifier","spelling":"NSImage","preciseIdentifier":"c:objc(cs)NSView"}]}}
        ]}
        """#.utf8)
        let функции = try кандидатыГрафа(граф, количество: 2)
        #expect(функции.map(\.ключ) == ["Pages.draw(Foundation.NSSize)"])
        #expect(функции.first?.выход == "AppKit.NSImage")
        #expect(функции.first?.зависимости.contains("AppKit") == true)
    }

    @Test func неявныйOptionalУФункцииC() throws {
        let граф = Data(#"""
        {"module":{"name":"Values"},"symbols":[
          {"kind":{"identifier":"swift.func"},"pathComponents":["make(_:)"],"identifier":{"precise":"c:@F@make"},"functionSignature":{"parameters":[{"declarationFragments":[{"spelling":"Int!"}]}],"returns":[{"spelling":"String!"}]}},
          {"kind":{"identifier":"swift.var"},"pathComponents":["value"],"identifier":{"precise":"c:@value"},"declarationFragments":[{"spelling":"let value: Int!"}]},
          {"kind":{"identifier":"swift.func"},"pathComponents":["bad()"],"identifier":{"precise":"c:@F@other"},"functionSignature":{"returns":[{"spelling":"Int!"}]}}
        ]}
        """#.utf8)
        let вызовы = try кандидатыГрафа(граф, количество: 3)
        #expect(вызовы.map(\.ключ) == ["Values.make(Int)", "Values.value() get"])
        #expect(вызовы.map(\.выход) == ["String?", "Int?"])
    }

    @Test func наследуемыйИнициализаторПоЦепочке() throws {
        let текст = #"""
        {"module":{"name":"Values"},"symbols":[
          {"kind":{"identifier":"swift.class"},"identifier":{"precise":"a"},"pathComponents":["Base"]},
          {"kind":{"identifier":"swift.class"},"identifier":{"precise":"b"},"pathComponents":["Middle"]},
          {"kind":{"identifier":"swift.class"},"identifier":{"precise":"c"},"pathComponents":["Leaf"]},
          {"kind":{"identifier":"swift.init"},"identifier":{"precise":"i"},"pathComponents":["Base","init(value:)"],
           "declarationFragments":[{"spelling":"init?(value: Int)"}],
           "functionSignature":{"parameters":[{"declarationFragments":[{"spelling":"Int"}]}],"returns":[]}}
        ],"relationships":[
          {"kind":"inheritsFrom","source":"c","target":"b"},
          {"kind":"inheritsFrom","source":"b","target":"a"},
          {"kind":"memberOf","source":"i","target":"a"}]}
        """#
        let ключ = "Values.Leaf.init(value:Int)"
        let карточка = """
        ```json
        {"модуль":"Values","сигнатуры":["\(ключ)"]}
        ```
        """
        func выбрать(_ граф: String) throws -> СписокПривязок {
            try СписокПривязок(карточка: карточка, граф: Data(граф.utf8))
        }
        let выбор = try выбрать(текст)
        let запись = try #require(выбор.привязки.first)
        #expect(запись.ключ == ключ)
        #expect(запись.выход == "Leaf?")
        #expect(запись.выражение == "{ Leaf(value: $0) }")
        #expect(try сгенерировать([выбор]).contains("Leaf(value: $0)"))
        func привести(_ сигнатура: String) throws -> СписокПривязок {
            try СписокПривязок(карточка: карточка.replacingOccurrences(of: ключ, with: сигнатура), граф: Data(текст.utf8))
        }
        let шаг = try привести("Values.Leaf(Leaf)->Middle")
        #expect(шаг.привязки.first?.выражение == "{ $0 as Middle }")
        #expect(throws: Отказ.self) { try привести("Values.Middle(Middle)->Leaf") }
        #expect(throws: Отказ.self) { try привести("Values.Leaf(Leaf)->Base") }
        // Ближайшее объявление закрывает одноимённую группу даже при недоступности.
        let своё = #"{"kind":{"identifier":"swift.init"},"identifier":{"precise":"j"},"pathComponents":["Middle","init(value:)"],"availability":[{"domain":"*","isUnconditionallyUnavailable":true}]}"#
        let сПереопределением = текст.replacingOccurrences(of: #""symbols":["#, with: #""symbols":["# + своё + ",")
        #expect(throws: Отказ.self) { try выбрать(сПереопределением) }
        for признак in [
            #""availability":[{"domain":"*","isUnconditionallyDeprecated":true}],"#,
            #""availability":[{"domain":"*","isUnconditionallyUnavailable":true}],"#
        ] {
            let закрыто = текст.replacingOccurrences(of: #""functionSignature":"#, with: признак + #""functionSignature":"#)
            #expect(throws: Отказ.self) { try выбрать(закрыто) }
        }
        let ребро = #"{"kind":"inheritsFrom","source":"b","target":"a"}"#
        for другое in [
            ребро.replacingOccurrences(of: #""a""#, with: #""c""#),
            ребро + "," + ребро.replacingOccurrences(of: #""a""#, with: #""c""#),
            ребро.replacingOccurrences(of: "inheritsFrom", with: "conformsTo")
        ] {
            #expect(throws: Отказ.self) { try выбрать(текст.replacingOccurrences(of: ребро, with: другое)) }
        }
    }

    @Test func приведениеПоСвязиНаследования() throws {
        func операции(_ связи: String) throws -> [Привязка] {
            let граф = Data(#"""
            {"module":{"name":"Values"},"symbols":[
              {"kind":{"identifier":"swift.class"},"identifier":{"precise":"c:@T@MutableRef"},"pathComponents":["Mutable"]},
              {"kind":{"identifier":"swift.class"},"identifier":{"precise":"c:@T@ValueRef"},"pathComponents":["Value"]}
            ],"relationships":[\#(связи)]}
            """#.utf8)
            return try кандидатыГрафа(граф, количество: 2)
        }
        let связь = #"{"kind":"inheritsFrom","source":"c:@T@MutableRef","target":"c:@T@ValueRef"}"#
        let чужая = связь.replacingOccurrences(of: "ValueRef", with: "UnknownRef")
        #expect(try операции(чужая).isEmpty)
        #expect(try операции(связь + "," + чужая).isEmpty)
        let вызов = try #require(операции(связь).first)
        #expect(вызов.ключ == "Values.Mutable(Mutable)->Value")
        #expect(вызов.выражение == "{ $0 as Value }")
    }

    @Test func кадрImageIOИзВнешнегоТипа() throws {
        func кадры(_ идентичность: String) throws -> [Привязка] {
            let граф = Data(#"{"module":{"name":"ImageIO"},"symbols":[{"kind":{"identifier":"swift.func"},"pathComponents":["frame()"],"functionSignature":{"returns":[{"kind":"typeIdentifier","spelling":"CGImage","preciseIdentifier":"\#(идентичность)"},{"spelling":"?"}]}}]}"#.utf8)
            return try кандидатыГрафа(граф, количество: 1)
        }
        #expect(try кадры("c:@T@CGColorRef").isEmpty)
        let кадр = try #require(кадры("c:@T@CGImageRef").first)
        #expect(кадр.выход == "CoreGraphics.CGImage?")
        #expect(кадр.зависимости == ["CoreGraphics"])
    }

    @Test func внешниеСсылкиCoreFoundation() throws {
        func операции(_ идентичность: String) throws -> [Привязка] {
            let граф = Data(#"{"module":{"name":"Values"},"symbols":[{"kind":{"identifier":"swift.func"},"pathComponents":["read(_:)"],"functionSignature":{"parameters":[{"declarationFragments":[{"kind":"typeIdentifier","spelling":"CFDictionary","preciseIdentifier":"\#(идентичность)"}]}],"returns":[{"kind":"typeIdentifier","spelling":"CFString","preciseIdentifier":"c:@T@CFStringRef"}]}}]}"#.utf8)
            return try кандидатыГрафа(граф, количество: 1)
        }
        #expect(try операции("c:@T@CFArrayRef").isEmpty)
        let чтение = try #require(операции("c:@T@CFDictionaryRef").first)
        #expect(чтение.ключ == "Values.read(CoreFoundation.CFDictionary)")
        #expect(чтение.выход == "CoreFoundation.CFString")
        #expect(чтение.зависимости == ["CoreFoundation"])
    }

    @Test func импортПерекрытогоМодуля() throws {
        let функция = Data(#"{"module":{"name":"IOSurface"},"symbols":[{"kind":{"identifier":"swift.func"},"pathComponents":["readWidth()"],"functionSignature":{"returns":[{"spelling":"Int"}]}}]}"#.utf8)
        let чтение = try #require(кандидатыГрафа(функция, количество: 1).first)
        #expect(чтение.ключ == "IOSurface.readWidth()")
        #expect(чтение.выражение == "readWidth")
        #expect(чтение.зависимости == ["func IOSurface.readWidth"])
        for (модуль, вид) in [("AudioUnit", "var"), ("IOSurface", "let")] {
            let граф = Data(#"{"module":{"name":"\#(модуль)"},"symbols":[{"kind":{"identifier":"swift.var"},"pathComponents":["sampleValue"],"declarationFragments":[{"spelling":"\#(вид) sampleValue: Int"}]}]}"#.utf8)
            let операция = try #require(кандидатыГрафа(граф, количество: 1).first)
            #expect(операция.ключ == модуль + ".sampleValue() get")
            #expect(операция.выражение == "{ sampleValue }")
            #expect(операция.зависимости == [вид + " " + модуль + ".sampleValue"])
        }
    }

    @Test func глобальныеЗначенияТолькоПоКлючу() throws {
        let граф = Data(#"{"module":{"name":"Values"},"symbols":[{"kind":{"identifier":"swift.var"},"pathComponents":["one"],"declarationFragments":[{"spelling":"let one: Int"}]},{"kind":{"identifier":"swift.var"},"pathComponents":["two"],"declarationFragments":[{"spelling":"var two: Double { get }"}]},{"kind":{"identifier":"swift.var"},"pathComponents":["address"],"declarationFragments":[{"spelling":"var address: UnsafePointer<Int> { get }"}]}]}"#.utf8)
        let операции = try кандидатыГрафа(граф, количество: 3)
        #expect(операции.map(\.ключ) == ["Values.one() get","Values.two() get"])
        #expect(операции.first?.вызов == "{ Values.one } as @Sendable () -> Int")
        let рамка = String(repeating: "\u{60}", count: 3)
        func карточка(_ выбор: String) throws -> СписокПривязок {
            try СписокПривязок(карточка: рамка + "json\n" + выбор + "\n" + рамка, граф: граф)
        }
        #expect(try карточка(#"{"модуль":"Values","сигнатуры":["Values.two() get"]}"#).привязки.count == 1)
        #expect(throws: (any Error).self) { try карточка(#"{"модуль":"Values","функции":["one"]}"#) }
    }

    @Test func получательРасширенияПоСвязи() throws {
        let связь = #"{"kind":"memberOf","source":"member","target":"s:6Values6RecordV","targetFallback":"Values.Record"}"#
        func граф(_ связи: String, вид: String = "swift.property") -> Data {
            Data(#"{"module":{"name":"Extra"},"symbols":[{"kind":{"identifier":"\#(вид)"},"pathComponents":["Record","value"],"identifier":{"precise":"member"},"declarationFragments":[{"spelling":"var value: Int { get set }"}]}],"relationships":[\#(связи)]}"#.utf8)
        }
        let операции = try кандидатыГрафа(граф(связь), количество: 1)
        #expect(операции.map(\.ключ) == ["Extra.Record.value(Values.Record)", "Extra.Record.value(Values.Record,Int) set"])
        #expect(операции.first?.зависимости == ["Values"])
        let поле = try кандидатыГрафа(граф(связь, вид: "swift.type.property"), количество: 1)
        #expect(поле.last?.выражение == "{ Values.Record.value = $0 }")
        let класс = связь.replacingOccurrences(of: "s:6Values6RecordV", with: "c:objc(cs)Record")
        #expect(try кандидатыГрафа(граф(класс), количество: 1).count == 2)
        for неверная in ["", связь + "," + класс, связь.replacingOccurrences(of: "6RecordV", with: "6RecordP"),
                         связь.replacingOccurrences(of: "Values.Record", with: "Other.Record"),
                         связь.replacingOccurrences(of: "memberOf", with: "conformsTo"),
                         связь.replacingOccurrences(of: "Values.Record", with: "Values.Other")] {
            #expect(try кандидатыГрафа(граф(неверная), количество: 1).isEmpty)
        }
        let рамка = String(repeating: "\u{60}", count: 3)
        let выбор = #"{"модуль":"Extra","сигнатуры":["Extra.Record.value(Values.Record)"]}"#
        let список = try СписокПривязок(карточка: рамка + "json\n" + выбор + "\n" + рамка, граф: граф(связь))
        #expect(список.привязки.count == 1)
    }

    @Test func методИСвойствоСОднимИменем() throws {
        let поле = #"{"kind":{"identifier":"swift.type.property"},"pathComponents":["Int","value"],"declarationFragments":[{"spelling":"static var value: Bool { get }"}]}"#
        let метод = #"{"kind":{"identifier":"swift.type.method"},"pathComponents":["Int","value()"],"functionSignature":{"returns":[{"spelling":"Bool"}]}}"#
        for символы in [[поле, метод], [метод, поле]] {
            let данные = Data(#"{"module":{"name":"Swift"},"symbols":[\#(символы.joined(separator: ","))]}"#.utf8)
            let записи = try кандидатыГрафа(данные, количество: 2)
            #expect(записи.first { $0.ключ == "Swift.Int.value() get->Bool" }?.выражение == "{ Int.value }")
            #expect(записи.first { $0.ключ == "Swift.Int.value()->Bool" }?.выражение == "{ Int.value() }")
        }
    }

    @Test func чтениеИЗаписьСвойства() throws {
        let шаблон = #"{"module":{"name":"Swift"},"symbols":[{"kind":{"identifier":"swift.property"},"pathComponents":["Int","value"],"declarationFragments":[{"spelling":"var value: Int { get set }"}]}]}"#
        let граф = Data(шаблон.utf8)
        let ключ = "Swift.Int.value(Int,Int) set"
        let итог = try итогГрафа(граф)
        #expect(итог.виды == ["swift.property": 1])
        #expect(итог.кандидаты == ["Swift.Int.value(Int)", ключ])
        let запись = try #require(кандидатыГрафа(граф, количество: 1).first { $0.ключ == ключ })
        #expect(запись.вызов == "{ $0.value = $1 } as @Sendable (inout Int, Int) -> Void")
        let статическое = Data(шаблон.replacingOccurrences(of: "swift.property", with: "swift.type.property").utf8)
        #expect(try кандидатыГрафа(статическое, количество: 1).last?.вызов == "{ Int.value = $0 } as @Sendable (Int) -> Void")
        for толькоЧтение in [" { get }", "", " { get private(set) }"] {
            let данные = Data(шаблон.replacingOccurrences(of: " { get set }", with: толькоЧтение).utf8)
            #expect(try итогГрафа(данные).кандидаты == ["Swift.Int.value(Int)"])
        }
        let рамка = String(repeating: "\u{60}", count: 3)
        let выбор = #"{"модуль":"Swift","сигнатуры":["Swift.Int.value(Int,Int) set"]}"#
        let список = try СписокПривязок(карточка: рамка + "json\n" + выбор + "\n" + рамка, граф: граф)
        #expect(список.привязки.map(\.ключ) == [ключ])
    }

    @Test func синхронныйОтказ() throws {
        let граф = #"{"module":{"name":"Swift"},"symbols":[{"kind":{"identifier":"swift.method"},"pathComponents":["Int","test()"],"declarationFragments":[{"spelling":"throws"}],"functionSignature":{"returns":[{"spelling":"Bool"}]}}]}"#
        let записи = try кандидатыГрафа(Data(граф.utf8), количество: 1)
        #expect(записи.first?.ключ == "Swift.Int.test(Int) throws")
        #expect(записи.first?.вызов == "{ try $0.test() } as @Sendable (Int) throws -> Bool")
        let изменяющий = Data(граф.replacingOccurrences(of: "throws", with: "mutating").utf8)
        let операция = try кандидатыГрафа(изменяющий, количество: 1).first
        #expect(операция?.ключ == "Swift.Int.test(Int) mutating")
        #expect(операция?.вызов == "{ $0.test() } as @Sendable (inout Int) -> Bool")
        let рамка = String(repeating: "\u{60}", count: 3)
        let выбор = #"{"модуль":"Swift","сигнатуры":["Swift.Int.test(Int) mutating"]}"#
        let список = try СписокПривязок(карточка: рамка + "json\n" + выбор + "\n" + рамка, граф: изменяющий)
        let код = try сгенерировать([список])
        #expect(код.contains("добавитьИзменение(\"Swift.Int.test(Int) mutating\""))
        let ожидаемый = граф.replacingOccurrences(of: #"{"spelling":"throws"}"#, with: #"{"spelling":"async"},{"spelling":"throws"}"#)
        let ожидание = try кандидатыГрафа(Data(ожидаемый.utf8), количество: 1).first
        #expect(ожидание?.ключ == "Swift.Int.test(Int) async throws")
        #expect(ожидание?.вызов == "{ try await $0.test() } as @Sendable (Int) async throws -> Bool")
        for запрещённое in ["inout", "rethrows"] {
            let правка = граф.replacingOccurrences(of: "throws", with: запрещённое)
            #expect(try кандидатыГрафа(Data(правка.utf8), количество: 1).isEmpty)
        }
    }

    @Test func явноеОтсутствиеРезультата() throws {
        let граф = #"{"module":{"name":"Lib"},"symbols":[{"kind":{"identifier":"swift.func"},"pathComponents":["run()"],"functionSignature":{"returns":[{"spelling":"Void"}]}},{"kind":{"identifier":"c.func"},"pathComponents":["runC"],"functionSignature":{"returns":[{"spelling":"void"}]}},{"kind":{"identifier":"swift.func"},"pathComponents":["unknown()"],"functionSignature":{}}]}"#
        let записи = try кандидатыГрафа(Data(граф.utf8), количество: 3)
        #expect(записи.map(\.ключ).sorted() == ["Lib.run()", "Lib.runC()"])
        #expect(записи.allSatisfy { $0.выход == "Void" })
    }

    @Test func отказКомпоновкиИсключаетОдинКлюч() throws {
        typealias Б = ПроверкаSDK.Библиотеки
        let известные: Set<String> = ["M.f()", "M.g()"]
        try Б.проверитьИсключения(["M.f()": "_f"], известные, [:])
        #expect(throws: (any Error).self) { try Б.проверитьИсключения(["M": "все"], известные, [:]) }
        #expect(throws: (any Error).self) { try Б.проверитьИсключения(["M.f()": ""], известные, [:]) }
        #expect(throws: (any Error).self) { try Б.проверитьИсключения(["M.g()": "_g"], известные, ["M.g()":"g"]) }
    }

    @Test func общиеКодировкиСовпадаютСВыпускомFoundation() throws {
        var корень = URL(fileURLWithPath: #filePath)
        for _ in 0..<4 { корень.deleteLastPathComponent() }
        let проект = корень.appendingPathComponent("Приложения/FUMA")
        let общий = проект.appendingPathComponent("macOS/Sources/ИсполнениеОператора/КодировкиСтрок.swift")
        let код = try String(contentsOf: общий, encoding: .utf8)
        let записи = try ПроверкаSDK.регистрации(код, общий.lastPathComponent)
        let база = Dictionary(uniqueKeysWithValues: записи.map { ($0.ключ, $0.строка) })
        let каталог = проект.appendingPathComponent("Привязки/Библиотеки")
        let список = каталог.appendingPathComponent("цели/arm64-apple-macos27.3.txt")
        let пути = try String(contentsOf: список, encoding: .utf8).split(separator: "\n")
        var совпало = 0
        for путь in пути where путь.hasPrefix("Foundation/") {
            let файл = каталог.appendingPathComponent(String(путь))
            let текст = try String(contentsOf: файл, encoding: .utf8)
            let общие = try ПроверкаSDK.регистрации(текст, файл.lastPathComponent, Set(база.keys))
            let остаток = try ПроверкаSDK.Библиотеки.дополнение(общие, база: база)
            #expect(остаток.isEmpty)
            совпало += общие.count
        }
        #expect(совпало == 25)
    }

    private func графДоступности() -> String {
        func символ(_ путь: [String], _ вид: String, _ номер: String, _ версия: Int) -> String {
            let версии = ["macOS", "iOS", "tvOS", "watchOS", "visionOS"].map {
                #"{"domain":"\#($0)","introduced":{"major":\#(версия)}}"#
            }.joined(separator: ",")
            return #"{"kind":{"identifier":"\#(вид)"},"identifier":{"precise":"\#(номер)"},"pathComponents":\#(путь),"availability":[\#(версии)]}"#
        }
        // Идентификаторы берём из единого реестра. Форму графа и ожидаемые
        // версии задаём здесь независимо от преобразования в ключ FUMA.
        let методы = ДоступностьSwift.символы.values.filter { $0.путь.last == "isTriviallyIdentical(to:)" }.map { метод in
            let путь = метод.путь
            let тип = путь.dropLast().joined(separator: ".")
            let номер = метод.номер
            let основа = символ(путь, "swift.method", номер, тип == "Substring" ? 26 : 27)
            let вход = #"{"name":"to","declarationFragments":[{"spelling":"other: "},{"spelling":"\#(тип)"}]}"#
            return String(основа.dropLast()) + #","functionSignature":{"parameters":[\#(вход)],"returns":[{"spelling":"Bool"}]}}"#
        }
        let свойства = ["DecodingError", "EncodingError"].map { тип in
            let основа = символ([тип, "debugDescription"], "swift.property", "s:s13\(тип)O16debugDescriptionSSvp", 26)
                .replacingOccurrences(of: #""major":26"#, with: #""major":26,"minor":4"#)
            return String(основа.dropLast()) + #","declarationFragments":[{"spelling":"var debugDescription: "},{"kind":"typeIdentifier","spelling":"String","preciseIdentifier":"s:SS"},{"spelling":" { get }"}]}"#
        }
        let дробная = символ(["Duration", "nanoseconds(_:)"], "swift.type.method", "s:s8DurationV11nanosecondsyABSdFZ", 26)
        let сигнатура = #","functionSignature":{"parameters":[{"name":"nanoseconds","declarationFragments":[{"spelling":"nanoseconds: "},{"spelling":"Double","preciseIdentifier":"s:Sd"}]}],"returns":[{"spelling":"Duration","preciseIdentifier":"s:s8DurationV"}]}}"#
        let приоритет = символ(["UnsafeCurrentTask", "escalatePriority(to:)"], "swift.method", "s:Sct16escalatePriority2toyScP_tF", 26)
        let хеш = символ(["UnownedTaskExecutor", "hashValue"], "swift.property", "s:12_Concurrency19UnownedTaskExecutorV9hashValueSivp", 27)
        let поля = [("name", "s:Sct4nameSSSgvp", "String", "s:SS", "?"),
                    ("hasActiveCancellationShield", "s:Sct27hasActiveCancellationShieldSbvp", "Bool", "s:Sb", "")].map { поле, номер, тип, код, суффикс in
            let основа = символ(["UnsafeCurrentTask", поле], "swift.property", номер, 27)
            return String(основа.dropLast()) + #","declarationFragments":[{"spelling":"var \#(поле): "},{"kind":"typeIdentifier","spelling":"\#(тип)","preciseIdentifier":"\#(код)"},{"spelling":"\#(суффикс) { get }"}]}"#
        }
        let строки = методы + свойства + поля + [
            символ(["UnownedTaskExecutor"], "swift.struct", "s:12_Concurrency19UnownedTaskExecutorV", 18),
            String(хеш.dropLast()) + #","declarationFragments":[{"spelling":"var hashValue: "},{"kind":"typeIdentifier","spelling":"Int","preciseIdentifier":"s:Si"},{"spelling":" { get }"}]}"#,
            String(приоритет.dropLast()) + #","functionSignature":{"parameters":[{"name":"to","declarationFragments":[{"spelling":"newPriority: "},{"kind":"typeIdentifier","spelling":"TaskPriority","preciseIdentifier":"s:ScP"}]}],"returns":[{"spelling":"()"}]}}"#,
            символ(["Duration", "nanoseconds(_:)"], "swift.type.method", "целая-перегрузка", 16),
            String(дробная.dropLast()) + сигнатура,
            широкийТип("Int128"), широкийТип("UInt128"),
            символ(["Unicode", "UTF8", "ValidationError"], "swift.struct", "s:s7UnicodeO4UTF8O15ValidationErrorV", 26),
            символ(["ByteOrder"], "swift.enum", "s:s9ByteOrderO", 27),
            символ(["Mirror", "DisplayStyle", "foreignReference"], "swift.enum.case",
                   "s:s6MirrorV12DisplayStyleO16foreignReferenceyA2DmF", 26)]
        return #"{"module":{"name":"Swift"},"symbols":[\#(строки.joined(separator: ","))]}"#
    }

    @Test func версииИсполнителяЗадач() throws {
        let граф = графДоступности()
        let профиль = try ДоступностьSwift(данные: профильSwift(Data(граф.utf8)))
        #expect(try профиль.условие("Swift.UnsafeCurrentTask.unownedTaskExecutor(UnsafeCurrentTask)", "UnownedTaskExecutor?")?.contains("iOS 18.0") == true)
        #expect(try профиль.условие("Swift.UnownedTaskExecutor.hashValue(UnownedTaskExecutor)", "Int")?.contains("iOS 27.0") == true)
        #expect(try профиль.условие("Swift.UnsafeCurrentTask.escalatePriority(UnsafeCurrentTask,TaskPriority)", "Void")?.contains("iOS 26.0") == true)
        #expect(try профиль.условие("Swift.UnownedJob.runSynchronously(UnownedJob,UnownedSerialExecutor)", "Void") == nil)
        for номер in ["s:ScP", "s:Si", "s:Sb", "s:Sct4nameSSSgvp", "s:Sct16escalatePriority2toyScP_tF"] {
            let иной = граф.replacingOccurrences(of: номер, with: "иной")
            #expect(throws: Отказ.self) { try профильSwift(Data(иной.utf8)) }
        }
    }

    @Test func версииТиповИВариантаПеречисленияИзГрафа() throws {
        let граф = графДоступности()
        let профиль = try ДоступностьSwift(данные: профильSwift(Data(граф.utf8)))
        #expect(try профиль.условие("Swift.ByteOrder.native()", "ByteOrder") ==
            "macOS 27.3, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0")
        #expect(try профиль.условие("Swift.Mirror.DisplayStyle.foreignReference()", "Mirror.DisplayStyle") ==
            "macOS 27.3, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0")
        #expect(try профиль.условие("Swift.Mirror.DisplayStyle.class()", "Mirror.DisplayStyle") == nil)
        #expect(try профиль.условие("Swift.x(Int128,ByteOrder)", "Int") ==
            "macOS 27.3, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0")
        let иной = граф.replacingOccurrences(of: #""major":26"#, with: #""major":25,"minor":2"#)
        let второй = try ДоступностьSwift(данные: профильSwift(Data(иной.utf8)))
        #expect(try второй.условие("Swift.Mirror.DisplayStyle.foreignReference()", "Mirror.DisplayStyle")?.contains("watchOS 25.2") == true)
        for (до, после) in [("s:s9ByteOrderO", "иной"), ("visionOS", "iOS"),
                            ("swift.enum.case", "swift.enum"), (#""major":27"#, #""major":28"#)] {
            let подмена = граф.replacingOccurrences(of: до, with: после)
            #expect(throws: Отказ.self) { try профильSwift(Data(подмена.utf8)) }
        }
        let файл = String(decoding: try профильSwift(Data(граф.utf8)), as: UTF8.self)
        for версия in ["27.0, *) {}", "0", "27.0-simulator", "28.0"] {
            let подмена = файл.replacingOccurrences(of: "27.0", with: версия)
            #expect(throws: Отказ.self) { try ДоступностьSwift(данные: Data(подмена.utf8)) }
        }
    }

    @Test func дробнаяВерсияСвойстваИВложенныйТип() throws {
        let граф = графДоступности()
        let профиль = try ДоступностьSwift(данные: профильSwift(Data(граф.utf8)))
        let версия = "macOS 27.3, iOS 26.4, tvOS 26.4, watchOS 26.4, visionOS 26.4"
        for тип in ["DecodingError", "EncodingError"] {
            let ключ = "Swift.\(тип).debugDescription(\(тип))"
            #expect(try профиль.условие(ключ, "String") == версия)
            #expect(try профиль.условие("Swift.\(тип).Context.debugDescription(\(тип).Context)", "String") == nil)
            let выражение = "{ $0.debugDescription } as @Sendable (\(тип)) -> String"
            let строка = "        добавить(\"\(ключ)\", \"String\", \"\(выражение)\", \(выражение))"
            let запись = try #require(ПроверкаSDK.регистрации(строка, "свойство").first)
            #expect(try ПроверкаSDK.Библиотеки.доступная(запись, профиль).строка.contains(версия))
            let иной = строка.replacingOccurrences(of: "$0.debugDescription", with: "$0.description")
            let подмена = try #require(ПроверкаSDK.регистрации(иной, "свойство").first)
            #expect(throws: Отказ.self) { try ПроверкаSDK.Библиотеки.доступная(подмена, профиль) }
        }
        let тип = "Unicode.UTF8.ValidationError"
        let минимум = "macOS 27.3, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0"
        #expect(try профиль.условие("Swift.\(тип).Kind.x()", "Int") == минимум)
        #expect(try профиль.условие("Swift.x([\(тип)?])", "Int") == минимум)
        #expect(try профиль.условие("Swift.x()", "Swift.\(тип).Kind?") == минимум)
        #expect(try профиль.условие("Swift.x(\(тип)Box,Other.ValidationError)", "My\(тип)") == nil)
        #expect(try профиль.условие("Swift.x(Unicode,UTF8,ValidationError)", "Int") == nil)
        #expect(try профиль.условие("Swift.x(Other.\(тип))", "Int") == nil)
        #expect(try профиль.условие("Swift.x(Swift.Int128)", "Int")?.contains("iOS 18.0") == true)
        #expect(try профиль.условие("Swift.x(Other.Int128)", "Int") == nil)
        for (до, после) in [("O16debugDescriptionSSvp", "O16debugDescriptionSivp"),
                            ("var debugDescription:", "var description:"), ("s:SS\"", "s:Si\""),
                            ("swift.property", "swift.type.property"), ("\"minor\":4", "\"minor\":-1")] {
            let подмена = граф.replacingOccurrences(of: до, with: после)
            #expect(подмена != граф)
            #expect(throws: Отказ.self) { try профильSwift(Data(подмена.utf8)) }
        }
    }

    @Test func сверкаНаходитНовоеСвойствоБезРучногоСписка() throws {
        let граф = графДоступности()
        let профиль = try ДоступностьSwift(данные: профильSwift(Data(граф.utf8)))
        let ключ = "Swift.Новый.поле(Новый)"
        let строки = try ПроверкаSDK.регистрации("        добавить(\"\(ключ)\", \"String\", \"f\", f)", "тест")
        func сверить(_ символы: String) throws -> СверкаСвойствSwift {
            let данные = Data(#"{"module":{"name":"Swift"},"symbols":[\#(символы)]}"#.utf8)
            return try сверитьСвойстваSwift(данные, профиль, строки)
        }
        let поле = #"{"kind":{"identifier":"swift.property"},"pathComponents":["Новый","поле"],"availability":[{"domain":"iOS","introduced":{"major":17}}]}"#
        #expect(try сверить(поле).совпало == 1)
        let минимум = поле.replacingOccurrences(of: #""major":17"#, with: #""major":27"#)
        #expect(try сверить(минимум).совпало == 1)
        let позднее = минимум.replacingOccurrences(of: #""major":27"#, with: #""major":27,"minor":1"#)
        #expect(throws: Отказ.self) { try сверить(позднее) }
        let устарело = поле.replacingOccurrences(of: #""introduced""#, with: #""deprecated""#)
        #expect(throws: Отказ.self) { try сверить(устарело) }
        let скрыто = поле.replacingOccurrences(of: #""major":17"#, with: #""major":18"#)
            .replacingOccurrences(of: "iOS", with: "tvOS")
        #expect(throws: Отказ.self) { try сверить(скрыто) }
        let владелец = позднее.replacingOccurrences(of: "swift.property", with: "swift.struct")
            .replacingOccurrences(of: #","поле""#, with: "")
        #expect(throws: Отказ.self) { try сверить(поле + "," + владелец) }
        #expect(throws: Отказ.self) { try сверить(поле + "," + поле) }
        func сНомером(_ текст: String, _ номер: String) -> String {
            String(текст.dropLast()) + #","identifier":{"precise":"\#(номер)"}}"#
        }
        let своё = сНомером(поле, "s:owner")
        let общее = сНомером(поле, "s:default::SYNTHESIZED::s:owner")
        #expect(try сверить(своё + "," + общее).совпало == 1)
        #expect(throws: Отказ.self) { try сверить(общее + "," + общее) }
        #expect(throws: Отказ.self) { try сверить(своё + "," + сНомером(позднее, "s:default::SYNTHESIZED::s:owner")) }
        #expect(try сверить(позднее.replacingOccurrences(of: "Новый", with: "Другой")).совпало == 0)
    }

    @Test func совпадениеПослеПодстановкиСохраняетОбаОбъявления() throws {
        let тип = #"{"kind":{"identifier":"swift.struct"},"pathComponents":["Box"],"declarationFragments":[{"spelling":"struct Box<T>"}],"swiftGenerics":{"parameters":[{"name":"T","depth":0,"index":0}]}}"#
        let метод = #"{"kind":{"identifier":"swift.init"},"identifier":{"precise":"generic"},"pathComponents":["Box","init(_:)"],"declarationFragments":[{"spelling":"init(_ value: T)"}],"functionSignature":{"parameters":[{"declarationFragments":[{"spelling":"value: T"}]}]}}"#
        let точный = метод.replacingOccurrences(of: ": T", with: ": Int").replacingOccurrences(of: "generic", with: "exact")
        let ключ = "Swift.Box<Int>.init(Int)"
        let вызов = "{ Box<Int>($0) } as @Sendable (Int) -> Box<Int>"
        let строка = "        добавить(\"\(ключ)\", \"Box<Int>\", \"\(вызов)\", \(вызов))"
        let профиль = try ДоступностьSwift(данные: профильSwift(Data(графДоступности().utf8)))
        let записи = try ПроверкаSDK.регистрации(строка, "тест")
        func проверить(_ второй: String) throws -> СверкаМетодовSwift {
            let данные = Data(#"{"module":{"name":"Swift"},"symbols":[\#(тип),\#(метод),\#(второй)]}"#.utf8)
            return try сверитьМетодыSwift(данные, профиль, записи, nil,
                специализации: [Специализация(тип: "Box", аргументы: ["Int"])])
        }
        #expect(try проверить(точный).ключи == [ключ: ["exact", "generic"]])
        let чужой = String(точный.dropLast()) + #","swiftGenerics":{"constraints":[{"kind":"sameType","lhs":"T","rhs":"Double"}]}}"#
        #expect(try проверить(чужой).ключи == [ключ: ["generic"]])
        let свой = чужой.replacingOccurrences(of: "Double", with: "Int")
        #expect(try проверить(свой).ключи == [ключ: ["exact", "generic"]])
        // Тот же отбор должен работать до дорогой компиляции SIL.
        // При совпадении ключей отбрасываем только неподходящее объявление.
        var сняты = [ОтсевСпециализации]()
        func доКомпиляции(_ второй: String, модуль: String = "Swift") throws -> [String] {
            сняты = []
            let данные = Data(#"{"module":{"name":"\#(модуль)"},"symbols":[\#(тип),\#(метод),\#(второй)]}"#.utf8)
            return try кандидатыГрафа(данные, количество: 3,
                специализации: [Специализация(тип: "Box", аргументы: ["Int"])],
                исключить: { сняты.append($0) }).map(\.ключ)
        }
        #expect(try доКомпиляции(чужой) == [ключ])
        let причина = try #require(сняты.first)
        #expect(сняты.count == 1 && причина.ключ == ключ && причина.объявление == "exact")
        #expect(причина.слева == "Int" && причина.справа == "Double")
        #expect(try доКомпиляции(свой) == [ключ, ключ])
        #expect(сняты.isEmpty)
        #expect(try доКомпиляции(чужой, модуль: "Other").count == 2)
        #expect(try доКомпиляции(чужой.replacingOccurrences(of: "Double", with: "Alias")).count == 2)
        #expect(try доКомпиляции(чужой.replacingOccurrences(of: "sameType", with: "conformance")).count == 2)
        #expect(throws: Отказ.self) { try проверить(метод) }
        let новый = String(точный.dropLast()) + #","availability":[{"domain":"tvOS","introduced":{"major":26}}]}"#
        #expect(throws: Отказ.self) { try проверить(новый) }
    }

    @Test func естественныйПорядокТребуетComparable() throws {
        let граф = Data(#"""
        {"module":{"name":"Swift"},"symbols":[
          {"kind":{"identifier":"swift.struct"},"pathComponents":["Array"],"swiftGenerics":{"parameters":[{"name":"Element","depth":0,"index":0}]}},
          {"kind":{"identifier":"swift.method"},"identifier":{"precise":"s:STsSL7ElementRpzrlE3minABSgyF::SYNTHESIZED::s:Sa"},"pathComponents":["Array","min()"],"functionSignature":{"returns":[{"spelling":"Self.Element?"}]},"swiftExtension":{"extendedModule":"Swift","typeKind":"swift.protocol","constraints":[{"kind":"conformance","lhs":"Self.Element","rhs":"Comparable","rhsPrecise":"s:SL"}]}},
          {"kind":{"identifier":"swift.func"},"identifier":{"precise":"s:s3minyxx_xtSLRzlF"},"pathComponents":["min(_:_:)"],"functionSignature":{"parameters":[{"declarationFragments":[{"spelling":"_ x: T"}]},{"declarationFragments":[{"spelling":"_ y: T"}]}],"returns":[{"spelling":"T"}]},"swiftGenerics":{"parameters":[{"name":"T","depth":0,"index":0}],"constraints":[{"kind":"conformance","lhs":"T","rhs":"Comparable","rhsPrecise":"s:SL"}]}}
        ]}
        """#.utf8)
        func проверить(_ тип: String) throws -> (ключи: [String], отсев: [ОтсевСпециализации]) {
            var отсев: [ОтсевСпециализации] = []
            let ключи = try кандидатыГрафа(граф, количество: 3, специализации: [
                Специализация(тип: "Array", аргументы: [тип]),
                Специализация(функция: "min(_:_:)", аргументы: [тип])
            ], исключить: { отсев.append($0) }).map(\.ключ)
            return (ключи, отсев)
        }
        let логический = try проверить("Bool")
        #expect(логический.ключи.isEmpty)
        #expect(логический.отсев.count == 2 && логический.отсев.allSatisfy { $0.протокол == "s:SL" })
        let целый = try проверить("Int")
        #expect(целый.ключи.sorted() == ["Swift.Array<Int>.min(Array<Int>)", "Swift.min<Int>(Int,Int)"])
        #expect(целый.отсев.isEmpty)
    }

    @Test func соединениеТребуетСтроковыхЭлементов() throws {
        let тип = #"{"kind":{"identifier":"swift.struct"},"pathComponents":["Array"],"swiftGenerics":{"parameters":[{"name":"Element","depth":0,"index":0}]}}"#
        let равенство = #"{"kind":"sameType","lhs":"Self.Element","rhs":"String","rhsPrecise":"s:SS"}"#
        let протокол = #"{"kind":"conformance","lhs":"Self.Element","rhs":"StringProtocol","rhsPrecise":"s:Sy"}"#
        func метод(_ id: String, _ условие: String) -> String {
            #"{"kind":{"identifier":"swift.method"},"identifier":{"precise":"\#(id)::SYNTHESIZED::s:Sa"},"pathComponents":["Array","joined(separator:)"],"functionSignature":{"parameters":[{"declarationFragments":[{"spelling":"separator: String"}]}],"returns":[{"spelling":"String"}]},"swiftExtension":{"extendedModule":"Swift","typeKind":"swift.protocol","constraints":[\#(условие)]},"swiftGenerics":{"constraints":[\#(условие)]}}"#
        }
        let методы = [метод("s:SKsSS7ElementRtzrlE6joined9separatorS2S_tF", равенство),
                      метод("s:STsSy7ElementRpzrlE6joined9separatorS2S_tF", протокол)]
        func проверить(_ элемент: String, _ методы: [String]) throws -> (ключи: [String], отсев: [ОтсевСпециализации]) {
            let список = ([тип] + методы).joined(separator: ",")
            var отсев: [ОтсевСпециализации] = []
            let ключи = try кандидатыГрафа(Data(#"{"module":{"name":"Swift"},"symbols":[\#(список)]}"#.utf8),
                количество: методы.count + 1, специализации: [Специализация(тип: "Array", аргументы: [элемент])],
                исключить: { отсев.append($0) }).map(\.ключ)
            return (ключи, отсев)
        }
        let отказ = try проверить("Bool", методы)
        #expect(отказ.ключи.isEmpty)
        #expect(отказ.отсев.count == 2)
        let строки = try проверить("String", методы)
        #expect(строки.ключи.contains("Swift.Array<String>.joined(Array<String>,String)"))
        #expect(строки.отсев.isEmpty)
        let чужой = try проверить("Bool", [метод("s:Other", протокол)])
        #expect(чужой.ключи.count == 1 && чужой.отсев.isEmpty)
    }

    @Test func протоколСкаляраУОператоровИЧленовSIMD() throws {
        let тип = #"{"kind":{"identifier":"swift.struct"},"pathComponents":["SIMD2"],"declarationFragments":[{"spelling":"struct SIMD2<Scalar>"}],"swiftGenerics":{"parameters":[{"name":"Scalar","depth":0,"index":0}]}}"#
        let вещественный = #"{"kind":"conformance","lhs":"Self.Scalar","rhs":"FloatingPoint","rhsPrecise":"s:SF"}"#
        let целый = #"{"kind":"conformance","lhs":"Self.Scalar","rhs":"FixedWidthInteger","rhsPrecise":"s:s17FixedWidthIntegerP"}"#
        func операция(_ знак: String, _ условие: String) -> String {
            #"{"kind":{"identifier":"swift.func.op"},"identifier":{"precise":"op"},"pathComponents":["SIMD2","\#(знак)(_:_:)"],"swiftGenerics":{"constraints":[\#(условие)]},"functionSignature":{"parameters":[{"declarationFragments":[{"spelling":"a: Self"}]},{"declarationFragments":[{"spelling":"b: Self"}]}],"returns":[{"spelling":"Self"}]}}"#
        }
        // У random(in:) граф перечисляет только целочисленное объявление.
        // Компилятор также принимает вызов с вещественным скаляром.
        let случайный = #"{"kind":{"identifier":"swift.type.method"},"pathComponents":["SIMD2","random(in:)"],"swiftGenerics":{"constraints":[\#(целый)]},"functionSignature":{"parameters":[{"declarationFragments":[{"spelling":"range: Range<Self.Scalar>"}]}],"returns":[{"spelling":"Self"}]}}"#
        var сняты = [ОтсевСпециализации]()
        func ключи(_ аргумент: String, _ символы: [String], модуль: String = "Swift") throws -> [String] {
            сняты = []
            let список = ([тип] + символы).joined(separator: ",")
            let данные = Data(#"{"module":{"name":"\#(модуль)"},"symbols":[\#(список)]}"#.utf8)
            return try кандидатыГрафа(данные, количество: символы.count + 1,
                специализации: [Специализация(тип: "SIMD2", аргументы: [аргумент])],
                исключить: { сняты.append($0) }).map(\.ключ)
        }
        let оба = [операция("+", вещественный), операция("&+", целый), случайный]
        #expect(try ключи("Int8", оба) == [
            "Swift.SIMD2<Int8>.&+(SIMD2<Int8>,SIMD2<Int8>)", "Swift.SIMD2<Int8>.random(in:Range<Int8>)"])
        #expect(сняты.count == 1 && сняты.first?.протокол == "s:SF")
        #expect(сняты.first?.слева == "Int8" && сняты.first?.справа == "FloatingPoint")
        #expect(try ключи("Float", оба) == [
            "Swift.SIMD2<Float>.+(SIMD2<Float>,SIMD2<Float>)", "Swift.SIMD2<Float>.random(in:Range<Float>)"])
        #expect(сняты.count == 1 && сняты.first?.протокол == "s:s17FixedWidthIntegerP")
        #expect(try ключи("UInt8", [операция("+", вещественный), операция("+", целый)]).count == 1)
        #expect(try ключи("Int8", оба, модуль: "Other").count == 3)
        for вариант in [
            вещественный.replacingOccurrences(of: "s:SF", with: "foreign"),
            вещественный.replacingOccurrences(of: "FloatingPoint", with: "Other"),
            вещественный.replacingOccurrences(of: "Self.Scalar", with: "Scalar"),
            вещественный.replacingOccurrences(of: #","rhsPrecise":"s:SF""#, with: "")
        ] {
            #expect(try ключи("Int8", [операция("+", вариант)]).count == 1)
            #expect(сняты.isEmpty)
        }

        let свойство = #"{"kind":{"identifier":"swift.property"},"identifier":{"precise":"s:s4SIMDPss17FixedWidthInteger6ScalarRpzrlE19leadingZeroBitCountxvp::SYNTHESIZED::s:s5SIMD2V"},"pathComponents":["SIMD2","leadingZeroBitCount"],"declarationFragments":[{"spelling":"var leadingZeroBitCount: Self { get }"}],"swiftExtension":{"extendedModule":"Swift","typeKind":"swift.protocol","constraints":[\#(целый)]}}"#
        let корень = #"{"kind":{"identifier":"swift.method"},"identifier":{"precise":"s:s4SIMDPsSF6ScalarRpzrlE10squareRootxyF::SYNTHESIZED::s:s5SIMD2V"},"pathComponents":["SIMD2","squareRoot()"],"functionSignature":{"parameters":[],"returns":[{"spelling":"Self"}]},"swiftExtension":{"extendedModule":"Swift","typeKind":"swift.protocol","constraints":[\#(вещественный)]},"swiftGenerics":{"constraints":[\#(вещественный)]}}"#
        let целыйКлюч = "Swift.SIMD2<Int8>.leadingZeroBitCount(SIMD2<Int8>)"
        let вещественныйКлюч = "Swift.SIMD2<Float>.squareRoot(SIMD2<Float>)"
        #expect(try ключи("Int8", [корень, свойство]) == [целыйКлюч])
        #expect(сняты.map(\.протокол) == ["s:SF"])
        #expect(try ключи("Float", [корень, свойство]) == [вещественныйКлюч])
        #expect(сняты.map(\.протокол) == ["s:s17FixedWidthIntegerP"])

        let другойПротокол = корень.replacingOccurrences(of: "s:s4SIMDP", with: "s:4Test5OtherP")
        let чужойПриёмник = корень.replacingOccurrences(of: "::s:s5SIMD2V", with: "::s:s5SIMD4V")
        let чужоеРасширение = корень.replacingOccurrences(of: #""extendedModule":"Swift""#, with: #""extendedModule":"Other""#)
        let ложноеУсловие = корень.replacingOccurrences(of: "s:SF", with: "foreign")
        for вариант in [другойПротокол, чужойПриёмник, чужоеРасширение, ложноеУсловие] {
            #expect(try ключи("Int8", [вариант, свойство]).count == 2)
            #expect(сняты.isEmpty)
        }
        let статический = корень
            .replacingOccurrences(of: "swift.method", with: "swift.type.method")
        #expect(try ключи("Int8", [статический, свойство]).count == 2)
        #expect(сняты.isEmpty)
    }

    @Test func сверкаПерегрузокПоСигнатуреИПереводу() throws {
        let профиль = try ДоступностьSwift(данные: профильSwift(Data(графДоступности().utf8)))
        let ключ = "Swift.Duration.init(ticks:Int)"
        let вызов = "{ Duration(ticks: $0) } as @Sendable (Int) -> Duration"
        let строка = "        добавить(\"\(ключ)\", \"Duration\", \"\(вызов)\", \(вызов))"
        let тип = #"{"kind":{"identifier":"swift.struct"},"pathComponents":["Duration"],"identifier":{"precise":"duration"}}"#
        let свой = #"{"kind":{"identifier":"swift.init"},"pathComponents":["Duration","init(ticks:)"],"identifier":{"precise":"own"},"declarationFragments":[{"spelling":"init(ticks: Int)"}],"functionSignature":{"parameters":[{"declarationFragments":[{"spelling":"ticks: Int"}]}]}}"#
        let поздно = #","availability":[{"domain":"iOS","introduced":{"major":27,"minor":1}}]}"#
        let новый = String(свой.dropLast()) + поздно
        let другойТип = новый.replacingOccurrences(of: "own", with: "double").replacingOccurrences(of: "Int", with: "Double")
        let другаяМетка = новый.replacingOccurrences(of: "own", with: "label").replacingOccurrences(of: "ticks", with: "seconds")
        func сверить(_ объявления: [String], _ текст: String, _ перевод: String? = nil) throws -> СверкаМетодовSwift {
            let граф = Data(#"{"module":{"name":"Swift"},"symbols":[\#(объявления.joined(separator: ","))]}"#.utf8)
            return try сверитьМетодыSwift(граф, профиль, ПроверкаSDK.регистрации(текст, "тест"), перевод)
        }
        let символы = [тип, свой, другойТип, другаяМетка]
        let план = try сверить(символы, строка)
        #expect(план.ключи == [ключ: ["own"]])
        #expect(план.безРегистрации == 2)
        let основа = Data(#"{"module":{"name":"Swift"},"symbols":[]}"#.utf8)
        let дополнение = Data(#"{"module":{"name":"Swift"},"symbols":[\#(тип),\#(свой)]}"#.utf8)
        let записи = try ПроверкаSDK.регистрации(строка, "тест")
        let вместе = try сверитьМетодыSwift(основа, профиль, записи, nil, дополнения: ["Other@Swift.symbols.json": дополнение])
        #expect(вместе.ключи == план.ключи)
        #expect(throws: Отказ.self) { try сверитьМетодыSwift(дополнение, профиль, записи, nil, дополнения: ["Other@Swift.symbols.json": дополнение]) }
        #expect(план.безУсловия == nil)
        let сАктором = строка.replacingOccurrences(of: "@Sendable", with: "@MainActor @Sendable")
        #expect(throws: Отказ.self) { try сверить(символы, сАктором) }
        let изоляция = String(сАктором.dropLast()) + ", главныйАктор: true)"
        #expect(try сверить(символы, изоляция).ключи == план.ключи)
        #expect(throws: Отказ.self) { try сверить([тип, новый], строка) }
        #expect(throws: Отказ.self) { try сверить([тип, свой, свой], строка) }
        #expect(throws: Отказ.self) { try сверить([тип, свой, свой.replacingOccurrences(of: "own", with: "ambiguous")], строка) }
        #expect(throws: Отказ.self) { try сверить(символы, строка.replacingOccurrences(of: "ticks: $0", with: "seconds: $0")) }
        #expect(throws: Отказ.self) { try сверить([String(тип.dropLast()) + поздно, свой], строка) }
        let команда = "    try выполнить(&память, \"\(ключ)\", \(вызов))"
        let исходник = """
        @MainActor func часть0(_ память: inout ПамятьAPI) throws {
        \(команда)
        }
        do {
            var память = ПамятьAPI()
            try часть0(&память)
            guard getchar() == EOF else { throw Отказ.поток }
        } catch {
            exit(2)
        }
        """
        #expect(try сверить(символы, строка, исходник).безУсловия == [ключ])
        let блок = "    if #available(macOS 27.3, *) {\n    \(команда)\n    } else {\n        try обработать(\"\(ключ)\") { _ in throw ПамятьAPI.Отказ.имя }\n    }"
        let защищённый = исходник.replacingOccurrences(of: команда, with: блок)
        #expect(try сверить(символы, строка, защищённый).безУсловия == [])
        // Встроенная регистрация может появиться раньше общей библиотеки.
        func широкий(_ текст: String) -> String { текст.replacingOccurrences(of: "Duration", with: "Int128") }
        let границы = "macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0"
        let ранний = широкий(защищённый).replacingOccurrences(of: "macOS 27.3", with: границы)
        let общая = ранний.replacingOccurrences(of: "macOS 15.0", with: "macOS 27.3")
        let набор = [широкий(тип), широкий(свой)]
        #expect(try сверить(набор, широкий(строка), общая).сУсловием == [широкий(ключ)])
        #expect(try сверить(набор, широкий(строка), ранний).сУсловием == [широкий(ключ)])
        for подмена in [широкий(исходник), ранний.replacingOccurrences(of: "15.0", with: "14.0"),
                        ранний.replacingOccurrences(of: "iOS 18.0", with: "iOS 17.0")] {
            #expect(throws: Отказ.self) { try сверить(набор, широкий(строка), подмена) }
        }
        let позднийМетод = широкий(новый).replacingOccurrences(of: "iOS", with: "macOS")
        #expect(throws: Отказ.self) { try сверить([набор[0], позднийМетод], широкий(строка), ранний) }
        #expect(try сверить([набор[0], позднийМетод], широкий(строка), общая).безУсловия == [])
        for (до, после) in [(команда, ""), (команда, команда + "\n" + команда), ("ticks: $0", "seconds: $0"),
                            ("macOS 27.3", "macOS 27.3, iOS 26.0"), ("throw ПамятьAPI.Отказ.имя", "return"),
                            ("try часть0(&память)", "")] {
            #expect(throws: Отказ.self) { try сверить(символы, строка, защищённый.replacingOccurrences(of: до, with: после)) }
        }
    }

    @Test func версияСтатическойПерегрузкиПоИдентификатору() throws {
        let граф = графДоступности()
        let профиль = try ДоступностьSwift(данные: профильSwift(Data(граф.utf8)))
        #expect(try профиль.условие("Swift.Duration.nanoseconds(Double)", "Duration") ==
            "macOS 27.3, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0")
        #expect(try профиль.условие("Swift.Duration.nanoseconds(Int)", "Duration") == nil)
        #expect(try профиль.условие("Swift.Duration.microseconds(Double)", "Duration") == nil)
        let номер = "s:s8DurationV11nanosecondsyABSdFZ"
        let данные = try JSONSerialization.jsonObject(with: Data(граф.utf8))
        let объект = try #require(данные as? [String: Any])
        var список = try #require(объект["symbols"] as? [[String: Any]])
        var дубль = try #require(список.first { ($0["identifier"] as? [String: String])?["precise"] == номер })
        дубль["identifier"] = ["precise": "другая-операция-с-тем-же-ключом"]
        список.append(дубль)
        let повтор = try JSONSerialization.data(withJSONObject: ["module": ["name": "Swift"], "symbols": список] as [String: Any])
        #expect(throws: Отказ.self) { try профильSwift(повтор) }
        for (до, после) in [(номер, "нет"), ("целая-перегрузка", номер),
                            ("nanoseconds(_:)", "nanoseconds(value:)"),
                            (#""spelling":"Double""#, #""spelling":"Int""#),
                            ("s:Sd\"", "s:Si\""), ("s:s8DurationV\"", "s:Si\"")] {
            let подмена = граф.replacingOccurrences(of: до, with: после)
            #expect(подмена != граф)
            #expect(throws: Отказ.self) { try профильSwift(Data(подмена.utf8)) }
        }
    }

    @Test func одноимённыеМетодыРазличаютсяПоОбъявлению() throws {
        let граф = графДоступности()
        let профиль = try ДоступностьSwift(данные: профильSwift(Data(граф.utf8)))
        let ключ = "Swift.String.isTriviallyIdentical(String,String)"
        let выражение = "{ $0.isTriviallyIdentical(to: $1) } as @Sendable (String, String) -> Bool"
        let строка = "        добавить(\"\(ключ)\", \"Bool\", \"\(выражение)\", \(выражение))"
        let граница = "macOS 27.3, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0"
        func применить(_ текст: String) throws -> String {
            let записи = try ПроверкаSDK.регистрации(текст, "проверка")
            let запись = try #require(записи.first)
            return try ПроверкаSDK.Библиотеки.доступная(запись, профиль).строка
        }
        #expect(try применить(строка) == String(строка.dropLast()) + ", начинаяСMacOS: \"27.3\", условиеApple: \"\(граница)\")")
        #expect(try профиль.условие("Swift.Substring.isTriviallyIdentical(Substring,Substring)", "Bool")?.contains("iOS 26.0") == true)
        #expect(try профиль.условие("Swift.String.UTF8View.isTriviallyIdentical(String.UTF8View,String.UTF8View)", "Bool") == граница)
        #expect(try профиль.условие("Swift.String.isTriviallyIdentical(String,Int)", "Bool") == nil)
        let массив = строка.replacingOccurrences(of: "String", with: "Array<Int>")
        #expect(try применить(массив) == массив)
        for (до, после) in [("to:", "with:"), ("Bool", "Int"), ("$1", "$0")] {
            #expect(throws: Отказ.self) { try применить(строка.replacingOccurrences(of: до, with: после)) }
        }
        for (до, после) in [("s:SS20isTriviallyIdentical2toSbSS_tF", "другой"),
                            ("isTriviallyIdentical(to:)", "isTriviallyIdentical(with:)"),
                            (#""name":"to""#, #""name":"with""#),
                            (#""spelling":"String""#, #""spelling":"Int""#),
                            (#""spelling":"Bool""#, #""spelling":"Int""#)] {
            let подмена = граф.replacingOccurrences(of: до, with: после)
            #expect(подмена != граф)
            #expect(throws: Отказ.self) { try профильSwift(Data(подмена.utf8)) }
        }
    }

    @Test func общиеРегистрацииУчитываютТипВладельцаВходаИВыхода() throws {
        let строки = [
            #"        добавить("Swift.Int128.bitWidth()", "Int", "f", f)"#,
            #"        добавить("Swift.Duration.attoseconds(Duration)", "Int128", "g", g)"#,
            #"        добавитьИзменение("Swift.x([Swift.UInt128?]) mutating", "Void", "h", h)"#,
            #"        добавить("Swift.Int128Box.x()", "UInt128Alias", "Int128", i)"#,
            #"        добавить("Other.Int128.x()", "Int128", "j", j)"#
        ]
        let вход = try ПроверкаSDK.регистрации(строки.joined(separator: "\n"), "проверка")
        let профиль = try ДоступностьSwift(данные: профильSwift(Data(графДоступности().utf8)))
        let итог = try вход.map { try ПроверкаSDK.Библиотеки.доступная($0, профиль) }
        let хвост = #", начинаяСMacOS: "27.3", условиеApple: "macOS 27.3, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0")"#
        #expect(итог.map(\.строка) == строки.prefix(3).map { String($0.dropLast()) + хвост } + строки.suffix(2))
    }

    @Test func штатныйНаборСохраняетСовместимость() throws {
        typealias Б = ПроверкаSDK.Библиотеки
        let строка = #"        добавить("Swift.x()", "Int", "x", x)"#
        let прежняя = String(строка.dropLast()) + #", начинаяСMacOS: "15.0")"#
        let новый = #"        добавить("Swift.y()", "Int", "y", y)"#
        let записи = try ПроверкаSDK.регистрации("import Swift\n" + строка + "\n" + новый, "Swift")
        let фильтр = try Б.дополнение(записи, база: ["Swift.x()": прежняя])
        #expect(фильтр.map(\.ключ) == ["Swift.y()"])
        let условие = #", условиеApple: "macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0")"#
        let полная = String(прежняя.dropLast()) + условие
        #expect(try Б.дополнение(записи, база: ["Swift.x()": полная]).map(\.ключ) == ["Swift.y()"])
        #expect(throws: (any Error).self) {
            try Б.дополнение(записи, база: ["Swift.x()": полная.replacingOccurrences(of: "visionOS", with: "другое")])
        }
        #expect(throws: (any Error).self) {
            try Б.дополнение(записи, база: ["Swift.x()": прежняя.replacingOccurrences(of: "Int", with: "Int8")])
        }
    }

    @Test func выпускНеСмешиваетФорматы() throws {
        typealias Б = ПроверкаSDK.Библиотеки
        let мета: Set<String> = ["SHA256SUMS", "охват.tsv"]
        let карта = мета.union(["библиотека.tsv", "README.md"])
        #expect(try Б.общий(карта))
        #expect(try !Б.общий(мета.union(["модуль-0.swift", "ПривязкиAPI.swift"])))
        #expect(throws: (any Error).self) { try Б.общий(карта.union(["модуль-0.swift"])) }
        #expect(throws: (any Error).self) { try Б.общий(карта.subtracting(["охват.tsv"])) }
    }

    @Test func отсутствиеЦелогоВыпускаОбнаруживаетсяПоОбщемуМанифесту() throws {
        let файлы: Set<String> = ["Основа.swift", "цели/arm64-apple-ios27.3.txt", "цели/arm64-apple-ios27.3.swift"]
        let цели: Set<String> = ["arm64-apple-ios27.3", "arm64-apple-ios27.3-дополнение"]
        try ПроверкаSDK.Библиотеки.сверитьЦели(файлы, каталоги: цели)
        #expect(throws: Отказ.self) {
            try ПроверкаSDK.Библиотеки.сверитьЦели(файлы, каталоги: цели.subtracting(["arm64-apple-ios27.3"]))
        }
        for имя in ["цели/arm64-apple-ios27.3.txt", "цели/arm64-apple-ios27.3.swift"] {
            #expect(throws: Отказ.self) { try ПроверкаSDK.Библиотеки.сверитьЦели(файлы.subtracting([имя]), каталоги: цели) }
        }
    }

    @Test func меткиПроверяютсяПоБайтамКаждогоИсходника() throws {
        typealias Б = ПроверкаSDK.Библиотеки
        let помечено = Data((меткаПривязок + "\nimport Foundation\n").utf8)
        let имена = ["Основа.swift", "Swift/часть.swift", "цели/пример.txt"]
        var прочитаны = [String]()
        let число = try Б.числоПомеченных(имена) { имя in
            прочитаны.append(имя)
            return имя.hasSuffix(".swift") ? помечено : Data("Основа.swift\n".utf8)
        }
        #expect(число == 2)
        #expect(прочитаны == имена)
        for подмена in ["", "// @generated другой\n", "\n" + меткаПривязок + "\n", меткаПривязок + " X\n"] {
            #expect(throws: Отказ.self) {
                try Б.числоПомеченных(имена) { $0 == "Swift/часть.swift" ? Data(подмена.utf8) : помечено }
            }
        }
        #expect(throws: Отказ.self) {
            try Б.числоПомеченных(имена) {
                if $0.hasSuffix(".txt") { throw Отказ("Не совпала сумма списка") }
                return помечено
            }
        }
    }

    @Test func обратныеАдресаБиблиотек() throws {
        typealias Б = ПроверкаSDK.Библиотеки
        let вход = [0, 0, 1, 2, 0]
        let код = Б.упаковать(вход)
        #expect(код == "0\t2\n1\t1\n2\t1\n0\t1\n")
        #expect(try Б.номера(код, частей: 3, записей: 5) == вход)
        for порча in ["", "0\t0\n", "0\t99999999999999\n", "-1\t1\n", "3\t1\n", "0\t5\n", код + "\n"] {
            #expect(throws: (any Error).self) { try Б.номера(порча, частей: 3, записей: 5) }
        }
    }

    @Test func общийИсходникПодключёнОдинРаз() throws {
        typealias Р = ПроверкаSDK.Регистрация
        let а = Р(ключ: "M.a()", строка: "        добавитьА()", импорты: ["import M"])
        let б = Р(ключ: "M.b()", строка: "        добавитьБ()", импорты: ["import N"])
        let в = Р(ключ: "M.b()", строка: "        добавитьВ()", импорты: б.импорты)
        func выпуск(_ наоборот: Bool) throws -> [String: Data] {
            var набор = ПроверкаSDK.Библиотеки()
            let цели = [("ios", [а, б]), ("tvos", [в, а])]
            for (цель, записи) in наоборот ? цели.reversed().map({ $0 }) : цели {
                try набор.включить(цель, записи)
            }
            return try набор.файлы(основа: меткаПривязок + "\n")
        }
        let файлы = try выпуск(false)
        let обратные = try выпуск(true)
        #expect(файлы == обратные)
        func пути(_ цель: String) throws -> Set<String> {
            guard let список = файлы["цели/" + цель + ".txt"] else { throw Отказ(цель) }
            return Set(String(decoding: список, as: UTF8.self).split(separator: "\n").map(String.init))
        }
        let аПути = try пути("ios"), бПути = try пути("tvos")
        let общие = аПути.intersection(бПути).filter { $0.hasPrefix("M/") }
        #expect(общие.count == 1)
        #expect(аПути.count == 4 && бПути.count == 4)
        let путь = try #require(общие.first)
        let текст = String(decoding: try #require(файлы[путь]), as: UTF8.self)
        #expect(текст.hasPrefix(меткаПривязок) && текст.contains(а.строка))
        #expect(!текст.contains(б.строка) && !текст.contains(в.строка))
    }

    @Test func библиотекаСохраняетВарианты() throws {
        typealias Р = ПроверкаSDK.Регистрация
        let а = Р(ключ: "M.f()", строка: "f()", импорты: ["import M"])
        let б = Р(ключ: а.ключ, строка: "@MainActor f()", импорты: а.импорты)
        let в = Р(ключ: а.ключ, строка: а.строка, импорты: ["import N"])
        let г = Р(ключ: "X.g()", строка: "#if arch(arm64)\ng()\n#endif", импорты: [])
        var биб = ПроверкаSDK.Библиотеки()
        try биб.включить("ios", [а, г])
        try биб.включить("tvos", [а])
        try биб.включить("macos", [б])
        try биб.включить("xros", [в])
        #expect(биб.цели[а] == ["ios", "tvos"])
        #expect(биб.цели.count == 4)
        #expect(биб.цели[г] == ["ios"])
        #expect(throws: (any Error).self) { try биб.включить("ios", [б]) }
        #expect(throws: (any Error).self) { try биб.включить("new", [а, б]) }
        #expect(биб.цели[а] == ["ios", "tvos"])
        #expect(throws: (any Error).self) {
            try биб.включить("new", [Р(ключ: "../foo", строка: "f", импорты: [])])
        }
        let д = Р(ключ: а.ключ, строка: "é", импорты: [])
        let е = Р(ключ: а.ключ, строка: "e\u{301}", импорты: [])
        #expect(д != е)
    }

    @Test func заменитьТолькоОбщуюЧасть() throws {
        let имя = "модуль-0.swift"
        let а = Data("a".utf8), б = Data("b".utf8)
        let старые = [имя: а, "охват.tsv": б]
        let новые = [имя: б, "охват.tsv": б]
        let хеш = "ca978112ca1bbdcafac231b39a23dc4da786eff8147c4e72b9807785afee48bb"
        let вход = ПроверкаSDK.сМанифестом(старые)
        func план(_ файлы: [String: Data], _ прежний: String) throws -> [String: Data] {
            try ПроверкаSDK.замена(имя, прежний, новые, Set(файлы.keys)) { файлы[$0]! }
        }
        let выход = try план(вход, хеш)
        #expect(Set(выход.keys) == [имя, "SHA256SUMS"])
        #expect(выход[имя] == б)
        #expect(выход["SHA256SUMS"] == ПроверкаSDK.сМанифестом(новые)["SHA256SUMS"])
        #expect(throws: (any Error).self) { try план(вход, "wrong") }
        for ключ in [имя, "охват.tsv", "SHA256SUMS", "лишний"] {
            var порча = вход
            порча[ключ] = Data()
            #expect(throws: (any Error).self) { try план(порча, хеш) }
        }
    }

    @Test func явныйВладелецПрофиляЦвета() {
        let запись = Привязка(имя: "ColorSync.ColorSyncProfile.headroomAdaptiveGainCurveMetadata",
            выражение: "{ $0.headroomAdaptiveGainCurveMetadata }", входы: ["ColorSyncProfile"], выход: "Data?")
        #expect(запись.импортыКода == ["class ColorSync.ColorSyncProfile"])
        #expect(запись.зависимости.isEmpty)
        let другая = Привязка(имя: "CoreGraphics.test", выражение: "test", входы: [], выход: "ColorSyncProfile")
        #expect(другая.импортыКода.isEmpty)
        let добавление = Привязка(имя: "ColorSync.ColorSyncProfile.adding", выражение: "{ $0.adding($1) }",
            входы: ["ColorSyncProfile", "ColorSyncProfile.HeadroomAdaptiveGainCurve"], выход: "ColorSyncProfile?")
        #expect(добавление.импортыКода == запись.импортыКода)
    }

    @Test func совместныеИмпортыГрафа() throws {
        let граф = #"{"module":{"name":"SpriteKit","bystanders":["SwiftUICore","SpriteKit","SwiftUI"]},"symbols":[{"kind":{"identifier":"swift.func"},"pathComponents":["value()"],"functionSignature":{"returns":[{"spelling":"Int"}]}}]}"#
        let карточка = """
        ```json
        {"модуль":"SpriteKit","сигнатуры":["SpriteKit.value()"]}
        ```
        """
        let список = try СписокПривязок(карточка: карточка, граф: Data(граф.utf8))
        let код = try сгенерировать([список])
        #expect(код.components(separatedBy: "import SwiftUI\n").count == 2)
        #expect(код.contains(#"зависимости: ["SwiftUI"]"#))
        let подмена = граф.replacingOccurrences(of: "SwiftUICore", with: "SwiftUI;exit(0)")
        #expect(throws: (any Error).self) {
            try кандидатыГрафа(Data(подмена.utf8), количество: 1)
        }
    }

    @Test func коллекцииВСигнатурах() throws {
        func ключи(_ тип: String) throws -> [String] {
            let граф: [String: Any] = [
                "module": ["name": "Swift"],
                "symbols": [["kind": ["identifier": "swift.func"], "pathComponents": ["example(_:)"],
                             "functionSignature": [
                                 "parameters": [["declarationFragments": [["spelling": "_ input: " + тип]]]],
                                 "returns": [["spelling": тип]]
                             ]]]
            ]
            return try итогГрафа(JSONSerialization.data(withJSONObject: граф)).кандидаты.sorted()
        }
        for тип in ["[UInt8]", "[[Int?]]?", "[String: [String: Double]?]",
                    "Dictionary<String, Array<Optional<Int>>>?", "Set<String>", "Int??"] {
            #expect(try ключи(тип) == ["Swift.example(" + тип + ")"])
        }
        for тип in ["[String: Unknown]", "[Int: Int: Int]", "[Int];print(0)", "[]",
                    "Array<Int, Int>", "[Int>", "[UnsafePointer<Int>]", "Int" + String(repeating: "?", count: 50)] {
            #expect(try ключи(тип).isEmpty)
        }
    }

    @Test func типИзСвязейГрафа() throws {
        let описание = """
        {"module":{"name":"Library"},"symbols":[
          {"kind":{"identifier":"swift.struct"},"identifier":{"precise":"record"},"pathComponents":["Record"]},
          {"kind":{"identifier":"swift.property"},"pathComponents":["Record","value"],
           "declarationFragments":[{"spelling":"var value: String { get }"}]}],
         "relationships":[
          {"source":"record","kind":"conformsTo","target":"s:SE"},
          {"source":"record","kind":"conformsTo","target":"s:Se"},
          {"source":"record","kind":"conformsTo","target":"s:s8SendableP"}]}
        """
        let итог = try итогГрафа(Data(описание.utf8))
        #expect(итог.кандидаты == ["Library.Record.value(Record)"])
        let вложенный = описание.replacingOccurrences(of: "[\"Record\"", with: "[\"Outer\",\"Record\"")
            .replacingOccurrences(of: "s:Se", with: "без-декодера")
        #expect(try итогГрафа(Data(вложенный.utf8)).кандидаты == ["Library.Outer.Record.value(Outer.Record)"])
        let локальное = описание.replacingOccurrences(of: "s:s8SendableP", with: "другой")
        #expect(try итогГрафа(Data(локальное.utf8)).кандидаты == итог.кандидаты)
        let обобщённое = локальное.replacingOccurrences(of: #""identifier":{"precise":"record"}"#,
            with: #""declarationFragments":[{"spelling":"struct Record<T>"}],"identifier":{"precise":"record"}"#)
        #expect(try итогГрафа(Data(обобщённое.utf8)).кандидаты.isEmpty)
    }

    @Test func псевдонимСтруктурыИзЗаголовкаСохраняется() throws {
        let данные = Data("""
        {"module":{"name":"Foundation"},"symbols":[
          {"kind":{"identifier":"swift.typealias"},"identifier":{"precise":"range"},
           "pathComponents":["NSRange"],"declarationFragments":[{"spelling":"typealias NSRange = _NSRange"}]},
          {"kind":{"identifier":"swift.property"},"pathComponents":["NSRange","length"],
           "declarationFragments":[{"spelling":"var length: Int { get }"}]}],
         "relationships":[{"source":"range","kind":"conformsTo","target":"s:s8SendableP"}]}
        """.utf8)
        #expect(try итогГрафа(данные).кандидаты == ["Foundation.NSRange.length(NSRange)"])
    }

    @Test func сверкаЗамечаетПотерюДажеПриРостеКаталога() {
        let было = ["M.a()":"a", "M.b()":"b", "M.c()":"c", "M.d()":"d"]
        let стало = ["M.a()":"a", "M.b()->Int":"b", "M.b()->Bool":"b2",
                     "M.c()":"другое", "M.e()":"d"]
        let итог = ПроверкаSDK.сравнить(было, стало)
        #expect(итог.сохранились == 1)
        #expect(итог.уточнения == ["M.b()":"M.b()->Int"])
        #expect(итог.потери == ["M.c()", "M.d()"])
        let повтор = ПроверкаSDK.сравнить(["M.b()":"b"], ["M.b()->Int":"b", "M.b()->UInt":"b"])
        #expect(повтор.потери == ["M.b()"])
    }

    @Test func случайПеречисления() throws {
        let граф = """
        {"module":{"name":"Swift"},"symbols":[
          {"kind":{"identifier":"swift.enum"},"identifier":{"precise":"rule"},"pathComponents":["Rule"]},
          {"kind":{"identifier":"swift.enum.case"},"pathComponents":["Rule","up"],
           "declarationFragments":[{"spelling":"case up"}]},
          {"kind":{"identifier":"swift.enum.case"},"pathComponents":["Rule","value(_:)"],
           "declarationFragments":[{"spelling":"case value(Int)"}]}],
         "relationships":[{"source":"rule","kind":"conformsTo","target":"s:s8SendableP"}]}
        """
        #expect(try итогГрафа(Data(граф.utf8)).кандидаты == ["Swift.Rule.up()", "Swift.Rule.value(Int)"])
        let составной = граф.replacingOccurrences(of: "value(_:)", with: "value(name:_:)")
            .replacingOccurrences(of: "value(Int)", with: "value(name: String, Dictionary<Int, String>)")
        let записи = try кандидатыГрафа(Data(составной.utf8), количество: 3)
        #expect(записи.last?.ключ == "Swift.Rule.value(name:String,Dictionary<Int, String>)")
        #expect(записи.last?.выражение == "{ Rule.value(name: $0, $1) }")
        for правка in ["value(Int, Int)", "value(name: Int)", "value([Int>)", "value(Int);exit(0)"] {
            let данные = Data(граф.replacingOccurrences(of: "value(Int)", with: правка).utf8)
            #expect(try итогГрафа(данные).кандидаты == ["Swift.Rule.up()"])
        }
    }

    @Test func точныйВыборКонструктора() throws {
        let рамка = String(repeating: "\u{60}", count: 3)
        let список = рамка + "json\n" + #"{"модуль":"Swift","сигнатуры":["Swift.Int.init(exactly:Double)"]}"# + "\n" + рамка
        let граф = """
        {"module":{"name":"Swift"},"symbols":[
        {"kind":{"identifier":"swift.init"},"pathComponents":["Int","init(exactly:)"],
        "declarationFragments":[{"spelling":"init?(exactly source: Double)"}],
        "functionSignature":{"parameters":[{"declarationFragments":[{"spelling":"source: Double"}]}]}},
        {"kind":{"identifier":"swift.init"},"pathComponents":["Int","init(_:)"],
        "declarationFragments":[{"spelling":"init(_ source: Double)"}],
        "functionSignature":{"parameters":[{"declarationFragments":[{"spelling":"source: Double"}]}]}}]}
        """
        let набор = try СписокПривязок(карточка: список, граф: Data(граф.utf8))
        #expect(набор.привязки.map(\.ключ) == ["Swift.Int.init(exactly:Double)"])
        #expect(набор.привязки.first?.выход == "Int?")
        #expect(набор.привязки.first?.выражение == "{ Int(exactly: $0) }")
        let повтор = граф.replacingOccurrences(of: "init(_:)", with: "init(exactly:)")
            .replacingOccurrences(of: "init(_ source:", with: "init?(exactly source:")
        let одинаковые = try СписокПривязок(карточка: список, граф: Data(повтор.utf8))
        #expect(одинаковые.привязки.count == 1)
        let разные = граф.replacingOccurrences(of: "init(_:)", with: "init(exactly:)")
        #expect(throws: (any Error).self) {
            try сгенерировать([СписокПривязок(карточка: список, граф: Data(разные.utf8))])
        }
        #expect(throws: (any Error).self) {
            try СписокПривязок(карточка: список.replacingOccurrences(of: "Double", with: "String"), граф: Data(граф.utf8))
        }
    }

    @Test func диагностикаБезСтрокиИзолируетсяДелением() throws {
        let ключи = (0..<256).map(String.init)
        let причина = "<unknown>:0: error: invalid literal"
        var вызовы = 0
        let итоги = try ПроверкаSDK.пакет(ключи) { часть in
            вызовы += 1
            return часть.contains("100") ? (1, [-1: причина]) : (0, [:])
        }
        #expect(вызовы == 17)
        #expect(итоги.values.filter { $0.статус == "проверено" }.count == 255)
        #expect(итоги["100"]?.причина?.contains(причина) == true)
        #expect(итоги["100"]?.статус == "неизвестно")
        вызовы = 0
        let общийСбой = try ПроверкаSDK.пакет(ключи) { _ in
            вызовы += 1
            return (1, [-1: причина])
        }
        #expect(вызовы <= 33)
        #expect(общийСбой.count == 256)
        #expect(общийСбой.values.allSatisfy { $0.статус == "неизвестно" })
    }

    @Test func временныйКаталогКомпилятораСКириллицей() throws {
        let файлы = FileManager.default
        let каталог = файлы.temporaryDirectory.appendingPathComponent("проба-" + UUID().uuidString)
        try файлы.createDirectory(at: каталог, withIntermediateDirectories: false)
        defer { try? файлы.removeItem(at: каталог) }
        let процесс = Process()
        процесс.executableURL = URL(fileURLWithPath: "/usr/bin/xcrun")
        процесс.arguments = ["swiftc", "-version"]
        процесс.standardOutput = FileHandle.nullDevice
        процесс.standardError = FileHandle.nullDevice
        настроитьКомпилятор(процесс, каталог)
        #expect(процесс.environment?["TMPDIR"] == ".")
        #expect(процесс.currentDirectoryURL?.path == каталог.path)
        try процесс.run()
        процесс.waitUntilExit()
        #expect(процесс.terminationReason == .exit && процесс.terminationStatus == 0)
    }

    @Test func советОбИмпортеНеЗакрываетСоседниеОперации() throws {
        let совет = "add '@preconcurrency' [#AddPreconcurrencyImport]"
        let ответ = try ПроверкаSDK.пакет(["a","b"]) { ключи in
            ключи.count == 2 ? (1, [-1:совет, 0:"нужен Sendable"]) : (0, [:])
        }
        #expect(ответ["a"]?.статус == "отклонено")
        #expect(ответ["b"]?.статус == "проверено")
        for ошибки in [[-1:совет], [-1:"нет модуля", 0:"ошибка"]] {
            let сбой = try ПроверкаSDK.пакет(["a","b"]) { _ in (1, ошибки) }
            #expect(сбой.values.allSatisfy { $0.статус == "неизвестно" })
        }
    }

    @Test func перепроверкаПослеОшибки() throws {
        var попытки: [[String]] = []
        let результат = try ПроверкаSDK.пакет(["a","b","c"]) { ключи in
            попытки.append(ключи)
            if ключи.contains("b") { return (1, [1:"ошибка b"]) }
            return (0, [:])
        }
        #expect(попытки == [["a","b","c"],["a","c"]])
        #expect(результат["b"]?.статус == "отклонено")
        #expect(результат["c"]?.статус == "проверено")
        for код: Int32 in [1, -9] {
            let сбой = try ПроверкаSDK.пакет(["a","b"]) { _ in (код, [:]) }
            #expect(сбой.count == 2 && сбой.values.allSatisfy { $0.статус == "неизвестно" })
        }
    }

    @Test func порядокСимволовНеВлияетНаКод() throws {
        let типы = ["SIMD2<Float>", "SIMD3<Double>", "UnsafePointer<Float>"]
        let первый = try сгенерировать([вход(["abs"], типы)])
        let второй = try сгенерировать([вход(["abs"], Array(типы.reversed()))])
        #expect(первый == второй)
        #expect(первый.contains("simd.abs(SIMD2<Float>)"))
        #expect(!первый.contains("UnsafePointer"))
    }

    @Test func толькоУказанныеСигнатурыПолучаютИзоляцию() throws {
        let граф = Data("""
        {"module":{"name":"Swift"},"symbols":[
          {"kind":{"identifier":"swift.property"},"pathComponents":["Int","value"],
           "declarationFragments":[{"spelling":"var value: Int { get }"}]}]}
        """.utf8)
        let ключ = "Swift.Int.value(Int)"
        func выбрать(_ метки: [String]) throws -> СписокПривязок {
            let выбор: [String: Any] = ["модуль":"Swift","сигнатуры":[ключ],"главныйАктор":метки]
            let json = try JSONSerialization.data(withJSONObject: выбор)
            let рамка = String(repeating: "\u{60}", count: 3)
            return try СписокПривязок(карточка: рамка + "json\n" + String(decoding: json, as: UTF8.self)
                                      + "\n" + рамка, граф: граф)
        }
        #expect(try выбрать([]).привязки.first?.вызов.contains("@MainActor") == false)
        let набор = try выбрать([ключ])
        #expect(набор.привязки.first?.ключ == ключ)
        #expect(набор.привязки.first?.вызов.contains("as @MainActor @Sendable") == true)
        #expect(throws: (any Error).self) { try выбрать(["другой"]) }
        #expect(throws: (any Error).self) { try выбрать([ключ, ключ]) }
    }

    @Test func меткиРазличаютПерегрузкиВоВсехРежимах() throws {
        func символ(_ метка: String) -> String {
            """
            {"kind":{"identifier":"swift.method"},"pathComponents":["Double","test(\(метка):)"],
             "functionSignature":{"parameters":[{"declarationFragments":[{"spelling":"x: Double"}]}],
                                  "returns":[{"spelling":"Bool"}]}}
            """
        }
        func граф(_ метки: [String]) -> Data {
            Data("""
            {"module":{"name":"Swift"},"symbols":[\(метки.map(символ).joined(separator: ","))]}
            """.utf8)
        }
        let простой = "Swift.Double.test(Double,Double)"
        let левый = "Swift.Double.test(Double,left:Double)"
        let правый = "Swift.Double.test(Double,right:Double)"
        #expect(try итогГрафа(граф(["left"])).кандидаты == [простой])
        for порядок in [["left", "right"], ["right", "left"]] {
            let данные = граф(порядок)
            #expect(try итогГрафа(данные).кандидаты == [левый, правый])
            #expect(try кандидатыГрафа(данные, количество: 2).map(\.ключ).sorted() == [левый, правый])
            #expect(try охват(данные).contains(правый))
            func выбрать(_ ключ: String) throws -> СписокПривязок {
                let рамка = String(repeating: "\u{60}", count: 3)
                return try СписокПривязок(карточка: рамка + "json\n"
                    + "{\"модуль\":\"Swift\",\"сигнатуры\":[\"\(ключ)\"]}\n" + рамка, граф: данные)
            }
            #expect(throws: (any Error).self) { try выбрать(простой) }
            #expect(try выбрать(левый).привязки.map(\.выражение) == ["{ $0.test(left: $1) }"])
        }
        #expect(try итогГрафа(граф(["left","left"])).кандидаты == [простой, простой])
        for метки in [["_","left"],["left","_"]] {
            let ключи = try итогГрафа(граф(метки)).кандидаты
            #expect(!ключи.contains(простой))
            #expect(ключи.contains(левый))
            #expect(ключи.contains(простой + "->Bool"))
        }
    }

    @Test func типРезультатаРазличаетОдноимённыеСвойства() throws {
        let данные = Data("""
        {"module":{"name":"Swift"},"symbols":[
          {"kind":{"identifier":"swift.property"},"pathComponents":["Int","value"],
           "declarationFragments":[{"spelling":"var value: Int { get }"}]},
          {"kind":{"identifier":"swift.property"},"pathComponents":["Int","value"],
           "declarationFragments":[{"spelling":"var value: Bool { get }"}]}]}
        """.utf8)
        #expect(try итогГрафа(данные).кандидаты == ["Swift.Int.value(Int)->Bool", "Swift.Int.value(Int)->Int"])
    }

    @Test func методСМестнымТипомИМеткой() throws {
        let рамка = String(repeating: "\u{60}", count: 3)
        let список = рамка + "json\n" + #"{"модуль":"Swift","функции":["Double.isLess"]}"# + "\n" + рамка
        let граф = """
        {"module":{"name":"Swift"},"symbols":[{"kind":{"identifier":"swift.method"},
        "pathComponents":["Double","isLess(than:)"],"functionSignature":{
        "parameters":[{"declarationFragments":[{"spelling":"other: Self"}]}],
        "returns":[{"spelling":"Bool"}]}}]}
        """
        let отчёт = try охват(Data(граф.utf8))
        let записано = try JSONDecoder().decode([String: String].self, from: Data(отчёт.utf8))
        #expect(записано["кандидат"] == "Swift.Double.isLess(Double,Double)")
        let неизвестный = граф.replacingOccurrences(of: "Double", with: "Object")
        let пропуск = try охват(Data(неизвестный.utf8))
        #expect(пропуск.contains("тип-получателя"))
        let код = try сгенерировать([СписокПривязок(карточка: список, граф: Data(граф.utf8))])
        let счёт = try итогГрафа(Data(граф.utf8))
        #expect(счёт.виды == ["swift.method": 1])
        #expect(счёт.кандидаты == ["Swift.Double.isLess(Double,Double)"])
        #expect(счёт.пропуски.isEmpty)
        #expect(try итогГрафа(Data(неизвестный.utf8)).пропуски == ["тип-получателя": 1])
        #expect(код.contains("Swift.Double.isLess(Double,Double)"))
        #expect(код.contains("$0.isLess(than: $1)"))
        let подмена = граф.replacingOccurrences(of: "than:", with: "exit(0):")
        #expect(throws: (any Error).self) { try СписокПривязок(карточка: список, граф: Data(подмена.utf8)) }
    }

    @Test func предупреждениеПриНулевомКодеИсключаетКлюч() throws {
        let итоги = try ПроверкаSDK.пакет(["a", "b"]) { ключи in
            ключи.contains("b") ? (0, [1: "нужен MainActor"]) : (0, [:])
        }
        #expect(итоги["a"]?.статус == "проверено")
        #expect(итоги["b"]?.статус == "отклонено")
    }

    @Test func публичныйИмпортИГеометрия() throws {
        #expect(импортSDK("SwiftUICore") == "SwiftUI")
        #expect(импортSDK("RealityFoundation") == "RealityKit")
        #expect(импортSDK("AppIntentsTypeSupport") == "AppIntents")
        let запись = Привязка(имя: "Foundation.NSWidth", выражение: "Foundation.NSWidth",
                              входы: ["NSRect"], выход: "Double")
        #expect(запись.вызов.contains("{ Foundation.NSWidth($0) }"))
    }

    @Test func частиКаталогаСовпадаютСПровереннымиВыражениями() throws {
        let набор = try вход(["abs"], ["Float"])
        let запись = try #require(набор.привязки.first)
        let ожидания = [запись.ключ: запись.вызов]
        let часть = try ПроверкаSDK.часть([набор], ожидания: ожидания, номер: 7)
        #expect(часть.contains("mutating func модуль7()"))
        #expect(часть.contains(запись.вызов))
        #expect(!часть.contains("struct ПамятьAPI"))
        let подмена = #expect(throws: Отказ.self) {
            try ПроверкаSDK.часть([набор], ожидания: [запись.ключ: "другое выражение"], номер: 7)
        }
        #expect(подмена?.description == "Часть 7: изменилось выражение для \(запись.ключ)")
        #expect(throws: (any Error).self) {
            try ПроверкаSDK.часть([], ожидания: ожидания, номер: 7)
        }
        let повтор = #expect(throws: Отказ.self) {
            try ПроверкаSDK.часть([набор, набор], ожидания: ожидания, номер: 7)
        }
        #expect(повтор?.description == "Часть 7: повтор ключа \(запись.ключ)")
        let пропуск = #expect(throws: Отказ.self) {
            try ПроверкаSDK.часть([набор], ожидания: ожидания.merging(["пропуск":"выражение"]) { _, новое in новое }, номер: 7)
        }
        #expect(пропуск?.description == "Часть 7: не воспроизведён ключ пропуск")
    }

    @Test func отклоняетКоллизииИПодстановкуКода() throws {
        for имена in [["abs", "abs"], ["нетТакой"], ["abs); exit(0)"]] {
            #expect(throws: (any Error).self) { try вход(имена, ["Float"]) }
        }
        let набор = try вход(["abs"], ["Float"])
        #expect(throws: (any Error).self) { try сгенерировать([набор, набор]) }
        #expect(throws: (any Error).self) { try вход(["abs"], ["Float); exit(0)"]) }
    }
}
