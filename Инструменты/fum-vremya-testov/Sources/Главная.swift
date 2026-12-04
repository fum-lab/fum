import Foundation

@main enum Главная {
    private static let справка = "Из корня FUM: swift run fum-vremya-testov [--фильтр REGEX] [--порог-секунд N]"

    static func main() {
        let аргументы = Array(CommandLine.arguments.dropFirst())
        if аргументы == ["--help"] {
            print(справка)
            return
        }
        guard let план = разобрать(аргументы) else {
            сообщить(справка)
            exit(2)
        }

        let корень = URL(fileURLWithPath: FileManager.default.currentDirectoryPath, isDirectory: true)
            .resolvingSymlinksInPath()
        let пакет = корень.appendingPathComponent("Прототипы/память-структурирующих-операторов")
        guard FileManager.default.fileExists(atPath: пакет.appendingPathComponent("Package.swift").path) else {
            сообщить("Измеритель запускается из корня FUM.")
            exit(2)
        }
        exit(исполнить(план, пакет: пакет, корень: корень))
    }

    private static func разобрать(_ аргументы: [String]) -> ПланЗамера? {
        guard аргументы.count.isMultiple(of: 2) else { return nil }
        var фильтр: String?
        var порог: Int?
        for позиция in stride(from: 0, to: аргументы.count, by: 2) {
            let значение = аргументы[позиция + 1]
            switch аргументы[позиция] {
            case "--фильтр" where фильтр == nil && !значение.isEmpty:
                фильтр = значение
            case "--порог-секунд" where порог == nil:
                guard let число = Int(значение), (1...86_400).contains(число) else { return nil }
                порог = число
            default: return nil
            }
        }
        return ПланЗамера(фильтр: фильтр, порогСекунд: порог ?? 60)
    }

    private static func исполнить(_ план: ПланЗамера, пакет: URL, корень: URL) -> Int32 {
        let таймер = DispatchSource.makeTimerSource()
        таймер.schedule(deadline: .now() + .seconds(план.порогСекунд))
        таймер.setEventHandler {
            сообщить("Прогон достиг \(план.порогСекунд) с и ещё выполняется.")
        }
        таймер.resume()
        defer { таймер.cancel() }

        do {
            let отчёт = try измерить(план, часы: { DispatchTime.now().uptimeNanoseconds / 1_000_000 }) {
                try запуститьSwift($0, пакет: пакет, корень: корень)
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
        let процесс = Process()
        процесс.executableURL = URL(fileURLWithPath: "/usr/bin/xcrun")
        процесс.arguments = ["swift"] + аргументы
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
        процесс.standardInput = FileHandle.nullDevice
        процесс.standardOutput = FileHandle.standardError
        процесс.standardError = FileHandle.standardError
        try процесс.run()
        процесс.waitUntilExit()
        return процесс.terminationReason == .exit ? процесс.terminationStatus : 128 + процесс.terminationStatus
    }

    private static func сообщить(_ текст: String) {
        FileHandle.standardError.write(Data((текст + "\n").utf8))
    }
}
