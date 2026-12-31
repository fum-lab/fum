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
        var занятВыход = false
        var открытСтенд = false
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
    fileprivate let снимок: СнимокУправления
    fileprivate let буферы: БуферыЭфира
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

@available(macOS 15, *)
struct ДоставкаКадра: Sendable {
    enum Ошибка: Error { case разрыв }
    enum Событие: Sendable {
        case данные(Range<Int64>), пропуск(Range<Int64>)

        fileprivate var поля: [Any] {
            switch self {
            case .данные(let r): [r.lowerBound, r.upperBound, "данные"]
            case .пропуск(let r): [r.lowerBound, r.upperBound, "пропуск"]
            }
        }
    }

    private struct Граница: Decodable {
        let конец: Int64
        init(from decoder: Decoder) throws {
            var поля = try decoder.unkeyedContainer()
            guard try поля.decode(Bool.self) else { throw Ошибка.разрыв }
            конец = try поля.decode(Int64.self)
            guard поля.isAtEnd else { throw Ошибка.разрыв }
        }
    }

    private let граф: ВыпускЭфира
    private let началоИстории: Int64
    private var микрофонНачат = false
    private var границы: (окно: Int64, звук: Int64)

    init(выпуск: Data, начало: Int64) throws {
        try self.init(граф: ВыпускЭфира(выпуск: выпуск), начало: начало)
    }

    func от(_ начало: Int64) throws -> Self {
        try Self(граф: граф, начало: начало)
    }

    private init(граф: ВыпускЭфира, начало: Int64) throws {
        guard начало >= 0 else { throw Ошибка.разрыв }
        self.граф = граф
        началоИстории = начало
        границы = (начало, начало)
    }

    private func проверить(_ начало: Int64, _ события: [Событие]) throws -> Int64 {
        let поля: [Any] = [начало, события.map(\.поля)]
        let результат: Граница = try граф.исполнить(JSONSerialization.data(withJSONObject: поля))
        return результат.конец
    }

    mutating func началоМикрофона(_ время: Int64) throws {
        guard !микрофонНачат, время >= 0 else { throw Ошибка.разрыв }
        if время > началоИстории {
            try принять(окно: [], звук: [.пропуск(началоИстории..<время)])
        } else {
            границы.звук = время
            микрофонНачат = true
        }
    }

    mutating func принять(окно: [Событие], звук: [Событие]) throws {
        границы = try (проверить(границы.окно, окно), проверить(границы.звук, звук))
        if !звук.isEmpty { микрофонНачат = true }
    }

    func решить(_ готовность: ГотовностьКадра, _ снимок: СнимокУправления,
                _ память: БуферыЭфира) throws -> ГотовностьКадра.Решение {
        guard снимок.начало >= началоИстории else { return .ошибка }
        return try готовность.решить(снимок, память, окноДо: границы.окно, звукДо: границы.звук)
    }
}

struct ГрафыВыдачи: Sendable {
    let источник: ДопускЭфира
    let пара, право, продвижение: ВыпускЭфира
}

@available(macOS 15, *)
final class ГоловаЭфира: Sendable {
    enum Ошибка: Error { case выходЗанят }
    enum Ответ: String { case принято, отказ = "отказ-без-передачи", частично }
    private struct Состояние: Decodable, Sendable {
        let право: String
        let номер: Int64
        let вызов: Bool
        init() { право = "свободно"; номер = 0; вызов = false }
        init(from decoder: Decoder) throws {
            var поля = try decoder.unkeyedContainer()
            право = try поля.decode(String.self)
            номер = try поля.decode(Int64.self)
            вызов = try поля.decode(Bool.self)
            guard поля.isAtEnd else { throw CocoaError(.coderInvalidValue) }
        }
    }

    private struct Запись: Sendable {
        let журнал: ЖурналВыдачи
        let ключ: [Int64]
        let данные: Data
        var разрешено: Bool
        var переход = Состояние()
    }
    private let графы: ГрафыВыдачи
    private let живойЭфир: Bool
    private let состояние: Mutex<Запись>

    func отозватьВыход() {
        состояние.withLock { $0.разрешено = false }
    }

    init(журнал: ЖурналВыдачи, графы: ГрафыВыдачи, сцена: Int64, подключение: Int64, номер: Int64, данные: Data, живойЭфир: Bool, разрешено: Bool) throws {
        try журнал.команды.память.withLock { поток in
            guard !поток.занятВыход else { throw Ошибка.выходЗанят }
            поток.занятВыход = true
        }
        self.графы = графы
        self.живойЭфир = живойЭфир
        let s = журнал.снимок
        let ключ = [s.выбор.0, сцена, подключение, номер, s.начало, s.конец]
        состояние = Mutex(Запись(журнал: журнал, ключ: ключ, данные: данные, разрешено: разрешено))
    }

    func продвинуть(_ журнал: ЖурналВыдачи, номер: Int64, данные: Data) throws -> Bool {
        try состояние.withLock { запись in
            let s = журнал.снимок
            let ключ = [s.выбор.0, запись.ключ[1], запись.ключ[2], номер, s.начало, s.конец]
            guard запись.журнал.команды === журнал.команды, запись.журнал.буферы === журнал.буферы,
                  запись.журнал.снимок.выбор.1.utf8.elementsEqual(s.выбор.1.utf8) else { return false }
            let вход: [Any] = [запись.ключ, ключ, запись.переход.право, запись.разрешено]
            let можно: Bool = try графы.продвижение.исполнить(JSONSerialization.data(withJSONObject: вход))
            guard можно else { return false }
            запись = Запись(журнал: журнал, ключ: ключ, данные: данные, разрешено: запись.разрешено)
            return true
        }
    }

    func передать(_ пара: [Int64], попытка: Int64, приём: (Data) throws -> Ответ) async throws {
        let журнал = состояние.withLock { $0.журнал }
        _ = try await журнал.передать(графы.источник) {
            try состояние.withLock { запись in
                guard запись.журнал === журнал else { return true }
                let вход: [Any] = [пара, запись.ключ, true, живойЭфир, запись.разрешено, запись.переход.право]
                let допуск: Bool = try графы.пара.исполнить(JSONSerialization.data(withJSONObject: вход))
                func переход(_ s: Состояние, _ событие: String) throws -> Состояние {
                    let поля: [Any] = [[s.право, s.номер] as [Any], событие, попытка, допуск]
                    return try графы.право.исполнить(JSONSerialization.data(withJSONObject: поля))
                }
                let резерв = try переход(запись.переход, "резерв")
                guard резерв.вызов else { return true }
                запись.переход = резерв
                do {
                    let ответ = try приём(запись.данные)
                    запись.переход = try переход(резерв, ответ.rawValue)
                } catch {
                    запись.переход = try переход(резерв, "обрыв")
                    throw error
                }
                return true
            }
        }
    }
}

@available(macOS 15, *)
extension ПриёмЭфира {
    struct КлючСтенда: Sendable {
        let открытие, сцена, профиль, попытка: Int64
        var поля: [Int64] { [открытие, сцена, 1, профиль, попытка] }
    }

    @available(macOS 26, *)
    func открытьСтенд(_ план: ВыпускЭфира, запрос: КлючСтенда, разрешение: КлючСтенда) throws -> ПетляЭфира? {
        let резерв = try команды.память.withLock { поток -> Bool in
            guard поток.изменения.isEmpty, !поток.занятВыход else { return false }
            guard let сейчас = стенд, сейчас.открытие == выбор.0 else { return false }
            let вход: [Any] = ["стенд", запрос.поля, сейчас.поля, разрешение.поля,
                               стенд != nil, false, false, !поток.открытСтенд]
            let исход: String = try план.исполнить(JSONSerialization.data(withJSONObject: вход))
            guard исход == "локально" else { return false }
            return буферы.покаОткрыто {
                поток.открытСтенд = true
                return true
            } ?? false
        }
        guard резерв else { return nil }
        return try ПетляЭфира()
    }

    @available(macOS 26, *)
    final class СтендСегментов: Sendable {
        private let приём: ПриёмЭфира
        private let петля: ПетляЭфира
        private let состояние = Mutex((число: 0, ошибка: Optional<POSIXError>.none))

        private let части: ПетляЭфира.Фрагменты
        private let отправка = Mutex(())
        private let чтение = Mutex(Int64(0))

        fileprivate init(_ приём: ПриёмЭфира, _ петля: ПетляЭфира, _ части: ПетляЭфира.Фрагменты) {
            self.части = части
            self.приём = приём
            self.петля = петля
        }

        func соответствует(_ источник: ПриёмЭфира, версия: Int64, подключение: Int64) -> Bool {
            приём === источник && приём.стенд?.сцена == версия && приём.стенд?.попытка == подключение
        }

        func остановить() {
            отправка.withLock { _ in
                состояние.withLock { if $0.ошибка == nil { $0.ошибка = POSIXError(.ECANCELED) } }
            }
        }

        var число: Int { состояние.withLock { $0.число } }

        func проверить() throws {
            if let ошибка = состояние.withLock({ $0.ошибка }) { throw ошибка }
        }

        func прочитать(ожиданиеМС: Int32 = 1000) throws -> Data {
            try проверить()
            return try чтение.withLock { номер in
                let пакет = try петля.собратьПакет(части, метка: номер, ожиданиеМС: ожиданиеМС)
                номер += 1
                return Data(пакет.dropFirst(8))
            }
        }

        func отправить(_ данные: Data) {
            отправка.withLock { _ in
                do {
                    try проверить()
                    var пакет = withUnsafeBytes(of: Int64(число).bigEndian) { Data($0) }
                    пакет.append(данные)
                    let блок = try петля.подготовитьБлок(части, части.упаковать(пакет))
                    try приём.команды.память.withLock { поток in
                        guard поток.открытСтенд, поток.изменения.isEmpty else { return }
                        _ = try приём.буферы.покаОткрыто {
                            guard try петля.отправитьЧасти(блок, ёмкость: части.ёмкость) == .принято
                            else { throw POSIXError(.EIO) }
                            состояние.withLock { $0.число += 1 }
                            return true
                        }
                    }
                } catch { состояние.withLock { $0.ошибка = error as? POSIXError ?? POSIXError(.EIO) } }
            }
        }
    }

    @available(macOS 26, *)
    func открытьСегменты(_ план: ВыпускЭфира, части: ПетляЭфира.Фрагменты, запрос: КлючСтенда, разрешение: КлючСтенда) throws -> СтендСегментов? {
        guard запрос.профиль == 2 else { return nil }
        return try открытьСтенд(план, запрос: запрос, разрешение: разрешение).map { СтендСегментов(self, $0, части) }
    }
}

struct ГотовностьПоказа: Decodable, Sendable {
    let кадров: Int
    let до: Int64

    init(from decoder: Decoder) throws {
        var поля = try decoder.unkeyedContainer()
        guard try поля.decode(Bool.self) else { throw CocoaError(.fileReadCorruptFile) }
        кадров = try поля.decode(Int.self)
        до = try поля.decode(Int64.self)
        guard поля.isAtEnd else { throw CocoaError(.coderInvalidValue) }
    }

    static func получить(_ граф: ВыпускЭфира, от: Int64, концы: [Int64],
                         звук: Int64, закрыто: Bool) throws -> Self {
        let вход: [Any] = [от, концы, звук, закрыто]
        let итог: Self = try граф.исполнить(JSONSerialization.data(withJSONObject: вход))
        guard (0...концы.count).contains(итог.кадров),
              итог.до == (итог.кадров == 0 ? от : концы[итог.кадров - 1]),
              итог.до >= от, итог.до <= звук else { throw CocoaError(.coderInvalidValue) }
        return итог
    }
}
