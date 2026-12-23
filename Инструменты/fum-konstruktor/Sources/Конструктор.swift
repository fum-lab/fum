import Foundation

struct Отказ: Error, CustomStringConvertible {
    let description: String
    init(_ текст: String) { description = текст }
}

func цель(_ корень: URL, _ путь: String) throws -> URL {
    let части = путь.components(separatedBy: "/")
    guard части.count >= 4, части[0] == "fuma", части[1] == "packages",
          путь.hasSuffix(".fuma"), !путь.contains("\n"),
          !части.contains(where: { $0.isEmpty || $0 == "." || $0 == ".." })
    else { throw Отказ("Нужен относительный путь к исходнику пакета FUMA") }
    var адрес = корень
    for (номер, имя) in части.enumerated() {
        адрес.appendPathComponent(имя)
        let свойства = try FileManager.default.attributesOfItem(atPath: адрес.path)
        let последний = номер == части.count - 1
        guard свойства[.type] as? FileAttributeType == (последний ? .typeRegular : .typeDirectory),
              !последний || свойства[.referenceCount] as? Int == 1
        else { throw Отказ("Недопустимый тип файла или ссылка") }
    }
    return адрес
}

// Один писатель дерева. Атомарная замена не блокирует сторонние редакторы.
func записать(_ корень: URL, _ путь: String, _ снимок: Data, _ итог: Data) throws {
    let файл = try цель(корень, путь)
    guard итог != снимок, !итог.isEmpty, try Data(contentsOf: файл) == снимок
    else { throw Отказ("Снимок устарел или нет изменения") }
    try итог.write(to: файл, options: .atomic)
    guard try Data(contentsOf: файл) == итог else { throw Отказ("Не подтверждена запись") }
}

private func выполнить(_ команда: String, _ параметры: [String]) throws -> Data {
    let процесс = Process()
    процесс.executableURL = URL(fileURLWithPath: "/usr/bin/" + команда)
    процесс.arguments = параметры
    let канал = Pipe()
    процесс.standardOutput = канал
    try процесс.run()
    let вывод = канал.fileHandleForReading.readDataToEndOfFile()
    процесс.waitUntilExit()
    guard процесс.terminationStatus == 0 else { throw Отказ("Отказ команды " + команда) }
    return вывод
}

@main struct Конструктор {
    static func main() {
        do { try запуск(Array(CommandLine.arguments.dropFirst())) }
        catch {
            FileHandle.standardError.write(Data((String(describing: error) + "\n").utf8))
            exit(1)
        }
    }

    static func запуск(_ параметры: [String]) throws {
        guard (параметры.count == 4 && параметры[0] == "показать") ||
              (параметры.count == 5 && параметры[0] == "записать")
        else { throw Отказ("fum-konstruktor показать|записать путь.fuma снимок программа [проверенная-копия]") }
        let корень = URL(fileURLWithPath: FileManager.default.currentDirectoryPath).resolvingSymlinksInPath()
        let путь = параметры[1]
        let файл = try цель(корень, путь)
        let git = ["-C", корень.path, "--literal-pathspecs"]
        guard try выполнить("git", git + ["rev-parse", "--show-prefix"]) == Data([10]),
              try выполнить("git", git + ["ls-files", "-z", "--error-unmatch", "--", путь]) == Data((путь+"\0").utf8)
        else { throw Отказ("Нужен отслеживаемый файл из корня дерева") }
        let снимок = try Data(contentsOf: URL(fileURLWithPath: параметры[2]))
        guard String(data: снимок, encoding: .utf8) != nil, try Data(contentsOf: файл) == снимок
        else { throw Отказ("Исходник отличается от снимка UTF-8") }
        let итог = try выполнить("jq", ["-L", корень.appendingPathComponent("fuma").path,
            "-Rjse", "--rawfile", "old", параметры[2], "--slurpfile", "p", параметры[3],
            "include \"вызовы\"; if ($p|length)==1 then constructor_source($old;$p[0]) else error(\"Нужна одна программа\") end", файл.path])
        if параметры[0] == "показать" {
            FileHandle.standardOutput.write(итог)
            return
        }
        guard try Data(contentsOf: URL(fileURLWithPath: параметры[4])) == итог
        else { throw Отказ("Результат отличается от проверенной копии") }
        try записать(корень, путь, снимок, итог)
    }
}
