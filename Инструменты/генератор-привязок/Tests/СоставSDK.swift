import Foundation
import Testing
@testable import ГенераторПривязок

@Suite struct ПроверкиСоставаSDK {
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
