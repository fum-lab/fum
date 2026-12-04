import Foundation
import Testing
@testable import FUMBindingGenerator

@Suite struct ПроверкиПакетовSDK {
    typealias Б = ПроверкаSDK.Библиотеки

    @Test func полнаяПроверкаКонкурентности() throws {
        let режим = "swiftLanguageModes: [.v6]"
        let выпуск = try Б.пакеты([("Alpha", "часть", "код")], сравнение: true)
        let манифесты = выпуск.filter { $0.key.hasSuffix("Package.swift") }
        #expect(манифесты["Modules/Package.swift"] != nil)
        for (путь, текст) in манифесты {
            #expect(текст.contains(режим), "Пакет \(путь) должен собираться в режиме Swift 6")
        }
    }

    @Test func совместимостьУжеПодключённыхОпераций() throws {
        var корень = URL(fileURLWithPath: #filePath)
        for _ in 0..<4 { корень.deleteLastPathComponent() }
        try Б.сверитьПодключение(корень.appendingPathComponent("Приложения/FUMA"))
    }

    @Test func самостоятельныйПакетСохраняетОперациюПриложения() throws {
        var корень = URL(fileURLWithPath: #filePath)
        for _ in 0..<4 { корень.deleteLastPathComponent() }
        let пример = корень.appendingPathComponent("Приложения/FUMA/Выпуски/SwiftPM/arm64-apple-macos27.3/Modules/Parts/BindAppKit/Sources")
        let ключ = #"добавить("AppKit.IndexPath.init(item:Int,section:Int)""#
        let файлы = try FileManager.default.contentsOfDirectory(at: пример, includingPropertiesForKeys: nil)
        let найден = try файлы.contains { try String(contentsOf: $0, encoding: .utf8).contains(ключ) }
        #expect(найден)
    }

    @Test func отпечатокЗависитОтПутейИБайтов() {
        let первый = Б.отпечатокПакетов(["а": "1", "б": "2"])
        #expect(первый == Б.отпечатокПакетов(["б": "2", "а": "1"]))
        #expect(первый != Б.отпечатокПакетов(["а": "1", "в": "2"]))
        #expect(первый != Б.отпечатокПакетов(["а": "1", "б": "3"]))
    }

    @Test func весьПрофильИРазмерГруппы() throws {
        let все = try Б.ВыборПакетов(["--все"])
        #expect(все.включает("ЕщёОдин"))
        let опыт = try Б.ВыборПакетов(["--все", "Accounts=24"])
        #expect(опыт.включает("AppKit"))
        #expect(опыт.шаг("Accounts") == 24)
        #expect(опыт.шаг("AppKit") == 48)
        let выбор = try Б.ВыборПакетов(["Accounts=24", "AppKit"])
        #expect(выбор.включает("Accounts"))
        #expect(!выбор.включает("ARKit"))
        #expect(выбор.шаг("Accounts") == 24)
        #expect(выбор.шаг("AppKit") == 48)
        for вход in [[], ["--все", "X"], ["A", "A=5"], ["A=0"], ["A=-2"], ["A="], ["../X"]] {
            #expect(throws: (any Error).self) { try Б.ВыборПакетов(вход) }
        }
        let записи = (0..<35).map { Б.Запись(ключ: "A.\($0)", строка: "        добавить(\($0))", импорты: []) }
        let обычный = Б.часть("ф", [], записи)
        let мелкий = Б.часть("ф", [], записи, шаг: выбор.шаг("Accounts"))
        #expect(!обычный.contains("часть24()"))
        #expect(мелкий.contains("часть24()"))
        #expect(мелкий.split(separator: "\n").filter { $0.contains("добавить(") }.map(String.init) == записи.map(\.строка))
    }

    @Test func всеВызовыПроверкиВнутриУсловияДоступности() throws {
        let выпуск = try Б.пакеты([("Alpha", "б1", "один"), ("Beta", "б2", "два")], сравнение: true)
        for путь in ["Probe/main.swift", "Modules/Parts/Probe/Sources/main.swift"] {
            let код = try #require(выпуск[путь])
            let начало = try #require(код.range(of: "if #available(macOS 27.3, *) {"))
            let конец = try #require(код[начало.upperBound...].firstIndex(of: "}"))
            let тело = код[начало.upperBound..<конец]
            #expect(тело.contains("источник.подключитьAlpha()"))
            #expect(тело.contains("источник.подключитьBeta()"))
        }
    }

    @Test func сравнениеЗаПределамиGit() throws {
        let здесь = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
        #expect(throws: Отказ.self) { try Б.проверитьМестоСравнения(здесь.appendingPathComponent("новый/опыт")) }
    }

    @Test func рабочийВыпускСодержитОдинМанифест() throws {
        let файлы = try Б.пакеты([("Alpha", "б1", "один"), ("Beta", "б2", "два")])
        #expect(файлы.keys.filter { $0.hasSuffix("Package.swift") } == ["Modules/Package.swift"])
        #expect(файлы.keys.allSatisfy { $0.hasPrefix("Modules/") })
        #expect(файлы["Modules/Parts/Probe/Sources/main.swift"] != nil)
    }

    @Test func триСхемыИспользуютОдниИсходники() throws {
        let части = [(модуль: "Alpha", имя: "б1", код: "один"), ("Beta", "б2", "два")]
        let выпуск = try Б.пакеты(части, сравнение: true)
        let рабочий = try Б.пакеты(части)
        #expect(рабочий.allSatisfy { выпуск[$0.key] == $0.value })
        #expect(выпуск["Package.swift"]?.contains("Modules/Parts/BindAlpha/Sources") == true)
        #expect(выпуск["Modules/Package.swift"]?.contains("Parts/BindBeta/Sources") == true)
        #expect(выпуск["Modules/Package.swift"]?.contains(".library(name: \"FUMSDK\"") == true)
        let вход = try #require(выпуск["Modules/Состав/Состав.swift"])
        #expect(вход.contains("подключитьAlpha()"))
        #expect(вход.contains("подключитьBeta()"))
        #expect(вход.contains("пропустить: пропустить"))
        #expect(выпуск["Modules/Parts/Probe/Package.swift"]?.contains("../BindAlpha") == true)
        #expect(выпуск["Modules/Parts/BindBeta/Package.swift"]?.contains("../Bridge") == true)
        #expect(выпуск.values.filter { $0 == "один" }.count == 1)
        #expect(выпуск["Modules/Parts/Probe/Sources/main.swift"]?.contains("подключитьBeta()") == true)
        #expect(throws: (any Error).self) { try Б.пакеты([]) }
        #expect(throws: (any Error).self) { try Б.пакеты(части + части) }
        #expect(throws: (any Error).self) { try Б.пакеты([("../X", "б1", "")]) }
        #expect(throws: (any Error).self) { try Б.пакеты([("X", "б1", ""), ("x", "б2", "")]) }
        #expect(throws: (any Error).self) { try Б.пакеты(части + [("Alpha", "б3", "")]) }
    }
}
