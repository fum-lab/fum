import Foundation
import CryptoKit
import FUMStructuringOperatorMemory

public enum КомандаИсторииFUMA: String, Codable, Sendable {
    case сохранить, отменить, повторить
}

public enum ИсходИсторииFUMA: String, Codable, Sendable {
    case сохранено, отменено, повторено
    case безИзменения = "без-изменения"
    case нечегоОтменять = "нечего-отменять"
    case нетПродолжения = "нет-продолжения"
    case нетТакогоПродолжения = "нет-такого-продолжения"
}

struct ЗапросИстории: Encodable {
    let команда: КомандаИсторииFUMA
    let текущая, новая: Int
    let родитель, предпочтение, ветвь, родительВетви: Int?
    let изменилось: Bool
}

struct РешениеИстории: Codable, Equatable {
    struct Связь: Codable, Equatable {
        let родитель, потомок: Int
    }
    let из, куда: Int
    let добавить: Bool
    let продолжение: Связь?
    let исход: ИсходИсторииFUMA
}

struct ПланировщикИстории {
    private let программа: ОпределениеОператора
    let отпечаток: String

    init(_ программа: ОпределениеОператора) throws {
        self.программа = программа
        отпечаток = try SHA256.hash(data: программа.данные()).map { String(format: "%02x", $0) }.joined()
    }

    func решить(_ запрос: ЗапросИстории) throws -> РешениеИстории {
        let данные = try каноническиеДанные(запрос)
        let результат = try AutomationExecutor.выполнить(программа,
            вход: .текст(String(decoding: данные, as: UTF8.self))).результат
        guard case .текст(let json) = результат else { throw ОтказИстории.неверныйПлан }
        return try JSONDecoder().decode(РешениеИстории.self, from: Data(json.utf8))
    }
}
