#if !FUM_TRANSFER
import Foundation
import Darwin

enum СнимокФайлов {
    static func передСменой(корень: String, запуск: UUID, поколение: UInt64, переход: String) throws {
        let ключ = запуск.uuidString.lowercased()
        let строка = try Процедура.git(["config", "--local", "--no-includes", "--default", "",
            "--get", "fumcheckpoint." + ключ + ".paths"], корень: корень)
        guard строка != "\n" else { return }
        let пути = try JSONDecoder().decode([String].self, from: Data(строка.utf8))
        try сохранить(пути, корень: корень, ссылка: "refs/fum/checkpoints/\(ключ)/\(поколение)-\(переход)")
    }

    struct Описание: Codable {
        let основа: String
        let пути: [String]
    }

    static func сохранить(_ пути: [String], корень: String, ссылка: String) throws {
        func git(_ args: [String], _ data: Data? = nil) throws -> String {
            try Процедура.git(["-c", "core.hooksPath=/dev/null"] + args, корень: корень, ввод: data)
                .trimmingCharacters(in: .newlines)
        }
        guard ссылка.hasPrefix("refs/fum/checkpoints/"), !пути.isEmpty, пути.count <= 64,
              Set(пути).count == пути.count, URL(fileURLWithPath: try git(["rev-parse","--show-toplevel"])).resolvingSymlinksInPath().path == URL(fileURLWithPath: корень).resolvingSymlinksInPath().path
        else { throw Отказ.недопустимыйФайл }
        let основа = try git(["rev-parse","--verify","HEAD"])
        var дерево = ""
        var остаток = 16 * 1024 * 1024
        func добавить(_ data: Data, _ режим: String, _ имя: String) throws {
            let oid = try git(["hash-object","-w","--stdin"], data)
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
            if fd < 0 && errno == ENOENT { continue }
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
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        try добавить(encoder.encode(Описание(основа: основа, пути: пути)), "100644", "manifest.json")
        let oid = try git(["mktree"], Data(дерево.utf8))
        _ = try git(["update-ref","--no-deref",ссылка,oid,""])
        guard try git(["rev-parse","--verify",ссылка]) == oid else { throw Отказ.некорректныйСнимок }
    }
}
#endif
