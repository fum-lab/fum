import Darwin
import Dispatch
import Foundation
import КонтейнерНаблюдений
import Testing
import FUMStructuringOperatorMemory
@testable import ИсторияВерсий

private final class МестоСборкиВызовов: NSObject {}

private func определение(_ версия: Int, множитель: Int) -> Data {
    Data("""
    {
      "схема":"fum.определение-оператора.2", "идентификатор":"масштаб", "версия":\(версия),
      "правила":[], "определения":[], "шаги":[{
        "идентификатор":"вычисление", "оператор":"вычислить-JSON", "аргументы":{"граф":{
          "схема":"fuma.граф-JSON.2", "числа":"целые64-без-дробей", "переменные":[],
          "результат":["умножить",["переменная","вход"],\(множитель)]
        }}
      }]
    }
    """.utf8)
}

@Test func вызовыПовторяютсяПоСохранённымВерсиям() throws {
    var корень = URL(fileURLWithPath: #filePath)
    for _ in 0..<7 { корень.deleteLastPathComponent() }
    let план = try Data(contentsOf: корень.appendingPathComponent("fuma/packages/история-версий/переход.json"))
    let временныйКаталог = FileManager.default.temporaryDirectory.appendingPathComponent("вызовы-\(UUID())")
    try FileManager.default.createDirectory(at: временныйКаталог, withIntermediateDirectories: false,
        attributes: [.posixPermissions: 0o700])
    defer { try? FileManager.default.removeItem(at: временныйКаталог) }
    let физическийПуть = try #require(realpath(временныйКаталог.path, nil))
    defer { free(физическийПуть) }
    let каталог = URL(fileURLWithPath: String(cString: физическийПуть), isDirectory: true)

    let первый: СсылкаНаВерсиюFUMA
    let соседний: СсылкаНаВерсиюFUMA
    let второй: СсылкаНаВерсиюFUMA
    do {
        let история = try ИсторияВызововОператоровFUMA(каталог: каталог, план: план)
        try история.сохранитьОпределение(определение(1, множитель: 2))
        первый = try история.вызвать("7")
        #expect(try история.перейти(.отменить) == .отменено)
        соседний = try история.вызвать("7")
        let адрес = try история.определениеВызова(соседний)
        let преобразователь = корень.appendingPathComponent("fuma/packages/история-версий/преобразовать-оператор.json")
        let программа = try ОпределениеОператора.разобрать(Data(contentsOf: преобразователь))
        #expect(try история.перейти(.отменить) == .отменено)
        #expect(try история.перейти(.отменить) == .отменено)
        try история.преобразоватьОпределение(адрес, программой: программа)
        второй = try история.вызвать("7")
    }
    let открытая = try ИсторияВызововОператоровFUMA(открыть: каталог, толькоЧтение: true)
    #expect(try открытая.повторить(первый).результат == .текст("14"))
    #expect(try открытая.повторить(второй).результат == .текст("21"))
    #expect(try открытая.повторить(первый).версияОпределения == 1)
    #expect(try открытая.повторить(второй).версияОпределения == 2)
    #expect(первый != соседний)
    #expect(try открытая.повторить(первый) == открытая.повторить(соседний))
    let общаяВерсия = try открытая.определениеВызова(первый)
    let сохранённая = try открытая.прочитатьОпределение(общаяВерсия)
    #expect(try сохранённая.данные() == ОпределениеОператора.разобрать(определение(1, множитель: 2)).данные())
    #expect(throws: ОтказИстории.невернаяЗапись(первый.номер)) {
        try открытая.прочитатьОпределение(первый)
    }
    #expect(try открытая.определениеВызова(соседний) == общаяВерсия)
    #expect(try открытая.определениеВызова(второй) != общаяВерсия)
    let причины = try открытая.причиныВызова(соседний)
    #expect(причины.достигнуты.contains(общаяВерсия.адрес))
    #expect(причины.достигнуты.contains(соседний.адрес))
    #expect(!причины.достигнуты.contains(первый.адрес))
    #expect(!причины.достигнуты.contains(второй.адрес))
    #expect(причины.недоступны.isEmpty)
    let причиныНовойВерсии = try открытая.причиныВызова(второй)
    #expect(причиныНовойВерсии.достигнуты.contains(общаяВерсия.адрес))
    #expect(!причиныНовойВерсии.достигнуты.contains(соседний.адрес))
    #expect(причиныНовойВерсии.достигнуты.filter { $0.hasPrefix("программа-преобразования:") }.count == 1)
    #expect(причиныНовойВерсии.недоступны.isEmpty)
    let чужой = СсылкаНаВерсиюFUMA(номер: первый.номер, хэшЗаписи: второй.хэшЗаписи)
    #expect(throws: ОтказИстории.невернаяЗапись(первый.номер)) {
        try открытая.повторить(чужой)
    }

    let сегмент = каталог.appendingPathComponent("сегмент.fumobs")
    let байтыДоПовтора = try Data(contentsOf: сегмент)
    let помощник = Bundle(for: МестоСборкиВызовов.self).bundleURL.deletingLastPathComponent()
        .appendingPathComponent("проверка-повтора-узла")
    let процесс = Process()
    процесс.executableURL = помощник
    процесс.currentDirectoryURL = каталог
    процесс.arguments = [".", "--вызовы"]
    процесс.environment = [:]
    let ввод = Pipe(), вывод = Pipe()
    процесс.standardInput = ввод
    процесс.standardOutput = вывод
    let завершился = DispatchSemaphore(value: 0)
    процесс.terminationHandler = { _ in завершился.signal() }
    try процесс.run()
    try ввод.fileHandleForWriting.write(contentsOf: JSONEncoder().encode([первый, второй]))
    try ввод.fileHandleForWriting.close()
    if завершился.wait(timeout: .now() + .seconds(5)) == .timedOut {
        kill(процесс.processIdentifier, SIGKILL)
        процесс.waitUntilExit()
        Issue.record("Повтор вызовов в отдельном процессе превысил 5 секунд")
        return
    }
    try #require(процесс.terminationReason == .exit && процесс.terminationStatus == 0)
    let ответы = try вывод.fileHandleForReading.readToEnd() ?? Data()
    #expect(try JSONDecoder().decode([String].self, from: ответы) == ["14", "21"])
    #expect(try Data(contentsOf: сегмент) == байтыДоПовтора)

    let неполная = каталог.appendingPathComponent("нет-определения")
    try FileManager.default.createDirectory(at: неполная, withIntermediateDirectories: false,
        attributes: [.posixPermissions: 0o700])
    do {
        let история = try ИсторияВызововОператоровFUMA(каталог: неполная, план: план)
        try история.сохранитьОпределение(определение(1, множитель: 99))
    }
    let адресВызоваБезОпределения: СсылкаНаВерсиюFUMA
    do {
        let исходныйНоситель = try Сегмент(кореньДанных: каталог, запись: false, создать: false)
        let новыйНоситель = try Сегмент(кореньДанных: неполная, запись: true, создать: false)
        let исходнаяЗапись = исходныйНоситель.записи[первый.номер]
        let данные = try исходныйНоситель.извлечь(исходнаяЗапись.описание.идентификатор)
        let квитанция = try новыйНоситель.добавить(исходнаяЗапись.описание, данные: данные)
        адресВызоваБезОпределения = .init(номер: первый.номер, хэшЗаписи: квитанция.хэш)
    }
    let неполнаяИстория = try ИсторияВызововОператоровFUMA(открыть: неполная, толькоЧтение: true)
    let неполныйСегмент = неполная.appendingPathComponent("сегмент.fumobs")
    let доОтказа = try Data(contentsOf: неполныйСегмент)
    #expect(throws: ОтказИстории.недоступноеОпределение(общаяВерсия)) {
        try неполнаяИстория.повторить(адресВызоваБезОпределения)
    }
    #expect(try Data(contentsOf: неполныйСегмент) == доОтказа)

}

@Test func результатВызоваДописанИРазрешаетсяПослеОткрытия() throws {
    var корень = URL(fileURLWithPath: #filePath)
    for _ in 0..<7 { корень.deleteLastPathComponent() }
    let план = try Data(contentsOf: корень.appendingPathComponent("fuma/packages/история-версий/переход.json"))
    let временныйКаталог = FileManager.default.temporaryDirectory
        .appendingPathComponent("результаты-вызовов-\(UUID())")
    try FileManager.default.createDirectory(at: временныйКаталог, withIntermediateDirectories: false,
        attributes: [.posixPermissions: 0o700])
    defer { try? FileManager.default.removeItem(at: временныйКаталог) }
    let физическийПуть = try #require(realpath(временныйКаталог.path, nil))
    defer { free(физическийПуть) }
    let каталог = URL(fileURLWithPath: String(cString: физическийПуть), isDirectory: true)
    let исходныйЖурнал = каталог.appendingPathComponent("сегмент.fumobs")
    let журналРезультатов = каталог.appendingPathComponent("результаты-вызовов/сегмент.fumobs")

    let перваяВерсия: СсылкаНаВерсиюFUMA
    let втораяВерсия: СсылкаНаВерсиюFUMA
    let исходныеБайты: Data
    let первыеБайтыРезультатов: Data
    let перваяЗапись: Квитанция
    do {
        let история = try ИсторияВызововОператоровFUMA(каталог: каталог, план: план)
        try история.сохранитьОпределение(определение(1, множитель: 2))
        перваяВерсия = try история.вызвать("7")
        try история.сохранитьОпределение(определение(2, множитель: 3))
        втораяВерсия = try история.вызвать("7")
        исходныеБайты = try Data(contentsOf: исходныйЖурнал)
        #expect(!FileManager.default.fileExists(atPath: журналРезультатов.path))

        let промах = try история.разрешитьРезультат(перваяВерсия)
        #expect(промах.вычислен)
        #expect(промах.наблюдение == (try каноническиеДанные(история.повторить(перваяВерсия))))
        перваяЗапись = промах.запись
        первыеБайтыРезультатов = try Data(contentsOf: журналРезультатов)
        let попадание = try история.разрешитьРезультат(перваяВерсия)
        #expect(!попадание.вычислен)
        #expect(попадание.запись == перваяЗапись)
        #expect(попадание.наблюдение == промах.наблюдение)
        #expect(try Data(contentsOf: журналРезультатов) == первыеБайтыРезультатов)
        #expect(try история.повторить(перваяВерсия).результат == .текст("14"))
        #expect(try Data(contentsOf: исходныйЖурнал) == исходныеБайты)
    }
    do {
        let чтение = try ИсторияВызововОператоровFUMA(открыть: каталог, толькоЧтение: true)
        #expect(try чтение.разрешитьРезультат(перваяВерсия).запись == перваяЗапись)
        #expect(throws: ОшибкаКонтейнера.толькоЧтение) {
            try чтение.разрешитьРезультат(втораяВерсия)
        }
        #expect(try Data(contentsOf: журналРезультатов) == первыеБайтыРезультатов)
    }
    do {
        let история = try ИсторияВызововОператоровFUMA(открыть: каталог)
        let второйПромах = try история.разрешитьРезультат(втораяВерсия)
        #expect(второйПромах.вычислен)
        #expect(второйПромах.запись != перваяЗапись)
        #expect(второйПромах.наблюдение == (try каноническиеДанные(история.повторить(втораяВерсия))))
        #expect(try история.повторить(втораяВерсия).результат == .текст("21"))
        #expect(try Data(contentsOf: журналРезультатов).starts(with: первыеБайтыРезультатов))
        #expect(try история.разрешитьРезультат(перваяВерсия).запись == перваяЗапись)
        #expect(try Data(contentsOf: исходныйЖурнал) == исходныеБайты)
    }
}

@Test func одновременныеЗапросыСохраняютОдинРезультатВызова() async throws {
    var корень = URL(fileURLWithPath: #filePath)
    for _ in 0..<7 { корень.deleteLastPathComponent() }
    let план = try Data(contentsOf: корень.appendingPathComponent("fuma/packages/история-версий/переход.json"))
    let временный = FileManager.default.temporaryDirectory.appendingPathComponent("один-результат-\(UUID())")
    try FileManager.default.createDirectory(at: временный, withIntermediateDirectories: false,
        attributes: [.posixPermissions: 0o700])
    defer { try? FileManager.default.removeItem(at: временный) }
    let путь = try #require(realpath(временный.path, nil))
    defer { free(путь) }
    let каталог = URL(fileURLWithPath: String(cString: путь), isDirectory: true)
    let вызов: СсылкаНаВерсиюFUMA
    let оператор: СсылкаНаВерсиюFUMA
    let эталон: НаблюдениеОператора
    do {
        let история = try ИсторияВызововОператоровFUMA(каталог: каталог, план: план)
        try история.сохранитьОпределение(определение(1, множитель: 2))
        вызов = try история.вызвать("7")
        оператор = try история.определениеВызова(вызов)
        try история.сохранитьОпределение(определение(2, множитель: 3))
        эталон = try история.повторить(вызов)
        #expect(эталон.результат == .текст("14"))
    }
    let исходныйЖурнал = каталог.appendingPathComponent("сегмент.fumobs")
    let исходныеБайты = try Data(contentsOf: исходныйЖурнал)
    let каталогРезультатов = каталог.appendingPathComponent("результаты-вызовов", isDirectory: true)

    let перехват = DispatchSemaphore(value: 1)
    defer { перехват.signal() }
    let первыйВДописи = DispatchSemaphore(value: 0)
    let отпустить = DispatchSemaphore(value: 0)
    let второйУЗамка = DispatchSemaphore(value: 0)
    let второйЗавершился = DispatchSemaphore(value: 0)
    func ждать(_ событие: DispatchSemaphore, секунды: Int) -> DispatchTimeoutResult {
        событие.wait(timeout: .now() + .seconds(секунды))
    }
    let системные = ФайловыеОперации.системные
    let операции = ФайловыеОперации(запись: системные.запись, синхронизация: { дескриптор in
        if перехват.wait(timeout: .now()) == .success {
            первыйВДописи.signal()
            guard отпустить.wait(timeout: .now() + .seconds(8)) == .success else {
                throw ОшибкаКонтейнера.занят
            }
        }
        try системные.синхронизация(дескриптор)
    })
    let первый = Task.detached {
        let история = try ИсторияВызововОператоровFUMA(открыть: каталог, толькоЧтение: true,
            публиковатьРезультаты: true, операции: операции)
        return try история.разрешитьРезультат(вызов)
    }
    defer { отпустить.signal() }
    try #require(ждать(первыйВДописи, секунды: 5) == .success)
    let второй = Task.detached {
        defer { второйЗавершился.signal() }
        let история = try ИсторияВызововОператоровFUMA(открыть: каталог, толькоЧтение: true,
            публиковатьРезультаты: true)
        #expect(throws: ОшибкаКонтейнера.занят) {
            _ = try Сегмент(кореньДанных: каталогРезультатов, запись: false, создать: false)
        }
        второйУЗамка.signal()
        return try история.разрешитьРезультат(вызов)
    }
    try #require(ждать(второйУЗамка, секунды: 5) == .success)
    #expect(ждать(второйЗавершился, секунды: 1) == .timedOut)
    отпустить.signal()
    let опубликованный = try await первый.value
    let найденный = try await второй.value
    #expect(опубликованный.вычислен)
    #expect(!найденный.вычислен)
    #expect(найденный.запись == опубликованный.запись)
    #expect(найденный.наблюдение == (try каноническиеДанные(эталон)))

    do {
        let сегмент = try Сегмент(кореньДанных: каталогРезультатов, запись: false, создать: false)
        #expect(сегмент.записи == [опубликованный.запись])
        struct Причина: Decodable {
            let вызов: СсылкаНаВерсиюFUMA
            let определение: СсылкаНаВерсиюFUMA
            let хэшНаблюдения: String
        }
        let причина = try JSONDecoder().decode(Причина.self, from: опубликованный.запись.описание.спецификация)
        #expect(причина.вызов == вызов)
        #expect(причина.определение == оператор)
        #expect(причина.хэшНаблюдения == эталон.хэшНаблюдения)
    }

    let журнал = каталогРезультатов.appendingPathComponent("сегмент.fumobs")
    let доПерезапуска = try Data(contentsOf: журнал)
    let помощник = Bundle(for: МестоСборкиВызовов.self).bundleURL.deletingLastPathComponent()
        .appendingPathComponent("проверка-повтора-узла")
    let процесс = Process()
    процесс.executableURL = помощник
    процесс.arguments = [каталог.path, "--результат"]
    let ввод = Pipe(), вывод = Pipe()
    процесс.standardInput = ввод
    процесс.standardOutput = вывод
    let завершился = DispatchSemaphore(value: 0)
    процесс.terminationHandler = { _ in завершился.signal() }
    try процесс.run()
    try ввод.fileHandleForWriting.write(contentsOf: JSONEncoder().encode(вызов))
    try ввод.fileHandleForWriting.close()
    if ждать(завершился, секунды: 5) == .timedOut {
        kill(процесс.processIdentifier, SIGKILL)
        процесс.waitUntilExit()
        Issue.record("Чтение результата в новом процессе превысило 5 секунд")
        return
    }
    try #require(процесс.terminationReason == .exit && процесс.terminationStatus == 0)
    let ответ = try JSONDecoder().decode([String: String].self,
        from: вывод.fileHandleForReading.readToEnd() ?? Data())
    #expect(ответ == ["адрес": вызов.адрес, "хэш": опубликованный.запись.хэш])
    #expect(try Data(contentsOf: журнал) == доПерезапуска)
    #expect(try Data(contentsOf: исходныйЖурнал) == исходныеБайты)
}
