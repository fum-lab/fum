import Foundation
import FUMStructuringOperatorMemory

final class КэшПакетаСтраницFUMA {
    fileprivate var страницы: [String: ВосстановлениеСтраницыFUMA.Результат] = [:]

    fileprivate func запомнить(_ страница: ВосстановлениеСтраницыFUMA.Результат) {
        // Не удерживаем более 1 МиБ байтов страниц в одном запросе.
        if страницы.count < 256 { страницы[страница.sha256] = страница }
    }
}

struct СтраницыЗаписиРедактораFUMA: Codable, Equatable {
    struct Страница: Codable, Equatable {
        let адрес: ЛогическийАдресFUMOS
        let sha256: String
    }

    let длина: Int
    let страницы: [Страница]

    func прочитать(_ адрес: ЛогическийАдресFUMOS, из снимок: СнимокТекстовогоРедактораFUMA,
                   каталогКэша: URL?) throws -> Data {
        guard let индекс = страницы.firstIndex(where: { $0.адрес == адрес })
        else { throw ОтказИстории.неверныйВход }
        var байты = Data()
        try прочитать(индексы: индекс...индекс, из: снимок, каталогКэша: каталогКэша) { байты = $0.байты }
        return байты
    }

    func восстановить(_ источник: СнимокТекстовогоРедактораFUMA, каталогКэша: URL?,
                       кэшПакета: КэшПакетаСтраницFUMA? = nil)
        throws -> СнимокТекстовогоРедактораFUMA {
        var байты = Data()
        try прочитать(индексы: страницы.indices, из: источник, каталогКэша: каталогКэша, кэшПакета: кэшПакета) {
            байты.append($0.байты)
        }
        let снимок = try JSONDecoder().decode(СнимокТекстовогоРедактораFUMA.self, from: байты.prefix(длина))
        guard снимок == источник, снимок.текст.utf8.elementsEqual(источник.текст.utf8)
        else { throw ОтказИстории.неверныйВход }
        return снимок
    }

    func сохранитьКэш(_ снимок: СнимокТекстовогоРедактораFUMA, в каталог: URL) throws -> Int {
        var адреса = Set<ЛогическийАдресFUMOS>()
        let индексы = страницы.indices.filter { адреса.insert(страницы[$0].адрес).inserted }
        var добавлено = 0
        try прочитать(индексы: индексы, из: снимок, каталогКэша: каталог) { страница in
            let файл = каталог.appendingPathComponent(страница.sha256 + ".bin")
            do {
                guard try Data(contentsOf: файл) == страница.байты else { throw ОтказИстории.неверныйВход }
                return
            } catch let ошибка as CocoaError where ошибка.code == .fileReadNoSuchFile {
                let подготовка = каталог.appendingPathComponent(".страница-\(UUID())")
                try страница.байты.write(to: подготовка, options: .withoutOverwriting)
                defer { try? FileManager.default.removeItem(at: подготовка) }
                do {
                    try FileManager.default.linkItem(at: подготовка, to: файл)
                    добавлено += 1
                } catch let ошибка as CocoaError where ошибка.code == .fileWriteFileExists {
                    guard try Data(contentsOf: файл) == страница.байты else { throw ОтказИстории.неверныйВход }
                }
            }
        }
        return добавлено
    }

    private func прочитать(индексы: some Collection<Int>, из снимок: СнимокТекстовогоРедактораFUMA,
                           каталогКэша: URL?, кэшПакета: КэшПакетаСтраницFUMA? = nil,
                           получить: (ВосстановлениеСтраницыFUMA.Результат) throws -> Void) throws {
        let размер = СтраницыИсторииРедактораFUMA.размерСтраницы
        guard длина > 0, страницы.count == (длина - 1) / размер + 1
        else { throw ОтказИстории.неверныйВход }
        var адреса = Set<ЛогическийАдресFUMOS>()
        let наблюдения = индексы.map { страницы[$0] }.filter { адреса.insert($0.адрес).inserted }.map {
            ["адресРезультата": $0.адрес.смещение, "страницаSHA256": $0.sha256] as [String: Any]
        }
        let профиль = try СтраницыИсторииРедактораFUMA.профиль(наблюдения: наблюдения)
        let читатель = try ВосстановлениеСтраницыFUMA.ЧитательПрофиля(
            профиль: профиль, отпечаток: СтраницыИсторииРедактораFUMA.отпечаток(профиль))
        var пересчёт: Data?
        for индекс in индексы {
            if let страница = кэшПакета?.страницы[страницы[индекс].sha256] {
                try получить(страница)
                continue
            }
            let страница = try читатель.прочитать(адрес: страницы[индекс].адрес.смещение, кэш: nil,
                прочитатьНаблюдение: { хэш in
                    if let каталогКэша {
                        do {
                            return try Data(contentsOf: каталогКэша.appendingPathComponent(хэш + ".bin"))
                        } catch let ошибка as CocoaError where ошибка.code == .fileReadNoSuchFile {
                            // Вытесненная страница восстанавливается из журнала.
                        }
                    }
                    let байты = try пересчёт ?? СтраницыИсторииРедактораFUMA.закодировать(снимок)
                    guard байты.count == длина else { throw ОтказИстории.неверныйВход }
                    пересчёт = байты
                    return СтраницыИсторииРедактораFUMA.страница(байты, с: индекс * размер)
                }, прочитатьГраф: { _ in throw ОтказИстории.неверныйВход })
            кэшПакета?.запомнить(страница)
            try получить(страница)
        }
    }

    struct Распределение {
        // Адреса в этом пространстве действуют в пределах одного журнала.
        private var следующий = ЛогическийАдресFUMOS(пространство: 1, смещение: 4096)
        private var адреса: [String: ЛогическийАдресFUMOS] = [:]

        private mutating func адрес(для хэша: String) throws -> ЛогическийАдресFUMOS {
            if let адрес = адреса[хэша] { return адрес }
            let адрес = следующий
            следующий = try следующий.сдвинуть(на: UInt64(СтраницыИсторииРедактораFUMA.размерСтраницы))
            адреса[хэша] = адрес
            return адрес
        }

        mutating func принять(_ запись: СтраницыЗаписиРедактораFUMA) throws {
            guard запись.длина > 0,
                  запись.страницы.count == (запись.длина - 1) / СтраницыИсторииРедактораFUMA.размерСтраницы + 1
            else { throw ОтказИстории.неверныйВход }
            var кандидат = self
            for страница in запись.страницы {
                let хэш = страница.sha256
                guard хэш.utf8.count == 64, хэш.utf8.allSatisfy({ (48...57).contains($0) || (97...102).contains($0) }),
                      try кандидат.адрес(для: хэш) == страница.адрес
                else { throw ОтказИстории.неверныйВход }
            }
            self = кандидат
        }

        mutating func разместить(_ снимок: СнимокТекстовогоРедактораFUMA) throws -> СтраницыЗаписиРедактораFUMA {
            let байты = try СтраницыИсторииРедактораFUMA.закодировать(снимок)
            let размер = СтраницыИсторииРедактораFUMA.размерСтраницы
            let страницы = try stride(from: 0, to: байты.count, by: размер).map { начало in
                let страница = СтраницыИсторииРедактораFUMA.страница(байты, с: начало)
                let хэш = СтраницыИсторииРедактораFUMA.отпечаток(страница)
                return try Страница(адрес: адрес(для: хэш), sha256: хэш)
            }
            return .init(длина: байты.count, страницы: страницы)
        }
    }
}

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

    fileprivate static let размерСтраницы = 4096
    let каталог: URL
    private let карта: Карта
    private let читатель: ВосстановлениеСтраницыFUMA.ЧитательПрофиля

    fileprivate static func отпечаток(_ байты: Data) -> String {
        String(sha256Digest(байты).dropFirst("sha256:".count))
    }

    fileprivate static func профиль(наблюдения: [[String: Any]]) throws -> Data {
        try JSONSerialization.data(withJSONObject: [
            "схема": "fum.эталон-восстановления-страницы.2", "размерСтраницы": размерСтраницы,
            "рецепты": [], "наблюдения": наблюдения,
        ], options: [.sortedKeys])
    }

    fileprivate static func закодировать(_ снимок: СнимокТекстовогоРедактораFUMA) throws -> Data {
        let кодировщик = JSONEncoder()
        кодировщик.outputFormatting = [.sortedKeys]
        return try кодировщик.encode(снимок)
    }

    fileprivate static func страница(_ байты: Data, с начало: Int) -> Data {
        let длина = min(размерСтраницы, байты.count - начало)
        var страница = Data(байты[начало..<(начало + длина)])
        страница.append(Data(repeating: 0, count: размерСтраницы - длина))
        return страница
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
        var смещение = UInt64(размерСтраницы)
        var адресаСтраниц: [String: ЛогическийАдресFUMOS] = [:]
        var наблюдения: [[String: Any]] = []
        let записи = try версии.map { версия in
            let байты = try закодировать(история.прочитатьВерсию(версия).снимок)
            let адреса = try stride(from: 0, to: байты.count, by: размерСтраницы).map { начало in
                let страница = Self.страница(байты, с: начало)
                let хэш = отпечаток(страница)
                let файл = каталог.appendingPathComponent(хэш + ".bin")
                if let сохранённый = адресаСтраниц[хэш] {
                    guard try Data(contentsOf: файл) == страница else { throw ОтказИстории.неверныйВход }
                    return сохранённый
                }
                let адрес = ЛогическийАдресFUMOS(смещение: смещение)
                let (следующее, переполнение) = смещение.addingReportingOverflow(UInt64(размерСтраницы))
                guard !переполнение else { throw ОтказИстории.неверныйВход }
                try страница.write(to: файл, options: .withoutOverwriting)
                смещение = следующее
                адресаСтраниц[хэш] = адрес
                наблюдения.append(["адресРезультата": адрес.смещение, "страницаSHA256": хэш])
                return адрес
            }
            return Запись(версия: версия, адреса: адреса, длина: байты.count)
        }
        let профиль = try профиль(наблюдения: наблюдения)
        let карта = try кодировщик.encode(Карта(профиль: профиль, версии: записи))
        try карта.write(to: каталог.appendingPathComponent("карта.json"), options: .withoutOverwriting)
        return отпечаток(карта)
    }

    public init(каталог: URL, отпечатокКарты: String) throws {
        let байты = try Data(contentsOf: каталог.appendingPathComponent("карта.json"))
        guard Self.отпечаток(байты) == отпечатокКарты else { throw ОтказИстории.неверныйВход }
        self.каталог = каталог
        карта = try JSONDecoder().decode(Карта.self, from: байты)
        читатель = try .init(профиль: карта.профиль, отпечаток: Self.отпечаток(карта.профиль))
    }

    var версии: [СсылкаНаВерсиюFUMA] { карта.версии.map(\.версия) }

    func снимок(_ версия: СсылкаНаВерсиюFUMA, источник: СнимокТекстовогоРедактораFUMA? = nil)
        throws -> СнимокТекстовогоРедактораFUMA? {
        guard let запись = карта.версии.first(where: { $0.версия == версия }) else { return nil }
        guard запись.длина > 0, запись.адреса.count == (запись.длина - 1) / Self.размерСтраницы + 1
        else { throw ОтказИстории.невернаяЗапись(версия.номер) }
        var байты = Data()
        var пересчёт: Data?
        for (номер, адрес) in запись.адреса.enumerated() {
            guard адрес.пространство == 0 else { throw ОтказИстории.неверныйВход }
            let страница = try читатель.прочитать(
                адрес: адрес.смещение, кэш: nil,
                прочитатьНаблюдение: { хэш in
                    do {
                        return try Data(contentsOf: каталог.appendingPathComponent(хэш + ".bin"))
                    } catch let ошибка as CocoaError where ошибка.code == .fileReadNoSuchFile {
                        guard let источник else { throw ошибка }
                        let исходныеБайты = try пересчёт ?? Self.закодировать(источник)
                        guard исходныеБайты.count == запись.длина
                        else { throw ОтказИстории.невернаяЗапись(версия.номер) }
                        пересчёт = исходныеБайты
                        return Self.страница(исходныеБайты, с: номер * Self.размерСтраницы)
                    }
                },
                прочитатьГраф: { _ in throw ОтказИстории.неверныйВход })
            байты.append(страница.байты)
        }
        let снимок = try JSONDecoder().decode(СнимокТекстовогоРедактораFUMA.self, from: байты.prefix(запись.длина))
        guard источник.map({ $0 == снимок }) ?? true else { throw ОтказИстории.невернаяЗапись(версия.номер) }
        return снимок
    }
}
