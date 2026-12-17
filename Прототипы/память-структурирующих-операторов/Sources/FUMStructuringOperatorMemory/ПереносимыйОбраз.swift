import Foundation

/// Индекс исполняемых страниц с содержимым и рецептами по отпечаткам.
public struct ПереносимыйОбразFUMOS: Codable, Sendable {
    public enum Архитектура: String, Codable, Sendable {
        case aarch64, rv64, x86_64
    }

    public struct Профиль: Codable, Equatable, Sendable {
        public let архитектура: Архитектура
        public let abi: String
        public let возможности: [String]

        public init(архитектура: Архитектура, abi: String, возможности: [String]) {
            self.архитектура = архитектура
            self.abi = abi
            self.возможности = возможности
        }

        fileprivate func подходит(узлу узел: Self) -> Bool {
            архитектура == узел.архитектура && abi == узел.abi
                && Set(возможности).isSubset(of: Set(узел.возможности))
        }
    }

    public struct Вариант: Codable, Equatable, Sendable {
        public let адрес: ЛогическийАдресFUMOS
        public let профиль: Профиль
        public let страница: String
        public let рецепт: String
        public let входы: [String]

        public init(адрес: ЛогическийАдресFUMOS, профиль: Профиль, страница: String,
                    рецепт: String, входы: [String]) {
            self.адрес = адрес
            self.профиль = профиль
            self.страница = страница
            self.рецепт = рецепт
            self.входы = входы
        }
    }

    public enum Отказ: Error, Equatable {
        case неизвестнаяСхема
        case несовместимыйПрофиль
        case неоднозначныйПрофиль
        case отсутствуетОбъект(String)
        case неверныйОбъект(String)
    }

    public let схема: String
    public let варианты: [Вариант]

    public init(варианты: [Вариант]) {
        схема = "fum.переносимый-образ.1"
        self.варианты = варианты
    }

    public func прочитать(
        _ адрес: ЛогическийАдресFUMOS, для узел: Профиль,
        объект: (String) throws -> Data?,
        восстановить: (Вариант, Data, [Data]) throws -> Data
    ) throws -> Data {
        try прочитать(адрес, для: узел, пространство: 0, окно: 0..<0,
            нативнаяСтраница: { _ in nil }, объект: объект, восстановить: восстановить)
    }

    /// Окно выдаёт вызывающая сторона. Адрес не превращается в указатель хоста.
    public func прочитать(
        _ адрес: ЛогическийАдресFUMOS, для узел: Профиль,
        пространство: UInt64, окно: Range<UInt64>,
        нативнаяСтраница: (UInt64) throws -> Data?,
        объект: (String) throws -> Data?,
        восстановить: (Вариант, Data, [Data]) throws -> Data
    ) throws -> Data {
        guard схема == "fum.переносимый-образ.1" else { throw Отказ.неизвестнаяСхема }
        let подходящие = варианты.filter { $0.адрес == адрес && $0.профиль.подходит(узлу: узел) }
        guard let вариант = подходящие.first else { throw Отказ.несовместимыйПрофиль }
        guard подходящие.count == 1 else { throw Отказ.неоднозначныйПрофиль }

        func получить(_ отпечаток: String) throws -> Data? {
            guard отпечаток.hasPrefix("sha256:"), отпечаток.utf8.count == 71,
                  отпечаток.utf8.dropFirst(7).allSatisfy({ (48...57).contains($0) || (97...102).contains($0) })
            else { throw Отказ.неверныйОбъект(отпечаток) }
            guard let байты = try объект(отпечаток) else { return nil }
            guard sha256Digest(байты) == отпечаток else { throw Отказ.неверныйОбъект(отпечаток) }
            return байты
        }

        func требовать(_ отпечаток: String) throws -> Data {
            guard let байты = try получить(отпечаток) else { throw Отказ.отсутствуетОбъект(отпечаток) }
            return байты
        }

        let байты: Data
        let начало = адрес.смещение
        if адрес.пространство == пространство, начало.isMultiple(of: 4096),
           окно.contains(начало), окно.upperBound - начало >= 4096,
           let локальная = try нативнаяСтраница(начало) {
            байты = локальная
        } else if let готовая = try получить(вариант.страница) {
            байты = готовая
        } else {
            байты = try восстановить(вариант, требовать(вариант.рецепт), вариант.входы.map(требовать))
        }
        guard байты.count == 4096, sha256Digest(байты) == вариант.страница else {
            throw Отказ.неверныйОбъект(вариант.страница)
        }
        return байты
    }
}
