// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
@MainActor package protocol СостояниеВладенияAPI: AnyObject {
    var размер: Int? { get }
    var передано: Bool { get }
}

@MainActor package final class ВладелецAPI<T: ~Copyable>: СостояниеВладенияAPI {
    private var ресурс: T?
    private let длина: ((borrowing T) -> Int)?
    package init(_ значение: consuming T, длина: ((borrowing T) -> Int)? = nil) {
        ресурс = consume значение
        self.длина = длина
    }
    package var размер: Int? { передано ? nil : длина?(значение) }
    package var передано: Bool { ресурс == nil }

    // Память проверяет владение до синхронного вызова на том же акторе.
    package var значение: T {
        _read { yield ресурс! }
        _modify { yield &ресурс! }
    }
    package func передать() -> T { ресурс.take()! }
}

package protocol ПриёмникSDK {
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

package struct ПоставщикSDK<Приёмник: ПриёмникSDK> {
    package var приёмник: Приёмник
    package init(приёмник: Приёмник) { self.приёмник = приёмник }
    package mutating func добавить<each Вход: Sendable, Выход: Sendable>(
        _ имя: String, _ тип: String, _ выражение: String,
        _ функция: @escaping @Sendable (repeat each Вход) throws -> Выход,
        импорт: String? = nil, зависимости: [String] = [], начинаяСMacOS: String? = nil, условиеApple: String? = nil
    ) {
        приёмник.добавить(имя, тип, выражение, функция,
            импорт: импорт, зависимости: зависимости, начинаяСMacOS: начинаяСMacOS, условиеApple: условиеApple)
    }
    package mutating func добавить<each Вход, Выход>(
        _ имя: String, _ тип: String, _ выражение: String,
        _ функция: @escaping @MainActor @Sendable (repeat each Вход) throws -> Выход,
        импорт: String? = nil, зависимости: [String] = [], главныйАктор: Bool, начинаяСMacOS: String? = nil, условиеApple: String? = nil
    ) {
        приёмник.добавить(имя, тип, выражение, функция,
            импорт: импорт, зависимости: зависимости, главныйАктор: главныйАктор, начинаяСMacOS: начинаяСMacOS, условиеApple: условиеApple)
    }
    package mutating func добавитьОжидание<each Вход: Sendable, Выход: Sendable>(
        _ имя: String, _ тип: String, _ выражение: String,
        _ функция: @escaping @Sendable (repeat each Вход) async throws -> Выход,
        импорт: String? = nil, зависимости: [String] = [], начинаяСMacOS: String? = nil, условиеApple: String? = nil
    ) {
        приёмник.добавитьОжидание(имя, тип, выражение, функция,
            импорт: импорт, зависимости: зависимости, начинаяСMacOS: начинаяСMacOS, условиеApple: условиеApple)
    }
    package mutating func добавитьОжидание<each Вход, Выход>(
        _ имя: String, _ тип: String, _ выражение: String,
        _ функция: @escaping @MainActor @Sendable (repeat each Вход) async throws -> Выход,
        импорт: String? = nil, зависимости: [String] = [], главныйАктор: Bool, начинаяСMacOS: String? = nil, условиеApple: String? = nil
    ) {
        приёмник.добавитьОжидание(имя, тип, выражение, функция,
            импорт: импорт, зависимости: зависимости, главныйАктор: главныйАктор, начинаяСMacOS: начинаяСMacOS, условиеApple: условиеApple)
    }
    package mutating func добавитьИзменение<Первый: Sendable, each Вход: Sendable, Выход: Sendable>(
        _ имя: String, _ тип: String, _ выражение: String,
        _ функция: @escaping @Sendable (inout Первый, repeat each Вход) throws -> Выход,
        импорт: String? = nil, зависимости: [String] = [], начинаяСMacOS: String? = nil, условиеApple: String? = nil
    ) {
        приёмник.добавитьИзменение(имя, тип, выражение, функция,
            импорт: импорт, зависимости: зависимости, начинаяСMacOS: начинаяСMacOS, условиеApple: условиеApple)
    }
    package mutating func добавитьИзменение<Первый, each Вход, Выход>(
        _ имя: String, _ тип: String, _ выражение: String,
        _ функция: @escaping @MainActor @Sendable (inout Первый, repeat each Вход) throws -> Выход,
        импорт: String? = nil, зависимости: [String] = [], главныйАктор: Bool, начинаяСMacOS: String? = nil, условиеApple: String? = nil
    ) {
        приёмник.добавитьИзменение(имя, тип, выражение, функция,
            импорт: импорт, зависимости: зависимости, главныйАктор: главныйАктор, начинаяСMacOS: начинаяСMacOS, условиеApple: условиеApple)
    }
}
