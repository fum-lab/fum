import AppKit
import CryptoKit
import Foundation

@main enum Передача {
    struct Ошибка: Error, CustomStringConvertible {
        let description: String
        init(_ текст: String) { description = текст }
    }

    static func проверить(_ имена: [String]) throws {
        guard !имена.isEmpty, Set(имена).count == имена.count, имена.allSatisfy({
            !["", ".", "..", ".partial"].contains($0) && !$0.contains("/")
                && $0.rangeOfCharacter(from: .controlCharacters) == nil
        }) else { throw Ошибка("Недопустимые или повторяющиеся имена файлов.") }
    }

    static let каталог = #"umask 077; test ! -L From-Mac && test -O From-Mac && test "$(stat -c %a From-Mac)" = 700 && test ! -L From-Mac/.partial"#

    static func аргументы(_ пути: [String]) -> [String] {
        ["--partial-dir=.partial", "--ignore-existing", "--progress", "--stats",
         "-e", "/usr/bin/ssh -F config", "--rsync-path=" + каталог + " && flock -n From-Mac rsync",
         "--"] + пути + ["receiver:From-Mac/"]
    }

    static func сверка(_ имя: String) -> String {
        let код = Data(имя.utf8).base64EncodedString()
        return каталог + #" && f="From-Mac/$(printf '%s' '\#(код)' | base64 -d)" && test ! -L "$f" && test -f "$f" && sha256sum < "$f""#
    }

    static func хэш(_ файл: URL) throws -> String {
        let поток = try FileHandle(forReadingFrom: файл)
        defer { try? поток.close() }
        var сумма = SHA256()
        while let блок = try autoreleasepool(invoking: { try поток.read(upToCount: 4 << 20) }), !блок.isEmpty {
            сумма.update(data: блок)
        }
        return сумма.finalize().map { String(format: "%02x", $0) }.joined()
    }

    @discardableResult
    static func выполнить(_ программа: String, _ аргументы: [String], читать: Bool = false) throws -> String {
        let процесс = Process()
        процесс.executableURL = URL(fileURLWithPath: "/usr/bin/" + программа)
        процесс.arguments = аргументы
        процесс.currentDirectoryURL = FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent(".ssh/fum-transfer")
        процесс.environment = ["PATH": "/usr/bin:/bin", "LC_ALL": "C"]
        let выход = читать ? Pipe() : nil
        if let выход { процесс.standardOutput = выход }
        try процесс.run()
        let данные = try выход?.fileHandleForReading.readToEnd() ?? Data()
        процесс.waitUntilExit()
        guard процесс.terminationStatus == 0 else {
            throw Ошибка("\(программа) завершилась с кодом \(процесс.terminationStatus). Проверьте соединение и свободное место.")
        }
        return String(decoding: данные, as: UTF8.self)
    }

    @MainActor static func main() {
        var файлы = CommandLine.arguments.dropFirst().map { URL(fileURLWithPath: $0) }
        if файлы.isEmpty {
            NSApplication.shared.setActivationPolicy(.accessory)
            if #available(macOS 14, *) { NSApplication.shared.activate() }
            else { NSApplication.shared.activate(ignoringOtherApps: true) }
            let выбор = NSOpenPanel()
            выбор.title = "Отправить файлы на MacBook с Ubuntu"
            выбор.prompt = "Отправить"
            выбор.canChooseDirectories = false
            выбор.allowsMultipleSelection = true
            guard выбор.runModal() == .OK else { return }
            файлы = выбор.urls
        }
        do {
            try проверить(файлы.map(\.lastPathComponent))
            for файл in файлы {
                let тип = try файл.resourceValues(forKeys: [.isRegularFileKey, .isSymbolicLinkKey])
                guard тип.isRegularFile == true, тип.isSymbolicLink == false else {
                    throw Ошибка("Выберите обычный файл.")
                }
            }
            try выполнить("rsync", аргументы(файлы.map(\.path)))
            for файл in файлы {
                print("Проверяю SHA-256 — \(файл.lastPathComponent)")
                let получено = try выполнить("ssh", ["-F", "config", "receiver", сверка(файл.lastPathComponent)], читать: true)
                guard try получено == хэш(файл) + "  -\n" else {
                    throw Ошибка("Содержимое различается. Файл на Ubuntu сохранён. Выберите другое имя для новой версии.")
                }
            }
            print("Проверено файлов — \(файлы.count). Папка на Ubuntu — ~/From-Mac.")
        } catch {
            print(error)
            exit(1)
        }
    }
}
