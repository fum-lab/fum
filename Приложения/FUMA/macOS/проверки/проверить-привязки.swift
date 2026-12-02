import Darwin
import Foundation

struct Ответ: Decodable {
    let id: String
    let процесс: Int32
    let результат: String?
    let ошибка: String?
}
struct Запись: Decodable {
    let операция: String
    let возвращает: String
}
struct Страница: Decodable {
    let всего: Int
    let функции: [Запись]
    let далее: Int?
}
struct Отказ: Error { let причина: String }

func ширина(_ тип: String) -> Int {
    if тип.hasPrefix("SIMD") { return Int(тип.dropFirst(4).prefix(while: \.isNumber)) ?? 1 }
    if тип.hasPrefix("simd_") { return Int(тип.filter(\.isNumber)) ?? 1 }
    return 1
}

func проверить(_ путь: String) throws {
    let процесс = Process()
    let вход = Pipe(), выход = Pipe()
    процесс.executableURL = URL(fileURLWithPath: путь)
    процесс.arguments = ["--поток-нативных-вызовов"]
    процесс.environment = ["PATH": "/usr/bin:/bin"]
    процесс.standardInput = вход
    процесс.standardOutput = выход
    try процесс.run()
    defer { if процесс.isRunning { процесс.terminate() } }

    var номер = 0
    func вызов(_ имя: String, _ аргументы: [String: String] = [:], ошибка: String? = nil) throws -> String {
        номер += 1
        let запрос: [String: Any] = ["id": String(номер), "операция": имя, "аргументы": аргументы]
        let данные = try JSONSerialization.data(withJSONObject: запрос)
        try вход.fileHandleForWriting.write(contentsOf: данные + Data([10]))
        let канал = выход.fileHandleForReading
        var строка = Data()
        var готовность = pollfd(fd: канал.fileDescriptor, events: Int16(POLLIN), revents: 0)
        repeat {
            guard poll(&готовность, 1, 10000) > 0 else { throw Отказ(причина: имя) }
            let часть = канал.availableData
            guard !часть.isEmpty, строка.count + часть.count <= 65536 else { throw Отказ(причина: имя) }
            строка.append(часть)
        } while строка.last != 10
        let ответ = try JSONDecoder().decode(Ответ.self, from: строка)
        guard ответ.id == String(номер), ответ.процесс == процесс.processIdentifier,
              ответ.ошибка == ошибка, (ответ.результат == nil) == (ошибка != nil)
        else { throw Отказ(причина: "\(имя) \(ответ.ошибка ?? "неожиданный ответ")") }
        return ответ.результат ?? ""
    }

    var записи: [Запись] = []
    repeat {
        let текст = try вызов("каталог-функций", ["начало": String(записи.count)])
        let страница = try JSONDecoder().decode(Страница.self, from: Data(текст.utf8))
        записи += страница.функции
        guard страница.всего == 2006, (1...32).contains(страница.функции.count),
              записи.count <= страница.всего,
              страница.далее == (записи.count < страница.всего ? записи.count : nil)
        else { throw Отказ(причина: "Состав каталога изменился") }
        if страница.далее == nil { break }
    } while true
    let ключи = записи.map(\.операция)
    let часы = "Darwin.mach_continuous_time()"
    guard ключи == Set(ключи).sorted(), ключи.first == часы,
          ключи.dropFirst().allSatisfy({ $0.hasPrefix("simd.") })
    else { throw Отказ(причина: "Неожиданная функция или порядок") }

    let до = mach_continuous_time()
    guard let такты = UInt64(try вызов(часы)), (до...mach_continuous_time()).contains(такты)
    else { throw Отказ(причина: часы) }

    for запись in записи.dropFirst() {
        let имя = запись.операция
        let типы = имя.drop(while: { $0 != "(" }).dropFirst().dropLast().split(separator: ",")
        var аргументы: [String: String] = [:]
        for (индекс, тип) in типы.enumerated() {
            let длина = ширина(String(тип))
            let дробь = ["float", "double", "half"].contains { тип.lowercased().contains($0) }
            let число = дробь && !имя.contains("acosh") ? String(Double(индекс + 1) / 8) : String(индекс + 2)
            аргументы[String(индекс + 1)] = длина == 1
                ? число : "[" + Array(repeating: число, count: длина).joined(separator: ",") + "]"
        }
        let текст = try вызов(имя, аргументы)
        let значение = try JSONSerialization.jsonObject(with: Data(текст.utf8), options: .fragmentsAllowed)
        let длина = ширина(запись.возвращает)
        guard длина == 1 ? значение is NSNumber : (значение as? [NSNumber])?.count == длина
        else { throw Отказ(причина: имя) }
    }
    let скалярное = "simd.dot(SIMD3<Float>,SIMD3<Float>)"
    _ = try вызов(скалярное, ["1":"[1,2]", "2":"[4,5,6]"], ошибка: "неверные-аргументы")
    guard try вызов(скалярное, ["1":"[1,2,3]", "2":"[4,5,6]"]) == "32",
          try вызов("тип-содержимого", ["расширение":"png"]) == "image/png"
    else { throw Отказ(причина: "Контрольные значения") }
    try вход.fileHandleForWriting.close()
    процесс.waitUntilExit()
    guard процесс.terminationStatus == 0 else { throw Отказ(причина: "Завершение процесса") }
    let имена = Set(ключи.map { $0.prefix(while: { $0 != "(" }) })
    print("Сигнатур \(ключи.count), имён \(имена.count), ответов \(номер), PID \(процесс.processIdentifier)")
}

do {
    guard CommandLine.arguments.count == 2 else { throw Отказ(причина: "Укажите путь к программе fum") }
    try проверить(CommandLine.arguments[1])
} catch {
    print(error)
    exit(1)
}
