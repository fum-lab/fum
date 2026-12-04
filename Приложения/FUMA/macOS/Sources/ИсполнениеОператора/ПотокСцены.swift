#if FUMA_MACOS
import Foundation

struct ВыполненныйВызовСцены: Codable {
    let шаг: ШагСобытияFUMA
    let ответ: String
}

@MainActor struct ВыполнениеВызововСцены {
    let записывать: Bool
    private(set) var вызовы: [ВыполненныйВызовСцены] = []

    mutating func вызвать(_ шаг: ШагСобытияFUMA, память: inout ПамятьAPI) async throws -> String {
        let ответ = try await КаталогAPI.общий.вызвать(шаг.операция, аргументы: шаг.аргументы, память: &память)
        if записывать { вызовы.append(ВыполненныйВызовСцены(шаг: шаг, ответ: ответ)) }
        return ответ
    }

    func вызовыДляСнимка() throws -> [ВыполненныйВызовСцены]? {
        guard записывать else { return nil }
        guard try JSONEncoder().encode(вызовы).count <= 262_144 else { throw ПотокСцены.Отказ.предел }
        return вызовы
    }
}

struct ПотокСцены: Encodable {
    enum Отказ: Error {
        case нетПодтверждённогоПотока
        case предел
    }

    struct Вызов: Encodable {
        let id: String
        let операция: String
        let аргументы: [String: String]
    }

    let схема = "fum.поток-сцены.1"
    let версия: String
    let поток: [Вызов]
    let ответы: [String: String]

    init(_ снимок: СнимокПостроенияСцены) throws {
        guard let вызовы = снимок.вызовыОткрытия, !вызовы.isEmpty else { throw Отказ.нетПодтверждённогоПотока }
        версия = снимок.версия
        поток = вызовы.enumerated().map { номер, вызов in
            Вызов(id: "шаг-" + String(номер + 1), операция: вызов.шаг.операция, аргументы: вызов.шаг.аргументы)
        }
        ответы = Dictionary(uniqueKeysWithValues: zip(поток.map(\.id), вызовы.map(\.ответ)))
    }
}
#endif
