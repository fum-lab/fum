import Foundation

enum ПроверкаХранилищ {
    static func поток(_ часть: String, _ строки: [String],
                      типы: [String] = ["Double", "Float", "Float16", "Int", "Int8", "Int16", "Int32", "Int64",
                                        "UInt", "UInt8", "UInt16", "UInt32", "UInt64"],
                      размеры: [Int] = [2, 4, 8, 16, 32, 64]) throws -> Data {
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
            for размер in размеры {
                let имя = "\(тип).SIMD\(размер)Storage"
                func взять(_ вызов: String, _ результат: String) throws -> String {
                    let ключ = "Swift.\(имя).\(вызов)"
                    guard каталог.removeValue(forKey: ключ) == результат else {
                        throw Отказ("Нет ожидаемой сигнатуры \(ключ) → \(результат)")
                    }
                    return ключ
                }
                let ячейка = "s\(номер)"
                let ссылка = "@" + ячейка
                try добавить(взять("init()", имя), ["сохранить": ячейка], "\"" + ссылка + "\"")
                try добавить(взять("scalarCount(\(имя))", "Int"), ["1": ссылка], String(размер))
                let чтение = try взять("subscript(\(имя),Int)", тип)
                // Границы задаёт тип. Ответ scalarCount не управляет индексами.
                for индекс in 0..<размер {
                    try добавить(чтение, ["1": ссылка, "2": String(индекс)], "0")
                }
            }
        }
        guard каталог.isEmpty else { throw Отказ("Лишние операции хранилищ SIMD") }
        return данные
    }
}
