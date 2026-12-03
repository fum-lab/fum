import Foundation

/// План полного выпуска использует те же точки входа, что и отдельные команды.
/// Внешние пути выводятся только в локальный план. Созданные данные сохраняются
/// и при отказе последующего шага.
enum ВыпускЦели {
    static func команды(_ вход: [String]) throws -> [[String]] {
        guard вход.count == 6, ["--все", "--без-cxx"].contains(вход[5]) else {
            throw Отказ("Укажите SDK, цель, новый каталог сборки, новый каталог выпуска, план специализаций и --все или --без-cxx")
        }
        _ = try ПлатформаApple(вход[1])
        let графы = вход[2] + "/графы"
        let основные = вход[2] + "/основные"
        let специальные = вход[2] + "/специализации"
        return [
            ["--модули-sdk", вход[0], вход[1], графы, вход[5]],
            ["--проверить-специализации", вход[0], графы, специальные, вход[4]],
            ["--проверить-sdk", вход[0], графы, основные],
            ["--выпустить-sdk", графы, основные, вход[3], специальные]
        ]
    }

    static func исполнить(_ шаги: [[String]], через вызов: ([String]) throws -> Void) rethrows {
        for шаг in шаги { try вызов(шаг) }
    }

    static func проверитьПлан(_ выбор: [String: [Специализация]]) throws {
        func заполнено(_ текст: String) -> Bool {
            !текст.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        }
        guard !выбор.isEmpty else { throw Отказ("Пустой план специализаций") }
        let суффикс = ".symbols.json"
        for имя in выбор.keys.sorted() {
            let части = имя.split(separator: "/", omittingEmptySubsequences: false)
            guard части.count == 2, заполнено(String(части[0])), части[0] != ".", части[0] != "..",
                  части[1].hasSuffix(суффикс), заполнено(String(части[1].dropLast(суффикс.count))),
                  let группа = выбор[имя], !группа.isEmpty, Set(группа).count == группа.count
            else { throw Отказ("Проверьте путь графа и список специализаций для " + имя) }
            for запрос in группа {
                let имена = [запрос.тип, запрос.функция].compactMap { $0 }
                guard имена.count == 1, заполнено(имена[0]),
                      !запрос.аргументы.isEmpty, запрос.аргументы.allSatisfy(заполнено)
                else { throw Отказ("Для " + имя + " задайте тип или функцию и непустые аргументы") }
            }
        }
    }

    static func план(_ аргументы: [String]) throws -> [[String]] {
        _ = try команды(аргументы)
        let фм = FileManager.default
        let корень = URL(fileURLWithPath: фм.currentDirectoryPath, isDirectory: true).resolvingSymlinksInPath()
        let sdk = URL(fileURLWithPath: аргументы[0]).resolvingSymlinksInPath()
        let цель = аргументы[1]
        let сборка = URL(fileURLWithPath: аргументы[2]).standardizedFileURL
        let выпуск = URL(fileURLWithPath: аргументы[3]).standardizedFileURL
        let план = URL(fileURLWithPath: аргументы[4]).resolvingSymlinksInPath()
        let библиотека = корень.appendingPathComponent("Приложения/FUMA/Привязки")
        guard фм.fileExists(atPath: корень.appendingPathComponent(".git").path),
              выпуск.deletingLastPathComponent().path == библиотека.path,
              выпуск.lastPathComponent == цель || выпуск.lastPathComponent.hasPrefix(цель + "-"),
              !сборка.pathComponents.starts(with: библиотека.pathComponents),
              !сборка.pathComponents.starts(with: sdk.pathComponents)
        else { throw Отказ("Запускайте из корня FUM. Для выпуска укажите имя цели внутри Приложения/FUMA/Привязки, для сборки отдельный путь") }
        for папка in [сборка, выпуск] {
            let родитель = папка.deletingLastPathComponent()
            guard родитель.path == родитель.resolvingSymlinksInPath().path,
                  try !фм.contentsOfDirectory(atPath: родитель.path).contains(папка.lastPathComponent),
                  !фм.fileExists(atPath: папка.path)
            else { throw Отказ("Нужен свободный путь " + папка.lastPathComponent) }
        }
        let система = try ПлатформаApple(цель)
        let настройки = try Data(contentsOf: sdk.appendingPathComponent("SDKSettings.json"))
        try система.проверитьSDK(настройки)
        try ПубличныеИмпортыSDK.сверить(sdk)
        let выбор = try JSONDecoder().decode([String: [Специализация]].self, from: Data(contentsOf: план))
        try проверитьПлан(выбор)
        return try команды([sdk.path, цель, сборка.path, выпуск.path, план.path, аргументы[5]])
    }

    static func выполнить(_ аргументы: [String], запись: Bool) throws {
        let шаги = try план(аргументы)
        if !запись {
            try FileHandle.standardOutput.write(contentsOf: документJSON(шаги))
            return
        }
        let сборка = URL(fileURLWithPath: шаги[0][3]).deletingLastPathComponent()
        try FileManager.default.createDirectory(at: сборка, withIntermediateDirectories: false)
        try исполнить(шаги) { шаг in
            switch шаг[0] {
            case "--модули-sdk": try РеестрSDK.выполнить(шаг)
            case "--проверить-sdk", "--проверить-специализации": try ПроверкаSDK.выполнить(шаг)
            case "--выпустить-sdk": try ПроверкаSDK.собратьКаталог(шаг)
            default: throw Отказ("Неизвестный этап выпуска")
            }
        }
    }
}
