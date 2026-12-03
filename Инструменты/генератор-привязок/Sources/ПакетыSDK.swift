import Foundation
import CryptoKit

extension ПроверкаSDK.Библиотеки {
    typealias ЧастьПакета = (модуль: String, имя: String, код: String)
    private static let версияПакета = "// swift-tools-version: 6.0"

    struct ВыборПакетов {
        let все: Bool
        let запись: Bool
        let сравнение: Bool
        private var размеры = [String: Int]()
        var модули: Set<String> { Set(размеры.keys) }

        init(_ вход: [String], запись: Bool = false, сравнение: Bool = false) throws {
            self.запись = запись
            self.сравнение = сравнение
            все = вход.first == "--все"
            guard !вход.isEmpty else { throw Отказ("Пустой выбор SDK") }
            for поле in вход.dropFirst(все ? 1 : 0) {
                let пара = поле.components(separatedBy: "=")
                guard (!все || пара.count == 2), пара.count <= 2, пара[0].wholeMatch(of: /[A-Za-z_][A-Za-z0-9_]*/) != nil,
                      let число = Int(пара.count == 2 ? пара[1] : "48"), (1...1024).contains(число),
                      размеры.updateValue(число, forKey: пара[0]) == nil
                else { throw Отказ("Ожидается --все или список разных модулей с необязательным размером группы от 1 до 1024") }
            }
        }

        func включает(_ имя: String) -> Bool { все || размеры[имя] != nil }
        func шаг(_ имя: String) -> Int { размеры[имя] ?? 48 }
    }

    // Обычный выпуск содержит только один пакет. Опыт добавляет манифесты к тем же исходникам.
    static func пакеты(_ части: [ЧастьПакета], сравнение: Bool = false) throws -> [String: String] {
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
        func манифест(_ имя: String, _ зависимости: [String], _ цели: [String], библиотека: String? = nil, общий: Bool = false) -> String {
            let продукты = общий ? ".library(name: \"FUMSDK\", targets: [\"СоставSDK\", \"БиблиотекаSDK\"])" : библиотека.map { ".library(name: \"\(имя)\", targets: [\"\($0)\"])" } ?? ""
            let пакеты = зависимости.map { ".package(path: \"../\($0)\")" }.joined(separator: ", ")
            return [версияПакета, меткаПривязок, "import PackageDescription", "",
                    "let package = Package(", "    name: \"\(имя)\", platforms: [.macOS(.v14)],",
                    "    products: [\(продукты)],", "    dependencies: [\(пакеты)],",
                    "    targets: [", "        " + цели.joined(separator: ",\n        "), "    ],", "    swiftLanguageModes: [.v6]", ")", ""]
                .joined(separator: "\n")
        }
        func продукт(_ имя: String) -> String { ".product(name: \"\(имя)\", package: \"\(имя)\")" }
        func запуск(_ зависимости: String, _ путь: String) -> String {
            ".executableTarget(name: \"Probe\", dependencies: [\(зависимости)], path: \"\(путь)\")"
        }
        let условие = "#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)"
        func программа(_ импорты: [String]) -> String {
            ([меткаПривязок, "import БиблиотекаSDK"] + импорты.map { "import " + $0 }
                + ["", условие, "if #available(macOS 27.3, *) {", "    var источник = ПоставщикSDK(приёмник: СверкаSDK())"]
                + модули.map { "    источник.подключить\($0)()" }
                + ["} else {", "    fatalError(\"Нужна macOS 27.3\")", "}", "#else", "#error(\"Нужны arm64 и SDK 27.3\")", "#endif", ""]).joined(separator: "\n")
        }
        файлы[база + "Bridge/Sources/Приёмник.swift"] = интерфейсРегистрации(дляСверки: true)
        let группы = Dictionary(grouping: части, by: \.модуль)
        for модуль in модули {
            let имя = "Bind" + модуль
            let каталог = база + имя + "/"
            let вызовы = группы[модуль, default: []].map { "        \($0.имя)()" }
            let вход = [меткаПривязок, "import БиблиотекаSDK", условие, "@available(macOS 27.3, *)", "extension ПоставщикSDK {",
                        "    public mutating func подключить\(модуль)() {"]
            файлы[каталог + "Sources/Вход\(модуль).swift"] = (вход + вызовы + ["    }", "}", "#endif", ""]).joined(separator: "\n")

        }
        файлы[база + "Probe/Sources/main.swift"] = программа(цели)
        func мост(_ путь: String) -> String {
            ".target(name: \"БиблиотекаSDK\", path: \"\(путь)Bridge/Sources\")"
        }
        let отдельные = цели.map {
            ".target(name: \"\($0)\", dependencies: [\"БиблиотекаSDK\"], path: \"Parts/\($0)/Sources\")"
        }
        let начало = [меткаПривязок, условие, "import БиблиотекаSDK"] + цели.map { "import " + $0 }
        let функция = ["", "@available(macOS 27.3, *)",
            "public func подключитьSDK<R: ПриёмникSDK>(_ приёмник: inout R, пропустить: Set<String> = []) {",
            "    var источник = ПоставщикSDK(приёмник: приёмник, пропустить: пропустить)"]
        let вызовы = модули.map { "    источник.подключить\($0)()" }
        файлы["Modules/Состав/Состав.swift"] = (начало + функция + вызовы
            + ["    приёмник = источник.приёмник", "}", "#endif", ""]).joined(separator: "\n")
        let зависимости = список(["БиблиотекаSDK"] + цели)
        файлы["Modules/Package.swift"] = манифест("Modules", [], [мост("Parts/")] + отдельные + [
            ".target(name: \"СоставSDK\", dependencies: [\(зависимости)], path: \"Состав\")",
            запуск(зависимости, "Parts/Probe/Sources")
        ], общий: true)
        guard сравнение else { return файлы }

        файлы[база + "Bridge/Package.swift"] = манифест("Bridge", [], [
            ".target(name: \"БиблиотекаSDK\", path: \"Sources\")"
        ], библиотека: "БиблиотекаSDK")
        for имя in цели {
            let каталог = база + имя + "/"
            файлы[каталог + "Package.swift"] = манифест(имя, ["Bridge"], [
                ".target(name: \"\(имя)\", dependencies: [\(продукт("Bridge"))], path: \"Sources\")"
            ], библиотека: имя)
        }
        let внешние = ["Bridge"] + цели
        файлы[база + "Probe/Package.swift"] = манифест("Probe", внешние, [
            запуск(внешние.map(продукт).joined(separator: ", "), "Sources")
        ])
        файлы["Probe/main.swift"] = программа(["Combined"])
        let входы = список(цели.map { база + $0 + "/Sources" })
        let исключения = список(["Modules/Package.swift", "Modules/Состав", база + "Bridge", база + "Probe", "Probe"]
            + цели.map { база + $0 + "/Package.swift" })
        файлы["Package.swift"] = манифест("Combined", [], [мост(база),
            ".target(name: \"Combined\", dependencies: [\"БиблиотекаSDK\"], path: \".\", exclude: [\(исключения)], sources: [\(входы)])",
            запуск(список(["БиблиотекаSDK", "Combined"]), "Probe")
        ])
        return файлы
    }

    static func проверитьМестоСравнения(_ выход: URL) throws {
        var каталог = выход.standardizedFileURL.resolvingSymlinksInPath()
        while каталог.path != "/" {
            if FileManager.default.fileExists(atPath: каталог.appendingPathComponent(".git").path) {
                throw Отказ("Для сравнения укажите каталог вне рабочего дерева Git")
            }
            каталог.deleteLastPathComponent()
        }
    }

    // Путь UTF-8 в NFC, нулевой байт и 32 байта SHA-256 содержимого.
    // Корневой каталог, порядок обхода и время записи в отпечаток не входят.
    static func отпечатокПакетов(_ файлы: [String: String]) -> String {
        var хеш = SHA256()
        for путь in файлы.keys.sorted(by: {
            $0.precomposedStringWithCanonicalMapping.utf8.lexicographicallyPrecedes($1.precomposedStringWithCanonicalMapping.utf8)
        }) {
            хеш.update(data: Data(путь.precomposedStringWithCanonicalMapping.utf8))
            хеш.update(data: Data([0]))
            хеш.update(data: Data(SHA256.hash(data: Data(файлы[путь]!.utf8))))
        }
        return хеш.finalize().map { String(format: "%02x", $0) }.joined()
    }

    // Выход целиком принадлежит генератору. Не удаляем посторонние и устаревшие файлы.
    static func записатьПакеты(_ файлы: [String: String], в корень: URL, запись: Bool) throws {
        let фм = FileManager.default
        print("SHA-256 плана", отпечатокПакетов(файлы))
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
                if запись { try данные.write(to: адрес, options: .atomic) }
            } else if запись {
                try фм.createDirectory(at: адрес.deletingLastPathComponent(), withIntermediateDirectories: true)
                try данные.write(to: адрес, options: .withoutOverwriting)
            }
            число += 1
            print(путь)
        }
        print("Файлов", файлы.count, запись ? "изменено" : "к изменению без записи", число)
    }
}
