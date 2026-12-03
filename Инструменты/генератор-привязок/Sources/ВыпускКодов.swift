import Foundation

/// Вход передаётся только после успешного завершения производителя.
/// Прежние исходники без метки и лишние части требуют разбора владельцем.
enum ВыпускКодов {
    static let метка = "// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift."

    static func измененияПеревода(_ новые: [String: Data], _ старые: [String: Data]) throws -> [String] {
        let имена = Set(["main.swift"] + (0..<max(0, новые.count - 1)).map { "часть-\($0).swift" })
        guard Set(новые.keys) == имена, Set(старые.keys).isSubset(of: имена),
              новые.values.allSatisfy({ $0.starts(with: (метка + "\n").utf8) }),
              старые.values.allSatisfy({ $0.starts(with: (метка + "\n").utf8) })
        else { throw Отказ("Проверьте состав и метки перевода") }
        return имена.filter { новые[$0] != старые[$0] }.sorted()
    }

    static func проверить(_ путь: String, _ данные: Data) throws {
        let ошибка = Отказ("Неверный результат для " + путь)
        guard данные.last == 10, let текст = String(data: данные, encoding: .utf8) else { throw ошибка }
        let строки = текст.dropLast().split(separator: "\n", omittingEmptySubsequences: false)
        guard !строки.isEmpty else { throw ошибка }
        switch путь {
        case "Коды/значения.json", "коды-исходного-выпуска.json":
            let пары = try JSONDecoder().decode([String: String].self, from: данные)
            guard !пары.isEmpty, пары.keys.allSatisfy({ !$0.isEmpty }) else { throw ошибка }
        case "Коды/проверка.jsonl", "Коды/ожидание.jsonl":
            var номера = Set<String>()
            for строка in строки {
                guard let объект = try JSONSerialization.jsonObject(with: Data(строка.utf8)) as? [String: Any],
                      let номер = объект["id"] as? String, !номер.isEmpty, номера.insert(номер).inserted
                else { throw ошибка }
                if путь == "Коды/проверка.jsonl" {
                    guard объект["операция"] is String, объект["аргументы"] is [String: String] else { throw ошибка }
                } else if !(объект["результат"] is String) { throw ошибка }
            }
        case "Коды/выборка-SHA256SUMS", "коды-SHA256SUMS":
            var имена = Set<Substring>()
            for строка in строки {
                guard let пара = строка.wholeMatch(of: /[a-f0-9]{64}  ((?:вход|ожидание)\.jsonl|(?:рантайм|перевод|регистрации)\/(?:Основа|main|часть-[0-9]+)\.swift)/),
                      имена.insert(пара.1).inserted else { throw ошибка }
            }
            let основа = путь.hasPrefix("Коды/") ? "регистрации" : "рантайм"
            guard имена.contains("перевод/main.swift"), имена.contains("\(основа)/Основа.swift") else { throw ошибка }
        case "охват-рантайма-macOS.tsv":
            guard строки.first == "модуль\tвыпуск\tрантайм\tсовпало\tнеподключено\tвне-выпуска", строки.count > 1 else { throw ошибка }
            for строка in строки.dropFirst() {
                let поля = строка.split(separator: "\t", omittingEmptySubsequences: false)
                guard поля.count == 6, !поля[0].isEmpty, поля.dropFirst().allSatisfy({ UInt($0) != nil }) else { throw ошибка }
            }
        default: throw ошибка
        }
    }

    static func принять(_ корень: URL, _ путь: String, _ данные: Data) throws -> Int {
        let фм = FileManager.default
        func прежнее(_ файл: URL) throws -> Data? {
            let папка = файл.deletingLastPathComponent()
            guard папка.resolvingSymlinksInPath().path == папка.path else { throw Отказ("Ссылка в пути выпуска") }
            guard try фм.contentsOfDirectory(atPath: папка.path).contains(файл.lastPathComponent) else { return nil }
            guard try фм.attributesOfItem(atPath: файл.path)[.type] as? FileAttributeType == .typeRegular
            else { throw Отказ("Ожидался обычный файл " + файл.lastPathComponent) }
            return try Data(contentsOf: файл)
        }
        let цель = корень.standardizedFileURL.appendingPathComponent(путь)
        var план = [(URL, Data?, Data)]()
        if путь == "Коды/Перевод" {
            let новые = try JSONDecoder().decode([String: String].self, from: данные).mapValues { Data($0.utf8) }
            var старые = [String: Data]()
            for имя in try фм.contentsOfDirectory(atPath: цель.path) where имя.hasSuffix(".swift") {
                старые[имя] = try прежнее(цель.appendingPathComponent(имя))
            }
            for имя in try измененияПеревода(новые, старые) {
                план.append((цель.appendingPathComponent(имя), старые[имя], новые[имя]!))
            }
        } else {
            try проверить(путь, данные)
            let было = try прежнее(цель)
            if было != данные { план.append((цель, было, данные)) }
        }
        for (файл, было, новое) in план {
            guard try прежнее(файл) == было else { throw Отказ("Файл изменился во время обновления") }
            try новое.write(to: файл, options: было == nil ? .withoutOverwriting : .atomic)
            FileHandle.standardError.write(Data(("Обновлён " + путь + " " + файл.lastPathComponent + "\n").utf8))
        }
        return план.count
    }
}
