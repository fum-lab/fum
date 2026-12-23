import Foundation
import CryptoKit

// Один приватный файл на действие. Неполная запись требует сверки.
func однократно(_ журнал: URL, _ вход: [Data], _ действие: () throws -> Void) throws {
    let части = вход.map { Data(SHA256.hash(data: $0)).base64EncodedString() }
    let начало = try JSONEncoder().encode(["начало.1"] + части) + Data([10])
    let конец = Data("[\"подтверждено\"]\n".utf8)
    let fd = open(журнал.path, O_WRONLY | O_CREAT | O_EXCL | O_NOFOLLOW, 0o600)
    if fd < 0 {
        guard errno == EEXIST,
              try FileManager.default.attributesOfItem(atPath: журнал.path)[.type] as? FileAttributeType == .typeRegular,
              try FileManager.default.attributesOfItem(atPath: журнал.path)[.size] as? Int == начало.count + конец.count
        else { throw Отказ("Нужна сверка операции и квитанции") }
        try допуск(0, начало + конец, Data(contentsOf: журнал))
        return
    }
    let файл = FileHandle(fileDescriptor: fd, closeOnDealloc: true)
    try допуск(1, начало + конец, Data())
    try файл.write(contentsOf: начало)
    try файл.synchronize()
    try действие()
    try файл.write(contentsOf: конец)
    try файл.synchronize()
    try файл.close()
}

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

private func допуск(_ новый: Int, _ эталон: Data, _ журнал: Data) throws {
    let запрос = try JSONSerialization.data(withJSONObject: [новый, Array(эталон), Array(журнал)] as [Any])
    let граф = URL(fileURLWithPath: "fuma/packages/внимание/допуск-действия.fuma").path
    guard запрос.count <= 4096,
          try выполнить("bash", ["Приложения/FUMA/Симуляторы/ARM64/проверить-поток-vz.sh",
            "--допуск", граф], запрос) == Data("PASS admission\n".utf8)
    else { throw Отказ("Нет допуска FUMOS") }
}

private func выполнить(_ команда: String, _ параметры: [String], _ вход: Data? = nil) throws -> Data {
    let процесс = Process()
    процесс.executableURL = URL(fileURLWithPath: команда == "bash" ? "/bin/bash" : "/usr/bin/" + команда)
    процесс.arguments = параметры
    let канал = Pipe()
    процесс.standardOutput = канал
    let ввод = Pipe()
    if let вход {
        процесс.standardInput = ввод
        try ввод.fileHandleForWriting.write(contentsOf: вход)
        try ввод.fileHandleForWriting.close()
    }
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
              (параметры.count == 5 && параметры[0] == "записать") ||
              (параметры.count == 6 && параметры[0] == "однократно")
        else { throw Отказ("fum-konstruktor показать|записать|однократно путь.fuma снимок программа [проверенная-копия [UUID.jsonl]]") }
        let корень = URL(fileURLWithPath: FileManager.default.currentDirectoryPath).resolvingSymlinksInPath()
        let путь = параметры[1]
        let файл = try цель(корень, путь)
        let git = ["-C", корень.path, "--literal-pathspecs"]
        guard try выполнить("git", git + ["rev-parse", "--show-prefix"]) == Data([10]),
              try выполнить("git", git + ["ls-files", "-z", "--error-unmatch", "--", путь]) == Data((путь+"\0").utf8)
        else { throw Отказ("Нужен отслеживаемый файл из корня дерева") }
        let снимок = try Data(contentsOf: URL(fileURLWithPath: параметры[2]))
        if параметры[0] == "однократно" {
            let журнал = URL(fileURLWithPath: параметры[5]).standardizedFileURL
            let папка = журнал.deletingLastPathComponent().resolvingSymlinksInPath()
            guard папка.path != корень.path, !папка.path.hasPrefix(корень.path + "/"),
                  журнал.pathExtension == "jsonl", UUID(uuidString: журнал.deletingPathExtension().lastPathComponent) != nil
            else { throw Отказ("Нужен приватный путь UUID.jsonl вне дерева") }
            let вход = try [Data(корень.path.utf8), Data(путь.utf8), снимок,
                Data(contentsOf: URL(fileURLWithPath: параметры[3])),
                Data(contentsOf: URL(fileURLWithPath: параметры[4]))]
            try однократно(журнал, вход) {
                try запуск(["записать"] + параметры[1...4])
            }
            return
        }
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
