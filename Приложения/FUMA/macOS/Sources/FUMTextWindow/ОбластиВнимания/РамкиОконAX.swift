import AppKit
import ApplicationServices

/// Считывает только рамки окон. Заголовки и содержимое не запрашиваются.
@MainActor
enum РамкиОконAX {
    static func прочитать(дисплей id: UInt32) throws -> Data {
        let доверен = AXIsProcessTrusted()
        guard CGDisplayIsActive(id) != 0 else { throw СнимокДисплея.Ошибка.нетДисплея }
        let экран = CGDisplayBounds(id)
        let (ширина, высота) = СнимокДисплея.пиксели(id)
        let дисплей: [String: Any] = [
            "id": id, "x": экран.minX, "y": экран.minY,
            "width": экран.width, "height": экран.height,
            "pixelWidth": ширина, "pixelHeight": высота
        ]
        let приложения = доверен ? NSWorkspace.shared.runningApplications
            .filter { $0.activationPolicy == .regular }.map(окна) : []
        return try JSONSerialization.data(withJSONObject: [
            "schema": "fum.ax-snapshot.1", "timestamp": ISO8601DateFormatter().string(from: Date()),
            "status": доверен ? "ok" : "waiting_for_accessibility_permission",
            "displays": [дисплей], "applications": приложения
        ])
    }

    private static func окна(_ приложение: NSRunningApplication) -> [String: Any] {
        let элемент = AXUIElementCreateApplication(приложение.processIdentifier)
        _ = AXUIElementSetMessagingTimeout(элемент, 0.25)
        var значение: CFTypeRef?
        let статус = AXUIElementCopyAttributeValue(элемент, kAXWindowsAttribute as CFString, &значение)
        let окна = статус == .success ? значение as? [AXUIElement] : nil
        let описания = окна?.map { ["frame": рамка($0) as Any? ?? NSNull()] } ?? []
        return ["pid": приложение.processIdentifier, "windowsReadable": окна != nil, "windows": описания]
    }

    private static func рамка(_ окно: AXUIElement) -> [String: Double]? {
        func значение(_ ключ: String, тип: AXValueType) -> AXValue? {
            var объект: CFTypeRef?
            guard AXUIElementCopyAttributeValue(окно, ключ as CFString, &объект) == .success,
                  let объект, CFGetTypeID(объект) == AXValueGetTypeID() else { return nil }
            let значение = объект as! AXValue
            return AXValueGetType(значение) == тип ? значение : nil
        }
        guard let начало = значение(kAXPositionAttribute, тип: .cgPoint),
              let размер = значение(kAXSizeAttribute, тип: .cgSize) else { return nil }
        var точка = CGPoint.zero
        var площадь = CGSize.zero
        guard AXValueGetValue(начало, .cgPoint, &точка), AXValueGetValue(размер, .cgSize, &площадь),
              [точка.x, точка.y, площадь.width, площадь.height].allSatisfy(\.isFinite) else { return nil }
        return ["x": точка.x, "y": точка.y, "width": площадь.width, "height": площадь.height]
    }
}
