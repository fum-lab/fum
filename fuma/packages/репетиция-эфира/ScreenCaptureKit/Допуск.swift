import Foundation
import FUMStructuringOperatorMemory

public struct СнимокУправления: Sendable {
    public typealias Открытие = (Int64, String)
    let выбор, сейчас: Открытие
    let начало, конец, подтверждено, учтено, издано: Int64
    let изменения: [(Int64, Int64)]

    public init(выбор: Открытие, сейчас: Открытие, начало: Int64, конец: Int64,
                подтверждено: Int64, учтено: Int64, издано: Int64, изменения: [(Int64, Int64)]) {
        self.выбор = выбор
        self.сейчас = сейчас
        self.начало = начало
        self.конец = конец
        self.подтверждено = подтверждено
        self.учтено = учтено
        self.издано = издано
        self.изменения = изменения
    }

    fileprivate var поля: [Any] {
        [[выбор.0, выбор.1] as [Any], [сейчас.0, сейчас.1] as [Any],
         начало, конец, подтверждено, учтено, издано, изменения.map { [$0.0, $0.1] }]
    }
}

public struct ДопускЭфира: Sendable {
    private let граф: ОпределениеОператора
    public init(выпуск: Data) throws {
        if let готовый = try? ОпределениеОператора.разобрать(выпуск) {
            граф = готовый
        } else {
            граф = try ОпределениеОператора.разобрать(ОпределениеОператора.компактныйВыпуск(выпуск))
        }
    }

    public func проверить(_ снимок: СнимокУправления) throws -> Bool {
        let данные = try JSONSerialization.data(withJSONObject: снимок.поля)
        let ответ = try AutomationExecutor.выполнить(граф, вход: .текст(String(decoding: данные, as: UTF8.self)))
        guard case let .текст(итог) = ответ.результат else { throw CocoaError(.coderInvalidValue) }
        return try JSONDecoder().decode(Bool.self, from: Data(итог.utf8))
    }
}
