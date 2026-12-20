import Foundation

@main
struct ПроверитьПримерЖурнала {
    static func main() throws {
        let каталог = URL(fileURLWithPath: CommandLine.arguments[1])
        let эталон = try СравнениеЖурнала.прочитать(URL(fileURLWithPath: CommandLine.arguments[2]))
        let пример = try ПримерЖурнала.выполнить(каталог)
        precondition(пример.текст == эталон.текст)
        let нулевой = try ПримерЖурнала.выполнить(каталог, ["-17", "0"])
        precondition(нулевой.вход.адрес == 0 && нулевой.до == -17 && нулевой.после == -2)
        let другой = try ПримерЖурнала.выполнить(каталог, ["-17", "41"])
        precondition(другой.вход.адрес == 41 && другой.до == -17 && другой.после == -2)
        precondition((try? ПримерЖурнала.выполнить(каталог.appendingPathComponent("нет-ресурсов"))) == nil)
        print("FUMA: пример редактора совпал с консолью")
    }
}
