import Foundation

/// Ссылка на неизменяемую инструкцию и наблюдаемое изменение для потребителя.
package struct Процедура: Codable, Equatable {
    package func проверитьДиалог(_ номер: String, корень: String) throws -> (запрос: String, отчёт: String) {
        let части = путь.split(separator: "/")
        guard части.count == 3, части[0] == "Журнал", части[2] == "отчёт.md"
        else { throw Отказ.нуженАрхивДиалога }
        let запрос = "Журнал/\(части[1])/запрос.md"
        do {
            let отчёт = try Self.изGit(путь, вклад: вклад, корень: корень)
            let реплика = try Self.изGit(запрос, вклад: номер, корень: корень)
            guard отчёт == self, реплика.коммит == коммит else { throw Отказ.нуженАрхивДиалога }
            let данные = try Self.git(["cat-file", "blob", объект], корень: корень)
            for заголовок in ["## Ответ", "## Выводы"] {
                guard let начало = данные.range(of: "\n\(заголовок)\n"),
                      let строка = данные[начало.upperBound...].split(whereSeparator: \.isNewline).first,
                      !строка.hasPrefix("#"), !строка.hasPrefix("<!--"),
                      !строка.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                else { throw Отказ.нуженАрхивДиалога }
            }
            guard данные.split(whereSeparator: \.isNewline).contains("<!-- FUM-ДИАЛОГ: \(номер) -->")
            else { throw Отказ.нуженАрхивДиалога }
            return (try Self.git(["cat-file", "blob", реплика.объект], корень: корень), данные)
        } catch { throw Отказ.нуженАрхивДиалога }
    }

    package let путь: String
    package let коммит: String
    package let объект: String
    package let вклад: String

    private static func допустим(_ путь: String) -> Bool {
        let части = путь.split(separator: "/", omittingEmptySubsequences: false)
        let формат = путь.hasSuffix(".md") || путь.hasSuffix(".fuma") || путь.hasSuffix(".fuma.json")
            || (путь.hasPrefix("fuma/packages/") && части.last == "определение.json")
        return формат && путь.utf8.count <= 4096 && путь.rangeOfCharacter(from: .controlCharacters) == nil
            && части.allSatisfy { !$0.isEmpty && $0 != "." && $0 != ".." && $0 != ".git" }
    }

    private static func идентификатор(_ значение: String) -> Bool {
        значение.utf8.count == 40 && значение.utf8.allSatisfy { (48...57).contains($0) || (97...102).contains($0) }
    }

    func проверить() throws {
        guard Self.допустим(путь), Self.идентификатор(коммит), Self.идентификатор(объект),
              !вклад.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        else { throw Отказ.нужнаПроцедура }
    }

    /// Берём только метаданные файла из зафиксированного дерева. Сценарий не исполняется.
    package static func изGit(_ путь: String, вклад: String, корень: String) throws -> Self {
        guard допустим(путь) else { throw Отказ.нужнаПроцедура }
        guard try git(["rev-parse","--show-prefix"], корень: корень) == "\n" else { throw Отказ.нужнаПроцедура }
        let коммит = try git(["rev-parse","--verify","HEAD^{commit}"], корень: корень).trimmingCharacters(in: .newlines)
        guard идентификатор(коммит) else { throw Отказ.нужнаПроцедура }
        let запись = try git(["ls-tree","--full-tree","-lz",коммит,"--",путь], корень: корень)
        let части = запись.split(separator: "\t")
        guard части.count == 2, части[1].utf8.elementsEqual((путь + "\0").utf8)
        else { throw Отказ.нужнаПроцедура }
        let поля = части[0].split(separator: " ")
        guard поля.count == 4, ["100644","100755"].contains(поля[0]), поля[1] == "blob",
              let размер = Int(поля[3]), размер > 0 else { throw Отказ.нужнаПроцедура }
        let инструкция = Self(путь: путь, коммит: коммит, объект: String(поля[2]), вклад: вклад)
        try инструкция.проверить()
        return инструкция
    }

    static func git(_ аргументы: [String], корень: String, ввод: Data? = nil) throws -> String {
        let данные = try байтыGit(аргументы, корень: корень, ввод: ввод)
        guard let строка = String(data: данные, encoding: .utf8) else { throw Отказ.нужнаПроцедура }
        return строка
    }

    static func байтыGit(_ аргументы: [String], корень: String, ввод: Data? = nil) throws -> Data {
        let процесс = Process()
        let вывод = Pipe()
        процесс.executableURL = URL(fileURLWithPath: "/usr/bin/git")
        процесс.arguments = ["-C", корень, "--literal-pathspecs"] + аргументы
        процесс.environment = ["PATH":"/usr/bin:/bin", "LC_ALL":"C", "GIT_OPTIONAL_LOCKS":"0",
            "GIT_NO_LAZY_FETCH":"1", "GIT_NO_REPLACE_OBJECTS":"1", "GIT_CONFIG_NOSYSTEM":"1",
            "GIT_CONFIG_GLOBAL":"/dev/null", "GIT_ATTR_NOSYSTEM":"1"]
        let вход = Pipe()
        процесс.standardInput = ввод == nil ? FileHandle.nullDevice : вход.fileHandleForReading
        процесс.standardError = FileHandle.nullDevice
        процесс.standardOutput = вывод
        try процесс.run()
        if let ввод {
            try вход.fileHandleForReading.close()
            defer { try? вход.fileHandleForWriting.close() }
            try вход.fileHandleForWriting.write(contentsOf: ввод)
        }
        let данные = вывод.fileHandleForReading.readDataToEndOfFile()
        процесс.waitUntilExit()
        guard процесс.terminationStatus == 0
        else { throw Отказ.нужнаПроцедура }
        return данные
    }
}
