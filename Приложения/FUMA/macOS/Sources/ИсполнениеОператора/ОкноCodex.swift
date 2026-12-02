import AppKit
import ApplicationServices

@MainActor final class ОкноCodexAPI {
    struct Рамка: Codable, Equatable {
        let x: Double, y: Double, ширина: Double, высота: Double
        init(_ рамка: CGRect) {
            x = рамка.origin.x
            y = рамка.origin.y
            ширина = рамка.size.width
            высота = рамка.size.height
        }
    }
    struct Результат: Encodable {
        let до: Рамка
        let запрос: Рамка
        let после: Рамка
        let совпало: Bool
    }
    private let исходная: CGRect
    private let прочитать: @MainActor () throws -> CGRect
    private let установить: @MainActor (CGSize) throws -> Void
    private var использовано = false

    init(прочитать: @escaping @MainActor () throws -> CGRect,
         установить: @escaping @MainActor (CGSize) throws -> Void) throws {
        исходная = try прочитать()
        self.прочитать = прочитать
        self.установить = установить
    }

    private static func ошибка(_ код: Int) -> NSError { NSError(domain: "FUMA.Codex.Window", code: код) }
    func рамка() throws -> Рамка { Рамка(try прочитать()) }

    func изменить(_ ширина: Int, _ высота: Int) async throws -> Результат {
        try Task.checkCancellation()
        guard (1...16384).contains(ширина), (1...16384).contains(высота) else { throw Self.ошибка(4) }
        guard !использовано, try прочитать() == исходная else { throw Self.ошибка(5) }
        let запрос = CGRect(origin: исходная.origin, size: CGSize(width: ширина, height: высота))
        использовано = true
        try установить(запрос.size)
        // После записи даже при отмене пытаемся прочитать результат. Запись не повторяем.
        try? await Task.sleep(for: .milliseconds(300))
        guard let после = try? прочитать() else { throw Self.ошибка(7) }
        return Результат(до: Рамка(исходная), запрос: Рамка(запрос), после: Рамка(после), совпало: после == запрос)
    }

    private static func атрибут(_ окно: AXUIElement, _ имя: String) -> CFTypeRef? {
        var результат: CFTypeRef?
        guard AXUIElementCopyAttributeValue(окно, имя as CFString, &результат) == .success else { return nil }
        return результат
    }

    private static func активное() throws -> AXUIElement {
        guard AXIsProcessTrusted() else { throw ошибка(1) }
        guard let приложение = NSWorkspace.shared.frontmostApplication,
              приложение.bundleIdentifier == "com.openai.codex" else { throw ошибка(2) }
        let процесс = AXUIElementCreateApplication(приложение.processIdentifier)
        guard let ссылка = атрибут(процесс, kAXFocusedWindowAttribute),
              CFGetTypeID(ссылка) == AXUIElementGetTypeID() else { throw ошибка(2) }
        let окно = ссылка as! AXUIElement
        guard атрибут(окно, kAXSubroleAttribute) as? String == kAXStandardWindowSubrole else { throw ошибка(2) }
        return окно
    }

    static func получить() throws -> ОкноCodexAPI {
        let окно = try активное()
        return try ОкноCodexAPI(прочитать: {
            guard CFEqual(окно, try активное()) else { throw ошибка(5) }
            var начало = CGPoint.zero, размер = CGSize.zero
            guard let p = атрибут(окно, kAXPositionAttribute), CFGetTypeID(p) == AXValueGetTypeID(),
                  let s = атрибут(окно, kAXSizeAttribute), CFGetTypeID(s) == AXValueGetTypeID(),
                  AXValueGetValue(p as! AXValue, .cgPoint, &начало),
                  AXValueGetValue(s as! AXValue, .cgSize, &размер),
                  размер.width > 0, размер.height > 0 else { throw ошибка(3) }
            return CGRect(origin: начало, size: размер)
        }, установить: { размер in
            var доступно = DarwinBoolean(false), новое = размер
            guard CFEqual(окно, try активное()),
                  атрибут(окно, "AXFullScreen") as? Bool == false,
                  AXUIElementIsAttributeSettable(окно, kAXSizeAttribute as CFString, &доступно) == .success,
                  доступно.boolValue, let данные = AXValueCreate(.cgSize, &новое) else { throw ошибка(3) }
            guard AXUIElementSetAttributeValue(окно, kAXSizeAttribute as CFString, данные) == .success
            else { throw ошибка(6) }
        })
    }
}
