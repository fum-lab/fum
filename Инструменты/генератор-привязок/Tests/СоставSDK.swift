import Foundation
import Testing
@testable import FUMBindingGenerator

@Suite struct ПроверкиСоставаSDK {
    @Test func отдельныйМодульРегистрации() throws {
        typealias Б = ПроверкаSDK.Библиотеки
        let код = Б.интерфейсРегистрации()
        var корень = URL(fileURLWithPath: #filePath)
        for _ in 0..<4 { корень.deleteLastPathComponent() }
        let файл = корень.appendingPathComponent("Приложения/FUMA/macOS/Sources/БиблиотекаSDK/Приёмник.swift")
        #expect(try Data(contentsOf: файл) == Data(код.utf8))
        #expect(код.contains("package protocol ПриёмникSDK"))
        #expect(код.contains("package final class ВладелецAPI"))
        #expect(код.contains("package struct ПоставщикSDK"))
        #expect(исходникПамяти.contains("private protocol СостояниеВладенияAPI"))
        #expect(!исходникПамяти.contains("БиблиотекаSDK"))
        #expect(!код.contains("КаталогAPI"))
        for имя in ["добавить", "добавитьОжидание", "добавитьИзменение"] {
            #expect(код.components(separatedBy: "приёмник." + имя + "(").count == 3)
        }
        let старый = Б.часть("пример", [], [])
        let новый = Б.часть("пример", [], [], библиотека: true)
        #expect(старый.contains("extension КаталогAPI {"))
        #expect(новый == старый.replacingOccurrences(of: "extension КаталогAPI {", with: "extension ПоставщикSDK {"))
    }

    @Test func группыБиблиотекСохраняютПорядок() throws {
        typealias Б = ПроверкаSDK.Библиотеки
        var корень = URL(fileURLWithPath: #filePath)
        for _ in 0..<4 { корень.deleteLastPathComponent() }
        let пакет = корень.appendingPathComponent("Приложения/FUMA/macOS")
        func текст(_ путь: String) throws -> String {
            try String(contentsOf: пакет.appendingPathComponent(путь), encoding: .utf8)
        }
        let имена = Б.группыSDK
        let описание = try текст("Package.swift")
        #expect(описание.contains(".product(name: \"FUMSDK\", package: \"FUMSDK\")"))
        #expect(!описание.contains("let группыSDK = "))
        #expect(!описание.contains("plugin(name: \"FUMBindings\""))
        // Историческая схема остаётся воспроизводимой для сравнения.
        #expect(try текст("Sources/ИсполнениеОператора/СоставБиблиотек.swift") == Б.входБиблиотеки(nil))
        #expect(throws: Отказ.self) { try Б.входБиблиотеки("чужая") }
        let список = try текст("../Привязки/Библиотеки/цели/arm64-apple-macos27.3.txt")
            .split(separator: "\n").dropFirst(2).map { String($0.prefix { $0 != "/" }) }
        var состав = [String]()
        for имя in имена {
            #expect(try текст("Sources/FUMSDK_\(имя)/Вход\(имя).swift") == Б.входБиблиотеки(имя))
            let края = имя.components(separatedBy: "_")
            try #require(края.count == 2)
            let часть = список.filter { $0 >= края[0] && (края[1] == "z" || $0 < края[1]) }
            #expect(!часть.isEmpty)
            состав += часть
        }
        #expect(состав == список)
    }

    @Test func дополненияПодключаютсяПоследними() throws {
        typealias Б = ПроверкаSDK.Библиотеки
        let один = ["        б1()"]
        #expect(try Б.вызовыГруппы(один) == один)
        let два = ["        дополнение_A_0()", "        дополнение_B_0()"]
        let вместе = try Б.вызовыГруппы(один + два)
        #expect(вместе == один + ["        подключитьДополнения()", "    }", "",
                                "    private mutating func подключитьДополнения() {"] + два)
        #expect(throws: Отказ.self) { try Б.вызовыГруппы(два + один) }
    }

    @Test func охватОдногоМодуля() throws {
        let шапка = "модуль\tпроверено\tотклонено\tколлизия\tнеизвестно\n"
        let строка = "A\t2\t1\t0\t0\n"
        let данные = Data((шапка + "AA\t3\t0\t0\t0\n" + строка).utf8)
        #expect(try ПроверкаSDK.охватМодуля("A", данные, принято: 2) == Data((шапка + строка).utf8))
        for имя in ["", "../A", "B", "A/AA", "."] {
            #expect(throws: Отказ.self) { try ПроверкаSDK.охватМодуля(имя, данные, принято: 2) }
        }
        for число in [0, 1, 3] {
            #expect(throws: Отказ.self) { try ПроверкаSDK.охватМодуля("A", данные, принято: число) }
        }
        let повтор = Data((шапка + строка + строка).utf8)
        #expect(throws: Отказ.self) { try ПроверкаSDK.охватМодуля("A", повтор, принято: 2) }
    }

    @Test func подфреймворкиИОбщиеИмена() throws {
        let sdk = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
            .deletingLastPathComponent().appendingPathComponent("Примеры/СоставSDK")
        let модули = try РеестрSDK.найти(sdk)
        #expect(модули.map(\.имя) == ["Outer", "Plain", "Shared"])
        let общий = try #require(модули.first { $0.имя == "Shared" })
        #expect(общий.источники == [
            "System/Library/SubFrameworks/Shared.framework",
            "System/Library/SubFrameworks/Shared.framework/Modules/module.modulemap",
            "usr/lib/swift/Shared.swiftmodule"
        ])
    }
}
