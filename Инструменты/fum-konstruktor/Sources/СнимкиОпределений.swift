import Foundation
import FUMStructuringOperatorMemory

// Ввод снимков из одного каталога. Сопоставление версий и тел выполняет FUMA.
extension Конструктор {
    static func записатьПакет(_ корень: URL, _ файлы: [(String, Data, Data)]) throws {
        var записано = 0
        do {
            for (имя, до, после) in файлы {
                try записать(корень, имя, до, после)
                записано += 1
            }
            for (имя, _, после) in файлы {
                guard try Data(contentsOf: цель(корень, имя)) == после else { throw Отказ("Изменён итог " + имя) }
            }
        } catch {
            var остаток: [String] = []
            for (имя, до, после) in файлы.prefix(записано).reversed() {
                do { try записать(корень, имя, после, до) }
                catch { остаток.append(имя) }
            }
            guard остаток.isEmpty else { throw Отказ("Нужна сверка после сбоя записи " + остаток.joined(separator: ", ")) }
            throw error
        }
    }

    // Для пакета все новые выпуски доступны до первого обращения к соседнему файлу.
    static func сверитьПакет(_ корень: URL, _ выпуски: [String: Data]) throws {
        var соседи = Set<String>()
        for (путь, выпуск) in выпуски {
            let строки = try сверитьСнимки(корень, путь, выпуск, кандидаты: выпуски)
            соседи.formUnion(try зависимости(корень, путь, строки))
        }
        let сборка = try ОпределениеОператора.разобрать(Data(contentsOf: цель(корень, "fuma/packages/типизация/развернуть-правило.fuma")))
        for путь in соседи.subtracting(выпуски.keys).sorted() {
            let файл = try цель(корень, путь)
            let план = try Data(contentsOf: файл)
            let имя = файл.deletingPathExtension().lastPathComponent.precomposedStringWithCanonicalMapping
            let выпуск = try ОпределениеОператора.развернутьПравило(имя, план, сборка)
            let строки = try сверитьСнимки(корень, путь, выпуск, кандидаты: выпуски)
            _ = try зависимости(корень, путь, строки)
        }
    }

    static func показатьСверку(_ корень: URL, _ путь: String, _ выпуск: Data) throws {
        var строки: [[String]] = []
        do {
            строки = try сверитьСнимки(корень, путь, выпуск)
            if !строки.isEmpty {
                let запись = try JSONEncoder().encode([[путь]] + строки)
                FileHandle.standardError.write(запись + Data([10]))
            }
        } catch {
            FileHandle.standardError.write(Data("Сверка вложенных определений недоступна — \(error)\n".utf8))
        }
        let потребители = try зависимости(корень, путь, строки)
        for адрес in потребители {
            do {
                let файл = try цель(корень, адрес)
                let план = try Data(contentsOf: файл)
                let имя = файл.deletingPathExtension().lastPathComponent.precomposedStringWithCanonicalMapping
                let сборка = try ОпределениеОператора.разобрать(Data(contentsOf: цель(корень, "fuma/packages/типизация/развернуть-правило.fuma")))
                let снимок = try ОпределениеОператора.развернутьПравило(имя, план, сборка)
                let записи = try сверитьСнимки(корень, адрес, снимок, кандидаты: [путь: выпуск])
                _ = try зависимости(корень, адрес, записи)
            } catch {
                FileHandle.standardError.write(Data("Нужна сверка потребителя \(адрес) — \(error)\n".utf8))
            }
        }
    }

    static func зависимости(_ корень: URL, _ путь: String, _ строки: [[String]]) throws -> [String] {
        let пакет = "fuma/packages/типизация/"
        let имя = "обязательные-источники-определений"
        let сборка = try ОпределениеОператора.разобрать(Data(contentsOf: цель(корень, пакет + "развернуть-правило.fuma")))
        let план = try Data(contentsOf: цель(корень, пакет + имя + ".fuma"))
        let правило = try ОпределениеОператора.разобрать(ОпределениеОператора.развернутьПравило(имя, план, сборка))
        let ввод = try JSONSerialization.data(withJSONObject: [путь.precomposedStringWithCanonicalMapping, строки] as [Any])
        let ответ = try AutomationExecutor.выполнить(правило, вход: .текст(String(decoding: ввод, as: UTF8.self)))
        guard case .текст(let текст) = ответ.результат else { throw Отказ("Нет решения по определениям") }
        let поля = try ОпределениеОператора.фрагментыJSON(текст.utf8)
        guard поля.count == 2, поля["0"] == "true", let список = поля["1"]
        else { throw Отказ("Не подтверждены обязательные определения " + путь) }
        return try JSONDecoder().decode([String].self, from: Data(список.utf8))
    }

    static func сверитьСнимки(_ корень: URL, _ путь: String, _ выпуск: Data,
                              кандидаты: [String: Data] = [:]) throws -> [[String]] {
        func поле(_ запись: String, _ ключ: String) throws -> String {
            guard let значение = try ОпределениеОператора.фрагментыJSON(запись.utf8)[ключ]
            else { throw Отказ("Нет поля " + ключ) }
            return значение
        }
        let список = try поле(String(decoding: выпуск, as: UTF8.self), "определения")
        let части = try ОпределениеОператора.фрагментыJSON(список.utf8)
        guard !части.isEmpty else { return [] }
        let каталог = (путь as NSString).deletingLastPathComponent
        let пакет = "fuma/packages/типизация/"
        let сборка = try ОпределениеОператора.разобрать(Data(contentsOf: цель(корень, пакет + "развернуть-правило.fuma")))
        func прочитать(_ адрес: String) throws -> Data {
            if let кандидат = кандидаты[адрес] { return кандидат }
            let файл = try цель(корень, адрес)
            let имя = файл.deletingPathExtension().lastPathComponent.precomposedStringWithCanonicalMapping
            let данные = try Data(contentsOf: файл)
            if (try? ОпределениеОператора.разобрать(данные)) != nil { return данные }
            return try ОпределениеОператора.развернутьПравило(имя, данные, сборка)
        }
        var имена: [String] = [], копии: [String] = [], источники: [String] = []
        for индекс in 0..<части.count {
            guard let запись = части[String(индекс)] else { throw Отказ("Нет определения") }
            let имя = try поле(запись, "идентификатор")
            имена.append(try JSONDecoder().decode(String.self, from: Data(имя.utf8)))
            копии.append(try "[\(имя),\(поле(запись, "версия")),\(поле(запись, "граф"))]")
        }
        let файлы = Set(имена.map { $0 + ".fuma" })
        for файл in try FileManager.default.contentsOfDirectory(atPath: корень.appendingPathComponent(каталог).path)
            where файлы.contains(файл) && файл != (путь as NSString).lastPathComponent {
            let текст = String(decoding: try прочитать(каталог + "/" + файл), as: UTF8.self)
            let шаги = try поле(текст, "шаги")
            let записи = try ОпределениеОператора.фрагментыJSON(шаги.utf8)
            guard записи.count == 1, let шаг = записи["0"] else { throw Отказ("Нужен одношаговый выпуск " + файл) }
            let граф = try поле(поле(шаг, "аргументы"), "граф")
            источники.append(try "[\(поле(текст, "идентификатор")),\(поле(текст, "версия")),\(граф)]")
        }
        let правило = try ОпределениеОператора.разобрать(прочитать(пакет + "сверка-вложенных-определений.fuma"))
        let ввод = "[[\(источники.joined(separator: ","))],[\(копии.joined(separator: ","))]]"
        let ответ = try AutomationExecutor.выполнить(правило, вход: .текст(ввод))
        guard case .текст(let текст) = ответ.результат else { throw Отказ("Нет ответа сверки") }
        let строки = try JSONDecoder().decode([String].self, from: Data(текст.utf8))
        guard строки.count == имена.count else { throw Отказ("Неверное число ответов сверки") }
        return zip(имена, строки).map { [$0, $1] }
    }
}
