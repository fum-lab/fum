#if !hasFeature(Embedded)
import Foundation

/// Переносимый снимок замкнутого определения и его зависимостей.
public struct ПакетОператораFUMA: Codable, Equatable, Sendable {
    public struct Зависимость: Codable, Equatable, Sendable {
        public let идентификатор: String
        public let версия: Int
        public let отпечаток: String
    }

    public let схема: String
    public let семантика: String
    public let идентификатор: String
    public let версия: Int
    public let исходник: Data
    public let отпечатокИсходника: String
    public let зависимости: [Зависимость]

    public init(исходник: Data) throws {
        let определение = try ОпределениеОператора.разобрать(исходник)
        guard определение.схема == "fum.определение-оператора.2",
              определение.шаги.allSatisfy({ шаг in
                  if case .вычислитьJSON = шаг.действие { return true }
                  return false
              }) else {
            throw ОшибкаИсполнения("пакет-оператора", "Ожидается составное определение графа JSON")
        }
        let состав = try СоставОпределений(определение)
        try состав.проверитьКомпозицию(определение)
        схема = "fuma.пакет-оператора.1"
        семантика = "fuma.граф-JSON.2"
        идентификатор = определение.идентификатор
        версия = определение.версия
        self.исходник = исходник
        отпечатокИсходника = sha256Digest(исходник)
        зависимости = try определение.определения.map { зависимость in
            Зависимость(идентификатор: зависимость.идентификатор, версия: зависимость.версия,
                        отпечаток: sha256Digest(try каноническиеДанные(зависимость.представление)))
        }.sorted { слева, справа in
            if !слева.идентификатор.utf8.elementsEqual(справа.идентификатор.utf8) {
                return слева.идентификатор.utf8.lexicographicallyPrecedes(справа.идентификатор.utf8)
            }
            return слева.версия < справа.версия
        }
    }

    public func проверитьЦелостность() throws {
        guard try self == Self(исходник: исходник) else {
            throw ОшибкаИсполнения("пакет-оператора", "Метаданные пакета расходятся с исходным определением")
        }
    }
}
#endif
