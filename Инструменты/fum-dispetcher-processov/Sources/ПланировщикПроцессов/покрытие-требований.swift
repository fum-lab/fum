import Foundation

package struct ПробелТребования: Error, CustomStringConvertible {
    package let description: String
    package init(_ причина: String) { description = "Покрытие требований — " + причина }
}

// Наименьшая неподвижная точка исключает циклы и цепочки с потерянной зависимостью.
func достижимыеЗадачи(_ процессы: [Процесс]) -> [Процесс] {
    var готовы = Set(процессы.filter { $0.состояние == .завершён }.map { $0.блок.номерПроцесса })
    let кандидаты = процессы.filter {
        $0.блок.вид == .задача && [.готов, .исполняется, .приостановлен, .ожидает].contains($0.состояние)
    }
    var размер: Int
    repeat {
        размер = готовы.count
        for задача in кандидаты where задача.зависимости.allSatisfy(готовы.contains) {
            готовы.insert(задача.блок.номерПроцесса)
        }
    } while готовы.count != размер
    return кандидаты.filter { готовы.contains($0.блок.номерПроцесса) }
}

package func покрытыеТребования(_ процессы: [Процесс]) -> Set<String> {
    Set(достижимыеЗадачи(процессы).flatMap { $0.блок.команды }.compactMap { команда in
        let слова = команда.инструкция.split(maxSplits: 3, whereSeparator: \.isWhitespace)
        guard слова.count == 4, слова[0] == "Покрытие", слова[2] == "—" else { return nil }
        return String(слова[1])
    })
}

package let путьРеестраТребований = "Планирование/реестр-требований-вариантов-и-кандидатов.json"

package func сверитьТребования(_ данные: Data, карточки: [String: String], покрытие: Set<String>) throws {
    struct Реестр: Decodable {
        struct Запись: Decodable {
            struct Статус: Decodable { let code, symbol: String }
            let id, file: String
            let status: Статус
        }
        let schema: String
        let requirements: [Запись]
    }
    let реестр = try JSONDecoder().decode(Реестр.self, from: данные)
    guard реестр.schema == "fum.planning.requirements-registry.v9", !реестр.requirements.isEmpty else {
        throw ПробелТребования("неизвестная схема или пустой реестр")
    }
    let статусы = ["🟡":"planned", "🚧":"in_progress", "✅":"verified", "🗑️":"withdrawn"]
    var номера = Set<String>(), имена = Set<String>(), остаток = Set<String>()
    for запись in реестр.requirements {
        let номер = запись.id, знак = запись.status.symbol
        let имя = String(запись.file.dropFirst("Требования/".count))
        guard номер.hasPrefix("FUM-REQ-"), номер.utf8.count == 12,
              номер.utf8.suffix(4).allSatisfy({ (48...57).contains($0) }),
              номера.insert(номер).inserted, имена.insert(имя).inserted,
              запись.file == "Требования/" + имя, имя.hasPrefix(знак + "-"),
              статусы[знак] == запись.status.code, let текст = карточки[имя],
              текст.split(whereSeparator: \.isNewline).filter({ $0.hasPrefix("<!-- FUM-REQUIREMENT-ID:") })
                == ["<!-- FUM-REQUIREMENT-ID: \(номер) -->"[...]] else {
            throw ПробелТребования("проверьте номер, файл и статус \(номер)")
        }
        if знак == "🟡" || знак == "🚧" { остаток.insert(номер) }
    }
    guard имена == Set(карточки.keys) else { throw ПробелТребования("состав каталога расходится с реестром") }
    let потеряны = остаток.subtracting(покрытие)
    if !потеряны.isEmpty { throw ПробелТребования("нет достижимой задачи для " + потеряны.sorted().joined(separator: ", ")) }
}
