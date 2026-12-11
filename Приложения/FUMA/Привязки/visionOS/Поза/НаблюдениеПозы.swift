import simd

struct НаблюдениеПозы: Codable, Equatable, Sendable {
    enum Качество: String, Codable, Sendable {
        case отслеживается
        case потеряно
        case отсутствует
    }

    enum Источник: String, Codable, Sendable {
        case arkitVisionOS = "arkit-visionos"
        case синтетический
    }

    let схема: UInt8
    let источник: Источник
    let сеанс: String
    let поколениеНачала: UInt64
    let времяСекунды: Double
    let качество: Качество
    let матрица: [Float]?

    init?(источник: Источник, сеанс: String, поколениеНачала: UInt64,
          времяСекунды: Double, качество: Качество, преобразование: simd_float4x4?) {
        guard !сеанс.isEmpty, времяСекунды.isFinite, времяСекунды >= 0,
              (качество == .отслеживается) == (преобразование != nil)
        else { return nil }

        let элементы = преобразование.map { матрица in
            (0..<4).flatMap { столбец in
                (0..<4).map { строка in матрица[столбец][строка] }
            }
        }
        if let элементы, !элементы.allSatisfy(\.isFinite) { return nil }
        схема = 1
        self.источник = источник
        self.сеанс = сеанс
        self.поколениеНачала = поколениеНачала
        self.времяСекунды = времяСекунды
        self.качество = качество
        матрица = элементы
    }
}

extension НаблюдениеПозы {
    private enum CodingKeys: String, CodingKey {
        case схема, источник, сеанс, поколениеНачала, времяСекунды, качество, матрица
    }

    init(from decoder: any Decoder) throws {
        let поля = try decoder.container(keyedBy: CodingKeys.self)
        let версия = try поля.decode(UInt8.self, forKey: .схема)
        let элементы = try поля.decodeIfPresent([Float].self, forKey: .матрица)
        guard версия == 1, элементы.map({ $0.count == 16 }) ?? true else {
            throw DecodingError.dataCorrupted(.init(codingPath: decoder.codingPath,
                debugDescription: "Неподдерживаемая версия или размер матрицы позы"))
        }
        let преобразование = элементы.map { значения in
            simd_float4x4(columns: (
                SIMD4(значения[0...3]), SIMD4(значения[4...7]),
                SIMD4(значения[8...11]), SIMD4(значения[12...15])))
        }
        guard let значение = try Self(
            источник: поля.decode(Источник.self, forKey: .источник),
            сеанс: поля.decode(String.self, forKey: .сеанс),
            поколениеНачала: поля.decode(UInt64.self, forKey: .поколениеНачала),
            времяСекунды: поля.decode(Double.self, forKey: .времяСекунды),
            качество: поля.decode(Качество.self, forKey: .качество),
            преобразование: преобразование
        ) else {
            throw DecodingError.dataCorrupted(.init(codingPath: decoder.codingPath,
                debugDescription: "Несогласованные поля наблюдения позы"))
        }
        self = значение
    }
}
