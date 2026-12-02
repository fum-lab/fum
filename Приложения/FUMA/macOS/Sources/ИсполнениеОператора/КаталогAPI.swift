import Foundation

struct КаталогAPI: Sendable {
    enum Отказ: String, Error {
        case аргументы = "неверные-аргументы"
        case результат = "недопустимый-результат"
        case имя = "неизвестная-операция"
    }

    private struct Запись: Encodable, Sendable {
        let операция: String
        let возвращает: String
    }

    private struct Страница: Encodable {
        let всего: Int
        let функции: [Запись]
        let далее: Int?
    }

    static let общий = КаталогAPI()
    private var записи: [Запись] = []
    private var инструкции: [String: (модуль: String, код: String)] = [:]
    private var функции: [String: @Sendable ([String: String]) throws -> String] = [:]

    private init() { заполнить() }

    private static func строка<T: Encodable>(_ значение: T) throws -> String {
        let кодировщик = JSONEncoder()
        кодировщик.outputFormatting = [.sortedKeys, .withoutEscapingSlashes]
        guard let данные = try? кодировщик.encode(значение) else { throw Отказ.результат }
        return String(decoding: данные, as: UTF8.self)
    }

    mutating func добавить<each Вход: Decodable & Sendable, Выход: Encodable & Sendable>(
        _ имя: String, _ тип: String, _ выражение: String,
        _ функция: @escaping @Sendable (repeat each Вход) -> Выход
    ) {
        записи.append(Запись(операция: имя, возвращает: тип))
        инструкции[имя] = (String(имя.prefix { $0 != "." }), "    try выполнить(\"\(имя)\", \(выражение))")
        функции[имя] = { аргументы in
            let декодер = JSONDecoder()
            var номер = 0
            func взять<T: Decodable>(_ тип: T.Type) throws -> T {
                номер += 1
                guard let текст = аргументы[String(номер)],
                      let значение = try? декодер.decode(тип, from: Data(текст.utf8))
                else { throw Отказ.аргументы }
                return значение
            }
            let входы = (repeat try взять((each Вход).self))
            guard номер == аргументы.count else { throw Отказ.аргументы }
            return try Self.строка(функция(repeat each входы))
        }
    }

    /// В исходник попадают только выражения из собранных привязок.
    func перевести(_ операции: [String]) throws -> String {
        guard !операции.isEmpty else { throw Отказ.аргументы }
        var модули: Set<String> = ["Foundation", "Darwin"]
        var строки: [String] = []
        var части: [String] = []
        for (индекс, имя) in операции.enumerated() {
            guard let инструкция = инструкции[имя] else { throw Отказ.имя }
            модули.insert(инструкция.модуль)
            if индекс.isMultiple(of: 48) {
                if индекс > 0 { строки.append("}") }
                строки.append("func часть\(индекс)() throws {")
                части.append("    try часть\(индекс)()")
            }
            строки.append(инструкция.код)
        }
        let заголовок = модули.sorted().map { "import " + $0 }
        строки += ["}", "do {"] + части
        строки += ["    guard getchar() == EOF else { throw Отказ.поток }",
                   "} catch {", "    exit(2)", "}", ""]
        return (заголовок + [Self.обработчик] + строки).joined(separator: "\n")
    }

    private static let обработчик = """
    struct Запрос: Decodable {
        let id: String
        let операция: String
        let аргументы: [String: String]
    }
    struct Ответ: Encodable {
        let id: String
        let процесс = getpid()
        var результат: String?
        var ошибка: String?
    }
    enum Отказ: Error { case поток, аргументы }

    func выполнить<each Вход: Decodable, Выход: Encodable>(
        _ имя: String, _ функция: @Sendable (repeat each Вход) -> Выход
    ) throws {
        var строка = Data()
        while true {
            let байт = getchar()
            if байт == 10 { break }
            guard байт != EOF, строка.count < \(ПотокНативныхВызовов.пределСтроки) else { throw Отказ.поток }
            строка.append(UInt8(байт))
        }
        let декодер = JSONDecoder()
        let запрос = try декодер.decode(Запрос.self, from: строка)
        guard запрос.операция == имя, !запрос.id.isEmpty else { throw Отказ.поток }

        var номер = 0
        func взять<T: Decodable>(_ тип: T.Type) throws -> T {
            номер += 1
            guard let текст = запрос.аргументы[String(номер)],
                  let значение = try? декодер.decode(тип, from: Data(текст.utf8))
            else { throw Отказ.аргументы }
            return значение
        }
        let кодировщик = JSONEncoder()
        кодировщик.outputFormatting = [.sortedKeys, .withoutEscapingSlashes]
        var ответ = Ответ(id: запрос.id)
        do {
            let входы = (repeat try взять((each Вход).self))
            guard номер == запрос.аргументы.count else { throw Отказ.аргументы }
            let данные = try кодировщик.encode(функция(repeat each входы))
            ответ.результат = String(decoding: данные, as: UTF8.self)
        } catch Отказ.аргументы {
            ответ.ошибка = "неверные-аргументы"
        } catch {
            ответ.ошибка = "недопустимый-результат"
        }
        try FileHandle.standardOutput.write(contentsOf: кодировщик.encode(ответ) + Data([10]))
    }
    """

    func вызвать(_ имя: String, аргументы: [String: String]) throws -> String {
        if имя == "каталог-функций" {
            guard Set(аргументы.keys).isSubset(of: ["начало", "префикс"]),
                  let начало = Int(аргументы["начало"] ?? "0"), начало >= 0
            else { throw Отказ.аргументы }
            let префикс = аргументы["префикс"] ?? ""
            let список = префикс.isEmpty ? записи : записи.filter { $0.операция.hasPrefix(префикс) }
            guard начало <= список.count else { throw Отказ.аргументы }
            let конец = начало + min(32, список.count - начало)
            return try Self.строка(Страница(
                всего: список.count, функции: Array(список[начало..<конец]), далее: конец < список.count ? конец : nil))
        }
        guard let функция = функции[имя] else { throw Отказ.имя }
        return try функция(аргументы)
    }
}
