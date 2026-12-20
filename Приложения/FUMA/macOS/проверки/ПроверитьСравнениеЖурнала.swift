import Foundation

@main
struct ПроверитьСравнениеЖурнала {
    static func main() throws {
        let файлы = CommandLine.arguments.dropFirst()
        precondition(файлы.count == 2)
        let отчёты = try файлы.map { try СравнениеЖурнала.прочитать(URL(fileURLWithPath: $0)) }
        precondition(отчёты[0].текст.contains("До исправления: -3"))
        precondition(отчёты[0].текст.contains("Ожидание: -2"))
        precondition(отчёты[1].текст.contains("До исправления: -17"))
        precondition(!отчёты[1].текст.contains("Ожидание"))
        let данные = #"{"вход":{"состояние":0,"ввод":true,"результат":false,"адрес":4294967297},"до":1,"после":4294967297}"#
        let пример = try СравнениеЖурнала.разобрать(Data(данные.utf8))
        precondition(пример.текст.contains("После исправления: 4294967297"))
        for строка in ["{}", данные + данные, данные.replacingOccurrences(of: "true", with: "1"),
                       данные.replacingOccurrences(of: "4294967297", with: "1.5"),
                       данные + String(repeating: " ", count: 65536)] {
            precondition((try? СравнениеЖурнала.разобрать(Data(строка.utf8))) == nil)
        }
        print("FUMA: проверен просмотр двух отчётов журнала")
    }
}
