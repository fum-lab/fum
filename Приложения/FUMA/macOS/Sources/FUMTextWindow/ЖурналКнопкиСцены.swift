import КонтейнерНаблюдений
import CryptoKit
import Foundation
import ИсторияВерсий

struct НажатиеКнопкиСцены: Codable {
    let адресЭлемента: String
    let адресНажатия: String
    let редакцияСцены: Int
    let редакцияНажатия: Int
    let поверхностьДоступна: Int
}

@MainActor
final class ЖурналКнопкиСцены {
    private static let тип = "fum.нажатие-кнопки-сцены"
    private let сегмент: Сегмент
    private let спецификация: Data

    private struct Переход: Codable {
        let вход: НажатиеКнопкиСцены
        let итог: Int
    }

    init(архив: URL, снимок: Data, граф: Data) throws {
        let каталог = архив.appending(path: "СобытияКнопкиСцены", directoryHint: .isDirectory)
        do {
            try FileManager.default.createDirectory(at: каталог, withIntermediateDirectories: false)
        } catch CocoaError.fileWriteFileExists {
            // Сегмент сам проверяет тип каталога и берёт эксклюзивный замок.
        }
        сегмент = try Сегмент(кореньДанных: каталог, запись: true)
        спецификация = Data(SHA256.hash(data: снимок)) + Data(SHA256.hash(data: граф))
    }

    func восстановить(адрес: String, вычислить: (НажатиеКнопкиСцены) throws -> Int) throws -> Int {
        var редакция = 0
        for квитанция in сегмент.записи {
            let описание = квитанция.описание
            guard описание.тип == Self.тип, описание.версияСхемы == 1,
                  описание.спецификация == спецификация else { throw ОтказИстории.несовместимыйСегмент }
            let данные = try сегмент.извлечь(описание.идентификатор)
            let переход = try JSONDecoder().decode(Переход.self, from: данные)
            guard переход.вход.адресЭлемента == адрес, переход.вход.редакцияСцены == редакция,
                  переход.итог >= 0, try вычислить(переход.вход) == переход.итог
            else { throw ОтказИстории.несовместимыйСегмент }
            редакция = переход.итог
        }
        return редакция
    }

    func добавить(_ вход: НажатиеКнопкиСцены, итог: Int) throws {
        let описание = ОписаниеНаблюдения(идентификатор: UUID().uuidString, тип: Self.тип,
            версияСхемы: 1, источник: "fum-text-window/scene",
            время: ISO8601DateFormatter().string(from: Date()), спецификация: спецификация)
        _ = try сегмент.добавить(описание, данные: JSONEncoder().encode(Переход(вход: вход, итог: итог)))
    }
}
