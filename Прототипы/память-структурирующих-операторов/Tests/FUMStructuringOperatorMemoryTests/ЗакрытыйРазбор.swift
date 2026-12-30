import Foundation
import Testing
@testable import FUMStructuringOperatorMemory

// Только для старых тестов с ограниченными по глубине образцами.
extension ВводТекстаFUMA {
    static func узел(_ данные: Data) throws -> УзелОпределения {
        try прочитатьВход(данные).корень
    }
}

extension РазборОпределения {
  mutating func разобрать() throws(ОшибкаИсполнения) -> УзелОпределения {
    var удержание = УдержаниеКонтейнеровJSON()
    defer { удержание.освободить() }
    return try разобрать(удержание: &удержание)
  }
}

@Suite struct ПроверкиЗакрытогоРазбора {
  @Test func границаКодировщикаFoundation() throws {
    let глубина = 513
    var узел = УзелОпределения.целое(7)
    for _ in 0..<глубина { узел = .массив([узел]) }
    let текст = String(repeating: "[", count: глубина) + "7" + String(repeating: "]", count: глубина)
    #expect(try каноническиеДанные(узел) == Data(текст.utf8))
  }

  @Test func байтыКаноническогоJSON() throws {
    let управление = String(decoding: UInt8(0)...31, as: UTF8.self)
    let узел: УзелОпределения = .объект([
      "e\u{301}": .строка(управление + "\"\\/🌨\u{2028}\u{2029}"),
      "f": .массив([.целое(.min), .целое(.max), .логическое(true), .логическое(false), .пусто]),
      "a2": .массив([]), "a10": .объект([:]), "ё": .строка("е\u{308}"),
      "\u{E000}": .целое(0), "🚀": .целое(1), "A": .строка("/"), "a": .пусто,
    ])
    let байты = байтыЗакрытогоJSON(узел)
    let кодировщик = JSONEncoder()
    кодировщик.outputFormatting = [.sortedKeys, .withoutEscapingSlashes]
    let образец = try кодировщик.encode(узел)
    #expect(try каноническиеДанные(узел) == образец)
    #expect(байты == Array(образец))
    var разбор = try РазборОпределения(байты, входJSON: true)
    #expect(try разбор.разобрать() == узел)
  }

  @Test func строкиИзБайтов() throws {
    let источник = #""С\u043D\u0435\u0433\uD83C\uDF28\n\t\/\\""#
    var разбор = try РазборОпределения(Array(источник.utf8))
    #expect(try разбор.разобрать() == .строка("Снег🌨\n\t/\\"))
  }

  @Test(arguments: [#""\uD800""#, #""\uDC00""#, #""\uD800\u0041""#, #""\u12x4""#, #""\v""#])
  func повреждённыеЭкранирования(_ источник: String) throws {
    var разбор = try РазборОпределения(Array(источник.utf8))
    let ошибка = #expect(throws: ОшибкаИсполнения.self) { try разбор.разобрать() }
    #expect(ошибка?.код == "схема")
    #expect(ошибка?.позицияБайта == источник.utf8.count)
  }

  @Test func повреждённыйUTF8() {
    let ошибка = #expect(throws: ОшибкаИсполнения.self) {
      try РазборОпределения([34, 0xc0, 0x80, 34] as [UInt8])
    }
    #expect(ошибка?.код == "схема")
  }
}
