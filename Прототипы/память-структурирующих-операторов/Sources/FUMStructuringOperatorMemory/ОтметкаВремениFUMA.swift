import Foundation

/// Домен обозначает общую шкалу часов. Источник описывает, где получена отметка.
public struct ОтметкаВремениFUMA: Codable, Equatable, Sendable {
    public enum Единица: String, Codable, Sendable { case наносекунда, тик }
    public enum Часы: String, Codable, Sendable { case монотонные, календарные }

    public let значение: Int64
    public let единица: Единица
    public let часы: Часы
    public let домен: UUID
    public let источник: String

    public init(значение: Int64, единица: Единица, часы: Часы, домен: UUID, источник: String) {
        self.значение = значение
        self.единица = единица
        self.часы = часы
        self.домен = домен
        self.источник = источник
    }
}
