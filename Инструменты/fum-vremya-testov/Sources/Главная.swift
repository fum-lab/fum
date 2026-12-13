import Foundation

@main enum Главная {
    private static let справка = "Из корня FUM: swift run fum-vremya-testov [--пакет ПУТЬ] [--каталог-сборки ПУТЬ] [--режим готовая-сборка] [--фильтр REGEX] [--порог-секунд N]"

    static func main() {
        let аргументы = Array(CommandLine.arguments.dropFirst())
        if аргументы == ["--help"] {
            print(справка)
            return
        }
        guard let параметры = разобрать(аргументы) else {
            сообщить(справка)
            exit(2)
        }

        let корень = URL(fileURLWithPath: FileManager.default.currentDirectoryPath, isDirectory: true)
            .resolvingSymlinksInPath()
        let пакет = URL(filePath: параметры.пакет ?? "Прототипы/память-структурирующих-операторов",
            directoryHint: .isDirectory, relativeTo: корень).standardizedFileURL.resolvingSymlinksInPath()
        guard FileManager.default.fileExists(atPath: корень.appending(path: "Package.swift").path),
              FileManager.default.fileExists(atPath: пакет.appending(path: "Package.swift").path) else {
            сообщить("Из корня FUM укажите каталог пакета с Package.swift.")
            exit(2)
        }
        let каталогСборки = параметры.каталогСборки.map {
            URL(filePath: $0, directoryHint: .isDirectory, relativeTo: корень).standardizedFileURL.path
        }
        exit(исполнить(параметры.план, пакет: пакет, корень: корень, каталогСборки: каталогСборки))
    }

    private static func разобрать(_ аргументы: [String])
        -> (план: ПланЗамера, пакет: String?, каталогСборки: String?)? {
        guard аргументы.count.isMultiple(of: 2) else { return nil }
        var фильтр: String?
        var порог: Int?
        var пакет: String?
        var каталогСборки: String?
        var собирает = true
        for позиция in stride(from: 0, to: аргументы.count, by: 2) {
            let значение = аргументы[позиция + 1]
            switch аргументы[позиция] {
            case "--фильтр" where фильтр == nil && !значение.isEmpty:
                фильтр = значение
            case "--пакет" where пакет == nil && !значение.isEmpty:
                пакет = значение
            case "--каталог-сборки" where каталогСборки == nil && !значение.isEmpty:
                каталогСборки = значение
            case "--режим" where собирает && значение == "готовая-сборка":
                собирает = false
            case "--порог-секунд" where порог == nil:
                guard let число = Int(значение), (1...86_400).contains(число) else { return nil }
                порог = число
            default: return nil
            }
        }
        return (ПланЗамера(фильтр: фильтр, порогСекунд: порог ?? 60, собирает: собирает), пакет, каталогСборки)
    }

    private static func исполнить(_ план: ПланЗамера, пакет: URL, корень: URL, каталогСборки: String?) -> Int32 {
        let таймер = DispatchSource.makeTimerSource()
        таймер.schedule(deadline: .now() + .seconds(план.порогСекунд))
        таймер.setEventHandler {
            сообщить("Прогон достиг \(план.порогСекунд) с и ещё выполняется.")
        }
        таймер.resume()
        defer { таймер.cancel() }

        do {
            let параметрыСборки = каталогСборки.map { ["--scratch-path", $0] } ?? []
            let отчёт = try измерить(план, часы: { DispatchTime.now().uptimeNanoseconds / 1_000_000 }) {
                try запуститьSwift($0 + параметрыСборки, пакет: пакет, корень: корень)
            }
            let кодировщик = JSONEncoder()
            кодировщик.outputFormatting = [.prettyPrinted, .sortedKeys]
            print(String(decoding: try кодировщик.encode(отчёт), as: UTF8.self))
            return отчёт.код
        } catch {
            сообщить("Сбой измерителя: \(error)")
            return 2
        }
    }

    private static func запуститьSwift(_ аргументы: [String], пакет: URL, корень: URL) throws -> Int32 {
        let каталогОтчётов = аргументы.first == "test"
            ? FileManager.default.temporaryDirectory.appending(path: UUID().uuidString, directoryHint: .isDirectory)
            : nil
        if let каталогОтчётов {
            try FileManager.default.createDirectory(at: каталогОтчётов, withIntermediateDirectories: false,
                attributes: [.posixPermissions: 0o700])
        }
        defer {
            if let каталогОтчётов { try? FileManager.default.removeItem(at: каталогОтчётов) }
        }
        let параметрыОтчёта = каталогОтчётов.map { ["--xunit-output", $0.appending(path: "тесты.xml").path] } ?? []
        let процесс = Process()
        процесс.executableURL = URL(fileURLWithPath: "/usr/bin/xcrun")
        процесс.arguments = ["swift"] + аргументы + параметрыОтчёта
        процесс.currentDirectoryURL = пакет
        процесс.environment = [
            "PATH": "/opt/homebrew/bin:/usr/bin:/bin",
            "LC_ALL": "C",
            "GIT_OPTIONAL_LOCKS": "0",
            "GIT_NO_LAZY_FETCH": "1",
            "GIT_NO_REPLACE_OBJECTS": "1",
            "GIT_CONFIG_NOSYSTEM": "1",
            "GIT_CONFIG_GLOBAL": "/dev/null",
            "GIT_ATTR_NOSYSTEM": "1",
            "ФУМА_КОРЕНЬ_ФИКСТУР_ГРАФА": корень.path,
        ]
        let вывод = каталогОтчётов == nil ? nil : Pipe()
        процесс.standardInput = FileHandle.nullDevice
        let назначение = вывод?.fileHandleForWriting ?? FileHandle.standardError
        процесс.standardOutput = назначение
        процесс.standardError = назначение
        try процесс.run()
        try вывод?.fileHandleForWriting.close()
        let выполненXCTest = вывод.map(передатьВыводТестов) ?? false
        процесс.waitUntilExit()
        let код = процесс.terminationReason == .exit ? процесс.terminationStatus : 128 + процесс.terminationStatus
        guard код == 0, let каталогОтчётов, !выполненXCTest else { return код }
        for имя in ["тесты.xml", "тесты-swift-testing.xml"] {
            let путь = каталогОтчётов.appending(path: имя)
            guard FileManager.default.fileExists(atPath: путь.path) else { continue }
            let отчёт = try XMLDocument(contentsOf: путь, options: [.nodeLoadExternalEntitiesNever])
            if try !отчёт.nodes(forXPath: "//testcase[not(skipped)]").isEmpty { return 0 }
        }
        сообщить("Не выполнено ни одного теста.")
        return 2
    }

    private static func передатьВыводТестов(_ канал: Pipe) -> Bool {
        let конец = канал.fileHandleForReading
        var остаток = Data()
        var выполненXCTest = false
        while true {
            let часть = конец.availableData
            if часть.isEmpty { return выполненXCTest }
            FileHandle.standardError.write(часть)
            if выполненXCTest { continue }
            остаток.append(часть)
            while let граница = остаток.firstIndex(of: 10) {
                let строка = String(decoding: остаток[..<граница], as: UTF8.self)
                остаток.removeSubrange(...граница)
                // На macOS XCTest не пишет xUnit через SwiftPM.
                if строка.hasPrefix("Test Case '-[") && строка.contains("]' passed (") {
                    выполненXCTest = true
                    остаток.removeAll()
                    break
                }
            }
        }
    }

    private static func сообщить(_ текст: String) {
        FileHandle.standardError.write(Data((текст + "\n").utf8))
    }
}
