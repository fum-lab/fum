import Foundation

/// Размер фактической поверхности и точный масштаб из подтверждённого наблюдения.
public struct РазмерПоверхностиFUMA: Codable, Equatable, Sendable {
    public let ширина, высота, поколение: Int
    private let масштабБиты: String

    public var масштаб: Double? { UInt64(масштабБиты).map(Double.init(bitPattern:)) }

    fileprivate init(ширина: Int, высота: Int, масштаб: Double, поколение: Int) {
        self.ширина = ширина
        self.высота = высота
        self.поколение = поколение
        масштабБиты = String(масштаб.bitPattern)
    }

    fileprivate func проверить() throws {
        guard (1...16_384).contains(ширина), (1...16_384).contains(высота), поколение > 0,
              let масштаб, масштаб.isFinite, масштаб > 0 else {
            throw ОшибкаИсполнения("размер-поверхности", "Недопустимый размер, масштаб или поколение")
        }
    }
}

/// Один писатель и отдельный каталог на сеанс. Повтор того же размера не добавляет запись.
public final class ЖурналРазмеровFUMA {
    public struct Страница: Codable, Equatable, Sendable {
        public struct Запись: Codable, Equatable, Sendable {
            public let поколение: Int
            public let размер: РазмерПоверхностиFUMA?
        }

        public let записи: [Запись]
        public let следующееПоколение: Int?
    }

    private let граф: ВоспроизводимыйГраф
    private let каталог: URL
    public private(set) var текущий: РазмерПоверхностиFUMA?
    private var отказЗаписи = false

    public init(программа: Data, каталог: URL) throws {
        граф = try ВоспроизводимыйГраф(программа)
        self.каталог = каталог
    }

    public static func каталог(в архиве: URL, сеанс: UUID) -> URL {
        архиве.appendingPathComponent("Размеры").appendingPathComponent(сеанс.uuidString)
    }

    public static func лента(в архиве: URL, сеанс: UUID, сПоколения начало: Int, предел: Int) throws -> Страница {
        guard начало > 0, предел > 0 else {
            throw ОшибкаИсполнения("размер-поверхности", "Недопустимый диапазон ленты размеров")
        }
        let папка = каталог(в: архиве, сеанс: сеанс)
        let последнее = try поколения(в: папка).max() ?? 0
        guard начало <= последнее else { return .init(записи: [], следующееПоколение: nil) }
        let конец = начало + min(предел - 1, последнее - начало)
        let записи = (начало...конец).map { номер in
            let файл = папка.appendingPathComponent("размер-\(номер).json")
            let размер = try? воспроизвести(файл)
            return Страница.Запись(поколение: номер, размер: размер?.поколение == номер ? размер : nil)
        }
        return .init(записи: записи, следующееПоколение: конец < последнее ? конец + 1 : nil)
    }

    private static func поколения(в папка: URL) throws -> [Int] {
        let имена: [String]
        do {
            имена = try FileManager.default.contentsOfDirectory(atPath: папка.path)
        } catch let ошибка as CocoaError where ошибка.code == .fileReadNoSuchFile || ошибка.code == .fileNoSuchFile {
            return []
        }
        return имена.compactMap { имя -> Int? in
            guard имя.hasPrefix("размер-"), имя.hasSuffix(".json"),
                  let номер = Int(имя.dropFirst("размер-".count).dropLast(".json".count)), номер > 0,
                  имя == "размер-\(номер).json" else { return nil }
            return номер
        }
    }

    public static func скопироватьАрхив(из архив: URL, в резерв: URL, сеанс: UUID) throws {
        let источник = каталог(в: архив, сеанс: сеанс)
        let наблюдения = try поколения(в: источник).sorted()
        guard !наблюдения.isEmpty else { return }
        let цель = каталог(в: резерв, сеанс: сеанс)
        try FileManager.default.createDirectory(at: цель, withIntermediateDirectories: true,
            attributes: [.posixPermissions: 0o700])
        for номер in наблюдения {
            let имя = "размер-\(номер).json"
            let копия = цель.appendingPathComponent(имя)
            try Data(contentsOf: источник.appendingPathComponent(имя)).write(to: копия, options: .withoutOverwriting)
            guard try воспроизвести(копия).поколение == номер else {
                throw ОшибкаИсполнения("размер-поверхности", "Поколение архивной копии не совпало")
            }
        }
    }

    public func подтвердить(ширина: Int, высота: Int, масштаб: Double) throws -> РазмерПоверхностиFUMA {
        guard !отказЗаписи else { throw ОшибкаИсполнения("размер-поверхности", "Журнал размеров остановлен после отказа") }
        if let текущий, текущий.ширина == ширина, текущий.высота == высота, текущий.масштаб == масштаб {
            return текущий
        }
        let наблюдение = РазмерПоверхностиFUMA(ширина: ширина, высота: высота, масштаб: масштаб,
            поколение: (текущий?.поколение ?? 0) + 1)
        try наблюдение.проверить()
        let вход = String(decoding: try каноническиеДанные(наблюдение), as: UTF8.self)
        try FileManager.default.createDirectory(at: каталог, withIntermediateDirectories: true,
            attributes: [.posixPermissions: 0o700])
        let файл = каталог.appendingPathComponent("размер-\(наблюдение.поколение).json")
        do {
            let запись = try граф.записать(вход, в: файл)
            let размер = try Self.вычислить(запись, наблюдение: наблюдение)
            текущий = размер
            return размер
        } catch {
            отказЗаписи = true
            throw error
        }
    }

    public static func воспроизвести(_ файл: URL) throws -> РазмерПоверхностиFUMA {
        let запись = try ВоспроизводимыйГраф.открыть(файл)
        let вход = try запись.текст(дляПрограммы: запись.граф.программа.base64EncodedString())
        let наблюдение = try JSONDecoder().decode(РазмерПоверхностиFUMA.self, from: Data(вход.utf8))
        return try вычислить(запись, наблюдение: наблюдение)
    }

    /// Копирует подтверждённые записи между переходами на исполнителе сеанса.
    public func скопировать(из архив: URL, в резерв: URL, сеанс: UUID) throws {
        guard каталог.standardizedFileURL.path == Self.каталог(в: архив, сеанс: сеанс).standardizedFileURL.path else {
            throw ОшибкаИсполнения("размер-поверхности", "Журнал относится к другому сеансу")
        }
        guard let текущий else { return }
        let менеджер = FileManager.default
        let цель = Self.каталог(в: резерв, сеанс: сеанс)
        try менеджер.createDirectory(at: цель.deletingLastPathComponent(), withIntermediateDirectories: true,
            attributes: [.posixPermissions: 0o700])
        try менеджер.createDirectory(at: цель, withIntermediateDirectories: false,
            attributes: [.posixPermissions: 0o700])
        for поколение in 1...текущий.поколение {
            let имя = "размер-\(поколение).json"
            let копия = цель.appendingPathComponent(имя)
            let данные = try Data(contentsOf: каталог.appendingPathComponent(имя))
            try данные.write(to: копия, options: .withoutOverwriting)
            guard try Self.воспроизвести(копия).поколение == поколение else {
                throw ОшибкаИсполнения("размер-поверхности", "Поколение копии не совпало")
            }
        }
    }

    private static func вычислить(
        _ запись: ВоспроизводимыйГраф.Запись, наблюдение: РазмерПоверхностиFUMA
    ) throws -> РазмерПоверхностиFUMA {
        let ответ = try запись.граф.исполнить(запись)
        let размер = try JSONDecoder().decode(РазмерПоверхностиFUMA.self, from: Data(ответ.utf8))
        try размер.проверить()
        guard размер == наблюдение else {
            throw ОшибкаИсполнения("размер-поверхности", "Граф вернул другой размер, масштаб или поколение")
        }
        return размер
    }
}
