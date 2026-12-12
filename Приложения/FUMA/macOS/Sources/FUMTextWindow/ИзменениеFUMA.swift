import Foundation
import FUMPureModelStep

struct ИзменениеFUMA {
    enum Отказ: Error {
        case дерево, занято, вершина, безИзменений, версияCodex
    }

    let codex: URL
    let дерево: URL
    let версия: CodexCLIContinuation.Version
    private let транспорт = FoundationModelOnlyProcessTransport()

    func выполнить(_ запрос: String) async throws -> String {
        let файлы = FileManager.default
        let корень = дерево.resolvingSymlinksInPath()
        guard дерево.path == корень.path,
              try дерево.appending(path: ".git").resourceValues(forKeys: [.isRegularFileKey]).isRegularFile == true,
              try await git(["rev-parse", "--show-toplevel"]).trimmingCharacters(in: .newlines) == корень.path
        else { throw Отказ.дерево }
        let ветка = try await git(["symbolic-ref", "HEAD"]).trimmingCharacters(in: .newlines)
        guard ветка.hasPrefix("refs/heads/codex/fuma-") || ветка.contains("/codex/fuma-")
        else { throw Отказ.дерево }

        let окружение = ProcessInfo.processInfo.environment.filter {
            ["HOME", "PATH", "TMPDIR", "CODEX_HOME"].contains($0.key)
        }
        do {
            try await версия.verify(executable: codex, environment: окружение, transport: транспорт,
                                    timeoutMilliseconds: 5_000)
        } catch { throw Отказ.версияCodex }

        let блокировка = дерево.appending(path: ".build/выполнение-изменения-fuma", directoryHint: .isDirectory)
        let относительныйПуть = ".build/выполнение-изменения-fuma"
        _ = try await git(["check-ignore", "--quiet", "--", относительныйПуть])
        try файлы.createDirectory(at: блокировка.deletingLastPathComponent(), withIntermediateDirectories: true)
        guard блокировка.deletingLastPathComponent().resolvingSymlinksInPath().path ==
                блокировка.deletingLastPathComponent().path else { throw Отказ.дерево }
        do { try файлы.createDirectory(at: блокировка, withIntermediateDirectories: false) }
        catch { throw Отказ.занято }
        defer {
            // Каталог принадлежит одному запуску и уже находится под блокировкой.
            try? файлы.removeItem(at: блокировка)
        }

        guard try await git(["status", "--porcelain=v1"]).isEmpty else { throw Отказ.занято }
        let основа = try await git(["rev-parse", "HEAD"])
        let ввод = блокировка.appending(path: "запрос.txt")
        let ответ = блокировка.appending(path: "ответ.txt")
        let инструкция = """
            Выполни задачу FUMA в предоставленном рабочем дереве как локальную правку.
            Сохрани изменения в рабочем дереве для проверки человеком. Не делай коммитов, push,
            переключений ветки, изменений Git-настроек или установки приложения.
            В конце кратко перечисли изменения и проверки.

            """
        try Data((инструкция + запрос).utf8).write(to: ввод, options: .withoutOverwriting)
        let результат = await транспорт.run(ModelOnlyProcessSpecification(
            executableURL: codex,
            arguments: ["-a", "never", "exec", "--sandbox", "workspace-write", "--ignore-user-config",
                        "--ignore-rules", "--ephemeral", "-C", дерево.path,
                        "-c", "web_search=\"disabled\"", "--disable", "apps", "--disable", "plugins",
                        "--output-last-message", ответ.path, "-"],
            environment: окружение,
            maxOutputBytes: 65_536, timeoutMilliseconds: 300_000, standardInputURL: ввод))
        guard try await git(["rev-parse", "HEAD"]) == основа,
              try await git(["symbolic-ref", "HEAD"]).trimmingCharacters(in: .newlines) == ветка
        else { throw Отказ.вершина }

        let файлыЗадачи = try await git(["status", "--porcelain=v1"])
        guard !файлыЗадачи.isEmpty else { throw Отказ.безИзменений }
        let описание: String
        if case .completed = результат,
           let файл = try? FileHandle(forReadingFrom: ответ) {
            defer { try? файл.close() }
            let данные = try файл.read(upToCount: 3072) ?? Data()
            описание = String(decoding: данные, as: UTF8.self)
        } else {
            описание = "Агент не подтвердил завершение. Проверьте оставленные правки."
        }
        let список = String(decoding: файлыЗадачи.utf8.prefix(2048), as: UTF8.self)
        return "Ветка \(ветка.dropFirst("refs/heads/".count))\n\n\(список)\n\(описание)"
    }

    private func git(_ аргументы: [String]) async throws -> String {
        let результат = await транспорт.run(ModelOnlyProcessSpecification(
            executableURL: URL(filePath: "/usr/bin/git"), arguments: ["-C", дерево.path, "-c", "core.quotePath=false"] + аргументы,
            environment: ["PATH": "/usr/bin:/bin", "LC_ALL": "C", "GIT_OPTIONAL_LOCKS": "0",
                          "GIT_NO_LAZY_FETCH": "1", "GIT_NO_REPLACE_OBJECTS": "1"],
            maxOutputBytes: 65_536, timeoutMilliseconds: 5_000))
        guard case .completed(let данные) = результат, let строка = String(data: данные, encoding: .utf8)
        else { throw Отказ.дерево }
        return строка
    }
}
