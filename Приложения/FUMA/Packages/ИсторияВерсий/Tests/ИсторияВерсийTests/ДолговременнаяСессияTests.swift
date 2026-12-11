import Foundation
import FUMStructuringOperatorMemory
import Testing
@testable import ИсторияВерсий

@Test func квантСессииРаспределяетОбщийБюджет() throws {
    struct Решение: Decodable, Equatable {
        let исход: String
        let поток: Int?
        let остаток, очерёдность: Int
    }
    var корень = URL(fileURLWithPath: #filePath)
    for _ in 0..<7 { корень.deleteLastPathComponent() }
    let граф = try ОпределениеОператора.разобрать(Data(contentsOf:
        корень.appendingPathComponent("fuma/packages/долговременная-сессия/квант.json")))

    func квант(_ остаток: Int, _ очерёдность: Int, _ первый: Int, _ второй: Int,
               отмена: Bool = false) throws -> Решение {
        let вход = """
        {"остаток":\(остаток),"очерёдность":\(очерёдность),"первый":\(первый),"второй":\(второй),"отмена":\(отмена)}
        """
        let результат = try AutomationExecutor.выполнить(граф, вход: .текст(вход))
        guard case .текст(let ответ) = результат.результат
        else { throw ОтказИстории.неверныйВход }
        return try JSONDecoder().decode(Решение.self, from: Data(ответ.utf8))
    }

    let первый = try квант(6, 0, 2, 1)
    #expect(первый == .init(исход: "квант", поток: 0, остаток: 4, очерёдность: 1))
    let второй = try квант(первый.остаток, первый.очерёдность, 2, 1)
    #expect(второй == .init(исход: "квант", поток: 1, остаток: 3, очерёдность: 0))
    let доступный = try квант(второй.остаток, второй.очерёдность, 4, 3)
    #expect(доступный == .init(исход: "квант", поток: 1, остаток: 0, очерёдность: 0))
    #expect(try квант(0, 0, 1, 0) == .init(исход: "бюджет", поток: nil, остаток: 0, очерёдность: 0))
    #expect(try квант(0, 1, 0, 0) == .init(исход: "ожидание", поток: nil, остаток: 0, очерёдность: 1))
    #expect(try квант(5, 1, 2, 3, отмена: true)
        == .init(исход: "отмена", поток: nil, остаток: 5, очерёдность: 1))
    #expect(try квант(5, 0, -1, 3) == .init(исход: "неверный-вход", поток: nil, остаток: 5, очерёдность: 0))
}
