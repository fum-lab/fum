/// Долговечная ссылка на байт в логическом пространстве FUMOS.
public struct ЛогическийАдресFUMOS: Codable, Hashable, Sendable {
    public let пространство: UInt64
    public let смещение: UInt64

    public enum Отказ: Error {
        case исчерпаноПространство
        case неверноеОкноРасхода
    }

    public enum ЗапасВремени: String, Sendable {
        case темпНеИзмерен
        case достаточно
        case готовитьПереход
    }

    /// Пространство 0 закреплено за прежними 64-битными ссылками.
    public init(пространство: UInt64 = 0, смещение: UInt64) {
        self.пространство = пространство
        self.смещение = смещение
    }

    public func сдвинуть(на длина: UInt64) throws -> Self {
        let (следующее, переполнение) = смещение.addingReportingOverflow(длина)
        guard !переполнение else { throw Отказ.исчерпаноПространство }
        return Self(пространство: пространство, смещение: следующее)
    }

    /// Сравнивает время до исчерпания при наблюдённом темпе со сроком подготовки.
    public func оценитьРасход(
        до текущая: Self, тиков: UInt64, запасТиков: UInt64
    ) throws -> ЗапасВремени {
        guard пространство == текущая.пространство, смещение <= текущая.смещение else {
            throw Отказ.неверноеОкноРасхода
        }
        let рост = текущая.смещение - смещение
        guard рост != 0 else { return .темпНеИзмерен }
        guard тиков != 0 else { throw Отказ.неверноеОкноРасхода }
        let остаток = UInt64.max - текущая.смещение + 1
        let доИсчерпания = остаток.multipliedFullWidth(by: тиков)
        let порог = рост.multipliedFullWidth(by: запасТиков)
        return (доИсчерпания.high, доИсчерпания.low) <= (порог.high, порог.low)
            ? .готовитьПереход : .достаточно
    }

    private enum Поле: String, CodingKey {
        case пространство, смещение
    }

    public init(from декодировщик: any Decoder) throws {
        if let прежнее = try? декодировщик.singleValueContainer().decode(UInt64.self) {
            self.init(смещение: прежнее)
            return
        }
        let поля = try декодировщик.container(keyedBy: Поле.self)
        let пространство = try Self.половина(.пространство, в: поля)
        guard пространство != 0 else {
            throw DecodingError.dataCorruptedError(
                forKey: .пространство, in: поля, debugDescription: "Для пространства 0 требуется 64-битное число")
        }
        try self.init(пространство: пространство, смещение: Self.половина(.смещение, в: поля))
    }

    public func encode(to кодировщик: any Encoder) throws {
        if пространство == 0 {
            var прежнее = кодировщик.singleValueContainer()
            try прежнее.encode(смещение)
            return
        }
        var поля = кодировщик.container(keyedBy: Поле.self)
        try поля.encode(Self.шестнадцатеричное(пространство), forKey: .пространство)
        try поля.encode(Self.шестнадцатеричное(смещение), forKey: .смещение)
    }

    private static func половина(
        _ поле: Поле, в поля: KeyedDecodingContainer<Поле>
    ) throws -> UInt64 {
        let строка = try поля.decode(String.self, forKey: поле)
        guard строка.utf8.count == 16,
              строка.utf8.allSatisfy({ (48...57).contains($0) || (97...102).contains($0) }),
              let число = UInt64(строка, radix: 16) else {
            throw DecodingError.dataCorruptedError(
                forKey: поле, in: поля, debugDescription: "Ожидаются 16 строчных шестнадцатеричных цифр")
        }
        return число
    }

    private static func шестнадцатеричное(_ число: UInt64) -> String {
        let цифры = String(число, radix: 16)
        return String(repeating: "0", count: 16 - цифры.utf8.count) + цифры
    }
}
