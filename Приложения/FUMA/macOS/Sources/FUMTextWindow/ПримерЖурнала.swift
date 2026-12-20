import Foundation
import FUMStructuringOperatorMemory

enum ПримерЖурнала {
    private enum Отказ: Error { case формат, проверка }
    private typealias Объект = [String: Any]

    static func встроенный(_ параметры: [String] = []) throws -> СравнениеЖурнала {
        guard let каталог = Bundle.main.resourceURL else { throw CocoaError(.fileNoSuchFile) }
        return try выполнить(каталог.appendingPathComponent("fuma/packages/обратная-связь"), параметры)
    }

    static func выполнить(_ каталог: URL, _ параметры: [String] = []) throws -> СравнениеЖурнала {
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
            let данные = try JSONSerialization.data(withJSONObject: вход)
            let итог = try AutomationExecutor.выполнить(граф, вход: .текст(String(decoding: данные, as: UTF8.self)))
            guard case .текст(let ответ) = итог.результат else { throw Отказ.формат }
            return try JSONSerialization.jsonObject(with: Data(ответ.utf8), options: .fragmentsAllowed)
        }
        let данные = try файл("продолжить-журнал.json")
        let исходное = try ОпределениеОператора.разобрать(данные)
        let план = try ОпределениеОператора.разобрать(файл("предложить-исправления-журнала.fuma"))
        let сборка = try ОпределениеОператора.разобрать(файл("развить-журнал.json"))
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
            // Независимые входы не наследуют адрес пользовательского примера.
            let пробы = [(-1, false, 19, -1), (-99, false, 19, -2), (-2, false, 19, -2),
                         (0, true, 0, -2), (0, true, 19, 19), (0, true, 41, 41), (7, false, 19, 7)]
            let годен = try пробы.allSatisfy { состояние, ввод, место, цель in
                let ответ = try шаг(кандидат, ["состояние": состояние, "ввод": ввод, "результат": false, "адрес": место])
                return ответ as? Int == цель
            }
            if годен {
                let отчёт: Объект = ["вход": вход, "до": до, "после": после, "ожидание": -2]
                return try СравнениеЖурнала.разобрать(JSONSerialization.data(withJSONObject: отчёт))
            }
        }
        throw Отказ.проверка
    }
}
