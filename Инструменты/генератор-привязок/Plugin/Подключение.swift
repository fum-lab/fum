import Foundation
import PackagePlugin

@main
struct Подключение: BuildToolPlugin {
    enum Отказ: Error { case профиль }

    func createBuildCommands(context: PluginContext, target: any Target) throws -> [Command] {
        let пакет = context.package.directoryURL
        let база = пакет.deletingLastPathComponent().appendingPathComponent("Привязки")
        let корень = база.appendingPathComponent("Библиотеки")
        let профиль = база.appendingPathComponent("штатные-модули-macOS.json")
        let список = корень.appendingPathComponent("цели/arm64-apple-macos27.3.txt")
        let прежние = пакет.appendingPathComponent("Sources/ИсполнениеОператора/ПривязкиAPI.swift")
        let части = try JSONDecoder().decode([String: Int].self, from: Data(contentsOf: профиль))
        let выход = context.pluginWorkDirectoryURL
        var входы = [профиль, прежние, список, корень.appendingPathComponent("SHA256SUMS")]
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
            let имя = файл.deletingPathExtension().lastPathComponent
            for i in 0..<число { файлы.append(выход.appendingPathComponent(имя + "_\(i).swift")) }
        }
        return [.buildCommand(displayName: "Подключить библиотеки FUMA",
                              executable: try context.tool(named: "ГенераторПривязок").url,
                              arguments: ["--штатные-библиотеки-sdk", корень.path, профиль.path, прежние.path, выход.path]
                                  + дополнительные.map { $0.path },
                              inputFiles: входы, outputFiles: файлы)]
    }
}
