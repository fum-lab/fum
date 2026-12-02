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
    private var функции: [String: @Sendable ([String: String]) throws -> String] = [:]

    private init() { заполнить() }

    private static func строка<T: Encodable>(_ значение: T) throws -> String {
        let кодировщик = JSONEncoder()
        кодировщик.outputFormatting = [.sortedKeys, .withoutEscapingSlashes]
        guard let данные = try? кодировщик.encode(значение) else { throw Отказ.результат }
        return String(decoding: данные, as: UTF8.self)
    }

    mutating func добавить<each Вход: Decodable & Sendable, Выход: Encodable & Sendable>(
        _ имя: String, _ тип: String, _ функция: @escaping @Sendable (repeat each Вход) -> Выход
    ) {
        записи.append(Запись(операция: имя, возвращает: тип))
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
