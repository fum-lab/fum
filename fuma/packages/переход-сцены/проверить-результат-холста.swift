import Foundation
import FUMStructuringOperatorMemory

struct Ресурс: Codable, Equatable {
    let адрес: String
    let формат: String
}
struct Предложение: Codable {
    let основание: Int64
    let запрос: Int64
    let ресурс: Ресурс
}
struct Вход: Encodable {
    let текущаяРедакцияХолста: Int64
    let текущаяРедакцияЗапроса: Int64
    let предложение: Предложение
}
struct Ответ: Decodable, Equatable {
    var редакция: Int64? = nil
    var основание: Int64? = nil
    var запрос: Int64? = nil
    var ресурс: Ресурс? = nil
    var отказ: String? = nil
}

enum Ошибка: Error { case аргументы, ответ(Int), перевод }

let аргументы = CommandLine.arguments
guard (2...3).contains(аргументы.count) else { throw Ошибка.аргументы }
let определение = try ОпределениеОператора.разобрать(Data(contentsOf: URL(filePath: аргументы[1])))
let текст = Ресурс(адрес: "память/100", формат: "text/plain")
func вход(_ холст: Int64, _ запрос: Int64, основание: Int64 = 3, версия: Int64 = 8,
          ресурс: Ресурс = текст) -> Вход {
    Вход(текущаяРедакцияХолста: холст, текущаяРедакцияЗапроса: запрос,
         предложение: Предложение(основание: основание, запрос: версия, ресурс: ресурс))
}
let форматы = ["text/plain", "image/png", "video/mp4", "audio/flac", "model/gltf-binary", "application/vnd.fum.test"]
var случаи: [(Вход, Ответ)] = форматы.enumerated().map { индекс, формат in
    let ресурс = Ресурс(адрес: "память/\(100 + индекс)", формат: формат)
    return (вход(3, 8, ресурс: ресурс), Ответ(редакция: 4, основание: 3, запрос: 8, ресурс: ресурс))
}
случаи += [
    (вход(0, 0, основание: 0, версия: 0), Ответ(редакция: 1, основание: 0, запрос: 0, ресурс: текст)),
    (вход(3, 9), Ответ(отказ: "устаревший-запрос")),
    (вход(3, 7), Ответ(отказ: "неизвестный-запрос")),
    (вход(4, 8), Ответ(отказ: "расхождение-редакции-холста")),
    (вход(3, -1), Ответ(отказ: "неверная-редакция-запроса")),
    (вход(-1, 8), Ответ(отказ: "неверная-редакция-холста")),
    (вход(.max, 8, основание: .max), Ответ(отказ: "переполнение-редакции")),
    (вход(.max - 1, 8, основание: .max - 1), Ответ(редакция: .max, основание: .max - 1, запрос: 8, ресурс: текст)),
    (вход(3, 8, ресурс: Ресурс(адрес: "", формат: текст.формат)), Ответ(отказ: "пустой-адрес-ресурса")),
    (вход(3, 8, ресурс: Ресурс(адрес: текст.адрес, формат: "")), Ответ(отказ: "пустой-формат-ресурса")),
]

let кодировщик = JSONEncoder()
кодировщик.outputFormatting = [.sortedKeys]
let декодировщик = JSONDecoder()
let входы = try случаи.map { String(decoding: try кодировщик.encode($0.0), as: UTF8.self) }
let ответы = try zip(входы, случаи).enumerated().map { индекс, пара in
    let (вход, случай) = пара
    let наблюдение = try AutomationExecutor.выполнить(определение, вход: .текст(вход))
    guard case .текст(let ответ) = наблюдение.результат,
          try декодировщик.decode(Ответ.self, from: Data(ответ.utf8)) == случай.1
    else { throw Ошибка.ответ(индекс) }
    return ответ
}

if аргументы.count == 3 {
    let процесс = Process()
    процесс.executableURL = URL(filePath: аргументы[2])
    let stdin = Pipe(), stdout = Pipe()
    процесс.standardInput = stdin
    процесс.standardOutput = stdout
    try процесс.run()
    try stdin.fileHandleForWriting.write(contentsOf: кодировщик.encode(входы))
    try stdin.fileHandleForWriting.close()
    let вывод = stdout.fileHandleForReading.readDataToEndOfFile()
    процесс.waitUntilExit()
    guard процесс.terminationStatus == 0,
          try декодировщик.decode([String].self, from: вывод) == ответы
    else { throw Ошибка.перевод }
    print("Скомпилированный Swift побайтно совпал с интерпретатором.")
}
print("Проверок перехода результата холста: \(случаи.count).")
