// @generated FUMA | Правьте fuma/packages/привязки-ctline/определение.json.
#if FUMA_CTLINE
import CoreText
import Foundation

extension КаталогAPI {
    mutating func подключитьCTLine() {
        добавить("FUMA.границыСтроки(String,Double)", "[[Double]]", #"""
{ (текст: String, размер: Double) throws -> [[Double]] in
    guard (1...512).contains(размер), текст.utf16.count <= 4096,
          !текст.contains(where: { $0.isNewline }) else { throw NSError(domain: "FUMA.CTLine", code: 1) }
    if текст.isEmpty { return [[0, 0, 0]] }
    guard let шрифт = CTFontCreateUIFontForLanguage(.system, CGFloat(размер), nil) else {
        throw NSError(domain: "FUMA.CTLine", code: 2)
    }
    let ключ = NSAttributedString.Key(kCTFontAttributeName as String)
    let строка = CTLineCreateWithAttributedString(NSAttributedString(
        string: текст, attributes: [ключ: шрифт]) as CFAttributedString)
    var границы = [0]
    var позиция = 0
    for знак in текст {
        позиция += String(знак).utf16.count
        границы.append(позиция)
    }
    return границы.map { индекс in
        var вторая: CGFloat = 0
        let первая = CTLineGetOffsetForStringIndex(строка, индекс, &вторая)
        return [Double(индекс), Double(первая), Double(вторая)]
    }
} as @Sendable (String, Double) throws -> [[Double]]
"""#, { (текст: String, размер: Double) throws -> [[Double]] in
    guard (1...512).contains(размер), текст.utf16.count <= 4096,
          !текст.contains(where: { $0.isNewline }) else { throw NSError(domain: "FUMA.CTLine", code: 1) }
    if текст.isEmpty { return [[0, 0, 0]] }
    guard let шрифт = CTFontCreateUIFontForLanguage(.system, CGFloat(размер), nil) else {
        throw NSError(domain: "FUMA.CTLine", code: 2)
    }
    let ключ = NSAttributedString.Key(kCTFontAttributeName as String)
    let строка = CTLineCreateWithAttributedString(NSAttributedString(
        string: текст, attributes: [ключ: шрифт]) as CFAttributedString)
    var границы = [0]
    var позиция = 0
    for знак in текст {
        позиция += String(знак).utf16.count
        границы.append(позиция)
    }
    return границы.map { индекс in
        var вторая: CGFloat = 0
        let первая = CTLineGetOffsetForStringIndex(строка, индекс, &вторая)
        return [Double(индекс), Double(первая), Double(вторая)]
    }
} as @Sendable (String, Double) throws -> [[Double]], импорт: "CoreText")
    }
}
#endif
