import Foundation
import FUMStructuringOperatorMemory

struct Нажатие: Encodable {
    let адресЭлемента = "toggle"
    let адресНажатия: String
    let редакцияСцены: Int64
    let редакцияНажатия: Int64
    let поверхностьДоступна: Int

    init(_ текущая: Int64, _ запрошенная: Int64, адрес: String = "toggle", поверхность: Int = 1) {
        адресНажатия = адрес
        редакцияСцены = текущая
        редакцияНажатия = запрошенная
        поверхностьДоступна = поверхность
    }
}

enum ОтказПроверки: Error {
    case аргументы, типОтвета, ожидания, отказПеревода, различиеПеревода
}

let аргументы = CommandLine.arguments
guard (2...3).contains(аргументы.count) else { throw ОтказПроверки.аргументы }
let определение = try ОпределениеОператора.разобрать(Data(contentsOf: URL(filePath: аргументы[1])))
let векторы: [(Нажатие, Int64)] = [
    (.init(7, 7), 8),
    (.init(8, 7), -1),
    (.init(7, 7, адрес: "outside"), -1),
    (.init(7, 7, поверхность: 0), -1),
    (.init(-1, -1), -1),
    (.init(.max, .max), -1),
    (.init(.max - 1, .max - 1), .max),
]
let кодировщик = JSONEncoder()
кодировщик.outputFormatting = [.sortedKeys]
let входы = try векторы.map {
    String(decoding: try кодировщик.encode($0.0), as: UTF8.self)
}
let ответы = try входы.map { вход in
    let выполнение = try AutomationExecutor.выполнить(определение, вход: .текст(вход))
    guard case .текст(let ответ) = выполнение.результат else { throw ОтказПроверки.типОтвета }
    return ответ
}
let наблюдения = try ответы.map { try JSONDecoder().decode(Int64.self, from: Data($0.utf8)) }
guard наблюдения == векторы.map({ $0.1 }) else { throw ОтказПроверки.ожидания }

if аргументы.count == 3 {
    let процесс = Process()
    процесс.executableURL = URL(filePath: аргументы[2])
    let вход = Pipe()
    let выход = Pipe()
    процесс.standardInput = вход
    процесс.standardOutput = выход
    try процесс.run()
    try вход.fileHandleForWriting.write(contentsOf: кодировщик.encode(входы))
    try вход.fileHandleForWriting.close()
    let данные = выход.fileHandleForReading.readDataToEndOfFile()
    процесс.waitUntilExit()
    guard процесс.terminationReason == .exit, процесс.terminationStatus == 0
    else { throw ОтказПроверки.отказПеревода }
    guard try JSONDecoder().decode([String].self, from: данные) == ответы
    else { throw ОтказПроверки.различиеПеревода }
    print("Скомпилированный Swift побайтно совпал с интерпретатором.")
}
print("Семь проверок перехода сцены прошли.")
