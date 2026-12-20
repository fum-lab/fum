import Foundation

enum ЯзыкСравнения {
    case русский, английский

    init(_ предпочтения: [String]) {
        for язык in предпочтения {
            switch Locale.Language(identifier: язык).languageCode?.identifier {
            case "ru": self = .русский; return
            case "en": self = .английский; return
            default: continue
            }
        }
        self = .английский
    }

    var заголовокВыбора: String {
        self == .русский ? "Выберите пример.json из каталога проверки FUMA" :
            "Choose пример.json from your FUMA run directory"
    }
}

struct ОшибкаВходаЖурнала: Error {}

enum ОтказЖурнала: String, Error {
    case формат = "journal-format"
    case проверка = "journal-rejected"
    case версия = "journal-version"
    case расхождение = "journal-mismatch"

    func описание(_ язык: ЯзыкСравнения) -> String {
        let ru = язык == .русский
        let текст = switch self {
        case .формат:
            ru ? "Проверьте комплект ресурсов FUMA." : "Check the FUMA app resources."
        case .проверка:
            ru ? "Ни один вариант не прошёл все проверки улучшения." : "No repair passed all improvement checks."
        case .версия:
            ru ? "Для этой программы нет соответствующего перевода Swift в приложении." : "This app has no matching Swift translation for the program."
        case .расхождение:
            ru ? "Интерпретатор FUMA и Swift дали разные ответы." : "The FUMA interpreter and Swift returned different answers."
        }
        return "\(текст) [\(rawValue)]"
    }
}

struct СравнениеЖурнала: Codable {
    struct Вход: Codable {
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
        try разобрать(данныеФайла(путь))
    }

    static func данныеФайла(_ путь: URL) throws -> Data {
        let свойства = try путь.resourceValues(forKeys: [.isRegularFileKey, .isSymbolicLinkKey])
        guard путь.isFileURL, свойства.isRegularFile == true, свойства.isSymbolicLink != true else {
            throw CocoaError(.fileReadUnsupportedScheme)
        }
        let файл = try FileHandle(forReadingFrom: путь)
        defer { try? файл.close() }
        let данные = try файл.read(upToCount: предел + 1) ?? Data()
        guard данные.count <= предел else { throw CocoaError(.fileReadTooLarge) }
        return данные
    }

    static func разобрать(_ данные: Data) throws -> Self {
        guard данные.count <= предел else { throw CocoaError(.fileReadTooLarge) }
        return try JSONDecoder().decode(Self.self, from: данные)
    }

    var текст: String { текст(на: .русский) }

    func текст(на язык: ЯзыкСравнения) -> String {
        if язык == .английский {
            var строки = [
                "State: \(вход.состояние)    Address: \(вход.адрес)",
                "Input: \(вход.ввод ? "yes" : "no")    Result ready: \(вход.результат ? "yes" : "no")",
                "",
                "Before repair: \(до)",
                "After repair: \(после)"
            ]
            if let ожидание { строки.append("Expected: \(ожидание)") }
            return строки.joined(separator: "\n")
        }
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
