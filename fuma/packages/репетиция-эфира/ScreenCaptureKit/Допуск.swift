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

struct ВыпускЭфира: Sendable {
    private let граф: ОпределениеОператора
    init(выпуск: Data) throws {
        if let готовый = try? ОпределениеОператора.разобрать(выпуск) {
            граф = готовый
        } else {
            граф = try ОпределениеОператора.разобрать(ОпределениеОператора.компактныйВыпуск(выпуск))
        }
    }

    func исполнить<T: Decodable>(_ данные: Data) throws -> T {
        let ответ = try AutomationExecutor.выполнить(граф, вход: .текст(String(decoding: данные, as: UTF8.self)))
        guard case let .текст(итог) = ответ.результат else { throw CocoaError(.coderInvalidValue) }
        return try JSONDecoder().decode(T.self, from: Data(итог.utf8))
    }
}

public struct ДопускЭфира: Sendable {
    private let граф: ВыпускЭфира
    public init(выпуск: Data) throws {
        граф = try ВыпускЭфира(выпуск: выпуск)
    }

    public func проверить(_ снимок: СнимокУправления) throws -> Bool {
        try граф.исполнить(JSONSerialization.data(withJSONObject: снимок.поля))
    }
}


@available(macOS 15, *)
public final class КомандыЭфира: Sendable {
    fileprivate struct Поток: Sendable {
        var сейчас: СнимокУправления.Открытие?
        var изменения: [(Int64, Int64)] = []
    }
    fileprivate let память = Mutex(Поток())

    public func опубликовать(номер: Int64, время: Int64, сейчас: СнимокУправления.Открытие) {
        память.withLock { поток in
            поток.сейчас = сейчас
            поток.изменения.append((номер, время))
        }
    }
}

@available(macOS 15, *)
public final class ЖурналВыдачи: Sendable {
    private let снимок: СнимокУправления
    private let буферы: БуферыЭфира
    let команды: КомандыЭфира

    init(_ исходный: СнимокУправления, буферы: БуферыЭфира, команды: КомандыЭфира) {
        self.буферы = буферы
        self.команды = команды
        снимок = исходный
    }

    func передать(_ граф: ДопускЭфира,
                   ожидание: () async throws -> Void = { try await Task.sleep(for: .milliseconds(1)) },
                   приём: () throws -> Bool) async throws -> Bool {
        while true {
            try Task.checkCancellation()
            // Закрытие необратимо. Для открытого канала повторяем проверку под замком при выдаче.
            guard !буферы.закрыто else { return false }
            let исход = try команды.память.withLock { поток -> Bool? in
                var s = снимок
                if let сейчас = поток.сейчас, let последнее = поток.изменения.last {
                    guard try граф.проверить(s) else { return false }
                    s.сейчас = сейчас
                    s.издано = последнее.0
                    s.изменения.append(contentsOf: поток.изменения)
                }
                guard try граф.проверить(s) else { return false }
                return try буферы.покаОткрыто(приём)
            }
            if let исход { return исход }
            try await ожидание()
        }
    }
}

@available(macOS 15, *)
struct ГотовностьКадра: Sendable {
    enum Решение: String, Decodable, Sendable {
        case ожидание, сборка, замена, ошибка
    }

    private let граф: ВыпускЭфира

    init(выпуск: Data) throws {
        граф = try ВыпускЭфира(выпуск: выпуск)
    }

    func решить(_ снимок: СнимокУправления, _ память: БуферыЭфира,
                окноДо: Int64, звукДо: Int64) throws -> Решение {
        let поля: [Any] = [снимок.начало, снимок.конец, окноДо, звукДо, снимок.подтверждено, память.закрыто]
        return try граф.исполнить(JSONSerialization.data(withJSONObject: поля))
    }
}
