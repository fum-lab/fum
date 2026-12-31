import Foundation
import Synchronization
import FUMStructuringOperatorMemory

public struct СнимокУправления: Sendable {
    public typealias Открытие = (Int64, String)
    let выбор: Открытие
    fileprivate(set) var сейчас: Открытие
    let начало, конец, подтверждено, учтено: Int64
    fileprivate(set) var издано: Int64
    fileprivate(set) var изменения: [(Int64, Int64)]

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


@available(macOS 15, *)
public final class ЖурналВыдачи: Sendable {
    private let снимок: Mutex<СнимокУправления>

    private let буферы: БуферыЭфира

    init(_ исходный: СнимокУправления, буферы: БуферыЭфира) {
        self.буферы = буферы
        снимок = Mutex(исходный)
    }

    public func опубликовать(номер: Int64, время: Int64, сейчас: СнимокУправления.Открытие) {
        снимок.withLock { s in
            s.сейчас = сейчас
            s.издано = номер
            s.изменения.append((номер, время))
        }
    }

    func передать(_ граф: ДопускЭфира,
                   ожидание: () async throws -> Void = { try await Task.sleep(for: .milliseconds(1)) },
                   приём: () throws -> Bool) async throws -> Bool {
        while true {
            try Task.checkCancellation()
            let исход = try снимок.withLock { s -> Bool? in
                guard try граф.проверить(s) else { return false }
                return try буферы.покаОткрыто(приём)
            }
            if let исход { return исход }
            try await ожидание()
        }
    }
}
