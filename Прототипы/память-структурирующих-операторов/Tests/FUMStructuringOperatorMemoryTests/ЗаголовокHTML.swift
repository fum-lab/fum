import Foundation
import Testing

@testable import FUMStructuringOperatorMemory

@Test func заголовокHTMLСовпадаетВГрафеИSwift() throws {
  let пакет = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
    .deletingLastPathComponent().deletingLastPathComponent()
  let источник = пакет.deletingLastPathComponent().deletingLastPathComponent()
    .appendingPathComponent("fuma/packages/браузер/заголовок.fuma")
  let определение = try ОпределениеОператора.разобрать(Data(contentsOf: источник))
  let сборка = try КомпиляцияГрафаДляПроверки(пакет: пакет)
  for (вход, ожидание) in [
    (#"[0,[["title","&#65;&#x451;&#X1F600;&#x80;&#38;lt;"],["/title",""]]]"#, #"[4,["Aё😀€&lt;"]]"#),
    (#"[0,[["title","&#0;&#xD800;&#99999999999999999999;"],["/title",""]]]"#, #"[4,["���"]]"#),
    (#"[0,[["title","ё &amp; 😀&amp;lt;"],["/title",""]]]"#, #"[4,["ё & 😀&lt;"]]"#),
    (#"[2,[["title","&lt;"],["/title",""]]]"#, "[2,[]]"),
    (#"[0,[["title",""],["/title",""]]]"#, #"[4,[""]]"#)
  ] {
    let шаг = try AutomationExecutor.выполнить(определение, вход: .текст(вход))
    #expect(шаг.результат.исходныеБайты == Data(ожидание.utf8))
    let предел = ПределыИсполнения(операций: шаг.выполненоОпераций)
    let программа = try #require(try ПодготовленныйГрафJSON(определение))
    let быстрый = try программа.ответ(вход, пределы: предел)
    #expect(быстрый.utf8.elementsEqual(ожидание.utf8))
    #expect(throws: ОшибкаИсполнения.self) {
      try программа.ответ(вход, пределы: .init(операций: шаг.выполненоОпераций - 1))
    }
    let ответ = try сборка.выполнить(определение, вход, пределы: предел)
    #expect(ответ.utf8.elementsEqual(("значение\n" + ожидание + "\n").utf8))
  }
}

@Test func сверкаПовтораПоБайтамFUMA() throws {
  let пакет = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
    .deletingLastPathComponent().deletingLastPathComponent()
  let источник = пакет.deletingLastPathComponent().deletingLastPathComponent()
    .appendingPathComponent("fuma/packages/внимание/сверить-повтор.fuma")
  let определение = try ОпределениеОператора.разобрать(Data(contentsOf: источник))
  let программа = try #require(try ПодготовленныйГрафJSON(определение))
  let сборка = try КомпиляцияГрафаДляПроверки(пакет: пакет)
  let примеры = пакет.deletingLastPathComponent().deletingLastPathComponent()
    .appendingPathComponent("Приложения/FUMA/Симуляторы/ARM64/повтор-памяти.json")
  let набор = try #require(JSONSerialization.jsonObject(with: Data(contentsOf: примеры)) as? [[String: Any]])
  #expect(набор.count == 13)
  for пример in набор {
    let данные = try JSONSerialization.data(withJSONObject: try #require(пример["вход"]))
    let вход = String(decoding: данные, as: UTF8.self)
    if пример["отказ"] != nil {
      #expect(throws: ОшибкаИсполнения.self) { try программа.ответ(вход) }
      continue
    }
    let ответ = String(try #require(пример["ожидание"] as? Int))
    #expect(try программа.ответ(вход) == ответ)
    let шаг = try AutomationExecutor.выполнить(определение, вход: .текст(вход))
    #expect(шаг.результат.исходныеБайты == Data(ответ.utf8))
    #expect(try сборка.выполнить(определение, вход, пределы: .init()) == "значение\n" + ответ + "\n")
  }
  let заголовок = try ОпределениеОператора.разобрать(Data(contentsOf:
    источник.deletingLastPathComponent().deletingLastPathComponent().appendingPathComponent("браузер/заголовок.fuma")))
  let повтор = try #require(try ПодготовленныйГрафJSON(заголовок))
  let результат = try повтор.ответ(#"[0,[["title","A"],["/title",""]]]"#)
  let байты = результат.utf8.map(String.init).joined(separator: ",")
  let адрес = "[4294967295,4294967295]"
  let снимок = "[[\(адрес)],[[\(адрес),[91,52,44,91,34,65,34,93,93]]],[[\(адрес),[\(байты)]]]]"
  #expect(try программа.ответ(снимок) == "1")
}
