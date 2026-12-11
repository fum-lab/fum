import Foundation
import FUMStructuringOperatorMemory

extension ХранилищеВерсийFUMA where Снимок == СнимокТекстовогоРедактораFUMA {
    private static var имяКаталогаСтраниц: String { "логические-страницы" }
    private static var имяОтпечаткаКарты: String { "карта.sha256" }

    /// Публикует проверенную проекцию одним переименованием каталога.
    public func подготовитьСтраницыРедактора(в архив: URL) throws -> String {
        let файлы = FileManager.default
        let имя = Self.имяКаталогаСтраниц
        guard try !файлы.contentsOfDirectory(atPath: архив.path).contains(имя)
        else { throw ОтказИстории.неверныйВход }
        let подготовка = архив.appendingPathComponent(".страницы-\(UUID())", isDirectory: true)
        try файлы.createDirectory(at: подготовка, withIntermediateDirectories: false)
        defer { try? файлы.removeItem(at: подготовка) }
        let ссылки = версииПоНомеру.compactMap { ссылкаНаВерсию($0.номер) }
        let отпечаток = try СтраницыИсторииРедактораFUMA.сохранить(версии: ссылки, из: self, в: подготовка)
        let страницы = try СтраницыИсторииРедактораFUMA(каталог: подготовка, отпечатокКарты: отпечаток)
        try проверитьСтраницыРедактора(страницы)
        try Data(отпечаток.utf8).write(to: подготовка.appendingPathComponent(Self.имяОтпечаткаКарты),
            options: .withoutOverwriting)
        try файлы.moveItem(at: подготовка, to: архив.appendingPathComponent(имя, isDirectory: true))
        return отпечаток
    }

    public func подключитьПодготовленныеСтраницыРедактора(в архив: URL) throws {
        let имя = Self.имяКаталогаСтраниц
        guard try FileManager.default.contentsOfDirectory(atPath: архив.path).contains(имя) else { return }
        let каталог = архив.appendingPathComponent(имя, isDirectory: true)
        let свойства = try каталог.resourceValues(forKeys: [.isDirectoryKey, .isSymbolicLinkKey])
        guard свойства.isDirectory == true, свойства.isSymbolicLink == false else {
            throw ОтказИстории.неверныйВход
        }
        let отпечаток = try String(contentsOf: каталог.appendingPathComponent(Self.имяОтпечаткаКарты), encoding: .utf8)
        try подключитьСтраницыРедактора(.init(каталог: каталог, отпечатокКарты: отпечаток))
    }
}

/// Проверенная файловая проекция снимков редактора в профиль логических страниц FUMA.
public struct СтраницыИсторииРедактораFUMA {
    private struct Запись: Codable {
        let версия: СсылкаНаВерсиюFUMA
        let адреса: [ЛогическийАдресFUMOS]
        let длина: Int
    }

    private struct Карта: Codable {
        let профиль: Data
        let версии: [Запись]
    }

    private static let размерСтраницы = 4096
    private let каталог: URL
    private let карта: Карта
    private let отпечатокПрофиля: String

    private static func отпечаток(_ байты: Data) -> String {
        String(sha256Digest(байты).dropFirst("sha256:".count))
    }

    public static func сохранить(
        версии: [СсылкаНаВерсиюFUMA], из история: ХранилищеВерсийFUMA<СнимокТекстовогоРедактораFUMA>,
        в каталог: URL
    ) throws -> String {
        guard !версии.isEmpty, Set(версии.map(\.номер)).count == версии.count,
              try FileManager.default.contentsOfDirectory(atPath: каталог.path).isEmpty
        else { throw ОтказИстории.неверныйВход }
        let кодировщик = JSONEncoder()
        кодировщик.outputFormatting = [.sortedKeys]
        var смещение: UInt64 = 4096
        var наблюдения: [[String: Any]] = []
        let записи = try версии.map { версия in
            let байты = try кодировщик.encode(история.прочитатьВерсию(версия).снимок)
            let адреса = try stride(from: 0, to: байты.count, by: размерСтраницы).map { начало in
                let длина = min(размерСтраницы, байты.count - начало)
                var страница = Data(байты[начало..<(начало + длина)])
                страница.append(Data(repeating: 0, count: размерСтраницы - длина))
                let хэш = отпечаток(страница)
                let файл = каталог.appendingPathComponent(хэш + ".bin")
                if FileManager.default.fileExists(atPath: файл.path) {
                    guard try Data(contentsOf: файл) == страница else { throw ОтказИстории.неверныйВход }
                } else {
                    try страница.write(to: файл, options: .withoutOverwriting)
                }
                let адрес = ЛогическийАдресFUMOS(смещение: смещение)
                let (следующее, переполнение) = смещение.addingReportingOverflow(UInt64(размерСтраницы))
                guard !переполнение else { throw ОтказИстории.неверныйВход }
                смещение = следующее
                наблюдения.append(["адресРезультата": адрес.смещение, "страницаSHA256": хэш])
                return адрес
            }
            return Запись(версия: версия, адреса: адреса, длина: байты.count)
        }
        let профиль = try JSONSerialization.data(withJSONObject: [
            "схема": "fum.эталон-восстановления-страницы.2", "размерСтраницы": размерСтраницы,
            "рецепты": [], "наблюдения": наблюдения,
        ], options: [.sortedKeys])
        let карта = try кодировщик.encode(Карта(профиль: профиль, версии: записи))
        try карта.write(to: каталог.appendingPathComponent("карта.json"), options: .withoutOverwriting)
        return отпечаток(карта)
    }

    public init(каталог: URL, отпечатокКарты: String) throws {
        let байты = try Data(contentsOf: каталог.appendingPathComponent("карта.json"))
        guard Self.отпечаток(байты) == отпечатокКарты else { throw ОтказИстории.неверныйВход }
        self.каталог = каталог
        карта = try JSONDecoder().decode(Карта.self, from: байты)
        отпечатокПрофиля = Self.отпечаток(карта.профиль)
    }

    var версии: [СсылкаНаВерсиюFUMA] { карта.версии.map(\.версия) }

    func снимок(_ версия: СсылкаНаВерсиюFUMA) throws -> СнимокТекстовогоРедактораFUMA? {
        guard let запись = карта.версии.first(where: { $0.версия == версия }) else { return nil }
        var байты = Data()
        for адрес in запись.адреса {
            guard адрес.пространство == 0 else { throw ОтказИстории.неверныйВход }
            let страница = try ВосстановлениеСтраницыFUMA.прочитать(
                адрес: адрес.смещение, профиль: карта.профиль, отпечатокПрофиля: отпечатокПрофиля, кэш: nil,
                прочитатьНаблюдение: { try Data(contentsOf: каталог.appendingPathComponent($0 + ".bin")) },
                прочитатьГраф: { _ in throw ОтказИстории.неверныйВход })
            байты.append(страница.байты)
        }
        guard запись.длина > 0, запись.длина <= байты.count else { throw ОтказИстории.неверныйВход }
        return try JSONDecoder().decode(СнимокТекстовогоРедактораFUMA.self, from: Data(байты.prefix(запись.длина)))
    }
}
