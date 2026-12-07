import Foundation
import Testing

@testable import FUMStructuringOperatorMemory

@Test func литералыSwiftИзСкаляровВыпускаетFUMA() throws {
  let пакет = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
    .deletingLastPathComponent().deletingLastPathComponent()
  let источник = пакет.deletingLastPathComponent().deletingLastPathComponent()
    .appendingPathComponent("fuma/packages/ограниченный-свифт-литерал/литерал-из-скаляров.json")
  let определение = try ОпределениеОператора.разобрать(Data(contentsOf: источник))

  func выпустить(_ вход: String, пределы: ПределыИсполнения = .init()) throws -> String {
    let наблюдение = try AutomationExecutor.выполнить(определение, вход: .текст(вход), пределы: пределы)
    guard case .текст(let json) = наблюдение.результат else {
      throw ОшибкаИсполнения("проверка-Swift", "Нужен JSON-литерал")
    }
    return try JSONDecoder().decode(String.self, from: Data(json.utf8))
  }

  let пустой = try выпустить("[]")
  let скаляры = "[0,10,34,92,65,101,769,55295,57344,128578,1114111]"
  let литерал = try выпустить(скаляры)
  #expect(пустой == #""""#)
  #expect(литерал == #""\u{000000}\u{00000a}\u{000022}\u{00005c}\u{000041}\u{000065}\u{000301}\u{00d7ff}\u{00e000}\u{01f642}\u{10ffff}""#)

  let сборка = try КомпиляцияГрафаДляПроверки(пакет: пакет)
  let вывод = try сборка.выполнить(
    исходник: "let литералы = [\(пустой), \(литерал)]\n",
    запуск: """
    for строка in литералы {
      print(строка.unicodeScalars.map { String($0.value) }.joined(separator: ","))
    }
    """,
    аргументы: [])
  #expect(Data(вывод.utf8) == Data(("\n" + скаляры.dropFirst().dropLast() + "\n").utf8))

  for вход in ["[-1]", "[55296]", "[57343]", "[1114112]", #"["42"]"#, "{}"] {
    #expect(throws: ОшибкаИсполнения.self) { try выпустить(вход) }
  }
  #expect(throws: ОшибкаИсполнения.self) {
    try выпустить(скаляры, пределы: .init(операций: 1))
  }
}
