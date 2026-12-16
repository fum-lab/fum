import Foundation
import Testing
@testable import ПланировщикПроцессов

@Test func покрытиеШагов() throws {
    let строка = "| [FUM-STEP-0237](шаг.md) | Частично покрыто | [архив](issues-01.json)"
    let остаток = строка + " Остаток [разбор](issues-02.json) |"
    try проверитьПокрытиеШагов(остаток, задачи: ["issues-02"])
    for запись in [строка + " |", остаток, остаток + "\n" + строка + " |"] {
        #expect(throws: Отказ.self) { try проверитьПокрытиеШагов(запись, задачи: ["issues-01"]) }
    }
    try проверитьПокрытиеШагов(строка.replacingOccurrences(of: "Частично покрыто", with: "Принято") + " |", задачи: [])
}
