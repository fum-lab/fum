import Foundation
import PackagePlugin

@main
struct Подключение: BuildToolPlugin {
    enum Отказ: Error { case профиль }

    func createBuildCommands(context: PluginContext, target: any Target) throws -> [Command] {
        let группа = target.name.hasPrefix("FUMSDK_")
        let границы = target.name.dropFirst("FUMSDK_".count).split(separator: "_").map(String.init)
        guard !группа || границы.count == 2 else { throw Отказ.профиль }
        func входит(_ модуль: String) -> Bool {
            !группа || (модуль >= границы[0] && (границы[1] == "z" || модуль < границы[1]))
        }
        let пакет = context.package.directoryURL
        let база = пакет.deletingLastPathComponent().appendingPathComponent("Привязки")
        let корень = база.appendingPathComponent("Библиотеки")
        let профиль = база.appendingPathComponent("штатные-модули-macOS.json")
        let список = корень.appendingPathComponent("цели/arm64-apple-macos27.3.txt")
        let прежние = пакет.appendingPathComponent("Sources/ИсполнениеОператора/ПривязкиAPI.swift")
        let части = try JSONDecoder().decode([String: Int].self, from: Data(contentsOf: профиль))
        let выход = context.pluginWorkDirectoryURL
        var входы = [профиль, прежние, список, корень.appendingPathComponent("SHA256SUMS"),
                      база.appendingPathComponent("доступность-Swift.json")]
        входы.append(прежние.deletingLastPathComponent().appendingPathComponent("ФайлыAPI.swift"))
        let дополнительные = ["ДанныеBase64.swift", "КодировкиСтрок.swift"].map {
            прежние.deletingLastPathComponent().appendingPathComponent($0)
        }
        входы.append(contentsOf: дополнительные)
        входы.append(база.appendingPathComponent("недоступные-символы-macOS.json"))
        var файлы = [выход.appendingPathComponent("ОбщиеМодули.swift")]
        for строка in try String(contentsOf: список, encoding: .utf8).split(separator: "\n").dropFirst(2) {
            let путь = String(строка)
            guard let основное = части[String(путь.prefix { $0 != "/" })] else { continue }
            let число = части[путь] ?? основное
            guard (1...64).contains(число),
                  путь.range(of: #"^[A-Za-z_][A-Za-z0-9_]*/б[0-9a-f]{24}\.swift$"#, options: .regularExpression) != nil
            else { throw Отказ.профиль }
            let файл = корень.appendingPathComponent(путь)
            входы.append(файл)
            guard входит(String(путь.prefix { $0 != "/" })) else { continue }
            let имя = файл.deletingPathExtension().lastPathComponent
            for i in 0..<число { файлы.append(выход.appendingPathComponent(имя + "_\(i).swift")) }
        }
        // Число частей уже записано в манифесте выпуска. Генератор проверит состав и хэши.
        let дополнения = база.appendingPathComponent("дополнения-sdk.json")
        входы.append(дополнения)
        let цели = try JSONDecoder().decode([String: [String]].self, from: Data(contentsOf: дополнения))
        let цель = "arm64-apple-macos27.3"
        guard let имена = цели[цель], !имена.isEmpty, Set(имена.map { $0.lowercased() }).count == имена.count
        else { throw Отказ.профиль }
        for модуль in имена.sorted() {
            guard модуль.range(of: #"\A[A-Za-z_][A-Za-z0-9_]*\z"#, options: .regularExpression) != nil
            else { throw Отказ.профиль }
            let каталог = база.appendingPathComponent(модуль).appendingPathComponent(цель)
            let суммы = каталог.appendingPathComponent("SHA256SUMS")
            входы += [суммы, каталог.appendingPathComponent("ПривязкиAPI.swift"), каталог.appendingPathComponent("охват.tsv")]
            let число = try String(contentsOf: суммы, encoding: .utf8).split(separator: "\n").count - 2
            guard число > 0 else { throw Отказ.профиль }
            for i in 0..<число {
                входы.append(каталог.appendingPathComponent("модуль-\(i).swift"))
                // Дополнения завершают общий список после всех основных групп.
                guard !группа || границы[1] == "z" else { continue }
                файлы.append(выход.appendingPathComponent("дополнение_\(модуль)_\(i).swift"))
            }
        }
        let выбор = файлы.dropFirst().map { $0.deletingPathExtension().lastPathComponent }.joined(separator: ",")
        return [.buildCommand(displayName: "Подключить библиотеки FUMA " + target.name,
                              executable: try context.tool(named: "FUMBindingGenerator").url,
                              arguments: [группа ? "--модуль-библиотек-sdk" : "--штатные-библиотеки-sdk",
                                          корень.path, профиль.path, прежние.path, выход.path]
                                  + дополнительные.map { $0.path } + (группа ? [выбор] : []),
                              inputFiles: входы, outputFiles: файлы)]
    }
}
