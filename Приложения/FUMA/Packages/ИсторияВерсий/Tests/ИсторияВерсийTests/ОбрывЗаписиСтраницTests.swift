import Darwin
import Dispatch
import Foundation
import FUMStructuringOperatorMemory
import ИсторияВерсий
import Testing

@Test(arguments: [false, true])
func страницыРедактораПереживаютОстановкуПисателя(послеПодтверждения: Bool) throws {
    let каталог = try создатьКаталогПроверкиИстории("остановка-писателя-\(UUID())")
    defer { try? FileManager.default.removeItem(at: каталог) }
    var корень = URL(fileURLWithPath: #filePath)
    for _ in 0..<7 { корень.deleteLastPathComponent() }
    let путьПрограммы = корень.appendingPathComponent("fuma/packages/история-версий/переход.json")
    let программа = try ОпределениеОператора.разобрать(Data(contentsOf: путьПрограммы))
    func снимок(_ текст: String) -> СнимокТекстовогоРедактораFUMA {
        .init(.init(текст: .init(номер: 0, текст: текст, начало: текст.count, конец: текст.count)))
    }

    let липа, клён: СсылкаНаВерсиюFUMA
    do {
        let история = try ХранилищеВерсийFUMA(программа: программа, основание: снимок("основа"),
            профиль: "текстовый-буфер.1", каталог: каталог)
        try #require(история.выполнить(.сохранить, снимок: снимок("липа")) == .сохранено)
        липа = try #require(история.ссылкаНаВерсию)
        try #require(история.выполнить(.отменить) == .отменено)
        try #require(история.выполнить(.сохранить, снимок: снимок("клён")) == .сохранено)
        клён = try #require(история.ссылкаНаВерсию)
        _ = try история.подготовитьСтраницыРедактора(в: каталог)
    }
    let процесс = Process()
    процесс.executableURL = программаПроверкиПовтораУзла()
    процесс.arguments = [каталог.path, "--прервать-запись-страниц", путьПрограммы.path,
                        послеПодтверждения ? "после" : "до"]
    процесс.standardInput = FileHandle.nullDevice
    let завершился = DispatchSemaphore(value: 0)
    процесс.terminationHandler = { _ in завершился.signal() }
    try процесс.run()
    let итог = завершился.wait(timeout: .now() + .seconds(5))
    if итог == .timedOut {
        _ = Darwin.kill(процесс.processIdentifier, SIGKILL)
        процесс.waitUntilExit()
    }
    try #require(итог == .success)
    try #require(процесс.terminationReason == .uncaughtSignal && процесс.terminationStatus == SIGKILL)

    let история = try ХранилищеВерсийFUMA<СнимокТекстовогоРедактораFUMA>(архивРедактора: каталог)
    try история.подключитьПодготовленныеСтраницыРедактора(в: каталог)
    let вершина = try #require(история.ссылкаНаВерсию)
    #expect(история.неполныйХвост == !послеПодтверждения)
    #expect(try история.прочитатьВерсию(вершина).снимок == снимок(послеПодтверждения ? "правка" : "клён"))
    #expect(try история.прочитатьВерсии([липа, клён]).map(\.снимок) == [снимок("липа"), снимок("клён")])
    let адреса = try история.адресаСтраницЗаписи(вершина)
    if послеПодтверждения {
        let адрес = try #require(адреса?.first)
        #expect(адреса?.count == 1)
        #expect(try история.прочитатьСтраницуЗаписи(адрес, версии: вершина).count == 4096)
    } else {
        #expect(вершина == клён)
        #expect(адреса == nil)
    }
}
