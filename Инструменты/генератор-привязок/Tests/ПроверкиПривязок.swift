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

    @Test func отклоняетКоллизииИПодстановкуКода() throws {
        for имена in [["abs", "abs"], ["нетТакой"], ["abs); exit(0)"]] {
            #expect(throws: (any Error).self) { try вход(имена, ["Float"]) }
        }
        let набор = try вход(["abs"], ["Float"])
        #expect(throws: (any Error).self) { try сгенерировать([набор, набор]) }
        #expect(throws: (any Error).self) { try вход(["abs"], ["Float); exit(0)"]) }
    }
}
