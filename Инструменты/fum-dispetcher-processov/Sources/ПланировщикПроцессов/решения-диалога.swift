import Foundation

// Нумерация непустых строк сохраняет повторные реплики и не зависит от пунктуации.
package func проверитьРешенияДиалога(запрос: String, отчёт: String, допустима: (String) -> Bool) throws {
    func строки(_ текст: String) -> [String] {
        текст.split(whereSeparator: \.isNewline).map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
    }
    var вход = строки(запрос)
    if вход.last == "<!-- FUM-MD-RECENCY:END -->", let i = вход.lastIndex(of: "<!-- FUM-MD-RECENCY:BEGIN -->") {
        вход.removeSubrange(i...)
    }
    let вывод = строки(отчёт)
    let раздел = "## Решения по обращениям"
    guard !вход.isEmpty, let i = вывод.firstIndex(of: раздел), i == вывод.lastIndex(of: раздел)
    else { throw Отказ.нужныРешенияДиалога }
    let решения = вывод.dropFirst(i + 1).prefix { !$0.hasPrefix("## ") && !$0.hasPrefix("<!--") }
    guard решения.count == вход.count else { throw Отказ.нужныРешенияДиалога }
    for (номер, строка) in решения.enumerated() {
        let части = строка.split(whereSeparator: \.isWhitespace)
        guard части.count >= 3, части[0] == String(номер + 1), допустима(String(части[1]))
        else { throw Отказ.нужныРешенияДиалога }
    }
}

extension Планировщик {
    package func проверитьСвязиДиалога(запрос: String, отчёт: String) throws {
        try проверитьОхват(отчёт)
        try проверитьРешенияДиалога(запрос: запрос, отчёт: отчёт) { ссылка in
            процессы.contains {
                $0.блок.вид == .задача && ссылка == "\($0.блок.номерПроцесса)@\($0.блок.ревизия)"
            }
        }
    }
}
