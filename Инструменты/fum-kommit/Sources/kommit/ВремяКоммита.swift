import Foundation

struct ИнтервалКоммита: Codable, Equatable, Sendable {
    let домен: UUID
    let начало, конец: UInt64

    var длительностьНс: UInt64? {
        конец >= начало ? конец - начало : nil
    }

    func перекрытиеНс(с другой: Self) -> UInt64? {
        guard домен == другой.домен, длительностьНс != nil, другой.длительностьНс != nil else { return nil }
        let от = max(начало, другой.начало)
        let до = min(конец, другой.конец)
        return до > от ? до - от : 0
    }
}

struct КвитанцияВремениКоммита: Codable, Equatable, Sendable {
    struct Сборка: Codable, Equatable, Sendable {
        let коммит: String
        let интервал: ИнтервалКоммита
    }

    let коммит: String
    let подготовка, проверки, git, доставка: ИнтервалКоммита?
    let сборка: Сборка?

    var интервалСборки: ИнтервалКоммита? {
        сборка?.коммит == коммит ? сборка?.интервал : nil
    }
}
