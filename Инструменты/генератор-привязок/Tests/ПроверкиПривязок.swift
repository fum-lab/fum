import Foundation
import Testing
@testable import ГенераторПривязок

@Suite struct ПроверкиГенерации {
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

    @Test func порядокСимволовНеВлияетНаКод() throws {
        let типы = ["SIMD2<Float>", "SIMD3<Double>", "UnsafePointer<Float>"]
        let первый = try сгенерировать([вход(["abs"], типы)])
        let второй = try сгенерировать([вход(["abs"], Array(типы.reversed()))])
        #expect(первый == второй)
        #expect(первый.contains("simd.abs(SIMD2<Float>)"))
        #expect(!первый.contains("UnsafePointer"))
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
        #expect(код.contains("Swift.Double.isLess(Double,Double)"))
        #expect(код.contains("$0.isLess(than: $1)"))
        let подмена = граф.replacingOccurrences(of: "than:", with: "exit(0):")
        #expect(throws: (any Error).self) { try СписокПривязок(карточка: список, граф: Data(подмена.utf8)) }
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
