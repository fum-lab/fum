import Darwin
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

@Test func сессияПродолжаетДвеОчередиПослеОткрытия() throws {
    var корень = URL(fileURLWithPath: #filePath)
    for _ in 0..<7 { корень.deleteLastPathComponent() }
    let план = try Data(contentsOf: корень.appendingPathComponent("fuma/packages/история-версий/переход.json"))
    let граф = try Data(contentsOf: корень.appendingPathComponent("fuma/packages/долговременная-сессия/квант.json"))
    let каталог = try создатьКаталогПроверкиИстории("два-потока-\(UUID())")
    defer { try? FileManager.default.removeItem(at: каталог) }

    typealias Сессия = ДолговременнаяСессияFUMA
    let подтверждено: Сессия.Состояние
    do {
        let сессия = try Сессия(каталог: каталог, план: план, граф: граф, бюджет: 6, ёмкость: 2)
        try сессия.принять(.init(идентификатор: "a1", стоимость: 2), в: 0)
        try сессия.принять(.init(идентификатор: "a2", стоимость: 4), в: 0)
        try сессия.принять(.init(идентификатор: "b1", стоимость: 1), в: 1)
        let доОтказа = сессия.ссылкаНаВерсию
        #expect(throws: Сессия.Отказ.очередьПолна) {
            try сессия.принять(.init(идентификатор: "a3", стоимость: 1), в: 0)
        }
        #expect(сессия.ссылкаНаВерсию == доОтказа)
        #expect(try сессия.квант() == .квант)
        подтверждено = сессия.состояние
        #expect(подтверждено.потоки.map(\.курсор) == [1, 0])
        #expect(подтверждено.последнийКвант?.работа.идентификатор == "a1")
        #expect(подтверждено.остаток == 4)
    }
    #expect(throws: Сессия.Отказ.несовместимыйГраф) {
        try Сессия(открыть: каталог, ожидаемыйОтпечатокГрафа: "чужой")
    }
    let сессия = try Сессия(открыть: каталог, ожидаемыйОтпечатокГрафа: sha256Digest(граф))
    #expect(сессия.состояние == подтверждено)
    #expect(try сессия.квант() == .квант)
    #expect(сессия.состояние.последнийКвант?.работа.идентификатор == "b1")
    #expect(сессия.состояние.потоки.map(\.курсор) == [1, 1])
    #expect(сессия.состояние.остаток == 3)
    let доОстановки = сессия.ссылкаНаВерсию
    #expect(try сессия.квант() == .бюджет)
    #expect(try сессия.квант(отмена: true) == .отмена)
    #expect(сессия.ссылкаНаВерсию == доОстановки)
}

@Test func сессияПродолжаетсяПослеАварийнойОстановкиПроцесса() throws {
    typealias Сессия = ДолговременнаяСессияFUMA
    var корень = URL(fileURLWithPath: #filePath)
    for _ in 0..<7 { корень.deleteLastPathComponent() }
    let план = try Data(contentsOf: корень.appendingPathComponent("fuma/packages/история-версий/переход.json"))
    let граф = try Data(contentsOf: корень.appendingPathComponent("fuma/packages/долговременная-сессия/квант.json"))
    let каталог = try создатьКаталогПроверкиИстории("холодный-повтор-\(UUID())")
    defer { try? FileManager.default.removeItem(at: каталог) }

    func подготовить(_ имя: String) throws -> Сессия {
        try FileManager.default.createDirectory(at: каталог.appendingPathComponent(имя), withIntermediateDirectories: false)
        let сессия = try Сессия(каталог: каталог.appendingPathComponent(имя), план: план,
                                 граф: граф, бюджет: 6, ёмкость: 2)
        try сессия.принять(.init(идентификатор: "a1", стоимость: 2), в: 0)
        try сессия.принять(.init(идентификатор: "a2", стоимость: 4), в: 0)
        try сессия.принять(.init(идентификатор: "b1", стоимость: 1), в: 1)
        return сессия
    }

    _ = try подготовить("авария")
    let эталон = try подготовить("непрерывно")
    try #require(эталон.квант() == .квант)
    let подтверждено = эталон.состояние
    try #require(эталон.квант() == .квант)
    try #require(эталон.квант() == .бюджет)

    func запустить(_ режим: String) throws -> Process {
        let процесс = Process()
        процесс.executableURL = программаПроверкиПовтораУзла()
        процесс.arguments = [каталог.appendingPathComponent("авария").path, режим]
        процесс.standardInput = FileHandle.nullDevice
        try процесс.run()
        return процесс
    }

    func ждать(_ условие: () -> Bool) -> Bool {
        let часы = ContinuousClock()
        let предел = часы.now.advanced(by: .seconds(10))
        while !условие() && часы.now < предел { Thread.sleep(forTimeInterval: 0.01) }
        return условие()
    }

    func убрать(_ процесс: Process) {
        if процесс.isRunning { _ = kill(процесс.processIdentifier, SIGKILL) }
        процесс.waitUntilExit()
    }

    let снимок = каталог.appendingPathComponent("авария/контрольная-точка.json")
    let первый = try запустить("--квант-сессии-и-ждать")
    defer { убрать(первый) }
    try #require(ждать { !первый.isRunning || FileManager.default.fileExists(atPath: снимок.path) })
    try #require(первый.isRunning)
    let записано = try JSONDecoder().decode(Сессия.Состояние.self, from: Data(contentsOf: снимок))
    #expect(записано == подтверждено)
    try #require(kill(первый.processIdentifier, SIGKILL) == 0)
    try #require(ждать { !первый.isRunning })
    #expect(первый.terminationReason == .uncaughtSignal)
    #expect(первый.terminationStatus == SIGKILL)

    let второй = try запустить("--продолжить-сессию")
    defer { убрать(второй) }
    try #require(ждать { !второй.isRunning })
    try #require(второй.terminationStatus == 0)

    let архив = try Сессия(открыть: каталог.appendingPathComponent("авария"), толькоЧтение: true)
    #expect(архив.состояние == эталон.состояние)
    #expect(архив.ссылкаНаВерсию?.номер == эталон.ссылкаНаВерсию?.номер)
}
