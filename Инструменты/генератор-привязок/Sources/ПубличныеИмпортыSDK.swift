import Foundation

/// Имена берём только из заголовков общедоступных интерфейсов выбранных SDK.
enum ПубличныеИмпортыSDK {
    private static func допустимо(_ имя: String) -> Bool {
        имя.wholeMatch(of: /[\p{L}_][\p{L}\p{M}\p{N}_]*/) != nil
    }

    static func имя(_ текст: String, для модуль: String) throws -> String {
        var флаги = [String: String]()
        var остаток = текст[...]
        while остаток.hasPrefix("//") {
            let строка = остаток.prefix { !$0.isNewline }
            остаток = остаток[строка.endIndex...].dropFirst()
            let слова = строка.split(whereSeparator: \.isWhitespace)
            guard слова.count >= 2, слова[0] == "//",
                  ["swift-module-flags:", "swift-module-flags-ignorable:"].contains(слова[1])
            else { continue }
            for i in слова.indices where слова[i] == "-module-name" || слова[i] == "-public-module-name" {
                guard i + 1 < слова.count, допустимо(String(слова[i + 1])),
                      флаги.updateValue(String(слова[i + 1]), forKey: String(слова[i])) == nil
                else { throw Отказ("Проверьте флаги модуля " + модуль) }
            }
        }
        guard флаги["-module-name"] == модуль else { throw Отказ("Не совпало имя модуля " + модуль) }
        return флаги["-public-module-name"] ?? модуль
    }

    static func исходник(_ пары: [(String, String)]) throws -> String {
        var имена = [String: String]()
        for (модуль, импорт) in пары {
            guard допустимо(модуль), допустимо(импорт),
                  имена[модуль] == nil || имена[модуль] == импорт
            else { throw Отказ("Несогласованный публичный импорт " + модуль) }
            имена[модуль] = импорт
        }
        let замены = имена.filter { $0.key != $0.value }
        guard !замены.isEmpty else { throw Отказ("Нет публичных замен подфреймворков") }
        var строки = [меткаПривязок, "// Получено командой --публичные-импорты-sdk.",
                      "let именаПодфреймворков: [String: String] = ["]
        for модуль in замены.keys.sorted() {
            let импорт = замены[модуль]!
            guard замены[импорт] == nil else { throw Отказ("Цепочка публичных импортов " + модуль) }
            строки.append("    \"\(модуль)\": \"\(импорт)\",")
        }
        return (строки + ["]", ""]).joined(separator: "\n")
    }

    static func сверить(_ пары: [(String, String)], с карта: [String: String]) throws {
        for (модуль, импорт) in пары where (карта[модуль] ?? модуль) != импорт {
            throw Отказ("Изменился публичный импорт " + модуль + ". Обновите --публичные-импорты-sdk и пересоберите генератор")
        }
    }

    static func сверить(_ sdk: URL) throws {
        try сверить(собрать([sdk.path]), с: именаПодфреймворков)
    }

    static func прочитать(_ пути: [String]) throws -> String {
        try исходник(собрать(пути))
    }

    private static func собрать(_ пути: [String]) throws -> [(String, String)] {
        let фм = FileManager.default
        var пары = [(String, String)]()
        for путь in пути {
            let sdk = URL(fileURLWithPath: путь).resolvingSymlinksInPath()
            let реестр = try РеестрSDK.найти(sdk)
            for модуль in реестр {
                for адрес in модуль.источники where адрес.hasPrefix("System/Library/SubFrameworks/")
                    && адрес.hasSuffix(".swiftmodule") {
                    let каталог = sdk.appendingPathComponent(адрес)
                    for файл in try фм.contentsOfDirectory(atPath: каталог.path).sorted()
                        where файл.hasSuffix(".swiftinterface") && !файл.hasSuffix(".private.swiftinterface")
                            && !файл.hasSuffix(".package.swiftinterface") {
                        let текст = try String(contentsOf: каталог.appendingPathComponent(файл), encoding: .utf8)
                        пары.append((модуль.имя, try имя(текст, для: модуль.имя)))
                    }
                }
            }
        }
        return пары
    }
}
