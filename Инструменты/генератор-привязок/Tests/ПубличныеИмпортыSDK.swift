import Foundation
import Testing
@testable import FUMBindingGenerator

@Suite struct ПроверкиПубличныхИмпортов {
    @Test func флагиЗаголовка() throws {
        let начало = "// swift-module-flags: -module-name Внутренний\n"
        let флаг = "-public-module-name Общий"
        let строка = "// swift-module-flags-ignorable: " + флаг + "\n"
        #expect(try ПубличныеИмпортыSDK.имя(начало + строка, для: "Внутренний") == "Общий")
        #expect(try ПубличныеИмпортыSDK.имя(начало + "import A\n" + строка, для: "Внутренний") == "Внутренний")
        #expect(try ПубличныеИмпортыSDK.имя("// swift-module-flags: " + флаг + " -module-name A", для: "A") == "Общий")
        for текст in ["", начало + строка + строка, начало + строка.replacingOccurrences(of: "Общий", with: "A.B"),
                      начало + строка.replacingOccurrences(of: " Общий", with: ""),
                      начало.replacingOccurrences(of: "Внутренний", with: "Другой")] {
            #expect(throws: Отказ.self) { try ПубличныеИмпортыSDK.имя(текст, для: "Внутренний") }
        }
    }

    @Test func импортДляКомпилятораИПеревода() {
        #expect(импортSDK("ShaderGraph") == "RealityKit")
        #expect(импортSDK("CoreAIAsset") == "CoreAI")
        #expect(импортSDK("SwiftUICore") == "SwiftUI")
        #expect(импортSDK("FocusEngine") == "FocusEngine")
    }

    @Test func сверкаПередВыпуском() throws {
        let карта = ["A": "Общий", "B": "ДругаяЦель"]
        try ПубличныеИмпортыSDK.сверить([("A", "Общий"), ("C", "C")], с: карта)
        for пары in [[("A", "A")], [("A", "Иной")], [("C", "Общий")], [("A", "Общий"), ("A", "Иной")]] {
            #expect(throws: Отказ.self) { try ПубличныеИмпортыSDK.сверить(пары, с: карта) }
        }
        #expect(throws: Отказ.self) { try ПубличныеИмпортыSDK.исходник([("A", "B"), ("B", "C")]) }
    }

    @Test func согласиеЦелей() throws {
        let пары = [("Z", "B"), ("A", "C"), ("Z", "B"), ("D", "D")]
        let код = try ПубличныеИмпортыSDK.исходник(пары)
        #expect(код.hasPrefix(меткаПривязок + "\n"))
        #expect(код.contains("    \"A\": \"C\",\n    \"Z\": \"B\","))
        #expect(!код.contains("\"D\""))
        #expect(try ПубличныеИмпортыSDK.исходник(пары.reversed()) == код)
        #expect(throws: Отказ.self) { try ПубличныеИмпортыSDK.исходник(пары + [("Z", "Z")]) }
        #expect(throws: Отказ.self) { try ПубличныеИмпортыSDK.исходник([]) }
    }
}
