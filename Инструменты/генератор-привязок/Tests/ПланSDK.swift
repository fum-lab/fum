import Foundation
import Testing
@testable import FUMBindingGenerator

@Suite struct ПроверкиПланаSDK {
    private func граф(_ ограничения: String = "", тип: String = "Int") -> Data {
        Data(#"""
        {"module":{"name":"Library"},"symbols":[
          {"kind":{"identifier":"swift.struct"},"identifier":{"precise":"box"},"pathComponents":["Box"],
           "availability":[\#(ограничения)]},
          {"kind":{"identifier":"swift.property"},"identifier":{"precise":"get"},"pathComponents":["Box","value"],
           "declarationFragments":[{"spelling":"var value: \#(тип) { get set }"}]},
          {"kind":{"identifier":"swift.func"},"identifier":{"precise":"global"},"pathComponents":["old()"],
           "availability":[{"domain":"*","isUnconditionallyDeprecated":true}],
           "functionSignature":{"returns":[{"spelling":"Int"}]}}
        ]}
        """#.utf8)
    }

    @Test func отборПоЦелиИВладельцу() throws {
        let данные = граф(#"{"domain":"iOS","deprecated":{"major":99}},{"domain":"xrOS","isUnconditionallyDeprecated":true}"#)
        for цель in ["ios27.3", "ios27.3-simulator", "xros27.3", "xros27.3-simulator", "macos27.3", "tvos27.3"] {
            let версия = try ПлатформаApple("arm64-apple-" + цель)
            let скрыть = цель.hasPrefix("ios") || цель.hasPrefix("xros")
            let срез = try срезОбъявлений(данные, версия, 3)
            #expect(срез["global"]?.first?.отбор == "deprecated")
            #expect(срез["get"]?.first?.отбор == (скрыть ? "deprecated" : "доступно"))
            let операции = try кандидатыГрафа(данные, количество: 3, версия: версия)
            #expect(операции.count == (скрыть ? 0 : 2))
            if скрыть {
                #expect(try итогГрафа(данные, версия: версия).пропуски["deprecated"] == 3)
            }
        }
    }

    @Test func дваВыпускаНаДиске() throws {
        let база = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
            .deletingLastPathComponent().appendingPathComponent("Примеры/ОбновлениеSDK")
        let до = база.appendingPathComponent("до").path
        let после = база.appendingPathComponent("после").path
        let отчёт = try ПланSDK.сравнить(до, после, [])
        let м = try #require(отчёт.модули.first)
        #expect(м.пересобрать)
        #expect(м.отбор == ["доступно": 3, "deprecated": 1])
        #expect(м.изменения["Sample.symbols.json"]?.map(\.ключ) == ["added", "old", "removed", "size"])
        #expect(м.сводка == ["добавлено": 1, "удалено": 1, "изменено": 2, "сталоУстаревшим": 1])
        let кратко = try ПланSDK.сравнить(до, после, [], подробно: false)
        #expect(кратко.модули.first?.сводка == м.сводка)
        #expect(кратко.модули.first?.изменения.isEmpty == true)
        let повтор = try ПланSDK.сравнить(после, после, ["Sample"])
        #expect(повтор.модули.first?.пересобрать == false)
        #expect(повтор.модули.first?.сводка.isEmpty == true)
        #expect(throws: Отказ.self) { try ПланSDK.сравнить(до, после, ["Missing"]) }
    }

    @Test func ссылкаНаУстаревшийТип() throws {
        let данные = Data(#"""
        {"module":{"name":"Library"},"symbols":[
          {"kind":{"identifier":"swift.typealias"},"identifier":{"precise":"alias"},"pathComponents":["Old"],
           "availability":[{"domain":"macOS","isUnconditionallyDeprecated":true}]},
          {"kind":{"identifier":"swift.func"},"identifier":{"precise":"read"},"pathComponents":["read()"],
           "functionSignature":{"returns":[{"spelling":"Int","preciseIdentifier":"alias"}]}}
        ]}
        """#.utf8)
        #expect(try итогГрафа(данные).пропуски["deprecated"] == 2)
        #expect(try срезОбъявлений(данные, ПлатформаApple("arm64-apple-ios27.3"), 2)["read"]?.first?.отбор == "доступно")
    }

    @Test func отдельныйОтказAccelerate() throws {
        let данные = Data(#"""
        {"module":{"name":"Accelerate"},"symbols":[
          {"kind":{"identifier":"swift.init"},"identifier":{"precise":"s:10Accelerate6vImageO10BufferTypeO8rawValueAESgSi_tcfc"},
           "pathComponents":["vImage","BufferType","init(rawValue:)"]}]}
        """#.utf8)
        let срез = try срезОбъявлений(данные, .исходная, 1)
        #expect(срез.values.first?.first?.отбор == "отказ-исполнения")
        #expect(try итогГрафа(данные).пропуски["отказ-исполнения"] == 1)
    }

    @Test func сверкаРегистраций() throws {
        typealias Р = ПроверкаSDK.Регистрация
        let а = Р(ключ: "A.f()", строка: "ё", импорты: [])
        let б = Р(ключ: "A.f()", строка: "е\u{308}", импорты: [])
        let в = Р(ключ: "B.f()", строка: "x", импорты: [])
        let г = Р(ключ: "C.f()", строка: "y", импорты: [])
        let д = Р(ключ: "D.f()", строка: "z", импорты: [])
        let итог = try ПроверкаSDK.дельтаРегистраций([а, в, г], [б, в, д])
        #expect(итог.совпало == 1)
        #expect(итог.изменены == [а.ключ])
        #expect(итог.толькоВБиблиотеке == [г.ключ])
        #expect(итог.толькоВСборке == [д.ключ])
        #expect(throws: Отказ.self) { try ПроверкаSDK.дельтаРегистраций([а, б], [в]) }
    }

    @Test func первыйСрезИПропуск() {
        let есть = РеестрSDK.Модуль(имя: "A", источники: [], статус: "получен", графы: ["A.symbols.json": 1])
        let ошибка = РеестрSDK.Модуль(имя: "A", источники: [], статус: "ошибка")
        #expect(ПланSDK.режим(nil, есть) == .первый)
        #expect(ПланSDK.режим(ошибка, есть) == .первый)
        #expect(ПланSDK.режим(есть, есть) == .сравнить)
        #expect(ПланSDK.режим(есть, ошибка) == .пробел)
        #expect(ПланSDK.режим(есть, nil) == .пробел)
    }

    @Test func выборДляКомпилятора() throws {
        var план = ПланSDK.Отчёт(исходнаяЦель: "a", новаяЦель: "b", изменилисьНастройкиSDK: false)
        план.модули = [.init(имя: "A", было: "получен", стало: "получен"),
                       .init(имя: "B", было: "получен", стало: "получен")]
        план.затронутыеБиблиотеки = []
        #expect(try ПланSDK.выбор(план).isEmpty)
        план.модули[0].пересобрать = true
        план.затронутыеБиблиотеки = ["B"]
        #expect(try ПланSDK.выбор(план) == ["A", "B"])
        план.безСравнения = ["B"]
        #expect(throws: Отказ.self) { try ПланSDK.выбор(план) }
    }

    @Test func порядокПересборки() throws {
        let связи: [String: Set<String>] = ["B": ["A"], "C": ["B"], "D": ["X"]]
        #expect(try ПланSDK.дляИзвлечения(["A"], связи) == ["A", "B", "C"])
        #expect(try ПланSDK.дляИзвлечения(["NewModule"], связи) == ["NewModule"])
        for неверно in [[], ["A", "A"], ["--все"], ["../A"], ["Новый"], [""]] {
            #expect(throws: Отказ.self) { try ПланSDK.дляИзвлечения(неверно, связи) }
        }
    }

    @Test func точечныйИмпортИзОбщегоВыпуска() throws {
        let каталог = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent().deletingLastPathComponent()
            .deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("Приложения/FUMA/Привязки/Библиотеки")
        let цель = "arm64-apple-macos27.3"
        var отчёт = ПланSDK.Отчёт(исходнаяЦель: цель, новаяЦель: цель, изменилисьНастройкиSDK: false)
        отчёт.модули = [.init(имя: "ColorSync", было: "получен", стало: "получен", пересобрать: true)]
        try ПланSDK.потребители(&отчёт, каталог)
        #expect(отчёт.затронутыеБиблиотеки?.contains("CoreGraphics") == true)
    }

    @Test func заголовокОбщейЧасти() throws {
        let текст = """
        // import Ложный
        import Foundation
        import Foundation
        import class ColorSync.ColorSyncProfile
        import func IOSurface.IOSurfaceCreate
        import let IOSurface.ключ
        import var AudioUnit.значение
        import struct Один.Два.Тип
        @preconcurrency import Другой.Часть

        extension КаталогAPI {
            // import НеМодуль
            let строка = " import НеИмпорт "
        }
        """
        #expect(try ПланSDK.поставщики(текст) == ["Foundation", "ColorSync", "IOSurface", "AudioUnit", "Один", "Другой"])
        for строка in ["import", "import class", "import func A", "import A..B", "import .A", "import A.",
                      "import A B", "import что A.B", "import A; import B", "#if false"] {
            #expect(throws: Отказ.self) { try ПланSDK.поставщики(строка + "\nextension КаталогAPI {") }
        }
        #expect(throws: Отказ.self) { try ПланSDK.поставщики("import A") }
    }

    @Test func причиныСверки() {
        let связи: [String: Set<String>] = ["A": ["X", "A"], "B": ["A", "X"], "C": ["B"], "D": ["D"]]
        var отчёт = ПланSDK.Отчёт(исходнаяЦель: "a", новаяЦель: "b", изменилисьНастройкиSDK: false)
        for имя in ["A", "B", "C", "D"] {
            отчёт.модули.append(.init(имя: имя, было: "получен", стало: "получен"))
        }
        отчёт.безСравнения = ["D"]
        ПланSDK.потребители(&отчёт, связи: связи)
        #expect(отчёт.источникиСверки == ["X": ["A", "B"], "D": ["D"]])
        #expect(отчёт.требуютСверки == ["A", "B", "C", "D"])
        #expect(отчёт.затронутыеБиблиотеки == [])
        отчёт.безСравнения = []
        отчёт.модули.append(.init(имя: "X", было: "получен", стало: "получен", пересобрать: true))
        ПланSDK.потребители(&отчёт, связи: связи)
        #expect(отчёт.источникиСверки == [:])
        #expect(отчёт.требуютСверки == [])
        #expect(отчёт.затронутыеБиблиотеки == ["A", "B", "C"])
    }

    @Test func потребителиИзменений() {
        let связи: [String: Set<String>] = ["B": ["A"], "C": ["B", "D"], "D": ["C"], "E": ["F"]]
        #expect(ПланSDK.замыкание(["A"], связи) == ["A", "B", "C", "D"])
        #expect(ПланSDK.замыкание([], связи).isEmpty)
    }

    @Test func производныеФайлы() throws {
        typealias В = ВыпускКодов
        let код = Data((В.метка + "\nimport Foundation\n").utf8)
        let новые = ["main.swift": код, "часть-0.swift": код]
        #expect(try В.измененияПеревода(новые, новые).isEmpty)
        #expect(try В.измененияПеревода(новые, ["main.swift": код]) == ["часть-0.swift"])
        #expect(throws: Отказ.self) { try В.измененияПеревода(новые, ["main.swift": Data()]) }
        #expect(throws: Отказ.self) { try В.измененияПеревода(новые, ["лишний.swift": код]) }
        #expect(throws: Отказ.self) { try В.измененияПеревода(["../main.swift": код], [:]) }
        #expect(throws: Отказ.self) { try В.измененияПеревода(["часть-0.swift": код], [:]) }
        #expect(throws: Отказ.self) { try В.проверить("../память.md", код) }
        #expect(throws: Отказ.self) { try В.проверить("Коды/проверка.jsonl", Data("{}\n".utf8)) }
        #expect(throws: Отказ.self) { try В.проверить("Коды/значения.json", Data("{}".utf8)) }
        #expect(throws: Отказ.self) { try В.проверить("коды-SHA256SUMS", Data("обрыв\n".utf8)) }
    }

    @Test func изменениеОбъявлений() throws {
        let до = try срезОбъявлений(граф(), .исходная, 3)
        let после = try срезОбъявлений(граф(#"{"domain":"Swift","deprecated":{"major":7}}"#, тип: "String"), .исходная, 3)
        #expect(ПланSDK.различия(до, до).isEmpty)
        #expect(ПланSDK.различия(до, после).map(\.ключ) == ["box", "get"])
        #expect(ПланSDK.различия(до, после).last?.после?.first?.объявление == "var value: String { get set }")
        #expect(ПланSDK.различия([:], до).allSatisfy { $0.до == nil })
        #expect(ПланSDK.различия(до, [:]).allSatisfy { $0.после == nil })
        #expect(throws: Отказ.self) { try срезОбъявлений(граф(), .исходная, 2) }
        let повтор = String(decoding: граф(), as: UTF8.self).replacingOccurrences(of: "\"get\"", with: "\"box\"")
        let общий = try срезОбъявлений(Data(повтор.utf8), .исходная, 3)
        #expect(общий["box"]?.count == 2)
        let переставлены = общий.mapValues { Array($0.reversed()) }
        #expect(ПланSDK.различия(общий, переставлены).isEmpty)
        #expect(ПланSDK.различия(общий, до).map(\.ключ) == ["box", "get"])
    }
}
