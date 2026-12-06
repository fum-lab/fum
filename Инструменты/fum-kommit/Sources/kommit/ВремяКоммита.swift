import Darwin
import Foundation

struct ИнтервалКоммита: Codable, Equatable, Sendable {
    let домен: UUID
    let начало, конец: UInt64

    var длительностьНс: UInt64? {
        конец >= начало ? конец - начало : nil
    }

    func перекрытиеНс(с другой: Self) -> UInt64? {
        guard домен == другой.домен, длительностьНс != nil, другой.длительностьНс != nil else { return nil }
        let от = max(начало, другой.начало)
        let до = min(конец, другой.конец)
        return до > от ? до - от : 0
    }
}

struct КвитанцияВремениКоммита: Codable, Equatable, Sendable {
    struct Сборка: Codable, Equatable, Sendable {
        let коммит: String
        let интервал: ИнтервалКоммита
    }

    let коммит: String
    let подготовка, проверки, git, доставка: ИнтервалКоммита?
    let сборка: Сборка?
    var доставкаПодтверждена: Bool? = nil

    var интервалСборки: ИнтервалКоммита? {
        сборка?.коммит == коммит ? сборка?.интервал : nil
    }
}


struct ЧасыКоммита: Sendable {
    let домен: UUID

    init() {
        var байты = [UInt8](repeating: 0, count: 37)
        var длина = байты.count
        let итог = байты.withUnsafeMutableBytes { адрес in
            sysctlbyname("kern.bootsessionuuid", адрес.baseAddress, &длина, nil, 0)
        }
        let uuid = итог == 0 && длина == 37 && байты.last == 0
            ? UUID(uuidString: String(decoding: байты.dropLast(), as: UTF8.self)) : nil
        домен = uuid ?? UUID()
    }

    var сейчас: UInt64 { DispatchTime.now().uptimeNanoseconds }

    func интервал(с начала: UInt64) -> ИнтервалКоммита {
        .init(домен: домен, начало: начала, конец: сейчас)
    }
}

struct КаталогЗамеровКоммита {
    static let переменная = "FUM_COMMIT_TIMING_DIR"
    let каталог: URL

    init?(корень: String) {
        guard let путь = ProcessInfo.processInfo.environment[Self.переменная] else { return nil }
        let адрес = URL(fileURLWithPath: путь, isDirectory: true).resolvingSymlinksInPath()
        let дерево = URL(fileURLWithPath: корень, isDirectory: true).resolvingSymlinksInPath()
        guard путь.hasPrefix("/"), адрес.path != дерево.path,
              !адрес.path.hasPrefix(дерево.path + "/"),
              (try? адрес.resourceValues(forKeys: [.isDirectoryKey]).isDirectory) == true else {
            FileHandle.standardError.write(Data("Замер коммита: нужен существующий каталог вне checkout.\n".utf8))
            return nil
        }
        каталог = адрес
    }

    func сохранить(_ значение: some Encodable, имя: String) {
        do {
            let кодировщик = JSONEncoder()
            кодировщик.outputFormatting = [.prettyPrinted, .sortedKeys]
            let данные = try кодировщик.encode(значение) + Data([10])
            try данные.write(to: каталог.appendingPathComponent(имя), options: .withoutOverwriting)
        } catch {
            FileHandle.standardError.write(Data("Замер коммита: квитанция \(имя) не записана: \(error).\n".utf8))
        }
    }
}

struct ПодготовкаЗамераКоммита: Codable, Equatable, Sendable {
    let ветка, родитель, дерево: String
    let интервал: ИнтервалКоммита

    init(снимок: Snimok, интервал: ИнтервалКоммита) {
        ветка = снимок.vetka
        родитель = снимок.baza
        дерево = снимок.derevo
        self.интервал = интервал
    }

    var имя: String { Self.имя(родитель: родитель, дерево: дерево) }

    static func имя(родитель: String, дерево: String) -> String {
        "подготовка-\(родитель)-\(дерево).json"
    }

    func соответствует(_ снимок: Snimok) -> Bool {
        ветка == снимок.vetka && родитель == снимок.baza && дерево == снимок.derevo
    }
}

extension КаталогЗамеровКоммита {
    func прочитатьПодготовку(_ снимок: Snimok) -> ИнтервалКоммита? {
        let имя = ПодготовкаЗамераКоммита.имя(родитель: снимок.baza, дерево: снимок.derevo)
        guard let данные = try? Data(contentsOf: каталог.appendingPathComponent(имя)),
              let подготовка = try? JSONDecoder().decode(ПодготовкаЗамераКоммита.self, from: данные),
              подготовка.соответствует(снимок) else { return nil }
        return подготовка.интервал
    }
}

func показатьВремяКоммита(каталог путь: String, oid: String) throws {
    guard путь.hasPrefix("/"), oid.utf8.count == 40,
          oid.utf8.allSatisfy({ (48...57).contains($0) || (97...102).contains($0) }) else {
        throw Oshibka.argumentyi
    }
    let каталог = URL(fileURLWithPath: путь, isDirectory: true)
    let декодировщик = JSONDecoder()
    let данные = try Data(contentsOf: каталог.appendingPathComponent("коммит-\(oid).json"))
    let квитанция = try декодировщик.decode(КвитанцияВремениКоммита.self, from: данные)
    guard квитанция.коммит == oid else { throw Oshibka.sostoyaniye }
    let файлСборки = каталог.appendingPathComponent("сборка-\(oid).json")
    var интервалСборки = квитанция.интервалСборки
    if FileManager.default.fileExists(atPath: файлСборки.path) {
        let сборка = try декодировщик.decode(КвитанцияВремениКоммита.Сборка.self, from: Data(contentsOf: файлСборки))
        guard сборка.коммит == oid else { throw Oshibka.sostoyaniye }
        интервалСборки = сборка.интервал
    }
    let интервалы: [(String, ИнтервалКоммита?)] = [
        ("подготовка", квитанция.подготовка), ("проверки", квитанция.проверки),
        ("git", квитанция.git), ("доставка", квитанция.доставка), ("сборка", интервалСборки)
    ]
    let длительности = интервалы.map { (имя, интервал) in
        ["этап": имя, "длительностьНс": интервал?.длительностьНс as Any? ?? NSNull()] as [String: Any]
    }
    var перекрытия: [[String: Any]] = []
    for (индекс, первая) in интервалы.enumerated() {
        for вторая in интервалы.dropFirst(индекс + 1) {
            let длительность = первая.1.flatMap { левая in вторая.1.flatMap { левая.перекрытиеНс(с: $0) } }
            перекрытия.append(["этапы": [первая.0, вторая.0], "длительностьНс": длительность as Any? ?? NSNull()])
        }
    }
    let итог: [String: Any] = [
        "схема": "fum.время-коммита.1",
        "коммит": oid,
        "доставкаПодтверждена": квитанция.доставкаПодтверждена as Any? ?? NSNull(),
        "длительности": длительности,
        "перекрытия": перекрытия
    ]
    let вывод = try JSONSerialization.data(withJSONObject: итог, options: [.sortedKeys, .prettyPrinted])
    FileHandle.standardOutput.write(вывод + Data([10]))
}
