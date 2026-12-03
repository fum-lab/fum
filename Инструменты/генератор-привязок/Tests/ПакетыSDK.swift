import Foundation
import Testing
@testable import ГенераторПривязок

@Suite struct ПроверкиПакетовSDK {
    typealias Б = ПроверкаSDK.Библиотеки

    @Test func триСхемыИспользуютОдниИсходники() throws {
        let части = [(модуль: "Alpha", имя: "б1", код: "один"), ("Beta", "б2", "два")]
        let выпуск = try Б.пакеты(части)
        #expect(выпуск["Package.swift"]?.contains("Modules/Parts/BindAlpha/Sources") == true)
        #expect(выпуск["Modules/Package.swift"]?.contains("Parts/BindBeta/Sources") == true)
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
