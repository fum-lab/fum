import Testing
@testable import FUMStructuringOperatorMemory

@Suite struct ПроверкиЗакрытогоРазбора {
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
