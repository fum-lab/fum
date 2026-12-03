import AppKit
import Darwin
import Testing
@testable import ИсполнениеОператора

private let окно = ШагСобытияFUMA(операция: "FUMA.Scene.window(CGRect)",
    аргументы: ["1": "[[150,150],[420,240]]", "сохранить": "окно"])
private let представление = ШагСобытияFUMA(операция: "AppKit.NSView.init(frame:Foundation.NSRect)",
    аргументы: ["1": "[[10,20],[40,40]]", "сохранить": "круг"])

@Test @MainActor func построениеСценыРазрешаетОдноОкноИНовыеИмена() throws {
    let название = ШагСобытияFUMA(операция: "AppKit.NSWindow.title(NSWindow,String) set",
        аргументы: ["1": "@окно", "2": "\"FUMA\""])
    let допуск = Set([окно, представление, название].map(\.операция))
    let план = try ПостроениеСцены([окно, представление, название], каталог: .общий, разрешены: допуск)
    #expect(план.имяОкна == "окно")
    #expect(план.имена == ["окно", "круг"])
    #expect(throws: ПостроениеСцены.Отказ.профиль) {
        try ПостроениеСцены([окно, окно], каталог: .общий, разрешены: допуск)
    }
    #expect(throws: ПамятьAPI.Отказ.аргументы) {
        try ПостроениеСцены([окно, представление, представление], каталог: .общий, разрешены: допуск)
    }
}

@Test @MainActor func построениеСценыПроверяетДопускИОбластьСсылок() throws {
    let допуск: Set<String> = [окно.операция, представление.операция]
    let показ = ШагСобытияFUMA(операция: "AppKit.NSWindow.orderFrontRegardless(NSWindow)", аргументы: ["1": "@окно"])
    #expect(throws: ПостроениеСцены.Отказ.профиль) {
        try ПостроениеСцены([окно, показ], каталог: .общий, разрешены: допуск.union([показ.операция]))
    }
    #expect(throws: ПостроениеСцены.Отказ.профиль) {
        try ПостроениеСцены([окно, представление], каталог: .общий, разрешены: [окно.операция])
    }

    let план = try ПостроениеСцены([окно, представление], каталог: .общий, разрешены: допуск)
    let операция = "AppKit.NSView.setFrameSize(NSView,Foundation.NSSize)"
    let размер = ШагСобытияFUMA(операция: операция, аргументы: ["1": "@круг", "2": "[55,55]"])
    try план.проверитьОбработчик([размер])
    #expect(throws: ПостроениеСцены.Отказ.зависимость) {
        try план.проверитьОбработчик([.init(операция: операция, аргументы: ["1": "@чужойКруг", "2": "[55,55]"])])
    }
}

@Test @MainActor func построениеСценыВосстанавливаетВыбранныйОбработчик() async throws {
    let путь = FileManager.default.temporaryDirectory
        .appendingPathComponent("сцена-тест-" + UUID().uuidString, isDirectory: true)
    try FileManager.default.createDirectory(at: путь, withIntermediateDirectories: false)
    defer { try? FileManager.default.removeItem(at: путь) }
    let физический = try #require(realpath(путь.path, nil))
    defer { free(физический) }
    let каталог = URL(fileURLWithPath: String(cString: физический), isDirectory: true)
    _ = NSApplication.shared

    let программа: [ШагСобытияFUMA] = [
        окно, представление,
        .init(операция: "AppKit.NSTextView.scrollableTextView()", аргументы: ["сохранить": "сцена"]),
        .init(операция: "FUMA.Scene.mount(NSWindow,NSScrollView)", аргументы: ["1": "@окно", "2": "@сцена"]),
        .init(операция: "AppKit.NSScrollView(NSScrollView)->NSView", аргументы: ["1": "@сцена", "сохранить": "вид"]),
        .init(операция: "AppKit.NSView.addSubview(NSView,NSView)", аргументы: ["1": "@вид", "2": "@круг"]),
        .init(операция: "AppKit.NSSlider.init(frame:Foundation.NSRect)",
              аргументы: ["1": "[[10,100],[180,24]]", "сохранить": "ползунок"]),
        .init(операция: "AppKit.NSSlider(NSSlider)->NSControl", аргументы: ["1": "@ползунок", "сохранить": "ввод"]),
        .init(операция: "AppKit.NSControl(NSControl)->NSView", аргументы: ["1": "@ввод", "сохранить": "видВвода"]),
        .init(операция: "AppKit.NSView.addSubview(NSView,NSView)", аргументы: ["1": "@вид", "2": "@видВвода"])
    ]
    let изменить: [ШагСобытияFUMA] = [
        .init(операция: "CoreGraphics.CGSize.init(width:Double,height:Double)",
              аргументы: ["1": "$значение", "2": "$значение"]),
        .init(операция: "AppKit.NSView.setFrameSize(NSView,Foundation.NSSize)",
              аргументы: ["1": "@круг", "2": "$результат:1"])
    ]
    let другая = ШагСобытияFUMA(операция: "AppKit.NSView.wantsLayer(NSView,Bool) set",
        аргументы: ["1": "@круг", "2": "true"])
    let номерОкна = "AppKit.NSWindow.windowNumber(NSWindow)"
    let ключи = Array(Set((программа + изменить + [другая]).map(\.операция) + [номерОкна]))

    struct Квитанция: Decodable {
        let версия: UUID
        let редакцииОбработчиков: [String: String]
    }
    struct Состояние: Decodable {
        let редакция: String
        let исполнено: Int
        let ошибка: String?
    }
    func ответ<T: Decodable>(_ тип: T.Type, _ ответ: (текст: String, ошибка: Bool)) throws -> T {
        try #require(!ответ.ошибка, "\(ответ.текст)")
        return try JSONDecoder().decode(тип, from: Data(ответ.текст.utf8))
    }
    func окноСеанса(_ сеанс: СеансFUMA) async throws -> NSWindow {
        let сырой = await сеанс.вызвать(номерОкна, аргументы: ["1": "@окно"])
        let номер = try ответ(Int.self, сырой)
        return try #require(NSApplication.shared.windows.first { $0.windowNumber == номер })
    }

    let сохранённая: Квитанция
    do {
        let сеанс = try СеансFUMA(разрешить: ключи, записыватьВСцену: каталог)
        _ = try ответ(Квитанция.self, await сеанс.построение(.build, программа: программа))
        let прежнееОкно = try await окноСеанса(сеанс)
        defer { сеанс.отключитьДействия(); прежнееОкно.close() }
        #expect(!сеанс.действие(.bind, элемент: "@ввод", программа: изменить).ошибка)
        сохранённая = try ответ(Квитанция.self, await сеанс.построение(.checkpoint))
        #expect(!сеанс.действие(.bind, элемент: "@ввод", программа: [другая]).ошибка)
        let поздняя = try ответ(Квитанция.self, await сеанс.построение(.checkpoint))
        #expect(поздняя.редакцииОбработчиков != сохранённая.редакцииОбработчиков)
    }

    let новый = try СеансFUMA(разрешить: ключи, записыватьВСцену: каталог)
    let собрана = try ответ(Квитанция.self, await новый.построение(.reopen, версия: сохранённая.версия))
    let новоеОкно = try await окноСеанса(новый)
    defer { новый.отключитьДействия(); новоеОкно.close() }
    #expect(собрана.редакцииОбработчиков == сохранённая.редакцииОбработчиков)
    let ползунок = try #require(новоеОкно.contentView?.subviews.compactMap { $0 as? NSSlider }.first)
    let круг = try #require(новоеОкно.contentView?.subviews.first { $0.frame.origin == CGPoint(x: 10, y: 20) })
    let до = try ответ(Состояние.self, новый.действие(.status, элемент: "@ввод"))
    #expect(до.исполнено == 0)
    #expect(круг.frame.size == CGSize(width: 40, height: 40))
    ползунок.maxValue = 100
    ползунок.doubleValue = 55
    #expect(NSApplication.shared.sendAction(try #require(ползунок.action), to: ползунок.target, from: ползунок))
    for _ in 0..<200 {
        let после = try ответ(Состояние.self, новый.действие(.status, элемент: "@ввод"))
        if после.исполнено == 1 {
            #expect(после.редакция == сохранённая.редакцииОбработчиков["ввод"])
            #expect(после.ошибка == nil)
            #expect(круг.frame.size == CGSize(width: 55, height: 55))
            return
        }
        try await Task.sleep(for: .milliseconds(5))
    }
    Issue.record("Событие AppKit не обработано восстановленной сценой")
}
