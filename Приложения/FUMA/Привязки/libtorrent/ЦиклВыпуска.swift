import CryptoKit
import Darwin
import Foundation

actor ЦиклВыпуска {
    static let общий = ЦиклВыпуска()
    private init() {}
    func итог(_ правило: Data, проверка: Data, вид: UInt8, код: UInt8, ожидание: UInt8, совпадение: Bool) async throws -> Bool {
        let вход = Data("[\(вид),\(код),\(ожидание),\(совпадение ? 1 : 0)]".utf8)
        let (решение, _) = try await вычислить(граф: правило, вход: вход,
            каталог: FileManager.default.temporaryDirectory, проверка: проверка)
        guard решение <= 1 else { throw Отказ.результат }
        return решение == 1
    }

    func повторитьРешение(_ ключ: String, из память: URL) async throws -> Bool {
        let (запись, проверка) = try ПамятьЦикла.решение(ключ, из: память)
        let шаг = try ПамятьЦикла.восстановить(запись.событие, из: память)
        try await повторить(запись.событие, из: память)
        let вход = Data("[\(запись.строка + 1),\(запись.столбец)]".utf8)
        let диск = try запрос(граф: шаг.граф, вход: вход, привязка: шаг.до + шаг.после)
        return try await повторитьПроверку(диск, проверка, запись.правило, запись.пара == true,
            запись.ответ, вид: 0, ожидание: запись.ожидание, совпадение: шаг.до == шаг.после)
    }

    private func проверяющий() throws -> Data {
        guard let путь = Bundle.main.url(forResource: "Решение", withExtension: "Image") else { throw Отказ.комплект }
        return try Data(contentsOf: путь)
    }

    // Для проверенного ключа из собственной истории. Диск рабочей ветки не подключается.
    func повторить(_ ключ: String, из память: URL) async throws {
        let шаг = try ПамятьЦикла.восстановить(ключ, из: память)
        let каталог = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: каталог, withIntermediateDirectories: false,
                                               attributes: [.posixPermissions: 0o700])
        defer { rmdir(каталог.path) }
        let образ = каталог.appendingPathComponent("guest.Image")
        let диск = каталог.appendingPathComponent("input.raw")
        try шаг.код.write(to: образ, options: .withoutOverwriting)
        defer { unlink(образ.path) }
        try шаг.вход.write(to: диск, options: .withoutOverwriting)
        defer { unlink(диск.path) }
        try await Машина.выполнить(["--проверить-arm64", образ.path, диск.path, "--запись"])
        let выход = try Data(contentsOf: диск)
        guard выход.count == шаг.вход.count,
              SHA256.hash(data: выход).map({ String(format: "%02x", $0) }).joined() == шаг.после
        else { throw Отказ.результат }
    }

    enum Отказ: Error { case графОтсутствует, размерГрафа, комплект, занят, диск, результат, нетПравила }

    private func загрузитьГраф(память: URL, диск: String) async throws -> Data {
        let хеш: String
        let начальный: Data?
        if let адрес = Bundle.main.url(forResource: "accepted-graph", withExtension: "sha256") {
            хеш = try String(contentsOf: адрес, encoding: .utf8)
            начальный = nil
        } else {
            guard let путь = Bundle.main.url(forResource: "Приём", withExtension: "fuma") else { throw Отказ.графОтсутствует }
            let байты = try Data(contentsOf: путь)
            начальный = байты
            хеш = SHA256.hash(data: байты).map { String(format: "%02x", $0) }.joined()
        }
        let поиск = try ПамятьЦикла.граф(из: память, диск: диск, хеш: хеш, начальный: начальный)
        switch поиск {
        case .готов(let граф): return граф
        case let .проверка(граф, номер, состояние):
            guard let путь = Bundle.main.url(forResource: "Источник", withExtension: "fuma") else { throw Отказ.комплект }
            let вход = Data("[\(номер),\(состояние)]".utf8)
            let (код, _) = try await вычислить(граф: Data(contentsOf: путь), вход: вход,
                каталог: память.deletingLastPathComponent(), привязка: диск + хеш, источник: (память, источникГрафаПриёма[номер * 3 + состояние]))
            guard код == 2, код == источникГрафаПриёма[номер * 3 + состояние] else { throw Отказ.результат }
            try Task.checkCancellation()
            try ПамятьЦикла.добавить(граф, в: память, раздел: "accepted/\(диск)")
            print("FUMA:SOURCE:RESTORE:\(диск):\(хеш)")
            return граф
        }
    }

    func проверитьИсточник() async throws {
        guard let путь = Bundle.main.url(forResource: "Источник", withExtension: "fuma") else { throw Отказ.комплект }
        let граф = try Data(contentsOf: путь)
        for (номер, ожидание) in источникГрафаПриёма.enumerated() {
            let вход = Data("[\(номер / 3),\(номер % 3)]".utf8)
            let (код, _) = try await вычислить(граф: граф, вход: вход, каталог: FileManager.default.temporaryDirectory)
            guard код == ожидание else { throw Отказ.результат }
            print("FUMA:SOURCE:\(код)")
        }
    }

    private func вычислить(граф: Data, вход: Data, каталог: URL, привязка: String? = nil, проверка: Data? = nil, источник: (URL, UInt8)? = nil) async throws -> (UInt8, Data) {
        let запрос = try запрос(граф: граф, вход: вход, привязка: привязка)
        let исполнитель = try проверка ?? проверяющий()
        let (код, ответ) = try await исполнить(запрос, исполнитель: исполнитель, каталог: каталог)
        if let (память, ожидание) = источник {
            let ключ = try ПамятьЦикла.источник(в: память, исполнитель: исполнитель, запрос: запрос,
                                                ответ: ответ, ожидание: ожидание)
            print("FUMA:SOURCE:EVENT:\(ключ)")
        }
        return (код, ответ)
    }

    private func запрос(граф: Data, вход: Data, привязка: String? = nil) throws -> Data {
        guard !граф.isEmpty, граф.count + вход.count <= 1016 else { throw Отказ.размерГрафа }
        var запрос = Data(count: 4096)
        for (смещение, длина) in [(0, граф.count), (4, вход.count)] {
            withUnsafeBytes(of: UInt32(длина).littleEndian) { запрос.replaceSubrange(смещение..<смещение+4, with: $0) }
        }
        запрос.replaceSubrange(8..<8+граф.count, with: граф)
        запрос.replaceSubrange(8+граф.count..<8+граф.count+вход.count, with: вход)
        // Сектор 3 сохраняет привязку запроса к паре снимков.
        if let привязка {
            guard привязка.utf8.count == 128 else { throw Отказ.комплект }
            запрос.replaceSubrange(1536..<1664, with: привязка.utf8)
        }
        return запрос
    }

    func повторитьИсточник(_ ключ: String, из память: URL) async throws -> Bool {
        let шаг = try ПамятьЦикла.источник(ключ, из: память)
        return try await повторитьПроверку(шаг.запрос, шаг.код, шаг.правило, шаг.пара,
            шаг.ответ, вид: 1, ожидание: шаг.ожидание, совпадение: false)
    }

    private func повторитьПроверку(_ диск: Data, _ проверка: Data, _ правило: Data?, _ пара: Bool,
        _ хеш: String, вид: UInt8, ожидание: UInt8, совпадение: Bool) async throws -> Bool {
        guard let правило else { throw Отказ.нетПравила }
        var кадр = диск
        if пара {
            let вход = Data("[\(вид),0,\(ожидание),\(совпадение ? 1 : 0)]".utf8)
            guard вход.count == 9, диск.count == 4096, диск[2048...].allSatisfy({ $0 == 0 })
            else { throw Отказ.комплект }
            let второй = try запрос(граф: правило, вход: вход)
            кадр.replaceSubrange(2048..<3072, with: второй.prefix(1024))
        }
        let (код, данные) = try await исполнить(кадр, исполнитель: проверка,
            каталог: FileManager.default.temporaryDirectory, пара: пара)
        // После полной проверки кадра сверяем исходный одиночный ответ с архивом.
        var ответ = данные
        if пара {
            ответ[1024] = 1
            ответ[1033] = 0
            ответ.replaceSubrange(2048..<3072, with: диск[2048..<3072])
        }
        guard SHA256.hash(data: ответ).map({ String(format: "%02x", $0) }).joined() == хеш
        else { throw Отказ.результат }
        if пара { return данные[1033] == 49 }
        return try await итог(правило, проверка: проверка, вид: вид, код: код, ожидание: ожидание, совпадение: совпадение)
    }

    private func исполнить(_ исходный: Data, исполнитель: Data, каталог: URL, пара: Bool = false) async throws -> (UInt8, Data) {
        guard исходный.count == 4096 else { throw Отказ.комплект }
        var запрос = исходный
        let образ = каталог.appendingPathComponent(".проверка-\(UUID().uuidString).Image")
        try исполнитель.write(to: образ, options: .withoutOverwriting)
        defer { unlink(образ.path) }
        let канал = каталог.appendingPathComponent(".решение-\(UUID().uuidString).raw")
        try запрос.write(to: канал, options: .withoutOverwriting)
        defer { unlink(канал.path) }
        try await Машина.выполнить(["--проверить-arm64", образ.path, канал.path, "--запись"])
        let ответ = try Data(contentsOf: канал)
        guard ответ.count == запрос.count, (48...51).contains(ответ[1032]) else { throw Отказ.результат }
        let код = ответ[1032] - 48
        запрос[1024] = пара ? 2 : 1
        if пара {
            guard (48...49).contains(ответ[1033]) else { throw Отказ.результат }
            запрос[1033] = ответ[1033]
        }
        запрос[1032] = ответ[1032]
        guard ответ == запрос else { throw Отказ.результат }
        return (код, ответ)
    }

    func решение(граф: Data, память: URL, строка: Int, столбец: Int, до: String, после: String, событие: String, проверка: Data) async throws -> UInt8 {
        guard (0...2).contains(строка), (0...3).contains(столбец) else { throw Отказ.результат }
        let каталог = память.deletingLastPathComponent()
        let вход = Data("[\(строка + 1),\(столбец)]".utf8)
        let (код, ответ) = try await вычислить(граф: граф, вход: вход, каталог: каталог, привязка: до + после, проверка: проверка)
        guard код <= 2 else { throw Отказ.результат }
        let ожидание = приёмДискаГостя[строка * 4 + столбец]
        try ПамятьЦикла.наблюдать(ответ, в: память,
                                  до: до, после: после, ожидание: ожидание)
        let ключ = try ПамятьЦикла.решение(событие, в: память, проверка: проверка, ответ: ответ,
            строка: строка, столбец: столбец, ожидание: ожидание)
        print("FUMA:VERDICT:\(ключ)")
        guard код == ожидание else {
            if Bundle.main.bundleIdentifier == "org.fum-lab.fuma.vz.window-test" {
                print("FUMA:CHECK:[\(строка + 1),\(столбец),\(код),\(ожидание)]")
            }
            throw Отказ.результат
        }
        return код
    }

    static func шаг(каталог: URL, доЗавершения: Bool = false) async throws {
        try await общий.выполнить(каталог: каталог, доЗавершения: доЗавершения)
    }

    private func выполнить(каталог: URL, доЗавершения: Bool) async throws {
        dispatchPrecondition(condition: .notOnQueue(.main))
        guard let образ = Bundle.main.url(forResource: "Цикл", withExtension: "Image"),
              let начало = Bundle.main.url(forResource: "Цикл", withExtension: "raw"),
              let список = Bundle.main.url(forResource: "Цикл", withExtension: "sha256")
        else { throw Отказ.комплект }
        let версии = try String(contentsOf: список, encoding: .utf8).split(separator: "\n").map(String.init)
        guard версии.count == 3, Set(версии).count == 3 else { throw Отказ.комплект }
        let файлы = FileManager.default
        try файлы.createDirectory(at: каталог, withIntermediateDirectories: true, attributes: [.posixPermissions: 0o700])
        let замок = open(каталог.appendingPathComponent("писатель").path,
                         O_CREAT | O_RDWR | O_EXLOCK | O_NONBLOCK | O_NOFOLLOW | O_CLOEXEC, 0o600)
        guard замок >= 0 else { throw Отказ.занят }
        defer { close(замок) }
        let диск = каталог.appendingPathComponent("цикл.raw")
        let размер = try начало.resourceValues(forKeys: [.fileSizeKey]).fileSize
        guard let размер, ПамятьЦикла.размерДискаДопустим(размер) else { throw Отказ.комплект }
        func снимок(_ файл: URL) throws -> (Data, String) {
            let свойства = try файлы.attributesOfItem(atPath: файл.path)
            guard свойства[.type] as? FileAttributeType == .typeRegular,
                  свойства[.referenceCount] as? Int == 1,
                  свойства[.size] as? Int == размер else { throw Отказ.диск }
            let данные = try Data(contentsOf: файл)
            guard данные.count == размер else { throw Отказ.диск }
            return (данные, SHA256.hash(data: данные).map { String(format: "%02x", $0) }.joined())
        }
        let отсутствует = !файлы.fileExists(atPath: диск.path)
        let память = каталог.appendingPathComponent("память.git")
        var (исходные, до) = try снимок(отсутствует ? начало : диск)
        if отсутствует && до != версии[0] { throw Отказ.комплект }
        guard версии.contains(до) else { throw Отказ.диск }
        if try ПамятьЦикла.сохранить(исходные, исполнитель: self, в: память, после: nil, версии: версии,
                                      создатьДиск: отсутствует ? диск : nil) {
            if отсутствует {
                (исходные, до) = try снимок(диск)
                guard версии.contains(до) else { throw Отказ.диск }
                print("FUMA:CYCLE:RESTORED:\(до)")
            } else {
                print("FUMA:CYCLE:RECOVERED:\(до)")
            }
            if !доЗавершения {
                _ = try await загрузитьГраф(память: память, диск: до)
                return
            }
        }
        var посещены = Set<Int>()
        while let индекс = версии.firstIndex(of: до) {
            let граф = try await загрузитьГраф(память: память, диск: до)
            // Диагональ графа «принять-диск-гостя» отмечает устойчивую версию.
            if доЗавершения && приёмДискаГостя[индекс * 4 + индекс + 1] == 2 { return }
            guard посещены.insert(индекс).inserted else { throw Отказ.результат }
            try Task.checkCancellation()
            // Гость получает отдельный файл. Принятый диск остаётся доступным до проверки.
            let проба = каталог.appendingPathComponent(".гость-\(UUID().uuidString).raw")
            try файлы.copyItem(at: диск, to: проба)
            var опубликована = false
            defer { if !опубликована { unlink(проба.path) } }
            let (ключКода, кодГостя) = try ПамятьЦикла.выбрать(.новый(Data(contentsOf: образ)), из: память, до: до, граф: граф)
            let копия = каталог.appendingPathComponent(".код-\(UUID().uuidString).Image")
            try кодГостя.write(to: копия, options: .withoutOverwriting)
            defer { unlink(копия.path) }
            try await Машина.выполнить(["--проверить-arm64", копия.path, проба.path, "--запись"])
            let (результат, после) = try снимок(проба)
            let событие = try ПамятьЦикла.событие(ключКода, в: память, вход: исходные, выход: результат, граф: граф)
            print("FUMA:EVENT:\(событие)")
            let столбец = версии.firstIndex(of: после).map { $0 + 1 } ?? 0
            let код = try await решение(граф: граф, память: память, строка: индекс, столбец: столбец, до: до, после: после, событие: событие, проверка: проверяющий())
            guard try снимок(диск).0 == исходные, try снимок(проба).0 == результат else { throw Отказ.диск }
            switch код {
            case 1:
                let файл = try FileHandle(forWritingTo: проба)
                try файл.synchronize()
                try файл.close()
                try ПамятьЦикла.добавить(граф, в: память, раздел: "prepared/\(после)")
                guard rename(проба.path, диск.path) == 0 else { throw Отказ.диск }
                опубликована = true
            case 2:
                guard результат == исходные else { throw Отказ.результат }
            default:
                throw Отказ.результат
            }
            _ = try ПамятьЦикла.сохранить(результат, исполнитель: self, в: память, после: исходные, версии: версии)
            try ПамятьЦикла.добавить(граф, в: память, раздел: "accepted/\(после)")
            print("FUMA:CYCLE:\(до):\(после)")
            if !доЗавершения { return }
            (исходные, до) = (результат, после)
        }
        throw Отказ.результат
    }
}
