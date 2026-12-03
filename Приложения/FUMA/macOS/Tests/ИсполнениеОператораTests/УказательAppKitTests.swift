import AppKit
import Testing
@testable import ИсполнениеОператора

@MainActor private final class ПеревёрнутыйВид: NSView {
    override var isFlipped: Bool { true }
}

@Test @MainActor func указательСценыУчитываетГраницыВОкне() throws {
    _ = NSApplication.shared
    let окно = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 280, height: 220), styleMask: [.titled],
                         backing: .buffered, defer: false)
    окно.isReleasedWhenClosed = false
    defer { окно.close() }
    let корень = try #require(окно.contentView)
    let цель = ПеревёрнутыйВид(frame: NSRect(x: 20, y: 30, width: 100, height: 80))
    цель.setBoundsOrigin(NSPoint(x: 8, y: 11))
    корень.addSubview(цель)

    let номерОкна = окно.windowNumber
    func щелчок(_ положение: NSPoint, окно: Int? = nil) throws -> NSEvent {
        try #require(NSEvent.mouseEvent(with: .leftMouseDown, location: положение, modifierFlags: [],
            timestamp: 0, windowNumber: окно ?? номерОкна,
            context: nil, eventNumber: 1, clickCount: 1, pressure: 1))
    }

    let точкаВОкне = цель.convert(NSPoint(x: 33, y: 31), to: nil)
    let событие = try щелчок(точкаВОкне)
    let точка = try #require(УказательСцены(событие, в: цель))
    #expect(точка.x == 25)
    #expect(точка.y == 60)
    #expect(точка.поля["xFraction"] == "0.25")
    #expect(точка.поля["yFraction"] == "0.75")

    let внеЦели = try щелчок(NSPoint(x: 5, y: 5))
    #expect(УказательСцены(внеЦели, в: цель) == nil)
    let безОкна = try щелчок(точкаВОкне, окно: 0)
    #expect(УказательСцены(безОкна, в: цель) == nil)

    let перекрытие = NSView(frame: цель.frame)
    корень.addSubview(перекрытие, positioned: .above, relativeTo: цель)
    #expect(УказательСцены(событие, в: цель) == nil)
    перекрытие.removeFromSuperview()
    цель.isHidden = true
    #expect(УказательСцены(событие, в: цель) == nil)
}

@Test @MainActor func программаУказателяПроверяетПоляДоУстановки() throws {
    let операция = "Swift.Double./(Double,Double)"
    let каталог = КаталогAPI.общий
    let шаг = ШагСобытияFUMA(операция: операция, аргументы: ["1": "$событие:xFraction", "2": "2"])
    _ = try ПрограммаСобытияFUMA([шаг], каталог: каталог, разрешены: [операция], поля: УказательСцены.именаПолей)
    #expect(throws: ПамятьAPI.Отказ.аргументы) {
        try ПрограммаСобытияFUMA([шаг], каталог: каталог, разрешены: [операция], поля: ["значение"])
    }
    let опечатка = ШагСобытияFUMA(операция: операция, аргументы: ["1": "$событие:xx", "2": "2"])
    #expect(throws: ПамятьAPI.Отказ.аргументы) {
        try ПрограммаСобытияFUMA([опечатка], каталог: каталог, разрешены: [операция], поля: УказательСцены.именаПолей)
    }
}
