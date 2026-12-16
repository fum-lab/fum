import Foundation
import CryptoKit

// Отдельный стенд хранения. Запуск гостя через заглушку запрещён.
enum Машина {
    static func выполнить(_ аргументы: [String]) async throws { fatalError() }
}

@main enum ПроверкаИсторииЦикла {
    static func main() {
        do { try проверить() } catch { exit(42) }
    }

    static func проверить() throws {
        let аргументы = CommandLine.arguments
        let база = URL(fileURLWithPath: аргументы[1])
        let вход = String(repeating: "a", count: 64)
        let граф = Data("graph".utf8)
        if аргументы[2] == "save" {
            let образ = try Data(contentsOf: URL(fileURLWithPath: аргументы[3]))
            let (ключ, _) = try ПамятьЦикла.выбрать(.новый(образ), из: база, до: вход, граф: граф)
            print(try ПамятьЦикла.записатьРезультат(ключ, в: база, до: вход, после: вход, граф: граф))
        } else {
            let (_, образ) = try ПамятьЦикла.выбрать(.повтор(после: вход, запись: аргументы[3]), из: база, до: вход, граф: граф)
            try образ.write(to: URL(fileURLWithPath: аргументы[4]), options: .withoutOverwriting)
        }
    }
}
