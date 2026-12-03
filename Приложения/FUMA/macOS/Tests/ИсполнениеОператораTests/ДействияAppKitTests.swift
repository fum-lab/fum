import AppKit
import Testing
@testable import ИсполнениеОператора

@Test @MainActor func действиеСлайдераИЗаменаПрограммы() async throws {
    _ = NSApplication.shared
    let размер = "CoreGraphics.CGSize.init(width:Double,height:Double)"
    let изменитьРазмер = "AppKit.NSView.setFrameSize(NSView,Foundation.NSSize)"
    let половина = "Swift.Double./(Double,Double)"
    let радиус = "QuartzCore.CALayer.cornerRadius(CALayer,CGFloat) set"
    let прозрачность = "AppKit.NSColor.withAlphaComponent(NSColor,CGFloat)"
    let цвет = "AppKit.NSColor.cgColor(NSColor)"
    let заливка = "QuartzCore.CALayer.backgroundColor(CALayer,CoreGraphics.CGColor?) set"
    let сеанс = try СеансFUMA(разрешить: [
        "FUMA.Scene.window(CGRect)", "FUMA.Scene.mount(NSWindow,NSScrollView)",
        "AppKit.*", размер, половина, радиус, "QuartzCore.CALayer.init()", заливка
    ])
    defer { сеанс.отключитьДействия() }

    struct ОшибкаПроверки: Error { let причина: String }

    func проверить(_ условие: Bool, _ причина: String) throws {
        guard условие else { throw ОшибкаПроверки(причина: причина) }
    }

    func вызвать(_ операция: String, _ вход: [String: String]) async throws -> String {
        let ответ = await сеанс.вызвать(операция, аргументы: вход)
        try проверить(!ответ.ошибка, операция + " " + ответ.текст)
        return ответ.текст
    }

    _ = try await вызвать("FUMA.Scene.window(CGRect)", ["1": "[[0,0],[320,240]]", "сохранить": "окно"])
    let до = try await вызвать("AppKit.NSWindow.windowNumber(NSWindow)", ["1": "@окно"])
    let окно = try #require(NSApplication.shared.windows.first { String($0.windowNumber) == до })
    defer { окно.close() }
    _ = try await вызвать("AppKit.NSTextView.scrollableTextView()", ["сохранить": "сцена"])
    _ = try await вызвать("FUMA.Scene.mount(NSWindow,NSScrollView)", ["1": "@окно", "2": "@сцена"])
    _ = try await вызвать("AppKit.NSScrollView(NSScrollView)->NSView", ["1": "@сцена", "сохранить": "вид"])
    _ = try await вызвать("AppKit.NSSlider.init(frame:Foundation.NSRect)", [
        "1": "[[20,20],[180,24]]", "сохранить": "слайдер"
    ])
    _ = try await вызвать("AppKit.NSSlider(NSSlider)->NSControl", ["1": "@слайдер", "сохранить": "ввод"])
    _ = try await вызвать("AppKit.NSControl(NSControl)->NSView", ["1": "@ввод", "сохранить": "ползунок"])
    _ = try await вызвать("AppKit.NSView.addSubview(NSView,NSView)", ["1": "@вид", "2": "@ползунок"])
    _ = try await вызвать("AppKit.NSView.init(frame:Foundation.NSRect)", [
        "1": "[[40,50],[30,30]]", "сохранить": "круг"
    ])
    _ = try await вызвать("AppKit.NSView.addSubview(NSView,NSView)", ["1": "@вид", "2": "@круг"])
    _ = try await вызвать("QuartzCore.CALayer.init()", ["сохранить": "слой"])
    _ = try await вызвать("AppKit.NSView.layer(NSView,QuartzCore.CALayer?) set", ["1": "@круг", "2": "@?слой"])
    _ = try await вызвать("AppKit.NSView.wantsLayer(NSView,Bool) set", ["1": "@круг", "2": "true"])
    _ = try await вызвать("AppKit.NSColor.systemRed()", ["сохранить": "красный"])
    let слайдер = try #require(окно.contentView?.subviews.compactMap { $0 as? NSSlider }.first)
    let круг = try #require(окно.contentView?.subviews.first { $0.frame.origin == CGPoint(x: 40, y: 50) })

    let увеличить: [ШагСобытияFUMA] = [
        .init(операция: размер, аргументы: ["1": "$значение", "2": "$значение"]),
        .init(операция: изменитьРазмер, аргументы: ["1": "@круг", "2": "$результат:1"]),
        .init(операция: половина, аргументы: ["1": "$значение", "2": "2"]),
        .init(операция: радиус, аргументы: ["1": "@слой", "2": "$результат:3"])
    ]
    let перваяПривязка = сеанс.действие(.bind, элемент: "@ввод", программа: увеличить)
    try проверить(!перваяПривязка.ошибка, перваяПривязка.текст)
    let исходныйПолучатель = try #require(слайдер.target)
    let исходноеДействие = try #require(слайдер.action)

    // Неудачная замена оставляет прежнюю программу и ответчика.
    #expect(сеанс.действие(.bind, элемент: "@ввод", программа: [
        .init(операция: изменитьРазмер, аргументы: ["1": "@круг", "2": "$результат:1"])
    ]).ошибка)
    #expect(сеанс.действие(.bind, элемент: "@ввод", программа: [
        .init(операция: "QuartzCore.CALayer.opacity(CALayer,Float) set", аргументы: [:])
    ]).ошибка)

    struct Состояние: Decodable {
        let исполнено: Int
        let значение: Double?
        let ошибка: String?
    }
    func доставить(_ число: Double, номер: Int) async throws {
        слайдер.doubleValue = число
        try проверить(NSApplication.shared.sendAction(исходноеДействие, to: исходныйПолучатель, from: слайдер), "AppKit отверг действие")
        for _ in 0..<300 {
            let ответ = сеанс.действие(.status, элемент: "@ввод")
            try проверить(!ответ.ошибка, ответ.текст)
            let состояние = try JSONDecoder().decode(Состояние.self, from: Data(ответ.текст.utf8))
            if состояние.исполнено == номер {
                #expect(состояние.значение == число)
                #expect(состояние.ошибка == nil)
                return
            }
            try await Task.sleep(for: .milliseconds(5))
        }
        Issue.record("Действие AppKit не дошло до программы FUMA")
    }

    слайдер.minValue = 0
    слайдер.maxValue = 100
    слайдер.isContinuous = true
    try await доставить(64, номер: 1)
    #expect(круг.frame.size == CGSize(width: 64, height: 64))
    #expect(круг.layer?.cornerRadius == 32)
    try проверить(NSApplication.shared.sendAction(исходноеДействие, to: исходныйПолучатель, from: слайдер), "AppKit отверг действие")
    try await Task.sleep(for: .milliseconds(50))
    let повтор = сеанс.действие(.status, элемент: "@ввод")
    #expect(try JSONDecoder().decode(Состояние.self, from: Data(повтор.текст.utf8)).исполнено == 1)

    let перекрасить: [ШагСобытияFUMA] = [
        .init(операция: прозрачность, аргументы: ["1": "@красный", "2": "$значение", "сохранить": "оттенок"]),
        .init(операция: цвет, аргументы: ["1": "@оттенок", "сохранить": "заливка"]),
        .init(операция: заливка, аргументы: ["1": "@слой", "2": "@?заливка"])
    ]
    let втораяПривязка = сеанс.действие(.bind, элемент: "@ввод", программа: перекрасить)
    try проверить(!втораяПривязка.ошибка, втораяПривязка.текст)
    #expect(слайдер.target === исходныйПолучатель)
    #expect(слайдер.action == исходноеДействие)
    try await доставить(0.75, номер: 2)
    try await доставить(0.25, номер: 3)
    #expect(круг.layer?.backgroundColor?.alpha == 0.25)
    #expect(круг.frame.size == CGSize(width: 64, height: 64))
    #expect(try await вызвать("AppKit.NSWindow.windowNumber(NSWindow)", ["1": "@окно"]) == до)

    _ = try await вызвать("освободить-значение", ["имя": "ввод"])
    #expect(слайдер.target == nil)
    #expect(слайдер.action == nil)
    #expect(сеанс.действие(.status, элемент: "@ввод").ошибка)
}
