import Foundation

enum ПроверкаХранилищ {
    static func поток(_ часть: String, _ строки: [String],
                      типы: [String] = ["Double", "Float", "Float16", "Int", "Int8", "Int16", "Int32", "Int64",
                                        "UInt", "UInt8", "UInt16", "UInt32", "UInt64"],
                      размеры: [Int]? = nil, векторы: Bool = false) throws -> Data {
        guard часть == "входы" || часть == "ожидания" else { throw Отказ("Нужны входы или ожидания") }
        var каталог = [String: String]()
        for строка in строки {
            let поля = строка.components(separatedBy: "\t")
            guard поля.count == 2, каталог.updateValue(поля[1], forKey: поля[0]) == nil else {
                throw Отказ("Повтор или неверная сигнатура: " + строка)
            }
        }
        let кодер = JSONEncoder()
        кодер.outputFormatting = [.sortedKeys, .withoutEscapingSlashes]
        var данные = Data()
        var номер = 0
        func добавить(_ ключ: String, _ аргументы: [String: String], _ результат: String) throws {
            let id = String(номер)
            if часть == "входы" {
                данные.append(try кодер.encode(ПроверкаЦелых.Запрос(id: id, операция: ключ, аргументы: аргументы)))
            } else {
                данные.append(try кодер.encode(["id": id, "результат": результат]))
            }
            данные.append(10)
            номер += 1
        }
        for тип in типы {
            for размер in размеры ?? (векторы ? [2, 3, 4, 8, 16, 32, 64] : [2, 4, 8, 16, 32, 64]) {
                let имя = векторы ? "SIMD\(размер)<\(тип)>" : "\(тип).SIMD\(размер)Storage"
                func взять(_ вызов: String, _ результат: String) throws -> String {
                    let ключ = "Swift.\(имя).\(вызов)"
                    guard каталог.removeValue(forKey: ключ) == результат else {
                        throw Отказ("Нет ожидаемой сигнатуры \(ключ) → \(результат)")
                    }
                    return ключ
                }
                let ячейка = "s\(номер)"
                let ссылка = "@" + ячейка
                var аргументы = ["сохранить": ячейка]
                if векторы {
                    for позиция in 1...размер { аргументы[String(позиция)] = String(позиция) }
                }
                let параметры = векторы ? Array(repeating: тип, count: размер).joined(separator: ",") : ""
                try добавить(взять("init(\(параметры))", имя), аргументы, "\"" + ссылка + "\"")
                if !векторы {
                    try добавить(взять("scalarCount(\(имя))", "Int"), ["1": ссылка], String(размер))
                }
                let чтение = try взять("subscript(\(имя),Int)", тип)
                // Границы задаёт тип. Ответ scalarCount не управляет индексами.
                for индекс in 0..<размер {
                    try добавить(чтение, ["1": ссылка, "2": String(индекс)], векторы ? String(индекс + 1) : "0")
                }
            }
        }
        guard каталог.isEmpty else { throw Отказ("Лишние операции хранилищ SIMD") }
        return данные
    }
}
