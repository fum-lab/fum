import Foundation

@main
struct ПроверитьПримерЖурнала {
    static func main() throws {
        let каталог = URL(fileURLWithPath: CommandLine.arguments[1])
        let эталон = try СравнениеЖурнала.прочитать(URL(fileURLWithPath: CommandLine.arguments[2]))
        let пример = try ПримерЖурнала.выполнить(каталог)
        precondition(пример.текст == эталон.текст)
        var принято = Data()
        _ = try ПримерЖурнала.выполнить(каталог, принять: { принято = $0 })
        let продолжение = try ПримерЖурнала.продолжить(принято, ["0", "4294967297", "true", "false"])
        precondition(продолжение == "4294967297")
        let каталогСтенда = URL(fileURLWithPath: CommandLine.arguments[2]).deletingLastPathComponent()
        let итог = try Data(contentsOf: каталогСтенда.appendingPathComponent("итог.json"))
        let изСтенда = try ПримерЖурнала.продолжить(итог, ["0", "4294967297", "true", "false"])
        precondition(изСтенда == продолжение)
        for подмена in [итог.dropLast(), итог + Data([32])] {
            do {
                _ = try ПримерЖурнала.продолжить(подмена, ["0", "19", "true", "false"])
                preconditionFailure("Принята подмена консольной программы")
            } catch ПримерЖурнала.Отказ.версия {}
        }
        let повтор = try ПримерЖурнала.продолжить(принято, ["-17", "41", "false", "false"])
        precondition(повтор == "-2")
        for ошибка in [Data(), принято.dropLast().prefix(12), принято + Data([32])] {
            precondition((try? ПримерЖурнала.продолжить(ошибка, ["0", "19", "true", "false"])) == nil)
        }
        for (этап, номер) in [(false, 1), (true, 1), (false, 23), (true, 23)] {
            var вызовы = [false: 0, true: 0]
            do {
                _ = try ПримерЖурнала.выполнить(каталог, ["-17", "41"], перевод: { после, вход in
                    вызовы[после, default: 0] += 1
                    if этап == после && вызовы[после] == номер { return "999" }
                    return try ПримерЖурнала.swift(после, вход)
                })
                preconditionFailure("Принято расхождение исполнителей")
            } catch ПримерЖурнала.Отказ.расхождение {}
            precondition(вызовы[этап] == номер)
        }
        let нулевой = try ПримерЖурнала.выполнить(каталог, ["-17", "0"])
        precondition(нулевой.вход.адрес == 0 && нулевой.до == -17 && нулевой.после == -2)
        let другой = try ПримерЖурнала.выполнить(каталог, ["-17", "41"])
        let копия = URL(fileURLWithPath: CommandLine.arguments[0]).deletingLastPathComponent()
            .appendingPathComponent(UUID().uuidString)
        let менеджер = FileManager.default
        try менеджер.createDirectory(at: копия, withIntermediateDirectories: false)
        defer { try? менеджер.removeItem(at: копия) }
        let программа = "продолжить-журнал.json"
        let план = "предложить-исправления-журнала.fuma"
        let исходник = try String(contentsOf: каталог.appendingPathComponent(программа), encoding: .utf8)
        for имя in [план, "развить-журнал.json", "испытать-пример-журнала.fuma", "проверить-улучшение-журнала.fuma"] {
            let путь = каталог.appendingPathComponent(имя)
            try менеджер.copyItem(at: путь, to: копия.appendingPathComponent(имя))
        }
        let проверка = копия.appendingPathComponent(программа)
        try исходник.write(to: проверка, atomically: true, encoding: .utf8)
        let объект = try JSONSerialization.jsonObject(with: Data(исходник.utf8))
        try JSONSerialization.data(withJSONObject: объект, options: .sortedKeys).write(to: проверка)
        let компактный = try ПримерЖурнала.выполнить(копия)
        precondition(компактный.текст == пример.текст)
        try исходник.write(to: проверка, atomically: true, encoding: .utf8)
        let исходный = try ПримерЖурнала.выполнить(копия)
        precondition(исходный.до == -3)
        func подмена(_ файл: URL, _ выражение: String) throws {
            let текст = try String(contentsOf: файл, encoding: .utf8)
            let значение = файл == проверка ? #""идентификатор": "иной-шаг""# :
                #""идентификатор": ["если", ["равно", ["переменная", "выражение"], ["путь", ["переменная", "граф"], "результат"]], ["путь", ["переменная", "шаг"], "идентификатор"], "иной-шаг"]"#
            let другой = текст.replacingOccurrences(of: выражение, with: значение)
            precondition(другой != текст)
            try другой.write(to: файл, atomically: true, encoding: .utf8)
            do {
                _ = try ПримерЖурнала.выполнить(копия)
                preconditionFailure("Принята версия без соответствующего перевода Swift")
            } catch ПримерЖурнала.Отказ.версия {}
            try текст.write(to: файл, atomically: true, encoding: .utf8)
        }
        try подмена(копия.appendingPathComponent("развить-журнал.json"),
                    #""идентификатор": ["путь", ["переменная", "шаг"], "идентификатор"]"#)
        try подмена(проверка, #""идентификатор": "выбрать-адрес-публикации""#)
        // Исходная версия уже проходит все 22 пробы, но ошибается при адресе 41.
        let состояние = #"["переменная", "состояние"]"#
        let частично = #"["если", ["равно", ["переменная", "адрес"], 19], ["если", ["меньше", \#(состояние), -2], -2, \#(состояние)], \#(состояние)]"#
        let безПрироста = исходник.replacingOccurrences(of: состояние, with: частично)
        precondition(безПрироста != исходник)
        try безПрироста.write(to: проверка, atomically: true, encoding: .utf8)
        do {
            _ = try ПримерЖурнала.выполнить(копия, ["-17", "41"])
            preconditionFailure("Принята версия без улучшения на контрольных входах")
        } catch ПримерЖурнала.Отказ.проверка {}
        let адрес = #"["переменная", "адрес"]"#
        let ограничение = #"["если", ["меньше", 4294967296, \#(адрес)], -2, \#(адрес)]"#
        let регрессия = исходник.replacingOccurrences(of: адрес, with: ограничение)
        precondition(регрессия != исходник)
        try регрессия.write(to: проверка, atomically: true, encoding: .utf8)
        do {
            _ = try ПримерЖурнала.выполнить(копия)
            preconditionFailure("Принята потеря большого адреса")
        } catch ПримерЖурнала.Отказ.проверка {}
        try исходник.write(to: проверка, atomically: true, encoding: .utf8)
        let путь = копия.appendingPathComponent(план)
        let рецепты = try String(contentsOf: путь, encoding: .utf8)
        let подмена = рецепты.replacingOccurrences(of: #"0, ["переменная", "цель"],"#, with: "0, -1,")
        precondition(подмена != рецепты)
        try подмена.write(to: путь, atomically: true, encoding: .utf8)
        do {
            _ = try ПримерЖурнала.выполнить(копия)
            preconditionFailure("Принят порог −1")
        } catch ПримерЖурнала.Отказ.проверка {}
        precondition(другой.вход.адрес == 41 && другой.до == -17 && другой.после == -2)
        precondition((try? ПримерЖурнала.выполнить(каталог.appendingPathComponent("нет-ресурсов"))) == nil)
        print("FUMA: пример редактора совпал с консолью")
    }
}
