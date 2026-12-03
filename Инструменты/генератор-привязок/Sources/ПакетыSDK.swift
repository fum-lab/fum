import Foundation

extension ПроверкаSDK.Библиотеки {
    typealias ЧастьПакета = (модуль: String, имя: String, код: String)
    private static let версияПакета = "// swift-tools-version: 6.0"

    // Три корня SwiftPM вложены друг в друга, чтобы все читали одни и те же части.
    static func пакеты(_ части: [ЧастьПакета]) throws -> [String: String] {
        var файлы = [String: String](), модули = [String](), имена = Set<String>()
        let база = "Modules/Parts/"
        for (модуль, имя, код) in части {
            guard модуль.wholeMatch(of: /[A-Za-z_][A-Za-z0-9_]*/) != nil,
                  имя.wholeMatch(of: /[а-яА-ЯёЁA-Za-z_][а-яА-ЯёЁA-Za-z_0-9]*/) != nil,
                  имена.insert(имя.lowercased()).inserted
            else { throw Отказ("Неверное имя или повтор части SDK") }
            if модули.last != модуль { модули.append(модуль) }
            файлы[база + "Bind\(модуль)/Sources/\(имя).swift"] = код
        }
        guard !модули.isEmpty, Set(модули.map { $0.lowercased() }).count == модули.count
        else { throw Отказ("Нужны непустые непрерывные группы с разными именами") }
        let цели = модули.map { "Bind" + $0 }
        func список(_ строки: [String]) -> String { строки.map { "\"\($0)\"" }.joined(separator: ", ") }
        func манифест(_ имя: String, _ зависимости: [String], _ цели: [String], библиотека: String? = nil) -> String {
            let продукты = библиотека.map { ".library(name: \"\(имя)\", targets: [\"\($0)\"])" } ?? ""
            let пакеты = зависимости.map { ".package(path: \"../\($0)\")" }.joined(separator: ", ")
            return [версияПакета, меткаПривязок, "import PackageDescription", "",
                    "let package = Package(", "    name: \"\(имя)\", platforms: [.macOS(\"27.3\")],",
                    "    products: [\(продукты)],", "    dependencies: [\(пакеты)],",
                    "    targets: [", "        " + цели.joined(separator: ",\n        "), "    ]", ")", ""]
                .joined(separator: "\n")
        }
        func продукт(_ имя: String) -> String { ".product(name: \"\(имя)\", package: \"\(имя)\")" }
        func запуск(_ зависимости: String, _ путь: String) -> String {
            ".executableTarget(name: \"Probe\", dependencies: [\(зависимости)], path: \"\(путь)\")"
        }
        func программа(_ импорты: [String]) -> String {
            ([меткаПривязок, "import БиблиотекаSDK"] + импорты.map { "import " + $0 }
                + ["", "var источник = ПоставщикSDK(приёмник: СверкаSDK())"]
                + модули.map { "источник.подключить\($0)()" } + [""]).joined(separator: "\n")
        }
        файлы[база + "Bridge/Sources/Приёмник.swift"] = интерфейсРегистрации(дляСверки: true)
        файлы[база + "Bridge/Package.swift"] = манифест("Bridge", [], [
            ".target(name: \"БиблиотекаSDK\", path: \"Sources\")"
        ], библиотека: "БиблиотекаSDK")
        let группы = Dictionary(grouping: части, by: \.модуль)
        for модуль in модули {
            let имя = "Bind" + модуль
            let каталог = база + имя + "/"
            let вызовы = группы[модуль, default: []].map { "        \($0.имя)()" }
            let вход = [меткаПривязок, "import БиблиотекаSDK", "", "extension ПоставщикSDK {",
                        "    public mutating func подключить\(модуль)() {"]
            файлы[каталог + "Sources/Вход\(модуль).swift"] = (вход + вызовы + ["    }", "}", ""]).joined(separator: "\n")
            файлы[каталог + "Package.swift"] = манифест(имя, ["Bridge"], [
                ".target(name: \"\(имя)\", dependencies: [\(продукт("Bridge"))], path: \"Sources\")"
            ], библиотека: имя)
        }
        let внешние = ["Bridge"] + цели
        файлы[база + "Probe/Sources/main.swift"] = программа(цели)
        файлы[база + "Probe/Package.swift"] = манифест("Probe", внешние, [
            запуск(внешние.map(продукт).joined(separator: ", "), "Sources")
        ])
        func мост(_ путь: String) -> String {
            ".target(name: \"БиблиотекаSDK\", path: \"\(путь)Bridge/Sources\")"
        }
        let отдельные = цели.map {
            ".target(name: \"\($0)\", dependencies: [\"БиблиотекаSDK\"], path: \"Parts/\($0)/Sources\")"
        }
        файлы["Modules/Package.swift"] = манифест("Modules", [], [мост("Parts/")] + отдельные + [
            запуск(список(["БиблиотекаSDK"] + цели), "Parts/Probe/Sources")
        ])
        файлы["Probe/main.swift"] = программа(["Combined"])
        let входы = список(цели.map { база + $0 + "/Sources" })
        let исключения = список(["Modules/Package.swift", база + "Bridge", база + "Probe", "Probe"]
            + цели.map { база + $0 + "/Package.swift" })
        файлы["Package.swift"] = манифест("Combined", [], [мост(база),
            ".target(name: \"Combined\", dependencies: [\"БиблиотекаSDK\"], path: \".\", exclude: [\(исключения)], sources: [\(входы)])",
            запуск(список(["БиблиотекаSDK", "Combined"]), "Probe")
        ])
        return файлы
    }

    // Выход целиком принадлежит опыту. При смене состава не удаляем прошлый выпуск.
    static func записатьПакеты(_ файлы: [String: String], в корень: URL) throws {
        let фм = FileManager.default
        var прежние = Set<String>()
        func сверить(_ папка: URL, _ префикс: String) throws {
            for адрес in try фм.contentsOfDirectory(at: папка, includingPropertiesForKeys: nil) {
                let путь = префикс + адрес.lastPathComponent
                let вид = try адрес.resourceValues(forKeys: [.isSymbolicLinkKey, .isDirectoryKey, .isRegularFileKey])
                guard вид.isSymbolicLink != true else { throw Отказ("Ссылка в выпуске " + путь) }
                if вид.isDirectory == true {
                    guard файлы.keys.contains(where: { $0.hasPrefix(путь + "/") }) else { throw Отказ("Лишний каталог " + путь) }
                    try сверить(адрес, путь + "/")
                } else {
                    let начало = (путь.hasSuffix("Package.swift") ? версияПакета + "\n" : "") + меткаПривязок + "\n"
                    guard вид.isRegularFile == true, файлы[путь] != nil,
                          try Data(contentsOf: адрес).starts(with: начало.utf8)
                    else { throw Отказ("Посторонний файл " + путь) }
                    прежние.insert(путь)
                }
            }
        }
        guard корень.standardizedFileURL.path == корень.resolvingSymlinksInPath().path else { throw Отказ("Подмена каталога") }
        if фм.fileExists(atPath: корень.path) { try сверить(корень, "") }
        var число = 0
        for путь in файлы.keys.sorted() {
            let адрес = корень.appendingPathComponent(путь)
            let данные = Data(файлы[путь]!.utf8)
            if прежние.contains(путь) {
                if try Data(contentsOf: адрес) == данные { continue }
                try данные.write(to: адрес, options: .atomic)
            } else {
                try фм.createDirectory(at: адрес.deletingLastPathComponent(), withIntermediateDirectories: true)
                try данные.write(to: адрес, options: .withoutOverwriting)
            }
            число += 1
            print(путь)
        }
        print("Файлов", файлы.count, "изменено", число)
    }
}
