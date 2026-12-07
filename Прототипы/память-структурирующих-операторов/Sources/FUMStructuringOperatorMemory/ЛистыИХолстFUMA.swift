import Foundation

/// Вычисляет команду окна на проекции текущего листа. Содержимое хранится в истории.
public enum ЛистыИХолстFUMA {
    public enum Действие: Equatable {
        case новыйЛист, скрытьТекст, безИзменения
    }

    private struct Вход: Encodable {
        let листы = [""]
        let лист = 0
        let текст: Bool
        let событие: СобытиеКлавишиFUMA
    }

    private struct Выход: Decodable {
        let листы: [String]
        let лист: Int
        let текст: Bool
    }

    public static func действие(_ событие: СобытиеКлавишиFUMA, текстВиден: Bool,
                                 граф: ОпределениеОператора) throws -> Действие {
        let ответ = try JSONDecoder().decode(Выход.self, from: ВводТекстаFUMA.выполнить(граф,
            Вход(текст: текстВиден, событие: событие)))
        switch (ответ.лист, ответ.листы, ответ.текст) {
        case (1, ["", ""], true): return .новыйЛист
        case (0, [""], false) where текстВиден: return .скрытьТекст
        case (0, [""], текстВиден): return .безИзменения
        default: throw ОшибкаИсполнения("лист", "Граф листов вернул неверную проекцию")
        }
    }
}
