#if !FUM_TRANSFER
import Foundation
import Darwin

enum СнимокФайлов {
    // После сбоя ссылка может уже существовать без последней строки журнала.
    private static func закрепить(_ oid: String, ссылка: String, корень: String) throws {
        func прочитать() throws -> String {
            try Процедура.git(["for-each-ref","--format=%(refname) %(objectname) %(symref)",ссылка], корень: корень)
        }
        let ожидается = ссылка + " " + oid + " \n"
        let прежнее = try прочитать()
        if !прежнее.isEmpty {
            guard прежнее == ожидается else { throw Отказ.конфликтСнимка }
            return
        }
        _ = try Процедура.git(["-c","core.hooksPath=/dev/null","update-ref","--no-deref",
            ссылка, oid, ""], корень: корень)
        guard try прочитать() == ожидается else { throw Отказ.некорректныйСнимок }
    }

    struct Возврат {
        var файлы: [(URL, Data, Bool)] = []
        var обновитьИсключения: (() throws -> Void)?

        func выполнить() throws {
            try обновитьИсключения?()
            for (url, данные, исполняемый) in файлы {
                let черновик = url.deletingLastPathComponent().appendingPathComponent(".fum-" + UUID().uuidString)
                try данные.write(to: черновик, options: .withoutOverwriting)
                defer { try? FileManager.default.removeItem(at: черновик) }
                try FileManager.default.setAttributes([.posixPermissions: исполняемый ? 0o700 : 0o600], ofItemAtPath: черновик.path)
                guard link(черновик.path, url.path) == 0 else { throw Отказ.конфликтСнимка }
            }
        }
    }

    @discardableResult
    static func передСменой(корень: String, запуск: UUID, карточка: String, поколение: UInt64, переход: String, возврат: Bool = false) throws -> Возврат {
        let ключ = запуск.uuidString.lowercased()
        let строка = try Процедура.git(["config", "--local", "--no-includes", "--default", "",
            "--get", "fumcheckpoint." + ключ + ".paths"], корень: корень)
        if строка == "\n" {
            return try автоматически(корень: корень, карточка: карточка, ключ: ключ,
                ссылка: "refs/fum/checkpoints/\(ключ)/\(поколение)-\(переход)", возврат: возврат)
        }
        let пути = try JSONDecoder().decode([String].self, from: Data(строка.utf8))
        return try сохранить(пути, корень: корень, ссылка: "refs/fum/checkpoints/\(ключ)/\(поколение)-\(переход)", возврат: возврат)
    }

    struct Описание: Codable {
        let основа: String
        let пути: [String]
    }

    @discardableResult
    static func сохранить(_ пути: [String], корень: String, ссылка: String, возврат: Bool = false) throws -> Возврат {
        func git(_ args: [String], _ data: Data? = nil) throws -> String {
            try Процедура.git(["-c", "core.hooksPath=/dev/null"] + args, корень: корень, ввод: data)
                .trimmingCharacters(in: .newlines)
        }
        guard ссылка.hasPrefix("refs/fum/checkpoints/"), пути.count <= 64,
              Set(пути).count == пути.count, URL(fileURLWithPath: try git(["rev-parse","--show-toplevel"])).resolvingSymlinksInPath().path == URL(fileURLWithPath: корень).resolvingSymlinksInPath().path
        else { throw Отказ.недопустимыйФайл }
        let основа = try git(["rev-parse","--verify","HEAD"])
        let снимок = возврат ? try git(["rev-parse","--verify",ссылка + "^{tree}"]) : ""
        var восстановить = Возврат()
        if возврат {
            let описание = try JSONDecoder().decode(Описание.self, from: Процедура.байтыGit(
                ["cat-file","blob",снимок + ":manifest.json"], корень: корень))
            guard описание.пути.map({ Data($0.utf8) }) == пути.map({ Data($0.utf8) }),
                  описание.основа.count == основа.count, описание.основа.allSatisfy({ $0.isHexDigit })
            else { throw Отказ.конфликтСнимка }
            if описание.основа != основа, !пути.isEmpty {
                let старые = try git(["ls-tree", описание.основа, "--"] + пути)
                guard try git(["ls-tree", основа, "--"] + пути) == старые else { throw Отказ.конфликтСнимка }
            }
        }
        var дерево = ""
        var остаток = 16 * 1024 * 1024
        func добавить(_ data: Data, _ режим: String, _ имя: String) throws {
            let oid = try git(возврат ? ["hash-object","--stdin"] : ["hash-object","-w","--stdin"], data)
            дерево += "\(режим) blob \(oid)\t\(имя)\n"
        }
        for (i, путь) in пути.enumerated() {
            let части = путь.components(separatedBy: "/")
            guard путь.utf8.count <= 1024, !части.contains(where: { $0.isEmpty || $0.hasPrefix(".") }),
                  !путь.unicodeScalars.contains(where: CharacterSet.controlCharacters.contains)
            else { throw Отказ.недопустимыйФайл }
            let url = URL(fileURLWithPath: корень).appendingPathComponent(путь)
            guard url.deletingLastPathComponent().resolvingSymlinksInPath().path == url.deletingLastPathComponent().path
            else { throw Отказ.недопустимыйФайл }
            let запись = try git(["ls-files","--stage","--",путь])
            if !запись.isEmpty {
                let поля = запись.prefix { $0 != "\t" }.split(separator: " ")
                guard !запись.contains("\n"), поля.count == 3, поля[2] == "0",
                      поля[0] == "100644" || поля[0] == "100755" else { throw Отказ.недопустимыйФайл }
                дерево += "\(поля[0]) blob \(поля[1])\tindex-\(i)\n"
            }
            let fd = open(url.path, O_RDONLY | O_NOFOLLOW | O_NONBLOCK | O_CLOEXEC)
            if fd < 0 && errno == ENOENT {
                guard возврат else { continue }
                let имя = "work-\(i)"
                let строка = try git(["ls-tree", снимок, "--", имя])
                if строка.isEmpty { continue }
                let объект = снимок + ":" + имя
                guard строка.hasPrefix("100644 blob ") || строка.hasPrefix("100755 blob "),
                      let размер = Int(try git(["cat-file","-s",объект])), размер <= остаток,
                      try git(["ls-files","--ignored","--others","--exclude-standard","--",путь]).isEmpty
                else { throw Отказ.конфликтСнимка }
                let данные = try Процедура.байтыGit(["cat-file","blob",объект], корень: корень)
                guard данные.count == размер else { throw Отказ.некорректныйСнимок }
                остаток -= размер
                восстановить.файлы.append((url, данные, строка.hasPrefix("100755")))
                try добавить(данные, String(строка.prefix(6)), имя)
                continue
            }
            guard fd >= 0 else { throw Отказ.недопустимыйФайл }
            let файл = FileHandle(fileDescriptor: fd, closeOnDealloc: true)
            defer { try? файл.close() }
            var st = stat()
            guard fstat(fd, &st) == 0, st.st_mode & S_IFMT == S_IFREG,
                  st.st_nlink == 1, st.st_uid == getuid(), st.st_size <= остаток,
                  try git(["ls-files","--others","--ignored","--exclude-standard","--",путь]).isEmpty
            else { throw Отказ.недопустимыйФайл }
            let data = try файл.read(upToCount: остаток + 1) ?? Data()
            guard data.count == st.st_size else { throw Отказ.недопустимыйФайл }
            остаток -= data.count
            try добавить(data, st.st_mode & 0o100 == 0 ? "100644" : "100755", "work-\(i)")
        }
        if возврат {
            let записи = try git(["ls-tree",снимок]).split(separator: "\n").filter { !$0.hasSuffix("\tmanifest.json") }
            guard записи.sorted() == дерево.split(separator: "\n").sorted() else { throw Отказ.конфликтСнимка }
            return восстановить
        }
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        try добавить(encoder.encode(Описание(основа: основа, пути: пути)), "100644", "manifest.json")
        let oid = try git(["mktree"], Data(дерево.utf8))
        try закрепить(oid, ссылка: ссылка, корень: корень)
        return Возврат()
    }
}
#endif

#if !FUM_TRANSFER
extension СнимокФайлов {
    private struct Начало: Codable {
        let области: [String]
        let исключения: [String]
    }

    private static func области(_ карточка: String, _ корень: String) throws -> [String] {
        let строка = try Процедура.git(["config","--local","--no-includes","--default","",
            "--get","fumcheckpoint." + карточка + ".directories"], корень: корень)
        if строка == "\n" { return [] }
        let пути = try JSONDecoder().decode([String].self, from: Data(строка.utf8))
        guard !пути.isEmpty, пути.count <= 64, пути.allSatisfy({ путь in
            путь.utf8.count <= 1024 && !путь.components(separatedBy: "/").contains {
                $0.isEmpty || $0.hasPrefix(".")
            }
        }) else { throw Отказ.недопустимыйФайл }
        return пути
    }

    private static func изменения(_ каталоги: [String], _ корень: String) throws -> [String] {
        let данные = try Процедура.байтыGit(["status","--porcelain=v1","-z","--no-renames",
            "--untracked-files=all","--"] + каталоги, корень: корень)
        guard данные.count <= 1024 * 1024 else { throw Отказ.превышенПредел }
        return try данные.split(separator: 0).map { запись in
            guard запись.count > 3, запись.dropFirst(2).first == 32,
                  let путь = String(data: запись.dropFirst(3), encoding: .utf8),
                  каталоги.contains(where: { путь.hasPrefix($0 + "/") })
            else { throw Отказ.недопустимыйФайл }
            return путь
        }
    }

    static func начать(корень: String, карточка: String, запуск: UUID) throws {
        guard FileManager.default.fileExists(atPath: корень + "/.git") else { return }
        let каталоги = try области(карточка, корень)
        guard !каталоги.isEmpty else { return }
        let начало = Начало(области: каталоги, исключения: try изменения(каталоги, корень))
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        let oid = try Процедура.git(["hash-object","-w","--stdin"], корень: корень,
            ввод: encoder.encode(начало)).trimmingCharacters(in: .newlines)
        try закрепить(oid, ссылка: "refs/fum/baselines/" + запуск.uuidString.lowercased(), корень: корень)
    }

    private static func автоматически(корень: String, карточка: String, ключ: String,
                                      ссылка: String, возврат: Bool) throws -> Возврат {
        let каталоги = try области(карточка, корень)
        guard !каталоги.isEmpty else { return Возврат() }
        let база = "refs/fum/baselines/" + ключ
        let прежний = try Процедура.git(["rev-parse","--verify",база], корень: корень).trimmingCharacters(in: .newlines)
        let начало = try JSONDecoder().decode(Начало.self, from: Процедура.байтыGit(
            ["cat-file","blob",прежний], корень: корень))
        guard начало.области == каталоги else { throw Отказ.конфликтСнимка }
        let исключения = Set(начало.исключения)
        let пути: [String]
        if возврат {
            пути = try JSONDecoder().decode(Описание.self, from: Процедура.байтыGit(
                ["cat-file","blob",ссылка + ":manifest.json"], корень: корень)).пути
            guard пути.allSatisfy({ путь in
                !исключения.contains(путь) && каталоги.contains { путь.hasPrefix($0 + "/") }
            }) else { throw Отказ.конфликтСнимка }
        } else {
            пути = try изменения(каталоги, корень).filter { !исключения.contains($0) }.sorted()
        }
        var результат = try сохранить(пути, корень: корень, ссылка: ссылка, возврат: возврат)
        if возврат {
            let сторонние = Set(try изменения(каталоги, корень)).subtracting(пути)
            let новые = исключения.union(сторонние)
            if новые != исключения {
                let обновление = Начало(области: каталоги, исключения: новые.sorted())
                результат.обновитьИсключения = {
                    let данные = try JSONEncoder().encode(обновление)
                    guard данные.count <= 1024 * 1024 else { throw Отказ.превышенПредел }
                    let oid = try Процедура.git(["hash-object","-w","--stdin"], корень: корень,
                        ввод: данные).trimmingCharacters(in: .newlines)
                    _ = try Процедура.git(["-c","core.hooksPath=/dev/null","update-ref","--no-deref",
                        база, oid, прежний], корень: корень)
                }
            }
        }
        return результат
    }
}
#endif
