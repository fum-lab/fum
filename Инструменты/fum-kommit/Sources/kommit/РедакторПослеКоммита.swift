import AppKit
import Darwin
import Foundation

struct ОшибкаОбновленияРедактора: Error, CustomStringConvertible {
    let description: String
    init(_ текст: String) { description = текст }
}

struct РедакторПослеКоммита {
    private typealias Отказ = ОшибкаОбновленияРедактора

    private static let среда = ["PATH": "/usr/bin:/bin", "LC_ALL": "C"]
    private static let путьСборки = "Приложения/FUMA/macOS/script/собрать-приложение-редактора.sh"
    private static let приложение = "fum.app.text-editor"
    let репозиторий: Repozitorij

    private var каталог: URL {
        URL(fileURLWithPath: репозиторий.korenj).resolvingSymlinksInPath().appending(path: "Приложения/FUMA/macOS/.build", directoryHint: .isDirectory)
    }

    private var пакет: URL { каталог.appending(path: "FUMA.app", directoryHint: .isDirectory) }

    func запуститьВФоне() throws -> Bool {
        guard FileManager.default.fileExists(atPath: пакет.path) else { return false }
        let журнал = try открыть("обновление-редактора.log", флаги: O_WRONLY | O_APPEND)
        let процесс = Process()
        процесс.executableURL = Bundle.main.executableURL
        guard процесс.executableURL != nil else { throw Отказ("Не найден исполняемый файл fum-kommit.") }
        процесс.arguments = ["obnovitj-redaktor", репозиторий.korenj, "--дождаться"]
        var среда = Self.среда
        if let каталог = КаталогЗамеровКоммита(корень: репозиторий.korenj) {
            среда[КаталогЗамеровКоммита.переменная] = каталог.каталог.path
        }
        процесс.environment = среда
        процесс.standardInput = FileHandle.nullDevice
        процесс.standardOutput = журнал
        процесс.standardError = журнал
        try процесс.run()
        return true
    }

    @MainActor
    var установлен: Bool { FileManager.default.fileExists(atPath: пакет.path) }

    @MainActor
    func обновить(ревизияСборки: String? = nil, установить: Bool = true) throws {
        let файлы = FileManager.default
        if ревизияСборки == nil && !установлен { return }
        let родитель = каталог.deletingLastPathComponent()
        guard родитель.resolvingSymlinksInPath().path == родитель.path else { throw Отказ("Подмена пути редактора.") }
        if !файлы.fileExists(atPath: каталог.path) {
            try файлы.createDirectory(at: каталог, withIntermediateDirectories: false)
        }
        guard каталог.resolvingSymlinksInPath().path == каталог.path else { throw Отказ("Подмена каталога сборки.") }
        let блокировка = try открыть("обновление-редактора.lock", флаги: O_RDWR)
        guard flock(блокировка.fileDescriptor, LOCK_EX) == 0 else {
            throw Отказ("Не удалось получить блокировку обновления редактора.")
        }
        defer {
            _ = flock(блокировка.fileDescriptor, LOCK_UN)
            try? блокировка.close()
        }
        let установленныйПакет = установить ? Bundle(url: пакет) : nil
        if установить {
            guard пакет.resolvingSymlinksInPath().path == пакет.path,
                  установленныйПакет?.bundleIdentifier == Self.приложение else {
                throw Отказ("Не подтверждён установленный редактор FUMA.")
            }
        }
        let текущий = try ревизияСборки ?? вершина()
        let скрипт = URL(fileURLWithPath: репозиторий.korenj).appending(path: Self.путьСборки)
        guard try Data(contentsOf: скрипт) == репозиторий.git("show", "\(текущий):\(Self.путьСборки)") else {
            throw Отказ("Сценарий сборки в каталоге отличается от коммита.")
        }
        if ревизияСборки == nil {
            let установленный = try ревизия(пакет)
            let сравнение = try выполнить("/bin/bash", [скрипт.path, "--сравнить-входы", установленный, текущий])
            if сравнение == 0 {
                print("Редактор \(установленный): входы совпадают с \(текущий).")
                return
            }
            guard сравнение == 1 else { throw Отказ("Сверка входов редактора завершилась с кодом \(сравнение).") }
        }

        let имя = "FUMA-\(UUID().uuidString)"
        let кандидат = каталог.appending(path: имя + ".app", directoryHint: .isDirectory)
        let прежний = каталог.appending(path: имя + "-прежний", directoryHint: .isDirectory)
        let кэш = каталог.appending(path: "кэш-сборки-редактора", directoryHint: .isDirectory)
        try файлы.createDirectory(at: кэш, withIntermediateDirectories: true)
        guard кэш.resolvingSymlinksInPath().path == кэш.path else {
            throw Отказ("Путь кэша сборки редактора изменён символической ссылкой.")
        }
        var аргументыСборки = [скрипт.path, "--ревизия", текущий, "--каталог-сборки", кэш.path]
        if let установленныйПакет, установленныйПакет.object(forInfoDictionaryKey: "FUMADefaultEditorRuntime") as? String == "unix" {
            // Foundation передаёт текст аргументов в файловой нормализации macOS.
            аргументыСборки.append("--unix-default")
            if let codex = установленныйПакет.object(forInfoDictionaryKey: "FUMACodexExecutable") as? String {
                guard codex.hasPrefix("/"),
                      let профиль = установленныйПакет.url(forResource: "Профиль-Codex", withExtension: "json"),
                      try выполнить("/usr/bin/codesign", ["--verify", "--deep", "--strict", пакет.path]) == 0
                else { throw Отказ("Подписанный профиль Codex установленного редактора не подтверждён.") }
                аргументыСборки += ["--агент-codex", codex, профиль.path]
                if let дерево = установленныйПакет.object(forInfoDictionaryKey: "FUMAChangeWorktree") as? String {
                    аргументыСборки += ["--change-worktree", дерево]
                }
            }
        }
        let часы = ЧасыКоммита()
        let начало = часы.сейчас
        defer { if !установить { try? файлы.removeItem(at: кандидат) } }
        let итог = try выполнить("/bin/bash", аргументыСборки + [кандидат.path])
        let интервал = часы.интервал(с: начало)
        FileHandle.standardError.write(Data(("Сборка пакета \(текущий): \(интервал.длительностьНс.map(String.init) ?? "неизвестно") нс, код \(итог)." + "\n").utf8))
        if итог == 0, let собранный = try? ревизия(кандидат) {
            КаталогЗамеровКоммита(корень: репозиторий.korenj)?.сохранить(
                КвитанцияВремениКоммита.Сборка(коммит: собранный, интервал: интервал),
                имя: "сборка-\(собранный).json")
        }
        guard итог == 0, try ревизия(кандидат) == текущий, try выполнить("/usr/bin/codesign", ["--verify", "--deep", "--strict", кандидат.path]) == 0 else {
            throw Отказ("Пакет не установлен. Сборка не подтверждена, код \(итог).")
        }

        guard установить else { return }
        guard try вершина() == текущий else { throw Отказ("Вершина изменилась после сборки.") }
        let экземпляр = try запущенныйРедактор()
        if let экземпляр {
            let pid = экземпляр.processIdentifier
            guard экземпляр.terminate(),
                  Self.дождаться(.выход, { kill(pid, 0) != 0 && errno == ESRCH }) else {
                throw Отказ("Редактор не завершился штатно. Пакет остаётся на прежнем месте.")
            }
        }

        do {
            try файлы.moveItem(at: пакет, to: прежний)
            do {
                try файлы.moveItem(at: кандидат, to: пакет)
            } catch {
                try файлы.moveItem(at: прежний, to: пакет)
                throw error
            }
        } catch {
            if экземпляр != nil, файлы.fileExists(atPath: пакет.path) { _ = try? выполнить("/usr/bin/open", [пакет.path]) }
            throw error
        }

        if экземпляр != nil {
            guard try выполнить("/usr/bin/open", [пакет.path]) == 0,
                  Self.дождаться(.запуск, { (try? запущенныйРедактор()?.isFinishedLaunching) == true }) else {
                throw Отказ("Пакет установлен. Запуск редактора не подтверждён, прежний пакет сохранён.")
            }
        }
        try файлы.removeItem(at: прежний)
        FileHandle.standardError.write(Data(("Редактор установлен из \(текущий)." + "\n").utf8))
    }

    private func открыть(_ имя: String, флаги: Int32) throws -> FileHandle {
        let путь = каталог.appending(path: имя).path
        let дескриптор = Darwin.open(путь, флаги | O_CREAT | O_NOFOLLOW | O_CLOEXEC, 0o600)
        guard дескриптор >= 0 else { throw Отказ("Не удалось открыть служебный файл \(имя).") }
        return FileHandle(fileDescriptor: дескриптор, closeOnDealloc: true)
    }

    private func вершина() throws -> String {
        try репозиторий.stroka(репозиторий.git("rev-parse", "--verify", "HEAD"))
    }

    private func ревизия(_ приложение: URL) throws -> String {
        let адрес = приложение.appending(path: "Contents/Resources/Ревизия-Git.txt")
        let файл = try FileHandle(forReadingFrom: адрес)
        defer { try? файл.close() }
        guard let данные = try файл.read(upToCount: 42),
              данные.count == 41, let oid = String(data: данные.dropLast(), encoding: .utf8),
              данные.last == 10, oid.utf8.allSatisfy({ (48...57).contains($0) || (97...102).contains($0) }) else {
            throw Отказ("У пакета редактора нет точной ревизии Git.")
        }
        return oid
    }

    @MainActor
    private func запущенныйРедактор() throws -> NSRunningApplication? {
        let процессы = NSRunningApplication.runningApplications(withBundleIdentifier: Self.приложение)
            .filter { !$0.isTerminated }
        guard процессы.count <= 1, процессы.allSatisfy({ $0.bundleURL?.path == пакет.path }) else {
            throw Отказ("Редактор работает из другого каталога или в нескольких экземплярах.")
        }
        return процессы.first
    }

    private func выполнить(_ путь: String, _ аргументы: [String]) throws -> Int32 {
        let процесс = Process()
        процесс.executableURL = URL(fileURLWithPath: путь)
        процесс.arguments = аргументы
        процесс.environment = Self.среда
        процесс.standardInput = FileHandle.nullDevice
        процесс.standardOutput = FileHandle.standardError
        try процесс.run()
        процесс.waitUntilExit()
        guard процесс.terminationReason == .exit else { throw Отказ("Процесс обновления завершён сигналом.") }
        return процесс.terminationStatus
    }

    enum Этап { case выход, запуск }

    static func дождаться(_ этап: Этап, _ условие: () -> Bool,
                          сейчас: () -> ContinuousClock.Instant = { .now },
                          шаг: () -> Void = { RunLoop.current.run(until: Date().addingTimeInterval(0.05)) }) -> Bool {
        let предел = сейчас().advanced(by: .seconds(этап == .выход ? 5 : 60))
        while !условие() {
            if сейчас() >= предел { return false }
            шаг()
        }
        return true
    }
}
