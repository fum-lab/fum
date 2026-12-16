import Foundation
import CryptoKit

// В стенде используется отдельный подписанный запускатель Apple VM.
enum Машина {
    static func выполнить(_ аргументы: [String]) async throws {
        let процесс = Process()
        процесс.executableURL = URL(fileURLWithPath: CommandLine.arguments[4])
        процесс.arguments = аргументы
        try процесс.run()
        процесс.waitUntilExit()
        guard процесс.terminationStatus == 0 else { throw ПамятьЦикла.Отказ.история }
    }
}

@main enum ПроверкаИсторииЦикла {
    static func main() async {
        do { try await проверить() } catch { exit(42) }
    }

    static func проверить() async throws {
        let аргументы = CommandLine.arguments
        let база = URL(fileURLWithPath: аргументы[1])
        if аргументы[2] == "event" {
            func файл(_ i: Int) throws -> Data { try Data(contentsOf: URL(fileURLWithPath: аргументы[i])) }
            let диск = try файл(4)
            let программа = try файл(5)
            let до = SHA256.hash(data: диск).map { String(format: "%02x", $0) }.joined()
            let (ключ, _) = try ПамятьЦикла.выбрать(.новый(файл(3)), из: база, до: до, граф: программа)
            print(try ПамятьЦикла.событие(ключ, в: база, вход: диск, выход: файл(6), граф: программа))
            return
        }
        if аргументы[2] == "replay" {
            try await ЦиклВыпуска.общий.повторить(аргументы[3], из: база)
            return
        }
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
