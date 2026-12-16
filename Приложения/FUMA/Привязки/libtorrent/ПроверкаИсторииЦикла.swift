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
        if аргументы[2] == "domain" {
            let исполнитель = try Data(contentsOf: URL(fileURLWithPath: аргументы[3]))
            for i in 0..<64 {
                let ответ = try await ЦиклВыпуска.общий.итог(Data(правилоПовтора), проверка: исполнитель,
                    вид: UInt8(i / 32), код: UInt8(i / 8 % 4), ожидание: UInt8(i / 2 % 4), совпадение: i % 2 == 1)
                print("FUMA:DOMAIN:\(ответ ? 1 : 0)")
            }
            return
        }
        if аргументы[2] == "decision" {
            let шаг = try ПамятьЦикла.восстановить(аргументы[3], из: база)
            let образ = try Data(contentsOf: URL(fileURLWithPath: аргументы[5]))
            _ = try await ЦиклВыпуска.общий.решение(граф: шаг.граф, память: база, строка: 0,
                столбец: аргументы.count == 7 ? 1 : 2, до: шаг.до, после: шаг.после, событие: аргументы[3], проверка: образ)
            return
        }
        if аргументы[2] == "verify" {
            let принято = try await ЦиклВыпуска.общий.повторитьРешение(аргументы[3], из: база)
            guard принято == (аргументы.count == 5) else { throw ПамятьЦикла.Отказ.история }
            return
        }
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
