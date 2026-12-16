import CGit2
import Darwin
import CryptoKit
import Foundation

// Репозиторий принадлежит диску цикла. Вызывается под его блокировкой.
enum ПамятьЦикла {
    enum Отказ: Error { case библиотека, история, кодОтсутствует }
    static func размерДискаДопустим(_ размер: Int) -> Bool {
        размер >= 1048576 && размер.isMultiple(of: 4096)
    }
    static let ветка = "refs/heads/fumos"
    #if FUMA_PAIRED_REPLAY
    private static let пара = true
    #else
    private static let пара = false
    #endif
    private struct Вычисление: Codable {
        let номер: UUID
        let исполнитель, запрос, ответ: String
        let ожидание: UInt8
        let правило: Data?
        let пара: Bool?
    }

    static func источник(в путь: URL, исполнитель: Data, запрос: Data, ответ: Data, ожидание: UInt8) throws -> String {
        try добавить(исполнитель, в: путь, раздел: "cycle-verifier/v1")
        try добавить(запрос, в: путь, раздел: "source-input/v1")
        let запись = Вычисление(номер: UUID(), исполнитель: отпечаток(исполнитель), запрос: отпечаток(запрос),
                                 ответ: отпечаток(ответ), ожидание: ожидание, правило: Data(правилоПовтора), пара: пара)
        let данные = try JSONEncoder().encode(запись)
        try добавить(данные, в: путь, раздел: "source-event/v1")
        return отпечаток(данные)
    }

    static func источник(_ ключ: String, из путь: URL) throws -> (код: Data, запрос: Data, ответ: String, ожидание: UInt8, правило: Data?, пара: Bool) {
        let данные = try блокКода(из: путь, раздел: "source-event/v1", код: ключ)
        let запись = try JSONDecoder().decode(Вычисление.self, from: данные)
        let запрос = try блокКода(из: путь, раздел: "source-input/v1", код: запись.запрос)
        guard запрос.count == 4096, верный(запись.ответ), запись.ожидание <= 3 else { throw Отказ.история }
        let код = try блокКода(из: путь, раздел: "cycle-verifier/v1", код: запись.исполнитель)
        return (код, запрос, запись.ответ, запись.ожидание, запись.правило, запись.пара == true)
    }

    struct Квитанция: Codable {
        let событие, исполнитель, ответ: String
        let строка, столбец: Int
        let ожидание: UInt8
        let правило: Data?
        let пара: Bool?
    }

    static func решение(_ событие: String, в путь: URL, проверка: Data, ответ: Data,
                        строка: Int, столбец: Int, ожидание: UInt8) throws -> String {
        try добавить(проверка, в: путь, раздел: "cycle-verifier/v1")
        let запись = Квитанция(событие: событие, исполнитель: отпечаток(проверка), ответ: отпечаток(ответ),
                               строка: строка, столбец: столбец, ожидание: ожидание, правило: Data(правилоПовтора), пара: пара)
        let данные = try JSONEncoder().encode(запись)
        try добавить(данные, в: путь, раздел: "cycle-verdict/v1")
        return отпечаток(данные)
    }

    static func решение(_ ключ: String, из путь: URL) throws -> (Квитанция, Data) {
        let данные = try блокКода(из: путь, раздел: "cycle-verdict/v1", код: ключ)
        let запись = try JSONDecoder().decode(Квитанция.self, from: данные)
        guard (0...2).contains(запись.строка), (0...3).contains(запись.столбец),
              запись.ожидание <= 2, верный(запись.ответ) else { throw Отказ.история }
        return (запись, try блокКода(из: путь, раздел: "cycle-verifier/v1", код: запись.исполнитель))
    }

    private struct Событие: Codable {
        let номер: UUID
        let до, после, граф, запись: String
    }

    // Наблюдение фиксирует и отклонённый результат. Оно не означает приём.
    static func событие(_ код: String, в путь: URL, вход: Data, выход: Data, граф: Data) throws -> String {
        guard размерДискаДопустим(вход.count), выход.count == вход.count else { throw Отказ.история }
        let до = отпечаток(вход), после = отпечаток(выход)
        let запись = try записатьРезультат(код, в: путь, до: до, после: после, граф: граф)
        try добавить(вход, в: путь, раздел: "cycle-input/v1")
        try добавить(граф, в: путь, раздел: "cycle-graph/v1")
        let событие = Событие(номер: UUID(), до: до, после: после, граф: отпечаток(граф), запись: запись)
        let данные = try JSONEncoder().encode(событие)
        try добавить(данные, в: путь, раздел: "cycle-event/v1")
        return отпечаток(данные)
    }

    static func восстановить(_ ключ: String, из путь: URL) throws -> (вход: Data, код: Data, после: String, до: String, граф: Data) {
        let данные = try блокКода(из: путь, раздел: "cycle-event/v1", код: ключ)
        let событие = try JSONDecoder().decode(Событие.self, from: данные)
        let вход = try блокКода(из: путь, раздел: "cycle-input/v1", код: событие.до)
        guard размерДискаДопустим(вход.count) else { throw Отказ.история }
        let граф = try блокКода(из: путь, раздел: "cycle-graph/v1", код: событие.граф)
        let (_, код) = try выбрать(.повтор(после: событие.после, запись: событие.запись),
                                   из: путь, до: событие.до, граф: граф)
        return (вход, код, событие.после, событие.до, граф)
    }

    private static func разделКода(_ до: String, _ граф: Data) throws -> String {
        guard верный(до),
              !граф.isEmpty else { throw Отказ.история }
        let ключ = отпечаток(граф)
        return "cycle-code/v1/\(до)/\(ключ)"
    }

    enum ЗапросКода {
        case новый(Data)
        case повтор(после: String, запись: String)
    }

    private static func отпечаток(_ данные: Data) -> String {
        SHA256.hash(data: данные).map { String(format: "%02x", $0) }.joined()
    }

    private static func верный(_ ключ: String) -> Bool {
        ключ.utf8.count == 64 && ключ.utf8.allSatisfy { (48...57).contains($0) || (97...102).contains($0) }
    }

    private static func разделРезультата(_ до: String, _ после: String, _ граф: Data) throws -> String {
        guard верный(до), верный(после), !граф.isEmpty else { throw Отказ.история }
        return "cycle-result/v1/\(до)/\(после)/\(отпечаток(граф))"
    }

    static func записатьРезультат(_ код: String, в путь: URL, до: String, после: String, граф: Data) throws -> String {
        guard верный(код) else { throw Отказ.история }
        let данные = Data(код.utf8)
        try добавить(данные, в: путь, раздел: разделРезультата(до, после, граф))
        return отпечаток(данные)
    }

    static func выбрать(_ запрос: ЗапросКода, из путь: URL, до: String, граф: Data) throws -> (String, Data) {
        let раздел = try разделКода(до, граф)
        let строка: Int
        let кандидат: Data?
        switch запрос {
        case .новый(let данные):
            строка = 0
            кандидат = данные
        case let .повтор(после, запись):
            строка = 1
            do {
                let адрес = try разделРезультата(до, после, граф)
                let ссылка = try блокКода(из: путь, раздел: адрес, код: запись)
                guard let ключ = String(data: ссылка, encoding: .utf8) else { throw Отказ.история }
                кандидат = try блокКода(из: путь, раздел: раздел, код: ключ)
            } catch Отказ.кодОтсутствует {
                кандидат = nil
            } catch Отказ.история {
                кандидат = Data()
            }
        }
        let состояние = кандидат.map { $0.isEmpty ? 2 : 1 } ?? 0
        let действие = источникКодаЦикла[строка * 3 + состояние]
        guard let данные = кандидат else { throw Отказ.история }
        let ключ = отпечаток(данные)
        switch действие {
        case 1 where строка == 0:
            try добавить(данные, в: путь, раздел: раздел)
            return (ключ, try блокКода(из: путь, раздел: раздел, код: ключ))
        case 2 where строка == 1: return (ключ, данные)
        default: throw Отказ.история
        }
    }

    private static func блокКода(из путь: URL, раздел: String, код: String) throws -> Data {
        guard верный(код),
              try путь.resourceValues(forKeys: [.isSymbolicLinkKey]).isSymbolicLink != true,
              git_libgit2_init() > 0 else { throw Отказ.история }
        defer { git_libgit2_shutdown() }
        var база, ссылка, блок: OpaquePointer?
        defer {
            git_blob_free(блок)
            git_reference_free(ссылка)
            git_repository_free(база)
        }
        try проверить(git_repository_open_bare(&база, путь.path))
        let статус = git_reference_lookup(&ссылка, база, "refs/fumos/\(раздел)/\(код)")
        if статус == GIT_ENOTFOUND.rawValue { throw Отказ.кодОтсутствует }
        try проверить(статус)
        guard let объект = git_reference_target(ссылка) else { throw Отказ.история }
        try проверить(git_blob_lookup(&блок, база, объект))
        guard let размер = Int(exactly: git_blob_rawsize(блок)), размер > 0,
              let начало = git_blob_rawcontent(блок) else { throw Отказ.история }
        let данные = Data(bytes: начало, count: размер)
        guard отпечаток(данные) == код else { throw Отказ.история }
        return данные
    }


    static func проверить(_ код: Int32) throws {
        guard код == 0 else { throw Отказ.библиотека }
    }

    // Запись наблюдения не продвигает ветку диска и не означает приём версии.
    static func наблюдать(_ ответ: Data, в путь: URL, до: String, после: String, ожидание: UInt8) throws {
        try добавить(ответ, в: путь, раздел: "decisions/\(до)/\(после)/\(ожидание)")
    }

    static func добавить(_ ответ: Data, в путь: URL, раздел: String) throws {
        guard try путь.resourceValues(forKeys: [.isSymbolicLinkKey]).isSymbolicLink != true,
              git_libgit2_init() > 0 else { throw Отказ.история }
        defer { git_libgit2_shutdown() }
        var база: OpaquePointer?, ссылка: OpaquePointer?
        defer {
            git_reference_free(ссылка)
            git_repository_free(база)
        }
        try проверить(git_repository_open_bare(&база, путь.path))
        let хеш = SHA256.hash(data: ответ).map { String(format: "%02x", $0) }.joined()
        let имя = "refs/fumos/\(раздел)/\(хеш)"
        var объект = git_oid()
        try ответ.withUnsafeBytes { буфер in
            try проверить(git_blob_create_from_buffer(&объект, база, буфер.baseAddress, буфер.count))
        }
        let код = git_reference_create(&ссылка, база, имя, &объект, 0, nil)
        if код == GIT_EEXISTS.rawValue {
            var прежний = git_oid()
            try проверить(git_reference_name_to_id(&прежний, база, имя))
            guard git_oid_equal(&прежний, &объект) == 1 else { throw Отказ.история }
        } else {
            try проверить(код)
        }
    }

    enum ПоискГрафа {
        case готов(Data)
        case проверка(Data, Int, Int)
    }

    static func граф(из путь: URL, диск: String, хеш: String, начальный: Data? = nil) throws -> ПоискГрафа {
        guard хеш.utf8.count == 64, хеш.utf8.allSatisfy({ (48...57).contains($0) || (97...102).contains($0) }),
              try путь.resourceValues(forKeys: [.isSymbolicLinkKey]).isSymbolicLink != true,
              git_libgit2_init() > 0 else { throw Отказ.история }
        defer { git_libgit2_shutdown() }
        var база: OpaquePointer?
        defer { git_repository_free(база) }
        try проверить(git_repository_open_bare(&база, путь.path))

        func прочесть(_ раздел: String) throws -> Data? {
            var ссылка: OpaquePointer?, блок: OpaquePointer?
            defer {
                git_blob_free(блок)
                git_reference_free(ссылка)
            }
            let код = git_reference_lookup(&ссылка, база, "refs/fumos/\(раздел)/\(диск)/\(хеш)")
            if код == GIT_ENOTFOUND.rawValue { return nil }
            try проверить(код)
            guard let объект = git_reference_target(ссылка) else { throw Отказ.история }
            try проверить(git_blob_lookup(&блок, база, объект))
            let размер = git_blob_rawsize(блок)
            guard размер > 0, размер <= 1016, let байты = git_blob_rawcontent(блок) else { throw Отказ.история }
            return Data(bytes: байты, count: Int(размер))
        }

        for (номер, раздел) in ["accepted", "prepared", "bundle"].enumerated() {
            let данные = try раздел == "bundle" ? начальный : прочесть(раздел)
            let состояние = данные.map { байты in
                SHA256.hash(data: байты).map { String(format: "%02x", $0) }.joined() == хеш ? 1 : 2
            } ?? 0
            if раздел == "prepared", состояние == 1, let данные {
                return .проверка(данные, номер, состояние)
            }
            let действие = источникГрафаПриёма[номер * 3 + состояние]
            switch действие {
            case 3: continue
            case 1:
                guard состояние == 1, let данные else { throw Отказ.история }
                return .готов(данные)
            default: throw Отказ.история
            }
        }
        throw Отказ.история
    }

    private static func создать(_ данные: Data, по адресу: URL) throws {
        let черновик = адресу.deletingLastPathComponent().appendingPathComponent(".цикл-\(UUID().uuidString)")
        let fd = open(черновик.path, O_WRONLY | O_CREAT | O_EXCL | O_CLOEXEC | O_NOFOLLOW, 0o600)
        guard fd >= 0 else { throw Отказ.история }
        var опубликован = false
        defer { if !опубликован { unlink(черновик.path) } }
        let файл = FileHandle(fileDescriptor: fd, closeOnDealloc: true)
        try файл.write(contentsOf: данные)
        try файл.synchronize()
        try файл.close()
        guard renamex_np(черновик.path, адресу.path, UInt32(RENAME_EXCL)) == 0 else { throw Отказ.история }
        опубликован = true
    }

    private static func прочитать(_ узел: OpaquePointer?, база: OpaquePointer?, имя: String, размер: Int) throws -> Data {
        var дерево: OpaquePointer?
        defer { git_tree_free(дерево) }
        try проверить(git_commit_tree(&дерево, узел))
        guard git_tree_entrycount(дерево) == 1,
              let запись = git_tree_entry_byname(дерево, имя),
              git_tree_entry_filemode(запись) == GIT_FILEMODE_BLOB else { throw Отказ.история }
        var блок: OpaquePointer?
        try проверить(git_blob_lookup(&блок, база, git_tree_entry_id(запись)))
        defer { git_blob_free(блок) }
        guard git_blob_rawsize(блок) == размер, let байты = git_blob_rawcontent(блок) else { throw Отказ.история }
        return Data(bytes: байты, count: размер)
    }

    private static func записать(_ данные: Data, имя: String, хеш новый: String, база: OpaquePointer?,
                                 ветка: String?, предок: OpaquePointer?) throws -> git_oid {
        var сборка: OpaquePointer?
        var автор: UnsafeMutablePointer<git_signature>?
        defer {
            git_signature_free(автор)
            git_treebuilder_free(сборка)
        }
        var объект = git_oid(), корень = git_oid(), коммит = git_oid()
        try данные.withUnsafeBytes { буфер in
            try проверить(git_blob_create_from_buffer(&объект, база, буфер.baseAddress, буфер.count))
        }
        try проверить(git_treebuilder_new(&сборка, база, nil))
        try проверить(git_treebuilder_insert(nil, сборка, имя, &объект, GIT_FILEMODE_BLOB))
        try проверить(git_treebuilder_write(&корень, сборка))
        var снимок: OpaquePointer?
        try проверить(git_tree_lookup(&снимок, база, &корень))
        defer { git_tree_free(снимок) }
        var родитель = предок
        try проверить(git_signature_now(&автор, "FUMOS", "fumos@localhost"))
        let число = родитель == nil ? 0 : 1
        try проверить(git_commit_create(&коммит, база, ветка, автор, автор, nil,
            "FUMOS SHA-256 " + новый, снимок, число, &родитель))
        return коммит
    }

    // Вызывается под замком каталога цикла. Явно назначенную базу не создаём.
    private static func приёмник(рядом путь: URL) throws -> String {
        let каталог = путь.deletingLastPathComponent()
        let адрес = каталог.appendingPathComponent("квитанции.git")
        if FileManager.default.fileExists(atPath: адрес.path) { return адрес.path }
        let черновик = каталог.appendingPathComponent(".квитанции-\(UUID().uuidString)")
        guard mkdir(черновик.path, 0o700) == 0 else { throw Отказ.история }
        var опубликован = false
        defer { if !опубликован { try? FileManager.default.removeItem(at: черновик) } }
        var база: OpaquePointer?
        defer { git_repository_free(база) }
        try проверить(git_repository_init(&база, черновик.path, 1))
        guard renamex_np(черновик.path, адрес.path, UInt32(RENAME_EXCL)) == 0 else { throw Отказ.история }
        опубликован = true
        return адрес.path
    }

    private static func доставить(_ текст: Data, хеш: String, каталог: String, строка: Int) throws -> Bool {
        guard каталог.hasPrefix("/"),
              try FileManager.default.attributesOfItem(atPath: каталог)[.type] as? FileAttributeType == .typeDirectory
        else { throw Отказ.история }
        var база, ссылка: OpaquePointer?
        defer {
            git_reference_free(ссылка)
            git_repository_free(база)
        }
        try проверить(git_repository_open_bare(&база, каталог))
        let имя = "refs/fum/receipts/" + хеш
        func состояние() throws -> Int {
            var запись, узел: OpaquePointer?
            defer {
                git_commit_free(узел)
                git_reference_free(запись)
            }
            let код = git_reference_lookup(&запись, база, имя)
            if код == GIT_ENOTFOUND.rawValue { return 0 }
            try проверить(код)
            guard let цель = git_reference_target(запись) else { return 2 }
            try проверить(git_commit_lookup(&узел, база, цель))
            guard git_commit_parentcount(узел) == 0 else { return 2 }
            return try прочитать(узел, база: база, имя: "cycle.sha256", размер: текст.count) == текст ? 1 : 2
        }
        switch приёмКвитанции[строка + (try состояние())] {
        case 1: return false
        case 2:
            var коммит = try записать(текст, имя: "cycle.sha256", хеш: хеш, база: база, ветка: nil, предок: nil)
            try проверить(git_reference_create(&ссылка, база, имя, &коммит, 0, nil))
            guard try состояние() == 1 else { throw Отказ.история }
            return true
        default: throw Отказ.история
        }
    }

    static func сохранить(_ данные: Data, исполнитель: isolated ЦиклВыпуска, в путь: URL, после предыдущая: Data?, версии: [String], создатьДиск: URL? = nil) throws -> Bool {
        dispatchPrecondition(condition: .notOnQueue(.main))
        func хеш(_ байты: Data) -> String {
            SHA256.hash(data: байты).map { String(format: "%02x", $0) }.joined()
        }
        let новый = хеш(данные)
        guard версии.count == 3, let диск = версии.firstIndex(of: новый) else { throw Отказ.история }
        var снимокИстории: Data?
        var история = 0
        guard git_libgit2_init() > 0 else { throw Отказ.библиотека }
        defer { git_libgit2_shutdown() }
        var база, родитель: OpaquePointer?
        defer {
            git_commit_free(родитель)
            git_repository_free(база)
        }
        let существует = FileManager.default.fileExists(atPath: путь.path)
        if существует {
            guard try путь.resourceValues(forKeys: [.isSymbolicLinkKey]).isSymbolicLink != true else { throw Отказ.история }
            try проверить(git_repository_open_bare(&база, путь.path))
        }
        var вершина = git_oid()
        let чтение = существует ? git_reference_name_to_id(&вершина, база, ветка) : GIT_ENOTFOUND.rawValue
        func сверить(_ узел: OpaquePointer?, ожидается: Int? = nil) throws -> (Data, Int) {
            var предок: OpaquePointer?
            defer {
                git_commit_free(предок)
            }
            let было = try прочитать(узел, база: база, имя: "cycle.raw", размер: данные.count)
            guard let позиция = версии.firstIndex(of: хеш(было)) else { throw Отказ.история }
            guard ожидается == nil || ожидается == позиция,
                  git_commit_parentcount(узел) == (позиция == 0 ? 0 : 1) else { throw Отказ.история }
            if позиция > 0 {
                try проверить(git_commit_parent(&предок, узел, 0))
                _ = try сверить(предок, ожидается: позиция - 1)
            }
            return (было, позиция)
        }
        if чтение == 0 {
            try проверить(git_commit_lookup(&родитель, база, &вершина))
            let (было, позиция) = try сверить(родитель)
            снимокИстории = было
            история = позиция + 1
            if let предыдущая, было != предыдущая && было != данные { throw Отказ.история }
        } else if существует {
            guard чтение == GIT_ENOTFOUND.rawValue, предыдущая == nil else { throw Отказ.история }
            var ссылки = git_strarray()
            try проверить(git_reference_list(&ссылки, база))
            defer { git_strarray_dispose(&ссылки) }
            var голова: OpaquePointer?
            try проверить(git_reference_lookup(&голова, база, "HEAD"))
            defer { git_reference_free(голова) }
            guard ссылки.count == 0, let цель = git_reference_symbolic_target(голова),
                  String(cString: цель) == ветка else { throw Отказ.история }
        }
        let действие = согласованиеДиска[история * 4 + (создатьДиск == nil ? диск + 1 : 0)]
        func подтвердить(_ номер: Int) throws -> Bool {
            let текст = Data((версии.joined(separator: "\n") + "\n").utf8)
            let строка = (номер - 1) * 3
            func передать(_ адрес: URL) throws -> Bool {
                var состояние = 0
                if FileManager.default.fileExists(atPath: адрес.path) {
                    let свойства = try FileManager.default.attributesOfItem(atPath: адрес.path)
                    состояние = 2
                    if свойства[.type] as? FileAttributeType == .typeRegular,
                       свойства[.referenceCount] as? Int == 1, свойства[.size] as? Int == текст.count,
                       try Data(contentsOf: адрес) == текст { состояние = 1 }
                }
                switch приёмКвитанции[строка + состояние] {
                case 1: return false
                case 2:
                    try создать(текст, по: адрес)
                    return true
                default: throw Отказ.история
                }
            }
            let локально = try передать(путь.deletingLastPathComponent().appendingPathComponent("принято.sha256"))
            guard приёмКвитанции[строка] == 2 else { return локально }
            let среда = ProcessInfo.processInfo.environment
            let git = try среда["FUMA_FUM_GIT"] ?? приёмник(рядом: путь)
            let доставлено = try доставить(текст, хеш: хеш(текст), каталог: git, строка: строка) || локально
            guard let каталог = среда["FUMA_FUM_INBOX"] else { return доставлено }
            guard каталог.hasPrefix("/"),
                  try FileManager.default.attributesOfItem(atPath: каталог)[.type] as? FileAttributeType == .typeDirectory
            else { throw Отказ.история }
            let адрес = URL(fileURLWithPath: каталог, isDirectory: true).appendingPathComponent("цикл.sha256")
            return try передать(адрес) || доставлено
        }
        switch действие {
        case 1: return try подтвердить(история)
        case 2:
            guard предыдущая == nil else { throw Отказ.история }
            if let создатьДиск {
                guard диск == 0 else { throw Отказ.история }
                try создать(данные, по: создатьДиск)
            }
            if !существует {
                try проверить(git_repository_init(&база, путь.path, 1))
                try проверить(git_repository_set_head(база, ветка))
            }
        case 3: break
        case 4:
            guard let создатьДиск, let снимокИстории, предыдущая == nil else { throw Отказ.история }
            try создать(снимокИстории, по: создатьДиск)
            _ = try подтвердить(история)
            return true
        default: throw Отказ.история
        }
        var коммит = try записать(данные, имя: "cycle.raw", хеш: новый, база: база, ветка: ветка, предок: родитель)
        try проверить(git_reference_name_to_id(&вершина, база, ветка))
        guard git_oid_equal(&вершина, &коммит) == 1 else { throw Отказ.история }
        _ = try подтвердить(диск + 1)
        return действие == 3 && предыдущая == nil
    }
}
