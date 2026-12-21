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
    let ответ = try сборка.выполнить(определение, вход, пределы: предел)
    #expect(ответ.utf8.elementsEqual(("значение\n" + ожидание + "\n").utf8))
  }
}
