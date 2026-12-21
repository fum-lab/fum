import Foundation
import Testing
@testable import FUMBindingGenerator

@Test func контрольХранилищSIMD() throws {
    let строки = [
        "Swift.Int8.SIMD2Storage.init()\tInt8.SIMD2Storage",
        "Swift.Int8.SIMD2Storage.scalarCount(Int8.SIMD2Storage)\tInt",
        "Swift.Int8.SIMD2Storage.subscript(Int8.SIMD2Storage,Int)\tInt8"
    ]
    let вход = try ПроверкаХранилищ.поток("входы", строки, типы: ["Int8"], размеры: [2])
    let запросы = try вход.split(separator: 10).map {
        try JSONDecoder().decode(ПроверкаЦелых.Запрос.self, from: $0)
    }
    #expect(запросы.map { $0.аргументы["2"] } == [nil, nil, "0", "1"])
    #expect(запросы.map(\.id) == ["0","1","2","3"])
    for набор in [Array(строки.dropLast()), строки + [строки[0]], строки + ["лишнее"], [строки[0], строки[1], строки[2] + "0"]] {
        #expect(throws: Отказ.self) {
            try ПроверкаХранилищ.поток("входы", набор, типы: ["Int8"], размеры: [2])
        }
    }
}
