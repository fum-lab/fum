import CryptoKit
import Foundation
import FUMStructuringOperatorMemory

enum ПримерЖурнала {
    typealias Отказ = ОтказЖурнала
    private typealias Объект = [String: Any]
    static func экспорт(_ параметры: [String]) throws -> Data {
        guard let каталог = Bundle.main.resourceURL else { throw CocoaError(.fileNoSuchFile) }
        var данные = Data()
        _ = try выполнить(каталог.appendingPathComponent("fuma/packages/обратная-связь"), параметры,
                          принять: { данные = $0 })
        guard !данные.isEmpty else { throw Отказ.проверка }
        return данные
    }

    static func продолжить(_ данные: Data, _ параметры: [String]) throws -> String {
        guard параметры.count == 4, let состояние = Int64(параметры[0]), let адрес = Int64(параметры[1]),
              let ввод = Bool(параметры[2]), let результат = Bool(параметры[3]) else { throw ОшибкаВходаЖурнала() }
        // До разбора допускается только точная последовательность байтов принятого графа.
        let отпечаток = Data(SHA256.hash(data: данные)).base64EncodedString()
        guard отпечаток == исправленныйЖурналSHA256 || отпечаток == итогСтендаSHA256
        else { throw Отказ.версия }
        let граф = try ОпределениеОператора.разобрать(данные)
        let вход: Объект = ["состояние": состояние, "адрес": адрес, "ввод": ввод, "результат": результат]
        let текст = String(decoding: try JSONSerialization.data(withJSONObject: вход, options: .sortedKeys), as: UTF8.self)
        let итог = try AutomationExecutor.выполнить(граф, вход: .текст(текст))
        guard case .текст(let ответ) = итог.результат, try исправленныйЖурнал(текст) == ответ
        else { throw Отказ.расхождение }
        return ответ
    }


    static func встроенный(_ параметры: [String] = [], принять: (Data) -> Void = { _ in }) throws -> СравнениеЖурнала {
        guard let каталог = Bundle.main.resourceURL else { throw CocoaError(.fileNoSuchFile) }
        return try выполнить(каталог.appendingPathComponent("fuma/packages/обратная-связь"), параметры, принять: принять)
    }

    static func swift(_ после: Bool, _ вход: String) throws -> String {
        try после ? исправленныйЖурнал(вход) : исходныйЖурнал(вход)
    }

    static func выполнить(_ каталог: URL, _ параметры: [String] = [],
                          перевод: (Bool, String) throws -> String = swift,
                          принять: (Data) -> Void = { _ in }) throws -> СравнениеЖурнала {
        let состояние: Int, адрес: Int
        if параметры.isEmpty {
            (состояние, адрес) = (-3, 19)
        } else {
            guard параметры.count == 2, let значение = Int(параметры[0]), значение < -2,
                  let место = Int(параметры[1]), место >= 0 else { throw ОшибкаВходаЖурнала() }
            (состояние, адрес) = (значение, место)
        }
        func файл(_ имя: String) throws -> Data {
            try Data(contentsOf: каталог.appendingPathComponent(имя))
        }
        func шаг(_ граф: ОпределениеОператора, _ вход: Объект) throws -> Any {
            let данные = try JSONSerialization.data(withJSONObject: вход, options: .sortedKeys)
            let итог = try AutomationExecutor.выполнить(граф, вход: .текст(String(decoding: данные, as: UTF8.self)))
            guard case .текст(let ответ) = итог.результат else { throw Отказ.формат }
            return try JSONSerialization.jsonObject(with: Data(ответ.utf8), options: .fragmentsAllowed)
        }
        let данные = try файл("продолжить-журнал.json")
        let исходное = try ОпределениеОператора.разобрать(данные)
        let план = try ОпределениеОператора.разобрать(файл("предложить-исправления-журнала.fuma"))
        let ресурс = try файл("развить-журнал.json")
        let сборка = try ОпределениеОператора.разобрать(ресурс)
        guard let библиотека = try JSONSerialization.jsonObject(with: ресурс) as? Объект,
              let определения = библиотека["определения"] as? [Объект] else { throw Отказ.формат }
        func сОпределениями(_ имя: String) throws -> ОпределениеОператора {
            guard var тест = try JSONSerialization.jsonObject(with: файл(имя)) as? Объект else { throw Отказ.формат }
            тест["определения"] = определения
            return try ОпределениеОператора.разобрать(JSONSerialization.data(withJSONObject: тест))
        }
        let контроль = try сОпределениями("испытать-пример-журнала.fuma")
        let улучшение = try сОпределениями("проверить-улучшение-журнала.fuma")
        guard let пробы = try шаг(контроль, [:]) as? [Объект], пробы.count == 22 else { throw Отказ.формат }
        let прежние = try пробы.map { try шаг(исходное, $0) }
        let вход: Объект = ["состояние": состояние, "ввод": false, "результат": false, "адрес": адрес]
        guard let программа = try JSONSerialization.jsonObject(with: данные) as? Объект,
              let шаги = программа["шаги"] as? [Объект], let аргументы = шаги.first?["аргументы"] as? Объект,
              let граф = аргументы["граф"] as? Объект, let дерево = граф["результат"] as? [Any],
              let до = try шаг(исходное, вход) as? Int, до == состояние,
              let варианты = try шаг(план, ["вход": вход, "наблюдение": до, "ожидание": -2,
                                          "свободныйХвост": -1]) as? [Объект], варианты.count == 3
        else { throw Отказ.формат }

        // Порог должен устранить ошибку, сохранив свободный хвост и действующие адреса.
        for вариант in варианты {
            guard let порог = вариант["граница"] as? Int else { throw Отказ.формат }
            let замена = try шаг(сборка, ["программа": дерево, "отбор": false, "наблюдение": до,
                                         "факт": до, "ожидание": -2, "граница": порог])
            let версия = try шаг(сборка, ["собрать": true, "программа": программа, "замена": замена])
            let кандидат = try ОпределениеОператора.разобрать(JSONSerialization.data(withJSONObject: версия))
            guard let после = try шаг(кандидат, вход) as? Int, после == -2 else { continue }
            let ответы = try пробы.map { try шаг(кандидат, $0) }
            guard let собранная = версия as? Объект, let операции = собранная["шаги"] as? [Объект],
                  let параметры = операции.first?["аргументы"] as? Объект,
                  let результат = параметры["граф"] as? Объект, let выражение = результат["результат"]
            else { throw Отказ.формат }
            let решение = try шаг(контроль, ["исходное": дерево, "замена": выражение, "ответы": ответы])
            guard решение as? Bool == true else { continue }
            let сравнение: Объект = [
                "до": ["входы": пробы, "ответы": прежние],
                "после": ["входы": пробы, "ответы": ответы]
            ]
            if try шаг(улучшение, сравнение) as? [Int] == [1] {
                func отпечаток(_ объект: Any) throws -> String {
                    let байты = try JSONSerialization.data(withJSONObject: объект, options: .sortedKeys)
                    return Data(SHA256.hash(data: байты)).base64EncodedString()
                }
                guard try отпечаток(программа) == исходныйЖурналSHA256,
                      try отпечаток(версия) == исправленныйЖурналSHA256 else { throw Отказ.версия }
                guard let было = прежние as? [Int], let стало = ответы as? [Int] else { throw Отказ.формат }
                for (номер, проба) in (пробы + [вход]).enumerated() {
                    let байты = try JSONSerialization.data(withJSONObject: проба, options: .sortedKeys)
                    let строка = String(decoding: байты, as: UTF8.self)
                    let исходныйОтвет = номер == пробы.count ? до : было[номер]
                    let новыйОтвет = номер == пробы.count ? после : стало[номер]
                    guard try перевод(false, строка) == String(исходныйОтвет),
                          try перевод(true, строка) == String(новыйОтвет) else { throw Отказ.расхождение }
                }
                let отчёт: Объект = ["вход": вход, "до": до, "после": после, "ожидание": -2]
                let итог = try СравнениеЖурнала.разобрать(JSONSerialization.data(withJSONObject: отчёт))
                принять(try JSONSerialization.data(withJSONObject: версия, options: .sortedKeys))
                return итог
            }
        }
        throw Отказ.проверка
    }
}
