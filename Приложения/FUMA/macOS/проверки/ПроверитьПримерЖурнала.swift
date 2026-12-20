import Foundation

@main
struct ПроверитьПримерЖурнала {
    static func main() throws {
        let каталог = URL(fileURLWithPath: CommandLine.arguments[1])
        let эталон = try СравнениеЖурнала.прочитать(URL(fileURLWithPath: CommandLine.arguments[2]))
        let пример = try ПримерЖурнала.выполнить(каталог)
        precondition(пример.текст == эталон.текст)
        precondition((try? ПримерЖурнала.выполнить(каталог.appendingPathComponent("нет-ресурсов"))) == nil)
        print("FUMA: пример редактора совпал с консолью")
    }
}
