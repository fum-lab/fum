import Foundation
import ПланировщикПроцессов

enum Сбой: Error { case параметры, git, занято, несовпадение }

enum Режим: String {
    case обычный = "fum-lab/fum"
    case предпубликация = "preprint"
    case личное = "lichnoye"
}

func ветка(_ имя: String, режим: Режим = .обычный) throws -> String {
    guard имя != "master", имя.wholeMatch(of: /[a-z0-9][a-z0-9-]{0,99}/) != nil else { throw Сбой.параметры }
    return режим.rawValue + "/" + имя
}

func git(_ путь: String, _ args: String...) throws -> String {
    let процесс = Process(), канал = Pipe()
    процесс.executableURL = URL(fileURLWithPath: "/usr/bin/git")
    процесс.arguments = ["-C", путь] + args
    процесс.standardOutput = канал
    try процесс.run()
    let вывод = канал.fileHandleForReading.readDataToEndOfFile()
    процесс.waitUntilExit()
    guard процесс.terminationStatus == 0 else { throw Сбой.git }
    return String(decoding: вывод, as: UTF8.self).trimmingCharacters(in: .newlines)
}

func запустить(_ аргументы: [String]) throws {
    let режим: Режим
    switch аргументы.first {
    case "--предпубликация": режим = .предпубликация
    case "--личное": режим = .личное
    default: режим = .обычный
    }
    let локально = режим != .обычный
    let a = Array(аргументы.dropFirst(локально ? 1 : 0))
    guard a.count >= 3 else { throw Сбой.параметры }
    let корень = FileManager.default.currentDirectoryPath
    let имя = a[1], метка = try ветка(имя, режим: режим), ref = "refs/heads/" + метка
    let путь = корень + (локально ? "/.git/фон-" + режим.rawValue + "-" : "/корень/фон-") + имя
    let основа = a[2]
    guard try git(корень, "rev-parse", "--show-toplevel") == корень,
          try git(корень, "symbolic-ref", "HEAD") == "refs/heads/fum-lab/fum/master",
          основа.wholeMatch(of: /[0-9a-f]{40}/) != nil else { throw Сбой.несовпадение }
    let профиль = ".codex/environments/environment.toml"
    func данные(_ каталог: String) throws -> Data {
        let файл = URL(fileURLWithPath: каталог + "/" + профиль)
        guard let адрес = realpath(файл.path, nil) else { throw Сбой.несовпадение }
        defer { free(адрес) }
        guard String(cString: адрес) == файл.path,
              try файл.resourceValues(forKeys: [.isRegularFileKey]).isRegularFile == true else { throw Сбой.несовпадение }
        return try Data(contentsOf: файл)
    }
    let среда = try данные(корень)
    let код = JSONEncoder()
    код.outputFormatting = [.sortedKeys, .withoutEscapingSlashes]
    switch a[0] {
    case "подготовить" where a.count == 4:
        let блок = try JSONDecoder().decode(БлокУправленияПроцессом.self, from: FileHandle.standardInput.readDataToEndOfFile())
        guard блок.номерПроцесса == имя, блок.команды.count == 1, блок.команды.first?.исполнитель == .агент, !среда.isEmpty, !a[3].isEmpty,
              try git(корень, "rev-parse", "HEAD") == основа,
              try локально || (git(корень, "ls-remote", "origin", "refs/heads/fum-lab/fum/master") == основа + "\trefs/heads/fum-lab/fum/master" &&
              git(корень, "ls-remote", "origin", ref).isEmpty),
              try git(корень, "branch", "--list", метка).isEmpty else { throw Сбой.занято }
        try FileManager.default.createDirectory(atPath: путь, withIntermediateDirectories: false)
        try код.encode(Планировщик(политика: .очередь)).write(to: URL(fileURLWithPath: путь + "/начало.json"), options: .withoutOverwriting)
        try Data().write(to: URL(fileURLWithPath: путь + "/переходы.jsonl"), options: .withoutOverwriting)
        _ = try ИсторияДиспетчера.выполнить(путь, запрос: (.создать(блок, []), 0))
        try Data((основа + "\n").utf8).write(to: URL(fileURLWithPath: путь + "/основа.txt"), options: .withoutOverwriting)
        _ = try git(корень, "branch", "--no-track", метка, основа)
        let ввод = (локально ? "Только локально. Запрещены push, PR и публикация. " : "") + "Подготовка фоновой карточки \(имя). Только в новом отдельном linked worktree FUM проверь pwd -P, HEAD \(основа), индекс и ref. В основной копии ничего не меняй. Если HEAD отсоединён на указанном OID и дерево чистое, переключись на существующую ветку \(метка) без создания, сброса и force. Сообщи физический путь, полный ref и HEAD. Дождись привязки до исполнения карточки. Не меняй общий журнал."
        let запрос: [String: Any] = ["prompt": ввод, "title": метка,
            "target": ["type":"project", "projectId":a[3], "environment":["type":"worktree",
                "startingState":["type":"branch", "branchName":метка, "onMissing":"error"]]]]
        print(String(decoding: try JSONSerialization.data(withJSONObject: запрос), as: UTF8.self))
    case "привязать" where a.count == 5:
        let дерево = a[3]
        guard let чат = UUID(uuidString: a[4]), дерево != корень,
              try String(contentsOfFile: путь + "/основа.txt", encoding: .utf8) == основа + "\n",
              try git(дерево, "rev-parse", "--show-toplevel") == дерево,
              try git(дерево, "rev-parse", "--path-format=absolute", "--git-common-dir") == git(корень, "rev-parse", "--path-format=absolute", "--git-common-dir"),
              try git(дерево, "rev-parse", "HEAD") == основа,
              try данные(дерево) == среда else { throw Сбой.несовпадение }
        let статус = try git(дерево, "status", "--porcelain", "-uall")
        guard статус.isEmpty || статус == "?? " + профиль else { throw Сбой.занято }
        if try git(дерево, "rev-parse", "--abbrev-ref", "HEAD") == "HEAD" {
            guard try git(корень, "rev-parse", ref) == основа else { throw Сбой.несовпадение }
            _ = try git(дерево, "switch", "--no-guess", метка)
        }
        guard try git(дерево, "symbolic-ref", "HEAD") == ref, try git(дерево, "rev-parse", "HEAD") == основа,
              try git(дерево, "status", "--porcelain", "-uall") == статус else { throw Сбой.несовпадение }
        let сеанс = СеансCodex(ветка: ref, чат: чат)
        _ = try ИсторияДиспетчера.выполнить(путь, запрос: (.закрепитьПоследовательныйСеанс(сеанс), 1))
        let план = try ИсторияДиспетчера.выполнить(путь, запрос: (.диспетчеризовать, 2))
        guard план.процессорныйСлот == имя else { throw Сбой.несовпадение }
        _ = try ИсторияДиспетчера.выполнить(путь, запрос: (.изСеанса(сеанс, .начатьКоманду(имя, UUID())), 3))
        print((локально ? "Только локально. Без push, PR и публикации. " : "") + "Исполняй только в \(дерево), \(ref), от \(основа). Фоновый слот ведёт родитель, общий журнал не меняй. " + план.процессы[0].блок.команды[0].инструкция)
    default: throw Сбой.параметры
    }
}
do { try запустить(Array(CommandLine.arguments.dropFirst())) }
catch { FileHandle.standardError.write(Data("\(error)\n".utf8)); exit(1) }
