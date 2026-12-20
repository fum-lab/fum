import Foundation

struct СравнениеЖурнала: Decodable {
    struct Вход: Decodable {
        let состояние: Int64
        let адрес: Int64
        let ввод: Bool
        let результат: Bool
    }

    let вход: Вход
    let до: Int64
    let после: Int64
    let ожидание: Int64?

    private static let предел = 65536

    static func прочитать(_ путь: URL) throws -> Self {
        let свойства = try путь.resourceValues(forKeys: [.isRegularFileKey, .isSymbolicLinkKey])
        guard путь.isFileURL, свойства.isRegularFile == true, свойства.isSymbolicLink != true else {
            throw CocoaError(.fileReadUnsupportedScheme)
        }
        let файл = try FileHandle(forReadingFrom: путь)
        defer { try? файл.close() }
        return try разобрать(файл.read(upToCount: предел + 1) ?? Data())
    }

    static func разобрать(_ данные: Data) throws -> Self {
        guard данные.count <= предел else { throw CocoaError(.fileReadTooLarge) }
        return try JSONDecoder().decode(Self.self, from: данные)
    }

    var текст: String {
        var строки = [
            "Состояние: \(вход.состояние)    Адрес: \(вход.адрес)",
            "Ввод: \(вход.ввод ? "да" : "нет")    Результат готов: \(вход.результат ? "да" : "нет")",
            "",
            "До исправления: \(до)",
            "После исправления: \(после)"
        ]
        if let ожидание { строки.append("Ожидание: \(ожидание)") }
        return строки.joined(separator: "\n")
    }
}
