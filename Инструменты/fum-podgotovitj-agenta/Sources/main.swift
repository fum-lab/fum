import Foundation

struct Отказ: Error, CustomStringConvertible {
    let description: String
    init(_ сообщение: String) { description = сообщение }
}

struct Квитанция: Encodable {
    let маршрут: String
    let ветка: String
    let ссылка: String
    let названиеЧата: String
    let коммит: String
    let репозиторий: String
}

struct РепозиторийGitHub: Decodable {
    struct Родитель: Decodable { let nameWithOwner: String }
    let isFork: Bool
    let nameWithOwner: String
    let parent: Родитель?
}

func запустить(_ команда: String, _ аргументы: [String], в папка: URL) throws -> Data {
    let процесс = Process()
    процесс.executableURL = URL(fileURLWithPath: "/usr/bin/env")
    процесс.currentDirectoryURL = папка
    процесс.arguments = [команда] + аргументы
    let вывод = Pipe()
    процесс.standardOutput = вывод
    try процесс.run()
    let данные = вывод.fileHandleForReading.readDataToEndOfFile()
    процесс.waitUntilExit()
    guard процесс.terminationReason == .exit, процесс.terminationStatus == 0 else {
        throw Отказ("Команда \(команда) завершилась с кодом \(процесс.terminationStatus)")
    }
    return данные
}

func текст(_ данные: Data) -> String {
    String(decoding: данные, as: UTF8.self).trimmingCharacters(in: .newlines)
}

func подготовить(_ аргументы: [String]) throws -> Квитанция {
    let подсказка = "fum-podgotovitj-agenta (локально КОРЕНЬ ИМЯ OID | карточка КОРЕНЬ REF OID | другой-узел КОРЕНЬ ИМЯ OID ВЛАДЕЛЕЦ ИМЯ-ФОРКА)"
    guard let маршрут = аргументы.first,
          ((маршрут == "локально" || маршрут == "карточка") && аргументы.count == 4) ||
          (маршрут == "другой-узел" && аргументы.count == 6) else { throw Отказ(подсказка) }
    guard аргументы[1].hasPrefix("/") else { throw Отказ("Укажите абсолютный корень репозитория") }
    let папка = URL(fileURLWithPath: аргументы[1]).standardizedFileURL.resolvingSymlinksInPath()
    func git(_ параметры: [String]) throws -> String {
        try текст(запустить("git", ["-C", папка.path] + параметры, в: папка))
    }

    let имя = аргументы[2]
    let коммит = аргументы[3]
    guard !имя.isEmpty, коммит.wholeMatch(of: /[0-9a-f]{40}/) != nil else {
        throw Отказ("Нужны непустое имя работы и полный OID")
    }
    let кореньGit = try git(["rev-parse", "--show-toplevel"])
    guard URL(fileURLWithPath: кореньGit).standardizedFileURL.resolvingSymlinksInPath().path == папка.path,
          try git(["cat-file", "-t", коммит]) == "commit" else {
        throw Отказ("Нужны корень checkout и существующий исходный коммит")
    }
    let исходныйURL = try git(["remote", "get-url", "--all", "origin"])
    guard let источник = исходныйURL.wholeMatch(of: /https:\/\/github\.com\/([a-zA-Z0-9-]+\/[a-zA-Z0-9_.-]+)\.git/) else {
        throw Отказ("Нужен один origin вида https://github.com/владелец/репозиторий.git")
    }

    let полныйИсточник = String(источник.1)
    func имяВетки(_ репозиторий: String) throws -> String {
        let ветка = "\(репозиторий)/codex/\(имя)"
        _ = try git(["check-ref-format", "refs/heads/\(ветка)"])
        return ветка
    }

    let ветка: String
    let репозиторий: String
    if маршрут == "карточка" {
        let префикс = "refs/heads/\(полныйИсточник)/codex/"
        guard имя.hasPrefix(префикс) else { throw Отказ("Ref карточки не принадлежит origin этого checkout") }
        let номер = String(имя.dropFirst(префикс.count))
        guard номер.wholeMatch(of: /[A-Za-z0-9._-]{1,100}/) != nil
        else { throw Отказ("Нужен полный ref с постоянным номером карточки") }
        _ = try git(["check-ref-format", имя])

        func существует(_ ссылка: String) throws -> Bool {
            let найденные = try git(["for-each-ref", "--format=%(refname)", ссылка])
            return найденные.split(separator: "\n").contains { $0 == ссылка }
        }

        let короткаяВетка = String(имя.dropFirst("refs/heads/".count))
        if try !существует(имя) {
            let удалённая = "refs/remotes/origin/\(короткаяВетка)"
            let основа = try существует(удалённая) ? git(["rev-parse", "--verify", удалённая + "^{commit}"]) : коммит
            _ = try git(["branch", "--no-track", короткаяВетка, основа])
        }
        guard try git(["for-each-ref", "--format=%(worktreepath)", имя]).isEmpty
        else { throw Отказ("Ветка карточки уже занята рабочим деревом") }
        let вершина = try git(["rev-parse", "--verify", имя + "^{commit}"])
        return Квитанция(маршрут: маршрут, ветка: короткаяВетка, ссылка: имя, названиеЧата: короткаяВетка,
                         коммит: вершина, репозиторий: исходныйURL)
    } else if маршрут == "локально" {
        репозиторий = исходныйURL
        ветка = try имяВетки(полныйИсточник)
        let ссылка = "refs/heads/\(ветка)"
        let существующий = try git(["for-each-ref", "--format=%(refname) %(objectname)", ссылка])
        if существующий.isEmpty {
            _ = try git(["branch", "--no-track", ветка, коммит])
        }
        let результат = try git(["rev-parse", "--verify", ссылка])
        guard результат == коммит else { throw Отказ("Ветка уже указывает на другой коммит") }
    } else {
        let владелец = аргументы[4]
        let имяФорка = аргументы[5]
        let форк = "\(владелец)/\(имяФорка)"
        guard владелец.wholeMatch(of: /[a-zA-Z0-9][a-zA-Z0-9-]*/) != nil,
              имяФорка.wholeMatch(of: /[a-zA-Z0-9][a-zA-Z0-9_.-]*/) != nil,
              форк.lowercased() != полныйИсточник.lowercased() else {
            throw Отказ("Нужны явные владелец и имя отдельного форка")
        }
        _ = try имяВетки(форк)
        func прочитатьФорк() throws -> РепозиторийGitHub {
            let данные = try запустить("gh", ["repo", "view", форк, "--json", "isFork,nameWithOwner,parent"], в: папка)
            return try JSONDecoder().decode(РепозиторийGitHub.self, from: данные)
        }
        let найденный: РепозиторийGitHub
        if let существующий = try? прочитатьФорк() {
            найденный = существующий
        } else {
            _ = try запустить("gh", ["repo", "fork", полныйИсточник, "--org", владелец, "--fork-name", имяФорка,
                                      "--clone=false", "--remote=false"], в: папка)
            найденный = try прочитатьФорк()
        }
        guard найденный.isFork, найденный.nameWithOwner.lowercased() == форк.lowercased(),
              найденный.parent?.nameWithOwner.lowercased() == полныйИсточник.lowercased() else {
            throw Отказ("GitHub не подтвердил происхождение точного форка")
        }
        репозиторий = "https://github.com/\(найденный.nameWithOwner).git"
        ветка = try имяВетки(найденный.nameWithOwner)
        let ссылка = "refs/heads/\(ветка)"
        let ожидаемый = "\(коммит)\t\(ссылка)"
        let был = try git(["ls-remote", "--refs", репозиторий, ссылка])
        if был.isEmpty {
            _ = try git(["push", репозиторий, "\(коммит):\(ссылка)"])
        }
        guard try git(["ls-remote", "--refs", репозиторий, ссылка]) == ожидаемый else {
            throw Отказ("Ветка форка указывает на другой коммит или её публикация не подтверждена")
        }
    }

    return Квитанция(маршрут: маршрут, ветка: ветка, ссылка: "refs/heads/\(ветка)", названиеЧата: ветка,
                     коммит: коммит, репозиторий: репозиторий)
}

do {
    let квитанция = try подготовить(Array(CommandLine.arguments.dropFirst()))
    let кодировщик = JSONEncoder()
    кодировщик.outputFormatting = [.sortedKeys, .withoutEscapingSlashes]
    print(try текст(кодировщик.encode(квитанция)))
} catch {
    FileHandle.standardError.write(Data("\(error)\n".utf8))
    exit(1)
}
