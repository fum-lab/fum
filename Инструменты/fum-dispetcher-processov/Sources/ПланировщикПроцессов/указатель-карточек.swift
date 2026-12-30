import Foundation
import FUMStructuringOperatorMemory

package struct СтрокаУказателя {
    package let номер: String
    package let имя: String
    package let путь: String

    package static func разобрать(_ текст: String) throws -> [Self] {
        let границы = текст.components(separatedBy: "<!-- карточки -->")
        guard границы.count == 3 else { throw Отказ.некорректныйСнимок }
        let строки = границы[1].split(separator: "\n")
        guard строки.first == "| Номер процесса | Русское название | Имя карточки |",
              строки.dropFirst().first == "| --- | --- | --- |" else { throw Отказ.некорректныйСнимок }
        let ключ = #/[a-z0-9]+(?:-[a-z0-9]+)*/#
        return try строки.dropFirst(2).map { строка in
            let поля = строка.split(separator: "|", omittingEmptySubsequences: false)
            guard поля.count == 5, поля[0].isEmpty, поля[4].isEmpty,
                  !поля[2].trimmingCharacters(in: .whitespaces).isEmpty else { throw Отказ.некорректныйСнимок }
            let номер = поля[1].trimmingCharacters(in: .whitespaces)
            let имя = поля[3].trimmingCharacters(in: .whitespaces)
            guard номер.wholeMatch(of: ключ) != nil else { throw Отказ.некорректныйСнимок }
            if имя.wholeMatch(of: ключ) != nil { return Self(номер: номер, имя: имя, путь: "") }
            guard let ссылка = имя.wholeMatch(of: #/\[([^\]]+)\]\(([^()]+\.json)\)(?:[, ·]+\[[^\]]+\]\([^()]+\.md(?:#[^()]*)?\))?/#)
            else { throw Отказ.некорректныйСнимок }
            let адрес = ссылка.2
            let путь = адрес.hasPrefix("../../") ? String(адрес.dropFirst(6))
                : "корень/диспетчер/" + String(адрес.hasPrefix("./") ? адрес.dropFirst(2) : адрес)
            let части = путь.split(separator: "/", omittingEmptySubsequences: false)
            guard части.allSatisfy({ !$0.isEmpty && $0 != ".." && $0 != "." && !$0.utf8.contains(0) }),
                  let файл = части.last?.dropLast(5), файл.wholeMatch(of: ключ) != nil
            else { throw Отказ.некорректныйСнимок }
            let метка = ссылка.1.wholeMatch(of: ключ) == nil ? String(файл) : String(ссылка.1)
            guard файл == номер || файл == метка else { throw Отказ.некорректныйСнимок }
            return Self(номер: номер, имя: метка, путь: путь)
        }
    }
}

package enum УказательКарточек {
    private struct Карточка: Decodable { let блок: БлокУправленияПроцессом }
    private struct Итог: Encodable { let задач: Int; let поколение: UInt64 }

    private static func выполнить(_ имя: String, _ поля: [Any]) throws -> [Any] {
        func ресурс(_ название: String) throws -> Data {
            guard let url = Bundle.module.url(forResource: название, withExtension: "fuma")
            else { throw Отказ.недопустимыйФайл }
            return try Data(contentsOf: url)
        }
        let сборка = try ОпределениеОператора.разобрать(ресурс("развернуть-правило"))
        let граф = try ОпределениеОператора.разобрать(
            ОпределениеОператора.развернутьПравило(имя, ресурс(имя), сборка))
        let вход = try JSONSerialization.data(withJSONObject: поля)
        let ответ = try AutomationExecutor.выполнить(граф, вход: .текст(String(decoding: вход, as: UTF8.self)))
        guard case .текст(let json) = ответ.результат,
              let результат = try JSONSerialization.jsonObject(with: Data(json.utf8)) as? [Any],
              результат.first as? Bool == true else { throw Отказ.некорректныйСнимок }
        return результат
    }

    package static func сверить(_ данные: Data, корень: URL, запрос: String) throws -> any Encodable {
        let снимок = try JSONDecoder().decode(Планировщик.self, from: данные)
        let каталог = корень.resolvingSymlinksInPath()
        func файл(_ путь: String) throws -> Data {
            let url = каталог.appendingPathComponent(путь)
            guard url.resolvingSymlinksInPath().path == url.path,
                  try url.resourceValues(forKeys: [.isRegularFileKey]).isRegularFile == true
            else { throw Отказ.недопустимыйФайл }
            return try Data(contentsOf: url)
        }
        return try сверить(снимок, запрос: запрос, файл: файл)
    }

    package static func сверить(_ снимок: Планировщик, запрос: String,
                                файл: (String) throws -> Data) throws -> any Encodable {
        let задачи = снимок.процессы.filter { $0.блок.вид == .задача }
        let таблица = try файл("корень/диспетчер/карточки.md")
        guard let текст = String(data: таблица, encoding: .utf8) else { throw Отказ.некорректныйСнимок }
        let строки = try СтрокаУказателя.разобрать(текст)
        _ = try выполнить("сверка-состава", [задачи.map { $0.блок.номерПроцесса }, строки.map(\.номер)])
        let выбор = try выполнить("имя-карточки", [строки.map { [$0.номер, $0.имя] }, запрос])
        try сверитьФайлы(строки, файл: файл)
        if запрос.isEmpty { return Итог(задач: задачи.count, поколение: снимок.поколение) }
        guard let номер = выбор.last as? String,
              let задача = задачи.first(where: { $0.блок.номерПроцесса == номер })
        else { throw Отказ.нетПроцесса }
        return задача
    }

    package static func сверитьФайлы(_ строки: [СтрокаУказателя], файл: (String) throws -> Data) throws {
        for строка in строки where !строка.путь.isEmpty {
            let запись = try JSONDecoder().decode(Карточка.self, from: файл(строка.путь))
            guard запись.блок.номерПроцесса == строка.номер, запись.блок.вид == .задача
            else { throw Отказ.некорректныйСнимок }
        }
    }
}
