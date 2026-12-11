import Foundation
import FUMStructuringOperatorMemory
import ИсторияВерсий

struct ЗапросСравненияБиблиотеки: Decodable {
    struct Проба: Decodable {
        let вход, ожидание: String
    }

    let план: Data
    let исходники: [Data]
    let пробы: [Проба]
    let архивПервым: Bool
    let разрешённоеИмя: String?

    struct Замер: Encodable {
        let способ: String
        let пополнениеСекунд, подборСекунд, первыйВызовСекунд: Double
        let байтовПослеПополнения, отвергнуто, сверено: Int
    }

    func выполнить(в каталог: URL) throws -> [Замер] {
        guard исходники.count == 2, пробы.count == 3 else { throw ОтказИстории.неверныйВход }
        if архивПервым {
            return [try архив(в: каталог), try файлы(в: каталог)]
        }
        return [try файлы(в: каталог), try архив(в: каталог)]
    }

    private var имя: String { разрешённоеИмя ?? "диапазоны-fumos" }
    private static let пределПакета = 262_144

    private func каталог(_ корень: URL, _ имя: String) throws -> URL {
        let путь = корень.appendingPathComponent(имя)
        try FileManager.default.createDirectory(at: путь, withIntermediateDirectories: false,
                                                attributes: [.posixPermissions: 0o700])
        return путь
    }

    private func упаковка(_ исходник: Data) throws -> Data {
        try каноническиеДанные(ПакетОператораFUMA(исходник: исходник))
    }

    private func размер(_ файл: URL) throws -> Int {
        guard let байтов = try файл.resourceValues(forKeys: [.fileSizeKey]).fileSize
        else { throw ОтказИстории.неверныйВход }
        return байтов
    }

    private func архив(в корень: URL) throws -> Замер {
        let путь = try каталог(корень, "архив")
        let начало = ProcessInfo.processInfo.systemUptime
        let история = try ИсторияВызововОператоровFUMA(каталог: путь, план: план)
        let ссылки = try исходники.map {
            try история.импортироватьПакет(упаковка($0), пределБайт: Self.пределПакета)
        }
        let послеПополнения = ProcessInfo.processInfo.systemUptime
        let байтов = try размер(путь.appendingPathComponent("сегмент.fumobs"))
        let началоПодбора = ProcessInfo.processInfo.systemUptime
        var отвергнуто = 0
        var принят: ИсторияВызововОператоровFUMA.ПроверенныйПакет?
        for ссылка in ссылки {
            do {
                for проба in пробы {
                    принят = try история.проверитьПакет(ссылка, разрешённоеИмя: имя,
                        проба: проба.вход, ожидание: проба.ожидание)
                }
                break
            } catch ИсторияВызововОператоровFUMA.ОтказПакета.расхождениеПробы {
                принят = nil
                отвергнуто += 1
            }
        }
        guard let принят, отвергнуто == 1 else { throw ОтказИстории.неверныйПлан }
        let послеПодбора = ProcessInfo.processInfo.systemUptime
        _ = try история.активироватьПакет(принят)
        let проба = пробы[0]
        let вызов = try история.вызвать(проба.вход)
        guard try история.повторить(вызов).результат == .текст(проба.ожидание)
        else { throw ОтказИстории.неверныйПлан }
        return Замер(способ: "архив", пополнениеСекунд: послеПополнения - начало,
            подборСекунд: послеПодбора - началоПодбора,
            первыйВызовСекунд: ProcessInfo.processInfo.systemUptime - послеПодбора,
            байтовПослеПополнения: байтов, отвергнуто: отвергнуто, сверено: пробы.count)
    }

    private func файлы(в корень: URL) throws -> Замер {
        let путь = try каталог(корень, "файлы")
        let начало = ProcessInfo.processInfo.systemUptime
        let пути = try исходники.enumerated().map { номер, исходник in
            let файл = путь.appendingPathComponent("пакет-\(номер).json")
            let байты = try упаковка(исходник)
            guard байты.count <= Self.пределПакета else { throw ОтказИстории.неверныйВход }
            try байты.write(to: файл, options: .atomic)
            return файл
        }
        let послеПополнения = ProcessInfo.processInfo.systemUptime
        let байтов = try пути.reduce(0) { try $0 + размер($1) }
        let началоПодбора = ProcessInfo.processInfo.systemUptime
        var отвергнуто = 0
        var принят: ОпределениеОператора?
        for файл in пути {
            let пакет = try JSONDecoder().decode(ПакетОператораFUMA.self, from: Data(contentsOf: файл))
            try пакет.проверитьЦелостность()
            guard пакет.идентификатор.utf8.elementsEqual(имя.utf8) else { throw ОтказИстории.неверныйВход }
            let кандидат = try ОпределениеОператора.разобрать(пакет.исходник)
            if try пробы.allSatisfy({ проба in
                try AutomationExecutor.выполнить(кандидат, вход: .текст(проба.вход)).результат == .текст(проба.ожидание)
            }) {
                принят = кандидат
                break
            }
            отвергнуто += 1
        }
        guard let принят, отвергнуто == 1 else { throw ОтказИстории.неверныйПлан }
        let послеПодбора = ProcessInfo.processInfo.systemUptime
        let выбранное = путь.appendingPathComponent("выбранное.json")
        try принят.данные().write(to: выбранное, options: .atomic)
        let проба = пробы[0]
        let загружено = try ОпределениеОператора.разобрать(Data(contentsOf: выбранное))
        guard try AutomationExecutor.выполнить(загружено, вход: .текст(проба.вход)).результат == .текст(проба.ожидание)
        else { throw ОтказИстории.неверныйПлан }
        return Замер(способ: "файлы", пополнениеСекунд: послеПополнения - начало,
            подборСекунд: послеПодбора - началоПодбора,
            первыйВызовСекунд: ProcessInfo.processInfo.systemUptime - послеПодбора,
            байтовПослеПополнения: байтов, отвергнуто: отвергнуто, сверено: пробы.count)
    }

}
