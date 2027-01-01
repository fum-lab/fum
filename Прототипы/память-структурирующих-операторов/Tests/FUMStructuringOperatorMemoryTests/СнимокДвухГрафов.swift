import Foundation
import Testing
@testable import FUMStructuringOperatorMemory

private func графСнимка() throws -> ПодготовленныйГрафJSON {
  var корень = URL(fileURLWithPath: #filePath)
  for _ in 0..<5 { корень.deleteLastPathComponent() }
  let путь = корень.appendingPathComponent("fuma/packages/замыкание-зависимостей/определение.json").path
  let граф = try ПодготовленныйГрафJSON(ОпределениеОператора.разобрать(КонечныйВвод.определение(путь)))
  return try #require(граф)
}

@Test func снимокДвухГрафов() throws {
  let канал = Pipe()
  let текст = "{\"выбор\":[\"е\\u0308\"],\"связи\":{}}\n"
  try канал.fileHandleForWriting.write(contentsOf: Data(текст.utf8))
  try канал.fileHandleForWriting.close()
  let граф = try графСнимка()
  let пара = try КонечныйВвод.соСнимком(канал.fileHandleForReading, граф: граф)
  let ответ = try граф.ответ(текст)
  #expect(пара.utf8.elementsEqual("[\(текст),\(ответ)]".utf8))
}

@Test func снимокДвухГрафовОтвергаетПовреждённыйВвод() throws {
  let граф = try графСнимка()
  for данные in [Data([0xFF]), Data("{},true".utf8)] {
    let канал = Pipe()
    try канал.fileHandleForWriting.write(contentsOf: данные)
    try канал.fileHandleForWriting.close()
    #expect(throws: (any Error).self) {
      try КонечныйВвод.соСнимком(канал.fileHandleForReading, граф: граф)
    }
  }
}

@Test func снимокДвухГрафовНеПропускаетОтказПромежуточного() throws {
  let канал = Pipe()
  let текст = #"{"выбор":[],"связи":{}}"#
  try канал.fileHandleForWriting.write(contentsOf: Data(текст.utf8))
  try канал.fileHandleForWriting.close()
  let граф = try графСнимка()
  _ = try граф.ответ(текст)
  // Тот же граф требует объект и отвергает пару из снимка и ответа.
  #expect(throws: (any Error).self) {
    try КонечныйВвод.соСнимком(канал.fileHandleForReading, граф: граф, промежуточные: [граф])
  }
}

@Test func снимокДвухГрафовСДополнительнымПотоком() throws {
  let канал = Pipe()
  try канал.fileHandleForWriting.write(contentsOf: Data("[1,2]\n".utf8))
  try канал.fileHandleForWriting.close()
  let вход = try КонечныйВвод.дополнить("[{},true]", из: канал.fileHandleForReading)
  #expect(вход == "[[{},true],[1,2]\n]")
}

@Test func снимокДвухГрафовСОтступамиНаГранице() throws {
  let пара = "[" + String(repeating: " ", count: 262_129) + "]"
  let канал = Pipe()
  try канал.fileHandleForWriting.write(contentsOf: Data(#"[    "а б"    ]"#.utf8))
  try канал.fileHandleForWriting.close()
  let вход = try КонечныйВвод.дополнить(пара, из: канал.fileHandleForReading)
  #expect(вход.hasSuffix(",[\"а б\"]]"))
}

@Test func снимокДвухГрафовТребуетЯвногоПодтверждения() throws {
  try КонечныйВвод.требоватьПодтверждение("true")
  for ответ in ["false", "1", "\"true\"", "[true]", "null", ""] {
    #expect(throws: ОшибкаИсполнения.self) {
      try КонечныйВвод.требоватьПодтверждение(ответ)
    }
  }
}

@Test func снимокДвухГрафовНеЧитаетДополнениеБезЦепочки() throws {
  let канал = Pipe()
  try канал.fileHandleForWriting.close()
  var чтений = 0
  #expect(throws: CocoaError.self) {
    try КонечныйВвод.исполнитьСоСнимком(канал.fileHandleForReading, пути: [], проверка: nil) {
      чтений += 1
      return nil
    }
  }
  #expect(чтений == 0)
}

@Test func снимокДвухГрафовНеПодменяетНедоступноеПравило() throws {
  enum ОтказЧтения: Error { case нетВерсии }
  let канал = Pipe()
  try канал.fileHandleForWriting.close()
  var запросы: [String] = []
  #expect(throws: ОтказЧтения.self) {
    try КонечныйВвод.исполнитьСоСнимком(
      канал.fileHandleForReading, пути: ["первый", "второй"], проверка: "приём",
      загрузка: { имя in
        запросы.append(имя)
        throw ОтказЧтения.нетВерсии
      }
    ) { Issue.record("Прочитано дополнение без правила"); return nil }
  }
  #expect(запросы == ["приём"])
}

@Test func снимокДвухГрафовДляПостроенияПланов() throws {
  let вход = #"{"contract":{"вход":"целое"},"definitions":[],"create":[["я", 9223372036854775807],["а", 2]],"cases":[{"вход":9},{"вход":10}]}"#
  let ответ = try КонечныйВвод.входДиагностики(Data(вход.utf8))
  let поля = try ОпределениеОператора.фрагментыJSON(ответ.utf8)
  let связи = try #require(поля["2"])
  let строки = try JSONDecoder().decode([[String]].self, from: Data(связи.utf8))
  #expect(строки == [["я", #"["я",9223372036854775807]"#], ["а", #"["а",2]"#]])
  #expect(поля["3"] == "\"9\"")
  #expect(throws: CocoaError.self) {
    try КонечныйВвод.входДиагностики(Data("{}".utf8))
  }
}
