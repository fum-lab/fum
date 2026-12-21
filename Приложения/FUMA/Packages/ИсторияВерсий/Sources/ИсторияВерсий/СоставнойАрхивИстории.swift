#if os(Linux)
import Glibc
#else
import Darwin
#endif
import FUMStructuringOperatorMemory
import КонтейнерНаблюдений
import Foundation

protocol НосительИстории {
    var кореньДанных: URL { get }
    var каталогиДанных: [URL] { get }
    var сегментЗаписи: Сегмент? { get }
    var записи: [Квитанция] { get }
    var последняяКвитанция: Квитанция? { get }
    var рост: [Сегмент.Прирост] { get }
    var естьХвост: Bool { get }
    func проверитьПраваЧтения() throws
    func скопироватьПодтверждённое(в каталог: URL) throws -> КвитанцияКопииСегмента
    func извлечь(_ идентификатор: String) throws -> Data
    func добавить(_ описание: ОписаниеНаблюдения, данные: Data) throws -> Квитанция
}

extension Сегмент: НосительИстории {
    var сегментЗаписи: Сегмент? { self }
    var каталогиДанных: [URL] { [кореньДанных] }
}

struct ГраницаПродолженияИстории: Codable, Equatable {
    let начало: Int
    let записейПредшественника: Int
    let хэшПредшественника: String

    init(предыдущий: Сегмент, начало: Int) throws {
        self.начало = начало
        записейПредшественника = предыдущий.записи.count
        хэшПредшественника = try предыдущий.хэшПодтверждённойЦепочки()
    }

    var описание: ОписаниеНаблюдения {
        .init(идентификатор: "граница-предшественника", тип: "fum.продолжение-истории",
              источник: "история-версий", время: "граница", спецификация: Data("fum.граница-истории.1".utf8))
    }
}

/// Держит замки всех файлов, пока снимок истории доступен для чтения.
final class СоставнойАрхивИстории: НосительИстории {
    let кореньДанных: URL
    var каталогиДанных: [URL] { сегменты.map(\.кореньДанных) }
    var записи: [Квитанция] { рост.map(\.квитанция) }
    var последняяКвитанция: Квитанция? { рост.last?.квитанция }
    private(set) var рост: [Сегмент.Прирост]
    var сегментЗаписи: Сегмент? { писатель }
    var естьХвост: Bool { (писатель ?? сегменты.last)?.естьХвост ?? false }

    private var сегменты: [Сегмент]
    private var расположение: [String: Сегмент]
    private var писатель: Сегмент?

    init(первый: Сегмент, продолжения: [URL], записьВПоследнийСегмент: Bool) throws {
        кореньДанных = первый.кореньДанных
        var файлы = [первый]
        var строки = первый.рост
        var индекс = Dictionary(uniqueKeysWithValues: строки.map { ($0.квитанция.описание.идентификатор, первый) })
        var каталоги: Set<URL> = [первый.кореньДанных.standardizedFileURL]
        for (индексСегмента, каталог) in продолжения.enumerated() {
            let номер = строки.count
            let предыдущий = файлы[файлы.count - 1]
            let ожидаемая = try ГраницаПродолженияИстории(предыдущий: предыдущий, начало: номер)
            guard каталоги.insert(каталог.absoluteURL.standardizedFileURL).inserted else {
                throw ОтказИстории.невернаяЗапись(номер)
            }
            let запись = записьВПоследнийСегмент && индексСегмента == продолжения.count - 1
            let файл: Сегмент
            do {
                файл = try Сегмент(кореньДанных: каталог, запись: запись, создать: false)
            } catch where !запись {
                throw ОтказИстории.невернаяЗапись(номер)
            }
            if запись, файл.естьХвост { throw ОшибкаКонтейнера.неполныйХвост }
            guard let перваяЗапись = файл.записи.first, перваяЗапись.описание == ожидаемая.описание,
                  let данные = try? файл.извлечь(перваяЗапись.описание.идентификатор),
                  try каноническиеДанные(ожидаемая) == данные
            else { throw ОтказИстории.невернаяЗапись(номер) }
            for строка in файл.рост.dropFirst() {
                let имя = строка.квитанция.описание.идентификатор
                guard индекс[имя] == nil else { throw ОтказИстории.невернаяЗапись(строки.count) }
                индекс[имя] = файл
                строки.append(строка)
            }
            файлы.append(файл)
        }
        рост = строки
        сегменты = файлы
        расположение = индекс
        if записьВПоследнийСегмент { писатель = файлы.last }
    }

    func начатьПродолжение(в каталог: URL) throws {
        guard let предыдущий = сегменты.last else {
            throw ОтказИстории.несовместимыйСегмент
        }
        try проверитьПраваЧтения()
        if let писатель { try писатель.замкнутьПодтверждённуюЗапись() }
        let граница = try ГраницаПродолженияИстории(предыдущий: предыдущий, начало: рост.count)
        try FileManager.default.createDirectory(at: каталог, withIntermediateDirectories: false,
            attributes: [.posixPermissions: 0o700])
        let файл = try Сегмент(кореньДанных: каталог, запись: true)
        _ = try файл.добавить(граница.описание, данные: каноническиеДанные(граница))
        сегменты.append(файл)
        писатель = файл
    }

    func проверитьПраваЧтения() throws {
        for сегмент in сегменты { try сегмент.проверитьПраваЧтения() }
    }

    func извлечь(_ идентификатор: String) throws -> Data {
        try проверитьПраваЧтения()
        guard let сегмент = расположение[идентификатор] else { throw ОшибкаКонтейнера.нетЗаписи }
        return try сегмент.извлечь(идентификатор)
    }

    func добавить(_ описание: ОписаниеНаблюдения, данные: Data) throws -> Квитанция {
        guard let писатель, расположение[описание.идентификатор] == nil else {
            throw ОтказИстории.несовместимыйСегмент
        }
        try проверитьПраваЧтения()
        let запись = try писатель.добавить(описание, данные: данные)
        расположение[описание.идентификатор] = писатель
        if let строка = писатель.рост.last { рост.append(строка) }
        return запись
    }

    private static let имяПродолжений = "Продолжения"
    private static let имяКвитанции = "полнота"
    private static let версияКвитанции = "fum.копия-истории.1"

    static func продолженияКопии(в каталог: URL) throws -> [URL] {
        let файлы = FileManager.default
        let именаКорня: [String]
        do {
            именаКорня = try файлы.contentsOfDirectory(atPath: каталог.path)
        } catch let ошибка as CocoaError where ошибка.code == .fileReadNoSuchFile || ошибка.code == .fileNoSuchFile {
            return []
        }
        guard именаКорня.contains(имяПродолжений) else { return [] }
        let корень = каталог.appending(path: имяПродолжений, directoryHint: .isDirectory)
        guard try файлы.attributesOfItem(atPath: корень.path)[.type] as? FileAttributeType == .typeDirectory
        else { throw ОтказИстории.несовместимыйСегмент }
        let имена = try файлы.contentsOfDirectory(atPath: корень.path)
        let число = имена.count - 1
        guard число > 0, имена.contains(имяКвитанции) else { throw ОтказИстории.несовместимыйСегмент }
        let квитанция = корень.appending(path: имяКвитанции)
        let ожидается = данныеКвитанции(продолжений: число)
        let дескриптор = open(квитанция.path, O_RDONLY | O_CLOEXEC | O_NOFOLLOW | O_NONBLOCK)
        guard дескриптор >= 0 else { throw ОтказИстории.несовместимыйСегмент }
        let файл = FileHandle(fileDescriptor: дескриптор, closeOnDealloc: true)
        var сведения = stat()
        guard fstat(дескриптор, &сведения) == 0, (сведения.st_mode & S_IFMT) == S_IFREG,
              сведения.st_size == ожидается.count,
              try файл.read(upToCount: ожидается.count + 1) == ожидается else {
            throw ОтказИстории.несовместимыйСегмент
        }
        let номера = (1...число).map(String.init)
        guard Set(имена) == Set(номера + [имяКвитанции]) else { throw ОтказИстории.несовместимыйСегмент }
        return номера.map { корень.appending(path: $0, directoryHint: .isDirectory) }
    }

    private static func данныеКвитанции(продолжений число: Int) -> Data {
        Data("\(версияКвитанции) \(число)\n".utf8)
    }

    func скопироватьСегменты(в назначение: URL, журналы: (URL, URL) throws -> Void)
        throws -> КвитанцияКопииСоставногоАрхиваFUMA {
        let файлы = FileManager.default
        guard try файлы.contentsOfDirectory(atPath: назначение.path).isEmpty
        else { throw ОтказИстории.неверныйВход }
        for сегмент in сегменты {
            let источник = сегмент.кореньДанных.resolvingSymlinksInPath()
            let цель = назначение.resolvingSymlinksInPath()
            var цельВИсточнике: FileManager.URLRelationship = .other
            var источникВЦели: FileManager.URLRelationship = .other
            try файлы.getRelationship(&цельВИсточнике, ofDirectoryAt: источник, toItemAt: цель)
            try файлы.getRelationship(&источникВЦели, ofDirectoryAt: цель, toItemAt: источник)
            guard цельВИсточнике == .other, источникВЦели == .other else { throw ОтказИстории.неверныйВход }
        }
        try проверитьПраваЧтения()
        let продолжения = назначение.appending(path: Self.имяПродолжений, directoryHint: .isDirectory)
        try файлы.createDirectory(at: продолжения, withIntermediateDirectories: false,
            attributes: [.posixPermissions: 0o700])
        var пути: [String] = []
        var квитанции: [КвитанцияКопииСегмента] = []
        for (индекс, сегмент) in сегменты.enumerated() {
            let цель: URL
            if индекс == 0 {
                цель = назначение
            } else {
                let путь = "\(Self.имяПродолжений)/\(индекс)"
                цель = назначение.appending(path: путь, directoryHint: .isDirectory)
                try файлы.createDirectory(at: цель, withIntermediateDirectories: true,
                    attributes: [.posixPermissions: 0o700])
                пути.append(путь)
            }
            квитанции.append(try сегмент.скопироватьПодтверждённое(в: цель))
            try журналы(сегмент.кореньДанных, цель)
        }
        try Self.данныеКвитанции(продолжений: пути.count).write(
            to: продолжения.appending(path: Self.имяКвитанции), options: .atomic)
        return .init(продолжения: пути, сегменты: квитанции)
    }

    func скопироватьПодтверждённое(в каталог: URL) throws -> КвитанцияКопииСегмента {
        throw ОтказИстории.несовместимыйСегмент
    }
}

public struct КвитанцияКопииСоставногоАрхиваFUMA: Encodable, Sendable {
    public let продолжения: [String]
    public let сегменты: [КвитанцияКопииСегмента]
}
