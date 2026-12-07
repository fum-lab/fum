import Foundation

/// Формирует Swift-текст из доверенной записи каталога, не исполняя нативный вызов.
public struct ТекстВызоваAPI: Encodable, Sendable {
    private static let определение = Result {
        guard let путь = Bundle.module.url(forResource: "текст-вызова-api", withExtension: "json",
                                           subdirectory: "Определения") else {
            throw ОшибкаИсполнения("текст-вызова-api", "В поставке отсутствует определение FUMA")
        }
        return try ОпределениеОператора.разобрать(Data(contentsOf: путь))
    }

    let имя: String
    let выражение: String?
    let команда: String?
    let изменяет: Bool
    let ожидает: Bool
    let доступен: Bool
    let версия: String?
    let условие: String?

    public init(
        имя: String, выражение: String? = nil, команда: String? = nil,
        изменяет: Bool = false, ожидает: Bool = false, доступен: Bool = true,
        версия: String? = nil, условие: String? = nil
    ) {
        self.имя = имя
        self.выражение = выражение
        self.команда = команда
        self.изменяет = изменяет
        self.ожидает = ожидает
        self.доступен = доступен
        self.версия = версия
        self.условие = условие
    }

    public func исходник() throws -> String {
        let вход = String(decoding: try каноническиеДанные(self), as: UTF8.self)
        let наблюдение = try AutomationExecutor.выполнить(try Self.определение.get(), вход: .текст(вход))
        return try JSONDecoder().decode(String.self, from: наблюдение.результат.исходныеБайты)
    }
}
