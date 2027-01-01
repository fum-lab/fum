import Darwin
import CryptoKit
import ПланировщикПроцессов
import Foundation
import chteniyemodelikhoda
import FUMStructuringOperatorMemory

private let общийРепозиторий = "fum-lab/fum"

struct НазначениеGit: Equatable {
    let репозиторий: String
    let адресОтправки: String?

    func основнаяВетка(_ ref: String) -> Bool {
        let имя = "refs/heads/\(репозиторий)"
        return ref == имя.lowercased() || ref == имя + "/master"
    }

    func веткаИсполнителя(_ ref: String) -> Bool {
        ref.hasPrefix("refs/heads/\(репозиторий)/codex/") ||
            ref.hasPrefix("refs/heads/codex/\(репозиторий.lowercased())/")
    }

    func допускает(_ ref: String) -> Bool {
        основнаяВетка(ref) || веткаИсполнителя(ref)
    }
}

enum Oshibka: Error {
    case argumentyi, git, sostoyaniye, bypassAttribution
    case чтениеОбъекта(String)
    case историяВнеИндекса(String)
    case данныеКоммиттера(String)
    case атрибуцияНеПодтверждена(String)
}

struct Repozitorij {
    let korenj: String

    // Путь служит байтовым ключом, объект берём из той же записи diff-tree.
    struct ИзменениеGit {
        let объект: String
        let прежний: String?
        let режим: String
        let вход: Data
    }

    func git(_ argumentyi: String..., параметры: [String] = [], средаВызова: [String: String] = [:], нетСовпаденийДопустимо: Bool = false) throws -> Data {
        let process = Process()
        let vyvod = Pipe()
        process.executableURL = URL(fileURLWithPath: "/usr/bin/git")
        process.arguments = ["-C", korenj, "-c", "core.hooksPath=/dev/null"] + параметры + argumentyi
        let sreda = [
            "PATH": "/usr/bin:/bin", "LC_ALL": "C", "GIT_TERMINAL_PROMPT": "0",
            "GIT_OPTIONAL_LOCKS": "0", "GIT_NO_LAZY_FETCH": "1", "GIT_NO_REPLACE_OBJECTS": "1",
            "GIT_CONFIG_NOSYSTEM": "1", "GIT_CONFIG_GLOBAL": "/dev/null", "GIT_ATTR_NOSYSTEM": "1",
        ]
        process.environment = sreda.merging(средаВызова) { _, novoye in novoye }
        process.standardInput = FileHandle.nullDevice
        process.standardOutput = vyvod
        process.standardError = FileHandle.nullDevice
        let завершение = DispatchSemaphore(value: 0)
        process.terminationHandler = { _ in завершение.signal() }
        try process.run()
        let bajtyi = vyvod.fileHandleForReading.readDataToEndOfFile()
        завершение.wait()
        if нетСовпаденийДопустимо && process.terminationStatus == 1 { return Data() }
        guard process.terminationStatus == 0 else { throw Oshibka.git }
        return bajtyi
    }

    func stroka(_ dannyye: Data) throws -> String {
        guard let stroka = String(data: dannyye, encoding: .utf8), stroka.last == "\n"
        else { throw Oshibka.git }
        return String(stroka.dropLast())
    }

    // Только декодирование протокола Git. Решение о снятии кода принимает граф FUMA.
    func фактыИзменений(_ база: String, _ дерево: String) throws -> [Data: ИзменениеGit] {
        let ответ = try git("diff-tree", "-r", "--no-renames", "--no-ext-diff", "--no-textconv",
                            "--raw", "--no-abbrev", "--numstat", "-z", база, дерево, "--")
        guard ответ.last == 0 else { throw Oshibka.sostoyaniye }
        let записи = ответ.dropLast().split(separator: 0, omittingEmptySubsequences: false)
        guard записи.count.isMultiple(of: 3) else { throw Oshibka.git }
        let число = записи.count / 3
        var итог: [Data: ИзменениеGit] = [:]
        func счётчик(_ байты: Data) throws -> Int {
            if байты == Data([45]) { return -1 } // Git выводит «-» для двоичных файлов.
            guard let n = Int(String(decoding: байты, as: UTF8.self)), n >= 0 else { throw Oshibka.git }
            return n
        }
        for i in 0..<число {
            let поля = записи[i * 2].split(separator: 32)
            let путь = Data(записи[i * 2 + 1])
            let строки = записи[2 * число + i].split(separator: 9, maxSplits: 2, omittingEmptySubsequences: false)
            guard поля.count == 5, поля[0].first == 58, строки.count == 3,
                  !путь.isEmpty, строки[2] == путь, итог[путь] == nil else { throw Oshibka.git }
            let режим = String(decoding: поля[1], as: UTF8.self)
            let вход: [Any] = [String(decoding: поля[4], as: UTF8.self),
                               String(decoding: поля[0].dropFirst(), as: UTF8.self),
                               режим, try счётчик(строки[0]), try счётчик(строки[1])]
            итог[путь] = try ИзменениеGit(объект: String(decoding: поля[3], as: UTF8.self),
                                            прежний: поля[0] == Data(":100644".utf8) || поля[0] == Data(":100755".utf8)
                                                ? String(decoding: поля[2], as: UTF8.self) : nil,
                                            режим: режим, вход: JSONSerialization.data(withJSONObject: вход))
        }
        return итог
    }

    func графСнятия(_ база: String) throws -> ОпределениеОператора {
        try определениеИзGit(база, "fuma/packages/fiksaciya-git/снятие-кода.fuma")
    }

    private func определениеИзGit(_ версия: String, _ путь: String, принято: Bool = false) throws -> ОпределениеОператора {
        let данные = try git("cat-file", "blob", версия + ":" + путь)
        if let готовое = try? ОпределениеОператора.разобрать(данные) { return готовое }
        guard try git("ls-tree", "-z", версия, "--", ":(literal)" + String(путь.dropLast(5)) + ".json").isEmpty
        else { throw Oshibka.sostoyaniye }
        return try ОпределениеОператора.разобрать(принято ? проверенныйВыпуск(версия, путь, данные) : выпуститьИзGit(путь, данные))
    }

    private func проверенныйВыпуск(_ версия: String, _ путь: String, _ данные: Data) throws -> Data {
        // Оба оператора и входы читаются из одной неизменяемой версии Git.
        func оператор(_ адрес: String) throws -> ОпределениеОператора {
            try ОпределениеОператора.разобрать(git("cat-file", "blob", версия + ":" + адрес))
        }
        let сборка = try оператор("fuma/packages/типизация/развернуть-правило.fuma")
        let сверка = try оператор("fuma/packages/сверка-результата-теста/определение.json")
        let имя = ((путь as NSString).lastPathComponent as NSString).deletingPathExtension
        let выпуск = try ОпределениеОператора.развернутьПравило(имя, данные, сборка)
        let граф = try ОпределениеОператора.разобрать(выпуск)
        guard let список = try ОпределениеОператора.фрагментыJSON(данные)["cases"] else { throw Oshibka.sostoyaniye }
        let примеры = try ОпределениеОператора.фрагментыJSON(список.utf8)
        guard !примеры.isEmpty else { throw Oshibka.sostoyaniye }
        for номер in 0..<примеры.count {
            guard let запись = примеры[String(номер)] else { throw Oshibka.sostoyaniye }
            let поля = try ОпределениеОператора.фрагментыJSON(запись.utf8)
            guard let вход = поля["вход"], let ожидание = поля["ожидание"] else { throw Oshibka.sostoyaniye }
            let ответ = try исполнить(граф, Data(вход.utf8))
            let пара = #"{"ожидание":\#(ожидание),"наблюдение":\#(ответ)}"#
            guard try исполнить(сверка, Data(пара.utf8)) == "1" else { throw Oshibka.sostoyaniye }
        }
        return выпуск
    }

    func исполнить(_ граф: ОпределениеОператора, _ вход: Data) throws -> String {
        let результат = try AutomationExecutor.выполнить(граф, вход: .текст(String(decoding: вход, as: UTF8.self)))
        guard case .текст(let json) = результат.результат else { throw Oshibka.sostoyaniye }
        return json
    }

    // Адаптер Git передаёт конструктору байты из дерева, не из рабочей копии.
    private func проверитьПеренос(_ путь: String, _ байты: Data, _ база: String, _ дерево: String,
                                  проверки: inout [(String, Data)]) throws -> Bool {
        guard путь.hasPrefix("fuma/packages/"), путь.hasSuffix(".fuma") else { return false }
        let план = String(путь.dropLast(5)) + ".json"
        let стараяЗапись = try git("ls-tree", "-z", база, "--", ":(literal)" + план)
        guard try git("ls-tree", "-z", дерево, "--", ":(literal)" + план).isEmpty else { return false }
        let исходник = try git("ls-tree", "-z", база, "--", ":(literal)" + путь)
        if исходник.isEmpty {
            if !стараяЗапись.isEmpty {
                guard стараяЗапись.starts(with: "100644 blob ".utf8),
                      try git("cat-file", "blob", база + ":" + план) == байты else { return false }
            }
            проверки.append((путь, байты))
            return true
        }
        guard исходник.starts(with: "100644 blob ".utf8) else { return false }
        let прежнее = try git("cat-file", "blob", база + ":" + путь)
        let перенос = !стараяЗапись.isEmpty
        if перенос {
            guard стараяЗапись.starts(with: "100644 blob ".utf8) else { return false }
            let ожидаемый = try ОпределениеОператора.планПереноса(git("cat-file", "blob", база + ":" + план), выпуск: прежнее) {
                try git("cat-file", "blob", база + ":" + ОпределениеОператора.путьСоставаПереноса)
            }
            guard ожидаемый == байты else { return false }
            _ = try ОпределениеОператора.разобрать(прежнее)
        } else if (try? ОпределениеОператора.разобрать(прежнее)) != nil { return false }
        if !перенос {
            проверки.append((путь, прежнее))
            проверки.append((путь, байты))
            return true
        }
        let результат = try проверенныйВыпуск(база, путь, байты)
        return try ОпределениеОператора.компактныйВыпуск(результат) == ОпределениеОператора.компактныйВыпуск(прежнее)
    }

    private func проверитьСнимки(_ база: String, _ проверки: [(String, Data)]) throws {
        guard !проверки.isEmpty else { return }
        let правила = ["fuma/packages/типизация/развернуть-правило.fuma",
                       "fuma/packages/сверка-результата-теста/разбиение-проверок.fuma",
                       "fuma/packages/сверка-результата-теста/связать-проверки.fuma",
                       "fuma/packages/типизация/исполнить-место-свёртки.fuma"]
        if try проверки.count == 1 || git("ls-tree", "-z", база, "--", правила[1]).isEmpty {
            for (путь, данные) in проверки { _ = try выпуститьИзGit(путь, данные) }
            return
        }
        let фс = FileManager.default
        let каталог = фс.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try фс.createDirectory(at: каталог, withIntermediateDirectories: false, attributes: [.posixPermissions: 0o700])
        defer { try? фс.removeItem(at: каталог) }
        func сохранить(_ путь: String, _ данные: Data) throws {
            let файл = каталог.appendingPathComponent(путь)
            try фс.createDirectory(at: файл.deletingLastPathComponent(), withIntermediateDirectories: true)
            try данные.write(to: файл, options: .withoutOverwriting)
        }
        for путь in правила {
            guard try git("ls-tree", "-z", база, "--", путь).starts(with: "100644 blob ".utf8)
            else { throw Oshibka.sostoyaniye }
            try сохранить(путь, git("cat-file", "blob", база + ":" + путь))
        }
        let пути = try проверки.enumerated().map { номер, запись in
            let путь = "fuma/packages/\(номер)/" + (запись.0 as NSString).lastPathComponent
            try сохранить(путь, запись.1)
            return путь
        }
        guard let конструктор = Bundle.main.executableURL?.deletingLastPathComponent().appendingPathComponent("fum-konstruktor")
        else { throw Oshibka.sostoyaniye }
        let процесс = Process()
        процесс.executableURL = конструктор
        процесс.currentDirectoryURL = URL(fileURLWithPath: korenj)
        процесс.arguments = ["проверить-снимки", каталог.path] + пути
        процесс.standardInput = FileHandle.nullDevice
        процесс.standardOutput = FileHandle.standardError
        try процесс.run()
        процесс.waitUntilExit()
        guard процесс.terminationReason == .exit, процесс.terminationStatus == 0 else { throw Oshibka.sostoyaniye }
        for (путь, запись) in zip(пути, проверки) {
            guard try Data(contentsOf: каталог.appendingPathComponent(путь)) == запись.1 else { throw Oshibka.sostoyaniye }
        }
    }

    private func выпуститьИзGit(_ путь: String, _ данные: Data) throws -> Data {
        let каталог = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: каталог, withIntermediateDirectories: false,
            attributes: [.posixPermissions: 0o700])
        defer { try? FileManager.default.removeItem(at: каталог) }
        let копия = каталог.appendingPathComponent((путь as NSString).lastPathComponent)
        let конструктор = Bundle.main.executableURL?.deletingLastPathComponent().appendingPathComponent("fum-konstruktor")
        guard let конструктор else { throw Oshibka.sostoyaniye }
        func выпуск(_ данные: Data) throws -> Data {
            try данные.write(to: копия, options: .atomic)
            let процесс = Process(), канал = Pipe()
            процесс.executableURL = конструктор
            процесс.currentDirectoryURL = URL(fileURLWithPath: korenj)
            процесс.arguments = ["выпустить-план", копия.path]
            процесс.standardInput = FileHandle.nullDevice
            процесс.standardOutput = канал
            try процесс.run()
            let ответ = канал.fileHandleForReading.readDataToEndOfFile()
            процесс.waitUntilExit()
            guard процесс.terminationReason == .exit, процесс.terminationStatus == 0,
                  try Data(contentsOf: копия) == данные else { throw Oshibka.sostoyaniye }
            _ = try ОпределениеОператора.разобрать(ответ)
            return ответ
        }
        return try выпуск(данные)
    }

    // Связывает два зафиксированных дерева с интерпретатором. Входы создаются
    // из объектов Git, без чтения файлов кандидата из рабочего каталога.
    func допускПутей(_ база: String, _ дерево: String, факты: [Data: ИзменениеGit]) throws -> [Data: String] {
        let пакет = "fuma/packages/fiksaciya-git"
        func правило(_ имя: String) throws -> ОпределениеОператора {
            let путь = "\(пакет)/\(имя).fuma"
            if факты[Data(путь.utf8)] != nil {
                _ = try определениеИзGit(дерево, путь)
            }
            return try определениеИзGit(база, путь, принято: true)
        }
        let снятие = try правило("снятие-кода")
        let свидетельство = try правило("свидетельство-изменения")
        let сверка = try правило("сверка-выпуска")
        let допуск = try правило("допуск-изменения")
        // Привязка двух версий Git к графам FUMA из базы. Сценарий не исполняется.
        var разметка: (ОпределениеОператора, ОпределениеОператора)?
        var сравнениеСтрок: ОпределениеОператора?
        var основания: ОпределениеОператора?
        var условия: ОпределениеОператора?
        typealias СнимокСценария = (текст: [String], пары: [[String]])
        var охваты: [String: String] = [:]
        func показатьОхват(_ путь: String, _ сторона: String, _ объект: String, _ данные: Data) throws -> СнимокСценария {
            if разметка == nil {
                let каталог = "fuma/packages/сверка-результата-теста/"
                разметка = try (определениеИзGit(база, каталог + "вызовы-отказа.fuma", принято: true),
                                определениеИзGit(база, каталог + "охват-сценария.fuma", принято: true))
                let адрес = каталог + "изменения-строк.fuma"
                if try !git("ls-tree", "-z", база, "--", ":(literal)" + адрес).isEmpty {
                    сравнениеСтрок = try определениеИзGit(база, адрес, принято: true)
                }
                let назначение = каталог + "основания-вызовов.fuma"
                if try !git("ls-tree", "-z", база, "--", ":(literal)" + назначение).isEmpty {
                    основания = try определениеИзGit(база, назначение, принято: true)
                }
                let контекст = каталог + "условия-сценария.fuma"
                if try !git("ls-tree", "-z", база, "--", ":(literal)" + контекст).isEmpty {
                    условия = try определениеИзGit(база, контекст, принято: true)
                }
            }
            guard let (вызовы, охват) = разметка else { throw Oshibka.sostoyaniye }
            var строки = try данные.split(separator: 10, omittingEmptySubsequences: false).map { часть in
                guard let строка = String(data: часть, encoding: .utf8) else { throw Oshibka.git }
                return строка
            }
            let всеСтроки = строки
            if данные.isEmpty || данные.last == 10 { строки.removeLast() }
            let входСтрок = try JSONEncoder().encode(строки)
            let метки = try исполнить(вызовы, входСтрок)
            let список = try JSONDecoder().decode([String].self, from: Data(метки.utf8))
            guard список.count == строки.count else { throw Oshibka.sostoyaniye }
            let пары = zip(строки, список).map { [$0, $1] }
            let отчёт = try исполнить(охват, JSONEncoder().encode(пары))
            if let условия, охваты[объект] == nil {
                let признаки = try исполнить(условия, входСтрок)
                FileHandle.standardError.write(Data("FUMA условия-сценария \(объект) \(путь.debugDescription) \(признаки)\n".utf8))
            }
            охваты[объект] = отчёт
            FileHandle.standardError.write(Data("FUMA охват-сценария \(сторона) \(объект) \(путь.debugDescription) \(отчёт)\n".utf8))
            return (всеСтроки, пары)
        }
        var ответы: [Data: String] = [:]
        var проверки: [(String, Data)] = []
        for ключ in факты.keys.sorted(by: { $0.lexicographicallyPrecedes($1) }) {
            guard let путь = String(data: ключ, encoding: .utf8), let факт = факты[ключ] else { throw Oshibka.git }
            let режим = факт.режим
            let ответ = try JSONDecoder().decode(String.self, from: Data(исполнить(снятие, факт.вход).utf8))
            let суффикс = (путь as NSString).pathExtension.lowercased()
            let сценарий = путь.hasPrefix("fuma/packages/") && суффикс == "sh"
            var прежниеСтроки: СнимокСценария = ([], [])
            if сценарий, let прежний = факт.прежний {
                прежниеСтроки = try показатьОхват(путь, "до", прежний, git("cat-file", "blob", прежний))
            }
            var граф = false, текст = false, записи = false, совпадает = false
            var метаданныеРаздачи: Data?
            if режим == "100644" || режим == "100755" {
                // Process на macOS может разложить буквы в аргументе «дерево:путь».
                let байты: Data
                do { байты = try git("cat-file", "blob", факт.объект) }
                catch { throw Oshibka.чтениеОбъекта(факт.объект) }
                текст = !байты.contains(0) && String(data: байты, encoding: .utf8) != nil
                if сценарий {
                    let новыеСтроки = try показатьОхват(путь, "после", факт.объект, байты)
                    if let прежний = факт.прежний, let сравнениеСтрок {
                        let номера = try исполнить(сравнениеСтрок, JSONEncoder().encode([прежниеСтроки.текст, новыеСтроки.текст]))
                        FileHandle.standardError.write(Data("FUMA изменения-строк \(прежний) \(факт.объект) \(путь.debugDescription) \(номера)\n".utf8))
                        if let основания {
                            let изменения = try JSONDecoder().decode([[Int]].self, from: Data(номера.utf8))
                            guard изменения.count == 2 else { throw Oshibka.sostoyaniye }
                            let стороны = [(прежний, прежниеСтроки.пары), (факт.объект, новыеСтроки.пары)]
                            for ((версия, пары), строки) in zip(стороны, изменения) {
                                let вход = try JSONSerialization.data(withJSONObject: [пары, строки] as [Any])
                                let связи = try исполнить(основания, вход)
                                FileHandle.standardError.write(Data("FUMA основания-вызовов \(версия) \(путь.debugDescription) \(связи)\n".utf8))
                            }
                        }
                    }
                }
                if суффикс == "torrent" {
                    // Тот же blob, что и у факта Git. Реестр читает правило из базового коммита.
                    let адрес = SHA256.hash(data: байты).map { String(format: "%02x", $0) }.joined()
                    метаданныеРаздачи = try JSONSerialization.data(withJSONObject: [режим, путь, байты.count, адрес] as [Any])
                }
                if суффикс == "swift" {
                    let источник = (путь as NSString).deletingPathExtension + ".fuma"
                    let запись = try git("ls-tree", "-z", дерево, "--", ":(literal)" + источник)
                    if запись.starts(with: "100644 blob ".utf8) {
                        let определение = try определениеИзGit(дерево, источник)
                        // Точный вывод штатного драйвера с завершающим LF от print.
                        let выпуск = try ПереводГрафаВSwift.исходник(определение) + "\n"
                        совпадает = байты == Data(выпуск.utf8)
                    }
                }
                if суффикс == "fuma" {
                    граф = (try? ОпределениеОператора.разобрать(байты)) != nil
                    if !граф, режим == "100644" { граф = try проверитьПеренос(путь, байты, база, дерево, проверки: &проверки) }
                }
                if суффикс == "json" || суффикс == "jsonl" {
                    let части = суффикс == "json" ? [байты] : байты.split(separator: 10).map { Data($0) }
                    записи = !части.isEmpty && части.allSatisfy {
                        (try? JSONSerialization.jsonObject(with: $0)) != nil
                    }
                }
            }
            let данные = try JSONSerialization.data(withJSONObject: [ответ, режим, суффикс, граф, текст, записи] as [Any])
            let ответГрафа: String
            if let вход = метаданныеРаздачи {
                ответГрафа = try исполнить(правило("сверка-раздачи"), вход)
            } else {
                ответГрафа = try исполнить(свидетельство, данные)
            }
            let тройка = try JSONDecoder().decode([String].self, from: Data(ответГрафа.utf8))
            let входСверки = try JSONSerialization.data(withJSONObject: [тройка, суффикс, режим, совпадает] as [Any])
            let вывод = try исполнить(сверка, входСверки)
            let адрес = ключ.base64EncodedString()
            let решение = try исполнить(допуск, Data(вывод.utf8))
            guard решение == "true" else {
                FileHandle.standardError.write(Data("FUMA: проверка файла не пройдена для \(путь.debugDescription) — \(вывод)\nБаза \(база) дерево \(дерево) путьBase64 \(адрес)\n".utf8))
                throw Oshibka.sostoyaniye
            }
            ответы[ключ] = вывод
        }
        // Передаём пути из того же diff-tree. Связи и затронутые сценарии определяет FUMA.
        let каталогСвязей = "fuma/packages/сверка-результата-теста/"
        let реестр = каталогСвязей + "рёбра-сценариев.json"
        let связи = каталогСвязей + "зависимые-сценарии.fuma"
        let изменения = каталогСвязей + "изменения-связей.fuma"
        if try !git("ls-tree", "-z", база, "--", ":(literal)" + реестр, ":(literal)" + изменения).isEmpty {
            // Исполняемый план всегда из базы. Из кандидата читаются только пары строк.
            let обход = try определениеИзGit(база, каталогСвязей + "версии-сценариев.fuma", принято: true)
            var пути = факты.keys.sorted { $0.lexicographicallyPrecedes($1) }.map { String(decoding: $0, as: UTF8.self) }
            var снимки: [[Any]] = []
            var реестры: [[[String]]] = []
            for версия in [база, дерево] {
                let запись = try git("ls-tree", "-z", версия, "--", ":(literal)" + реестр)
                if запись.isEmpty {
                    FileHandle.standardError.write(Data("FUMA нет реестра сценариев \(версия)\n".utf8))
                    // Пустая сторона только для поиска затронутых путей. В отчёте снимок отсутствует.
                    реестры.append([])
                    continue
                }
                guard запись.starts(with: "100644 blob ".utf8) else { throw Oshibka.sostoyaniye }
                let данные = try git("cat-file", "blob", версия + ":" + реестр)
                let пары = try JSONDecoder().decode([[String]].self, from: данные)
                guard пары.allSatisfy({ $0.count == 2 }) else { throw Oshibka.sostoyaniye }
                снимки.append([версия, пары])
                реестры.append(пары)
            }
            if факты[Data(реестр.utf8)] != nil,
               try !git("ls-tree", "-z", база, "--", ":(literal)" + изменения).isEmpty {
                let сравнение = try определениеИзGit(база, изменения, принято: true)
                let добавка = try исполнить(сравнение, JSONEncoder().encode(реестры))
                пути += try JSONDecoder().decode([String].self, from: Data(добавка.utf8))
                FileHandle.standardError.write(Data("FUMA изменения-связей \(база) \(дерево) \(добавка)\n".utf8))
            }
            let вход = try JSONSerialization.data(withJSONObject: [пути, снимки] as [Any])
            let отчёт = try исполнить(обход, вход)
            FileHandle.standardError.write(Data("FUMA версии-сценариев \(отчёт)\n".utf8))
            // Привязка результата FUMA к объектам Git. Все решения о достижимости уже приняты графом.
            guard let версии = try JSONSerialization.jsonObject(with: Data(отчёт.utf8)) as? [[Any]]
            else { throw Oshibka.sostoyaniye }
            for ряд in версии {
                guard ряд.count == 2, let версия = ряд[0] as? String, версия == база || версия == дерево,
                      let причины = ряд[1] as? [[Any]] else { throw Oshibka.sostoyaniye }
                for пара in причины {
                    guard пара.count == 2, let источник = пара[0] as? String, let цели = пара[1] as? [String]
                    else { throw Oshibka.sostoyaniye }
                    for цель in цели {
                        let адрес = "\(версия) \(источник.debugDescription) \(цель.debugDescription)"
                        guard !цель.isEmpty, !цель.utf8.contains(0) else { throw Oshibka.sostoyaniye }
                        let запись = try git("ls-tree", "-z", версия, "--", ":(literal)" + цель)
                        let поля = запись.split(separator: 9, maxSplits: 1)
                        guard поля.count == 2, поля[1].elementsEqual(Data(цель.utf8) + Data([0])),
                              запись.starts(with: "100644 blob ".utf8) || запись.starts(with: "100755 blob ".utf8),
                              let код = поля[0].split(separator: 32).last, let объект = String(data: код, encoding: .ascii)
                        else {
                            FileHandle.standardError.write(Data("FUMA неизвестный-потребитель \(адрес)\n".utf8))
                            continue
                        }
                        if охваты[объект] == nil {
                            let байты = try git("cat-file", "blob", объект)
                            guard !байты.contains(0), String(data: байты, encoding: .utf8) != nil else {
                                FileHandle.standardError.write(Data("FUMA неизвестный-потребитель \(адрес) \(объект)\n".utf8))
                                continue
                            }
                            _ = try показатьОхват(цель, версия, объект, байты)
                        }
                        guard let места = охваты[объект] else { throw Oshibka.sostoyaniye }
                        FileHandle.standardError.write(Data("FUMA внешние-вызовы \(адрес) \(объект) \(места)\n".utf8))
                    }
                }
            }
        } else if try !git("ls-tree", "-z", база, "--", ":(literal)" + связи).isEmpty {
            let правилоСвязей = try определениеИзGit(база, связи, принято: true)
            let пути = факты.keys.map { String(decoding: $0, as: UTF8.self) }
            let пары = try исполнить(правилоСвязей, JSONEncoder().encode(пути))
            if пары != "[]" {
                FileHandle.standardError.write(Data("FUMA зависимые-сценарии \(база) \(дерево) \(пары)\n".utf8))
            }
        }
        try проверитьСнимки(база, проверки)
        return ответы
    }

    func назначение() throws -> НазначениеGit {
        let configured = try git("config", "--get-all", "remote.origin.url", нетСовпаденийДопустимо: true)
        if configured.isEmpty {
            return НазначениеGit(репозиторий: общийРепозиторий, адресОтправки: nil)
        }
        func один(_ данные: Data) throws -> String {
            let адрес = try stroka(данные)
            guard !адрес.isEmpty, адрес.rangeOfCharacter(from: .controlCharacters) == nil
            else { throw Oshibka.sostoyaniye }
            return адрес
        }
        func github(_ адрес: String) -> String? {
            let префиксы = ["https://github.com/", "git@github.com:", "ssh://git@github.com/"]
            guard let префикс = префиксы.first(where: { адрес.hasPrefix($0) }) else { return nil }
            let путь = адрес.dropFirst(префикс.count)
            let имя = путь.hasSuffix(".git") ? путь.dropLast(4) : путь
            guard имя.wholeMatch(of: #/[a-zA-Z0-9][a-zA-Z0-9-]*/[a-zA-Z0-9][a-zA-Z0-9_.-]*/#) != nil
            else { return nil }
            return String(имя)
        }
        let чтение = try один(git("remote", "get-url", "--all", "origin"))
        let запись = try один(git("remote", "get-url", "--push", "--all", "origin"))
        if let имя = github(чтение), github(запись)?.lowercased() == имя.lowercased() {
            return НазначениеGit(репозиторий: имя, адресОтправки: запись)
        }
        guard [чтение, запись].allSatisfy({ $0.hasPrefix("/") || $0.hasPrefix("file:///") })
        else { throw Oshibka.sostoyaniye }
        return НазначениеGit(репозиторий: общийРепозиторий, адресОтправки: запись)
    }

    func отправить(_ коммит: String, в ветку: String, по адрес: String) throws {
        var параметры: [String] = []
        var среда: [String: String] = [:]
        if let ссылка = URL(string: адрес), ссылка.scheme == "https", ссылка.host == "github.com",
           let помощник = ["/opt/homebrew/bin/gh", "/usr/local/bin/gh"].first(where: {
               FileManager.default.isExecutableFile(atPath: $0)
           }), let каталог = getpwuid(getuid())?.pointee.pw_dir {
            параметры += ["-c", "credential.https://github.com.helper=",
                          "-c", "credential.https://github.com.helper=!\(помощник) auth git-credential"]
            среда = ["HOME": String(cString: каталог), "GH_PROMPT_DISABLED": "1"]
        }
        let отправлен = (try? git("push", "--no-force", "--no-follow-tags", "--recurse-submodules=no",
                                   "--", адрес, "\(коммит):\(ветку)", параметры: параметры, средаВызова: среда)) != nil
        let ответ = try? git("ls-remote", "--refs", "--exit-code", "--", адрес, ветку,
                              параметры: параметры, средаВызова: среда)
        let совпадает = ответ == Data("\(коммит)\t\(ветку)\n".utf8)
        guard отправлен && совпадает else {
            let исход = отправлен ? "Git принял push." : "Команда push завершилась ошибкой."
            let сверка = ответ == nil ? "Удалённую вершину прочитать не удалось." :
                (совпадает ? "Удалённый OID совпадает." : "Удалённый OID отличается.")
            throw ОшибкаДоставки("\(исход) \(сверка)")
        }
    }

    // Проверяем именно дерево плана. Один поиск на группу путей, разбор только кандидатов.
    func предупреждения(_ дерево: String, пути: [String], показать: Bool) throws -> Int {
        var число = 0
        let swift = пути.filter { $0.hasSuffix(".swift") }
        func сообщить(_ текст: String) {
            FileHandle.standardError.write(Data((текст + "\n").utf8))
        }
        do {
            for начало in stride(from: 0, to: swift.count, by: 128) {
                let группа = Array(swift[начало...].prefix(128))
                let список = try git(параметры: ["--literal-pathspecs", "grep", "-l", "-z", "-F", "XCTest", дерево, "--"] + группа, нетСовпаденийДопустимо: true)
                for имя in список.split(separator: 0) {
                    let объект = String(decoding: имя, as: UTF8.self)
                    let путь = String(объект.dropFirst(дерево.count + 1))
                    let исходник = try git("cat-file", "blob", объект)
                    let процесс = Process(), вход = Pipe(), выход = Pipe()
                    процесс.executableURL = URL(fileURLWithPath: "/usr/bin/swiftc")
                    процесс.arguments = ["-frontend", "-dump-parse", "-"]
                    процесс.standardInput = вход
                    процесс.standardOutput = выход
                    процесс.standardError = FileHandle.nullDevice
                    try процесс.run()
                    let канал = вход.fileHandleForWriting
                    Task.detached {
                        defer { try? канал.close() }
                        try? канал.write(contentsOf: исходник)
                    }
                    let разбор = String(decoding: выход.fileHandleForReading.readDataToEndOfFile(), as: UTF8.self)
                    процесс.waitUntilExit()
                    if процесс.terminationStatus != 0 || !разбор.contains("(source_file") {
                        throw Oshibka.sostoyaniye
                    }
                    for строка in разбор.split(separator: "\n") {
                        let узел = строка.trimmingCharacters(in: .whitespaces)
                        guard узел.hasPrefix("(import_decl "),
                              узел.contains("module=\"XCTest\"") || узел.contains("module=\"XCTest."),
                              let начало = узел.range(of: "range=[<stdin>:") else { continue }
                        let номер = узел[начало.upperBound...].prefix(while: { $0.isNumber })
                        число += 1
                        if показать { сообщить("\(путь):\(номер): warning: XCTest — используйте Swift Testing для модульных тестов") }
                    }
                }
            }
        } catch {
            сообщить("warning: проверка импорта XCTest неполна (\(error))")
            throw error
        }
        return число
    }

    func проверитьРост(_ снимок: Snimok, пути: [String], сообщение: String?) throws {
        let было = try предупреждения(снимок.baza, пути: пути, показать: false)
        let стало = try предупреждения(снимок.derevo, пути: пути, показать: true)
        let рост = стало - было
        guard рост > 0 else { return }
        let метка = "FUM-Warnings: +\(рост) "
        FileHandle.standardError.write(Data("XCTest в изменённых файлах: \(было) → \(стало). Для исключения завершите сообщение строкой «\(метка)<причина>».\n".utf8))
        guard let сообщение else { return }
        guard let строка = сообщение.split(separator: "\n").last, строка.hasPrefix(метка),
              !строка.dropFirst(метка.count).trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        else { throw Oshibka.sostoyaniye }
    }

    func snimok(puti: [String], проверенный: Snimok? = nil) throws -> Snimok {
        guard try stroka(git("rev-parse", "--show-toplevel")) == korenj else {
            throw Oshibka.sostoyaniye
        }
        let vetka = try stroka(git("symbolic-ref", "HEAD"))
        let назначение = try назначение()

        for marker in ["MERGE_HEAD", "CHERRY_PICK_HEAD", "REVERT_HEAD", "rebase-merge", "rebase-apply", "sequencer"] {
            let sutj = try stroka(git("rev-parse", "--path-format=absolute", "--git-path", marker))
            if FileManager.default.fileExists(atPath: sutj) { throw Oshibka.sostoyaniye }
        }
        let baza = try stroka(git("rev-parse", "--verify", "HEAD"))
        // Повторяется и при сверке снимка перед продвижением ветки.
        let история = try git("ls-files", "--others", "--modified", "-z", "--",
            ":(glob)корень/диспетчер/**/начало.json", ":(glob)корень/диспетчер/**/переходы.jsonl",
            ":(glob)корень/диспетчер/**/переходы-*.jsonl", ":(glob)корень/фон-*/переходы-*.jsonl")
        if !история.isEmpty {
            let пути = история.split(separator: 0).map { String(decoding: $0, as: UTF8.self) }
            throw Oshibka.историяВнеИндекса(пути.joined(separator: "\n"))
        }
        let derevo = try stroka(git("write-tree"))
        let факты = try фактыИзменений(baza, derevo)
        let sostav = факты.keys
        guard !sostav.isEmpty, Set(sostav) == Set(puti.map { Data($0.utf8) }),
              sostav.count == puti.count else { throw Oshibka.sostoyaniye }
        _ = try git("diff-tree", "-r", "--check", baza, derevo)
        if puti.contains(where: { $0 == путьРеестраТребований || $0.hasPrefix("Требования/") ||
            $0 == "корень/диспетчер/разбор-требований.md" }) {
            do { try проверитьТребования(derevo) }
            catch let ошибка as ПробелТребования { throw ошибка }
            catch { throw ПробелТребования("не удалось проверить подготовленное дерево (\(error))") }
        }
        // Повторная сверка перед update-ref заново получает дерево индекса.
        // Только неизменное дерево уже прошло проверку указателя в этом вызове.
        let каталог = "корень/диспетчер/"
        if проверенный?.derevo != derevo, puti.contains(where: { путь in
            guard путь.hasPrefix(каталог) else { return false }
            let имя = путь.dropFirst(каталог.count)
            return имя == "карточки.md" || имя == "начало.json" || имя == "переходы.jsonl" ||
                (!имя.contains("/") && имя.hasPrefix("переходы-") && имя.hasSuffix(".jsonl"))
        }) {
            _ = try сверитьУказатель(derevo)
        } else if проверенный?.derevo != derevo, puti.contains(where: { $0.hasSuffix(".json") }) {
            let путь = каталог + "карточки.md"
            if try !git("ls-tree", "-z", derevo, "--", ":(literal)" + путь).isEmpty {
                let строки = try СтрокаУказателя.разобрать(stroka(файлУказателя(derevo, путь)))
                let изменённые = строки.filter { факты[Data($0.путь.utf8)] != nil }
                try УказательКарточек.сверитьФайлы(изменённые) { try файлУказателя(derevo, $0) }
            }
        }
        try проверитьДиалоги(derevo, база: baza, пути: puti)
        let фон = назначение.допускает(vetka) ? nil : try фоновыйСеанс(vetka, основа: baza, назначение: назначение)
        // В самостоятельных репозиториях без пакета фиксации этого графа нет.
        var допуски: [Data: String] = [:]
        if try !git("ls-tree", "-z", baza, "--", "fuma/packages/fiksaciya-git").isEmpty {
            допуски = try допускПутей(baza, derevo, факты: факты)
        }
        return Snimok(vetka: vetka, baza: baza, derevo: derevo, назначение: назначение, фон: фон, допуски: допуски)
    }

    func планировщикИзGit(_ дерево: String, каталог: String) throws -> Планировщик {
        func файл(_ имя: String) throws -> Data {
            try git("cat-file", "blob", дерево + ":" + каталог + "/" + имя)
        }
        let начало = try JSONDecoder().decode(Планировщик.self, from: файл("начало.json"))
        let текущая = try файл("переходы.jsonl")
        return try ИсторияДиспетчера(начало: начало, переходы: текущая, имена: {
            try git("ls-tree", "-z", "--name-only", дерево + ":" + каталог)
                .split(separator: 0).map { String(decoding: $0, as: UTF8.self) }
        }, прочитатьЧасть: файл).снимок
    }

    func сверитьУказатель(_ дерево: String) throws -> any Encodable {
        let план = try планировщикИзGit(дерево, каталог: "корень/диспетчер")
        return try УказательКарточек.сверить(план, запрос: "") { try файлУказателя(дерево, $0) }
    }

    func проверитьТребования(_ дерево: String) throws {
        func данные(_ путь: String) throws -> Data { try git("cat-file", "blob", "\(дерево):\(путь)") }
        let список = try git("ls-tree", "-z", "\(дерево):Требования")
        var файлы = [String: String]()
        for запись in список.split(separator: 0) {
            guard let строка = String(data: запись, encoding: .utf8), let таб = строка.firstIndex(of: "\t")
            else { throw Oshibka.sostoyaniye }
            let имя = String(строка[строка.index(after: таб)...])
            guard имя.hasSuffix(".md"), имя != "README.md" else { continue }
            guard строка.hasPrefix("100644 blob "), файлы[имя] == nil,
                  let объект = строка[..<таб].split(separator: " ").last,
                  let текст = String(data: try git("cat-file", "blob", String(объект)), encoding: .utf8)
            else { throw Oshibka.sostoyaniye }
            файлы[имя] = текст
        }
        let план = try планировщикИзGit(дерево, каталог: "корень/диспетчер")
        try сверитьТребования(данные(путьРеестраТребований), карточки: файлы,
                              покрытие: покрытыеТребования(план.процессы))
    }

    // Указатель и карточка должны быть обычными файлами одного дерева.
    // Сверяем имя побайтно и читаем объект именно из ответа ls-tree.
    private func файлУказателя(_ дерево: String, _ путь: String) throws -> Data {
        guard !путь.isEmpty else { throw Oshibka.sostoyaniye }
        let запись = try git("ls-tree", "-z", дерево, "--", ":(literal)" + путь)
        let префикс = "100644 blob ".utf8
        guard запись.starts(with: префикс), let таб = запись.firstIndex(of: 9),
              запись[(таб + 1)...].elementsEqual((путь + "\0").utf8) else { throw Oshibka.sostoyaniye }
        return try git("cat-file", "blob", String(decoding: запись[префикс.count..<таб], as: UTF8.self))
    }

    // Декодируем фиксированные ячейки Markdown. Выбор строки и пути выполняет FUMA.
    private func строкиУказателя(_ дерево: String) throws -> [[String]] {
        let каталог = "корень/диспетчер/"
        let текст = try stroka(файлУказателя(дерево, каталог + "карточки.md"))
        return try СтрокаУказателя.разобрать(текст).map { [$0.номер, $0.путь] }
    }

    func проверитьДиалоги(_ дерево: String, база: String, пути: [String]) throws {
        let папки = Set(пути.compactMap { путь -> String? in
            let части = путь.split(separator: "/")
            guard части.count == 3, части[0] == "Журнал", части[1].hasPrefix("dialog-"),
                  ["запрос.md", "отчёт.md"].contains(части[2]) else { return nil }
            return String(части[1])
        })
        guard !папки.isEmpty else { return }
        func данные(_ путь: String) throws -> Data { try git("cat-file", "blob", "\(дерево):\(путь)") }
        let правило = try определениеИзGit(база, "fuma/packages/fiksaciya-git/путь-карточки.fuma", принято: true)
        let строки = try строкиУказателя(дерево)
        struct Карточка: Decodable { let блок: БлокУправленияПроцессом }
        var принятые = Set<String>()
        func проверена(_ ссылка: String) -> Bool {
            if принятые.contains(ссылка) { return true }
            let номер = String(ссылка.prefix { $0 != "@" })
            guard let вход = try? JSONSerialization.data(withJSONObject: [номер, строки] as [Any], options: .withoutEscapingSlashes),
                  let ответ = try? исполнить(правило, вход),
                  let путь = try? JSONDecoder().decode(String.self, from: Data(ответ.utf8)),
                  let файл = try? файлУказателя(дерево, путь),
                  let карточка = try? JSONDecoder().decode(Карточка.self, from: файл),
                  карточка.блок.вид == .задача, ссылка == "\(карточка.блок.номерПроцесса)@\(карточка.блок.ревизия)" else { return false }
            принятые.insert(ссылка)
            return true
        }
        for папка in папки {
            let путь = "Журнал/\(папка)"
            let запрос = try stroka(данные("\(путь)/запрос.md"))
            let отчёт = try stroka(данные("\(путь)/отчёт.md"))
            try Планировщик.проверитьСсылкиГрафа(отчёт, допустима: проверена)
            try проверитьРешенияДиалога(запрос: запрос, отчёт: отчёт, допустима: проверена)
        }
    }

    func проверитьКандидатаСлияния(_ кандидат: String, снимок: Snimok) throws {
        guard кандидат != снимок.baza,
              try stroka(git("rev-parse", "--verify", "--end-of-options", "\(кандидат)^{commit}")) == кандидат,
              try stroka(git("rev-parse", "--verify", "\(кандидат)^{tree}")) == снимок.derevo
        else { throw Oshibka.sostoyaniye }
        _ = try git("merge-base", "--is-ancestor", снимок.baza, кандидат)
    }

    func данныеКоммиттера() throws -> (String, String) {
        func поле(_ ключ: String) throws -> String {
            let данные = try git("config", "--local", "--no-includes", "--get-all", ключ,
                                  нетСовпаденийДопустимо: true)
            guard let значение = try? stroka(данные), !значение.isEmpty,
                  значение == значение.trimmingCharacters(in: .whitespacesAndNewlines),
                  значение.rangeOfCharacter(from: .controlCharacters) == nil,
                  !значение.contains("<"), !значение.contains(">")
            else { throw Oshibka.данныеКоммиттера(ключ) }
            return значение
        }
        let имя = try поле("user.name")
        let почта = try поле("user.email")
        return (имя, почта)
    }

    func ustanovitjAvtorstvo(_ snimok: Snimok) throws -> [String: String] {
        let (имя, почта) = try данныеКоммиттера()
        return ["GIT_AUTHOR_NAME": snimok.основная ? "FUM Codex" : имя,
                "GIT_AUTHOR_EMAIL": почта, "GIT_COMMITTER_NAME": имя, "GIT_COMMITTER_EMAIL": почта]
    }
}

struct Snimok: Equatable {
    let vetka: String
    let baza: String
    let derevo: String
    let назначение: НазначениеGit
    let фон: UUID?
    let допуски: [Data: String]

    var основная: Bool { назначение.основнаяВетка(vetka) }
}

struct ОшибкаДоставки: Error {
    let описание: String
    init(_ описание: String) { self.описание = описание }
}

@MainActor
func vypolnitj() throws {
    let argumentyi = CommandLine.arguments
    if argumentyi.count == 4, argumentyi[1] == "показать-время" {
        try показатьВремяКоммита(каталог: argumentyi[2], oid: argumentyi[3])
        return
    }
    guard argumentyi.count >= 3, argumentyi[2].hasPrefix("/") else { throw Oshibka.argumentyi }
    let repo = Repozitorij(korenj: argumentyi[2])
    if argumentyi[1] == "сверить-указатель" {
        guard argumentyi.count == 4 else { throw Oshibka.argumentyi }
        let дерево = try repo.stroka(repo.git("rev-parse", "--verify", "--end-of-options", argumentyi[3] + "^{tree}"))
        let итог = try repo.сверитьУказатель(дерево)
        print(String(decoding: try JSONEncoder().encode(итог), as: UTF8.self))
        return
    }
    if argumentyi[1] == "допуск-путей" {
        guard argumentyi.count == 5 else { throw Oshibka.argumentyi }
        let база = try repo.stroka(repo.git("rev-parse", "--verify", "--end-of-options", argumentyi[3] + "^{commit}"))
        let дерево = try repo.stroka(repo.git("rev-parse", "--verify", "--end-of-options", argumentyi[4] + "^{tree}"))
        let ответы = try repo.допускПутей(база, дерево, факты: repo.фактыИзменений(база, дерево))
        print("FUMA PASS \(ответы.count)")
        return
    }
    if argumentyi[1] == "факты-изменения" || argumentyi[1] == "снятие-кода" {
        guard argumentyi.count == 6 else { throw Oshibka.argumentyi }
        func дерево(_ имя: String) throws -> String {
            try repo.stroka(repo.git("rev-parse", "--verify", "--end-of-options", имя + "^{tree}"))
        }
        let база = try дерево(argumentyi[3])
        let факты = try repo.фактыИзменений(база, дерево(argumentyi[4]))
        guard let вход = факты[Data(argumentyi[5].utf8)]?.вход else { throw Oshibka.sostoyaniye }
        if argumentyi[1] == "снятие-кода" {
            let правило = try repo.графСнятия(база)
            print(try repo.исполнить(правило, вход))
        } else {
            FileHandle.standardOutput.write(вход)
        }
        return
    }
    if argumentyi[1] == "проверить-коммиттера" {
        guard argumentyi.count == 3,
              try repo.stroka(repo.git("rev-parse", "--show-toplevel")) == repo.korenj
        else { throw Oshibka.argumentyi }
        _ = try repo.данныеКоммиттера()
        print("FUM COMMITTER PASS")
        return
    }
    if argumentyi[1] == "obnovitj-redaktor" {
        guard try repo.stroka(repo.git("rev-parse", "--show-toplevel")) == repo.korenj,
              try repo.назначение().основнаяВетка(repo.stroka(repo.git("symbolic-ref", "HEAD")))
        else { throw Oshibka.sostoyaniye }
        let редактор = РедакторПослеКоммита(репозиторий: repo)
        if argumentyi.count == 4, argumentyi[3] == "--дождаться" {
            try редактор.обновить()
        } else {
            guard argumentyi.count == 3 else { throw Oshibka.argumentyi }
            print(try редактор.запуститьВФоне() ? "Проверка редактора запущена в фоне." : "Редактор не установлен.")
        }
        return
    }

    guard argumentyi.count >= 4 else { throw Oshibka.argumentyi }
    if argumentyi[1] == "plan" {
        let замеры = КаталогЗамеровКоммита(корень: repo.korenj)
        let часы = замеры.map { _ in ЧасыКоммита() }
        let начало = часы?.сейчас
        let plan = try repo.snimok(puti: Array(argumentyi.dropFirst(3)))
        try repo.проверитьРост(plan, пути: Array(argumentyi.dropFirst(3)), сообщение: nil)
        if let начало, let часы, let замеры {
            let подготовка = ПодготовкаЗамераКоммита(снимок: plan, интервал: часы.интервал(с: начало))
            замеры.сохранить(подготовка, имя: подготовка.имя)
        }
        print(plan.vetka)
        print(plan.baza)
        print(plan.derevo)
        return
    }

    let слияние = argumentyi[1] == "слияние-с-моделью"
    let sModelju = argumentyi[1] == "kommit-s-modelju" || слияние
    let метаданные = argumentyi[1] == "коммит-по-метаданным"
    let nachaloPutej = слияние ? 11 : (sModelju ? 10 : (метаданные ? 9 : 7))
    guard sModelju || метаданные || argumentyi[1] == "kommit", argumentyi.count > nachaloPutej,
          !argumentyi[6].trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    else { throw Oshibka.argumentyi }
    let kontekst: (putj: String, zadacha: UUID, khod: UUID)?
    if sModelju {
        guard argumentyi[7].hasPrefix("/"),
              let zadacha = UUID(uuidString: argumentyi[8]), let khod = UUID(uuidString: argumentyi[9])
        else { throw Oshibka.argumentyi }
        kontekst = (argumentyi[7], zadacha, khod)
    } else {
        kontekst = nil
    }
    var хвост = argumentyi.dropFirst(nachaloPutej)
    let требоватьМодель = хвост.first == "--требовать-модель"
    if требоватьМодель {
        guard sModelju else { throw Oshibka.argumentyi }
        хвост.removeFirst()
    }
    let безУстановки = хвост.first == "--без-установки"
    if безУстановки { хвост.removeFirst() }
    let puti = Array(хвост)
    guard !puti.isEmpty else { throw Oshibka.argumentyi }
    let замеры = КаталогЗамеровКоммита(корень: repo.korenj)
    let часы = замеры.map { _ in ЧасыКоммита() }
    let началоПроверок = часы?.сейчас
    let tekuschij = try repo.snimok(puti: puti)
    if let фон = tekuschij.фон {
        guard требоватьМодель, !слияние, kontekst?.zadacha == фон else { throw Oshibka.sostoyaniye }
    }
    guard tekuschij.vetka == argumentyi[3], tekuschij.baza == argumentyi[4], tekuschij.derevo == argumentyi[5],
          let адрес = tekuschij.назначение.адресОтправки,
          !sModelju || tekuschij.фон != nil || tekuschij.основная || (!слияние && tekuschij.назначение.веткаИсполнителя(tekuschij.vetka))
    else { throw Oshibka.sostoyaniye }
    if tekuschij.основная, !sModelju, !метаданные {
        throw Oshibka.bypassAttribution
    }
    let кандидат = слияние ? argumentyi[10] : nil
    if let кандидат {
        try repo.проверитьКандидатаСлияния(кандидат, снимок: tekuschij)
    }
    try repo.проверитьРост(tekuschij, пути: puti, сообщение: argumentyi[6])

    var avtorstvo = try repo.ustanovitjAvtorstvo(tekuschij)
    if метаданные {
        guard tekuschij.основная,
              let автор = ModeljKhoda.изМетаданных(модель: argumentyi[7], усилие: argumentyi[8])
        else { throw Oshibka.argumentyi }
        avtorstvo["GIT_AUTHOR_NAME"] = автор.imyaAvtora
    }
    var сообщение = argumentyi[6]
    if let kontekst {
        var причина = "metadata-invalid"
        let атрибуты = try? ModeljKhoda.prochitatj(
            putj: kontekst.putj, zadacha: kontekst.zadacha, khod: kontekst.khod,
            diagnostika: { причина = $0 }
        )
        if let атрибуты {
            avtorstvo["GIT_AUTHOR_NAME"] = атрибуты.imyaAvtora
            сообщение += "\n\nCodex-Turn-Context-Model: \(атрибуты.modelj)"
            if let усилие = атрибуты.usiliye {
                сообщение += "\nCodex-Turn-Context-Effort: \(усилие)"
            }
        } else {
            if требоватьМодель { throw Oshibka.атрибуцияНеПодтверждена(причина) }
            FileHandle.standardError.write(Data(
                "Модель хода не подтверждена (\(причина)). Используется нейтральное имя автора.\n".utf8
            ))
        }
    }
    let редактор = РедакторПослеКоммита(репозиторий: repo)
    let предыдущий = СбойСборки(repo, tekuschij.vetka, tekuschij.baza)
    let изменения = puti.contains { путь in
        ["Приложения/FUMA/", "fuma/", "Прототипы/память-структурирующих-операторов/",
         "Прототипы/чистый-модельный-шаг/"].contains { путь.hasPrefix($0) }
    }
    let условия = [изменения, try предыдущий.есть(), tekuschij.основная, !безУстановки, редактор.установлен]
    let решение = решенияСборки[условия.reversed().reduce(0) { $0 * 2 + ($1 ? 1 : 0) }]
    if решение.отметить {
        сообщение += "\n\nFUMA-Build-Failed: \(tekuschij.baza)"
    }
    var запись = ["-c", "commit.gpgsign=false", "commit-tree", tekuschij.derevo, "-p", tekuschij.baza]
    if let кандидат { запись += ["-p", кандидат] }
    запись += ["-m", сообщение]
    let проверки = началоПроверок.flatMap { часы?.интервал(с: $0) }
    let подготовка = замеры?.прочитатьПодготовку(tekuschij)
    let началоGit = часы?.сейчас
    let kommit = try repo.stroka(repo.git(параметры: запись, средаВызова: avtorstvo))
    guard try repo.snimok(puti: puti, проверенный: tekuschij) == tekuschij else { throw Oshibka.sostoyaniye }
    _ = try repo.git("update-ref", "-m", "fum-kommit", tekuschij.vetka, kommit, tekuschij.baza)
    let git = началоGit.flatMap { часы?.интервал(с: $0) }
    print(kommit)
    var сбойСборки = false
    if решение.собрать {
        do {
            try редактор.обновить(ревизияСборки: kommit, установить: решение.установить)
        } catch {
            сбойСборки = true
            FileHandle.standardError.write(Data("Коммит \(kommit) сохранён. Сбой выпуска FUMA: \(error)\n".utf8))
            do {
                try СбойСборки(repo, tekuschij.vetka, kommit).записать()
            } catch {
                FileHandle.standardError.write(Data("Отметка не сохранена: \(error)\n".utf8))
            }
        }
    }
    let началоДоставки = часы?.сейчас
    var подтверждена = false
    defer {
        let доставка = началоДоставки.flatMap { часы?.интервал(с: $0) }
        замеры?.сохранить(КвитанцияВремениКоммита(коммит: kommit, подготовка: подготовка, проверки: проверки,
            git: git, доставка: доставка, сборка: nil, доставкаПодтверждена: подтверждена), имя: "коммит-\(kommit).json")
    }
    try repo.отправить(kommit, в: tekuschij.vetka, по: адрес)
    подтверждена = true
    if сбойСборки { throw ОшибкаОбновленияРедактора("Коммит доставлен, выпуск FUMA не подтверждён.") }
}

do {
    try vypolnitj()
} catch let ошибка as ОшибкаДоставки {
    FileHandle.standardError.write(Data("Локальный коммит сохранён. \(ошибка.описание)\n".utf8))
    exit(2)
} catch Oshibka.атрибуцияНеПодтверждена(let причина) {
    FileHandle.standardError.write(Data(
        "Модель хода не подтверждена (\(причина)). Коммит не создан.\n".utf8
    ))
    exit(1)
} catch Oshibka.чтениеОбъекта(let объект) {
    FileHandle.standardError.write(Data("Допуск путей остановлен. Git не прочитал blob \(объект) из diff-tree.\n".utf8))
    exit(1)
} catch Oshibka.историяВнеИндекса(let пути) {
    FileHandle.standardError.write(Data("История диспетчера вне индекса. Проверьте изменения и включите их в коммит.\n\(пути)\n".utf8))
    exit(1)
} catch Oshibka.данныеКоммиттера(let ключ) {
    FileHandle.standardError.write(Data(
        "Коммит не создан. Проверьте единственное локальное значение git config --local \(ключ) в этом клоне.\n".utf8
    ))
    exit(1)
} catch Oshibka.bypassAttribution {
    FileHandle.standardError.write(Data(
        "Обычный kommit запрещён в основной ветке. Используйте kommit-s-modelju или коммит-по-метаданным.\n".utf8
    ))
    exit(1)
} catch let ошибка as ПробелТребования {
    FileHandle.standardError.write(Data((ошибка.description + "\n").utf8))
    exit(1)
} catch let ошибка as Отказ {
    FileHandle.standardError.write(Data((ошибка.rawValue + "\n").utf8))
    exit(1)
} catch let ошибка as ОшибкаОбновленияРедактора {
    FileHandle.standardError.write(Data((ошибка.description + "\n").utf8))
    exit(3)
} catch {
    let podskazka = """
    Otkaz fum-kommit.
    коммит-по-метаданным <корень> <ветка> <родитель> <дерево> <сообщение> <модель> <усилие> [--без-установки] <пути...>
    plan <korenj> <puti...>
    факты-изменения <корень> <база> <дерево> <путь>
    снятие-кода <корень> <база> <дерево> <путь>
    допуск-путей <корень> <база> <дерево>
    сверить-указатель <корень> <ревизия>
    показать-время <каталог-квитанций> <OID>
    kommit <korenj> <vetka> <baza> <derevo> <soobscheniye> [--без-установки] <puti...>
    kommit-s-modelju <korenj> <vetka> <baza> <derevo> <soobscheniye> <JSONL> <UUID-zadachi> <UUID-khoda> [--требовать-модель] [--без-установки] <puti...>
    слияние-с-моделью <корень> <ветка> <основа> <дерево> <сообщение> <JSONL> <UUID-задачи> <UUID-хода> <OID-кандидата> [--требовать-модель] [--без-установки] <пути...>
    obnovitj-redaktor <korenj> [--дождаться]
    """
    FileHandle.standardError.write(Data(podskazka.utf8))
    exit(1)
}
