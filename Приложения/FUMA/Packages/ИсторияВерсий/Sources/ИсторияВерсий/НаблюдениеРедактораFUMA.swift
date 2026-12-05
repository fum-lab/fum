import Foundation
import FUMStructuringOperatorMemory

/// Ревизия растёт внутри сеанса даже при возврате к прежней версии истории.
public struct РевизияРедактораFUMA: Codable, Equatable, Sendable {
    public let сеанс: UUID
    public let номер: UInt64
}

public struct НаблюдениеРедактораFUMA: Codable, Equatable, Sendable {
    public enum Причина: String, Codable, Sendable {
        case начало, ввод, история, восстановление, правилоВвода, указатель
    }

    public let ревизия: РевизияРедактораFUMA
    public let версияИстории: Int
    public let снимок: СнимокТекстовогоРедактораFUMA
    public let поиск: ПоискLEAPFUMA?
    public let причина: Причина
}

public enum ОтказПотокаРедактораFUMA: Error, Equatable {
    case невернаяЁмкость, подпискаЗаменена, отставание, устаревшаяРевизия, невернаяВерсияПравила
    case устаревшаяЦель(запрошенная: СсылкаНаВерсиюFUMA, текущая: СсылкаНаВерсиюFUMA)
}
