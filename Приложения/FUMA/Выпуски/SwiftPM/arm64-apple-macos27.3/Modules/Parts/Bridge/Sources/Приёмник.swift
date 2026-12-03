// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
@MainActor public protocol СостояниеВладенияAPI: AnyObject {
    var размер: Int? { get }
    var передано: Bool { get }
}

@MainActor public final class ВладелецAPI<T: ~Copyable>: СостояниеВладенияAPI {
    private var ресурс: T?
    private let длина: ((borrowing T) -> Int)?
    public init(_ значение: consuming T, длина: ((borrowing T) -> Int)? = nil) {
        ресурс = consume значение
        self.длина = длина
    }
    public var размер: Int? { передано ? nil : длина?(значение) }
    public var передано: Bool { ресурс == nil }

    // Память проверяет владение до синхронного вызова на том же акторе.
    public var значение: T {
        _read { yield ресурс! }
        _modify { yield &ресурс! }
    }
    public func передать() -> T { ресурс.take()! }
}

public protocol ПриёмникSDK {
    mutating func добавить<each Вход: Sendable, Выход: Sendable>(
        _ имя: String, _ тип: String, _ выражение: String,
        _ функция: @escaping @Sendable (repeat each Вход) throws -> Выход,
        импорт: String?, зависимости: [String], начинаяСMacOS: String?, условиеApple: String?
    )
    mutating func добавить<each Вход, Выход>(
        _ имя: String, _ тип: String, _ выражение: String,
        _ функция: @escaping @MainActor @Sendable (repeat each Вход) throws -> Выход,
        импорт: String?, зависимости: [String], главныйАктор: Bool, начинаяСMacOS: String?, условиеApple: String?
    )
    mutating func добавитьОжидание<each Вход: Sendable, Выход: Sendable>(
        _ имя: String, _ тип: String, _ выражение: String,
        _ функция: @escaping @Sendable (repeat each Вход) async throws -> Выход,
        импорт: String?, зависимости: [String], начинаяСMacOS: String?, условиеApple: String?
    )
    mutating func добавитьОжидание<each Вход, Выход>(
        _ имя: String, _ тип: String, _ выражение: String,
        _ функция: @escaping @MainActor @Sendable (repeat each Вход) async throws -> Выход,
        импорт: String?, зависимости: [String], главныйАктор: Bool, начинаяСMacOS: String?, условиеApple: String?
    )
    mutating func добавитьИзменение<Первый: Sendable, each Вход: Sendable, Выход: Sendable>(
        _ имя: String, _ тип: String, _ выражение: String,
        _ функция: @escaping @Sendable (inout Первый, repeat each Вход) throws -> Выход,
        импорт: String?, зависимости: [String], начинаяСMacOS: String?, условиеApple: String?
    )
    mutating func добавитьИзменение<Первый, each Вход, Выход>(
        _ имя: String, _ тип: String, _ выражение: String,
        _ функция: @escaping @MainActor @Sendable (inout Первый, repeat each Вход) throws -> Выход,
        импорт: String?, зависимости: [String], главныйАктор: Bool, начинаяСMacOS: String?, условиеApple: String?
    )
}

public struct ПоставщикSDK<Приёмник: ПриёмникSDK> {
    public var приёмник: Приёмник
    private let пропустить: Set<String>
    public init(приёмник: Приёмник, пропустить: Set<String> = []) { self.приёмник = приёмник; self.пропустить = пропустить }
    public mutating func добавить<each Вход: Sendable, Выход: Sendable>(
        _ имя: String, _ тип: String, _ выражение: String,
        _ функция: @escaping @Sendable (repeat each Вход) throws -> Выход,
        импорт: String? = nil, зависимости: [String] = [], начинаяСMacOS: String? = nil, условиеApple: String? = nil
    ) {
        guard !пропустить.contains(имя) else { return }
        приёмник.добавить(имя, тип, выражение, функция,
            импорт: импорт, зависимости: зависимости, начинаяСMacOS: начинаяСMacOS, условиеApple: условиеApple)
    }
    public mutating func добавить<each Вход, Выход>(
        _ имя: String, _ тип: String, _ выражение: String,
        _ функция: @escaping @MainActor @Sendable (repeat each Вход) throws -> Выход,
        импорт: String? = nil, зависимости: [String] = [], главныйАктор: Bool, начинаяСMacOS: String? = nil, условиеApple: String? = nil
    ) {
        guard !пропустить.contains(имя) else { return }
        приёмник.добавить(имя, тип, выражение, функция,
            импорт: импорт, зависимости: зависимости, главныйАктор: главныйАктор, начинаяСMacOS: начинаяСMacOS, условиеApple: условиеApple)
    }
    public mutating func добавитьОжидание<each Вход: Sendable, Выход: Sendable>(
        _ имя: String, _ тип: String, _ выражение: String,
        _ функция: @escaping @Sendable (repeat each Вход) async throws -> Выход,
        импорт: String? = nil, зависимости: [String] = [], начинаяСMacOS: String? = nil, условиеApple: String? = nil
    ) {
        guard !пропустить.contains(имя) else { return }
        приёмник.добавитьОжидание(имя, тип, выражение, функция,
            импорт: импорт, зависимости: зависимости, начинаяСMacOS: начинаяСMacOS, условиеApple: условиеApple)
    }
    public mutating func добавитьОжидание<each Вход, Выход>(
        _ имя: String, _ тип: String, _ выражение: String,
        _ функция: @escaping @MainActor @Sendable (repeat each Вход) async throws -> Выход,
        импорт: String? = nil, зависимости: [String] = [], главныйАктор: Bool, начинаяСMacOS: String? = nil, условиеApple: String? = nil
    ) {
        guard !пропустить.contains(имя) else { return }
        приёмник.добавитьОжидание(имя, тип, выражение, функция,
            импорт: импорт, зависимости: зависимости, главныйАктор: главныйАктор, начинаяСMacOS: начинаяСMacOS, условиеApple: условиеApple)
    }
    public mutating func добавитьИзменение<Первый: Sendable, each Вход: Sendable, Выход: Sendable>(
        _ имя: String, _ тип: String, _ выражение: String,
        _ функция: @escaping @Sendable (inout Первый, repeat each Вход) throws -> Выход,
        импорт: String? = nil, зависимости: [String] = [], начинаяСMacOS: String? = nil, условиеApple: String? = nil
    ) {
        guard !пропустить.contains(имя) else { return }
        приёмник.добавитьИзменение(имя, тип, выражение, функция,
            импорт: импорт, зависимости: зависимости, начинаяСMacOS: начинаяСMacOS, условиеApple: условиеApple)
    }
    public mutating func добавитьИзменение<Первый, each Вход, Выход>(
        _ имя: String, _ тип: String, _ выражение: String,
        _ функция: @escaping @MainActor @Sendable (inout Первый, repeat each Вход) throws -> Выход,
        импорт: String? = nil, зависимости: [String] = [], главныйАктор: Bool, начинаяСMacOS: String? = nil, условиеApple: String? = nil
    ) {
        guard !пропустить.contains(имя) else { return }
        приёмник.добавитьИзменение(имя, тип, выражение, функция,
            импорт: импорт, зависимости: зависимости, главныйАктор: главныйАктор, начинаяСMacOS: начинаяСMacOS, условиеApple: условиеApple)
    }
}
public struct СверкаSDK: ПриёмникSDK {
    public init() {}
    public mutating func добавить<each Вход: Sendable, Выход: Sendable>(
        _ имя: String, _ тип: String, _ выражение: String,
        _ функция: @escaping @Sendable (repeat each Вход) throws -> Выход,
        импорт: String?, зависимости: [String], начинаяСMacOS: String?, условиеApple: String?
    ) { print(имя) }
    public mutating func добавить<each Вход, Выход>(
        _ имя: String, _ тип: String, _ выражение: String,
        _ функция: @escaping @MainActor @Sendable (repeat each Вход) throws -> Выход,
        импорт: String?, зависимости: [String], главныйАктор: Bool, начинаяСMacOS: String?, условиеApple: String?
    ) { print(имя) }
    public mutating func добавитьОжидание<each Вход: Sendable, Выход: Sendable>(
        _ имя: String, _ тип: String, _ выражение: String,
        _ функция: @escaping @Sendable (repeat each Вход) async throws -> Выход,
        импорт: String?, зависимости: [String], начинаяСMacOS: String?, условиеApple: String?
    ) { print(имя) }
    public mutating func добавитьОжидание<each Вход, Выход>(
        _ имя: String, _ тип: String, _ выражение: String,
        _ функция: @escaping @MainActor @Sendable (repeat each Вход) async throws -> Выход,
        импорт: String?, зависимости: [String], главныйАктор: Bool, начинаяСMacOS: String?, условиеApple: String?
    ) { print(имя) }
    public mutating func добавитьИзменение<Первый: Sendable, each Вход: Sendable, Выход: Sendable>(
        _ имя: String, _ тип: String, _ выражение: String,
        _ функция: @escaping @Sendable (inout Первый, repeat each Вход) throws -> Выход,
        импорт: String?, зависимости: [String], начинаяСMacOS: String?, условиеApple: String?
    ) { print(имя) }
    public mutating func добавитьИзменение<Первый, each Вход, Выход>(
        _ имя: String, _ тип: String, _ выражение: String,
        _ функция: @escaping @MainActor @Sendable (inout Первый, repeat each Вход) throws -> Выход,
        импорт: String?, зависимости: [String], главныйАктор: Bool, начинаяСMacOS: String?, условиеApple: String?
    ) { print(имя) }
}
