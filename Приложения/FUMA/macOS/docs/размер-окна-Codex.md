# Изменение размера окна Codex средствами macOS

Разовый опыт прямого вызова API доступности из Swift 6. Нужны активное окно Codex и уже выданное разрешение на управление компьютером. Запрос разрешения не выполняется. Повторный запуск снова уменьшит окно. Используйте только по явному запросу. Если после записи вернулся код 3, сначала проверьте фактическую геометрию. Регистрация в рантайме FUMA в этом опыте не выполнялась.

```swift
import AppKit
import ApplicationServices

func прочитать(_ окно: AXUIElement, _ имя: String) -> CFTypeRef? {
    var значение: CFTypeRef?
    guard AXUIElementCopyAttributeValue(окно, имя as CFString, &значение) == .success else { return nil }
    return значение
}
func рамка(_ окно: AXUIElement) -> CGRect? {
    var начало = CGPoint.zero, размер = CGSize.zero
    guard let p = прочитать(окно, kAXPositionAttribute), CFGetTypeID(p) == AXValueGetTypeID(),
          let s = прочитать(окно, kAXSizeAttribute), CFGetTypeID(s) == AXValueGetTypeID(),
          AXValueGetValue(p as! AXValue, .cgPoint, &начало),
          AXValueGetValue(s as! AXValue, .cgSize, &размер) else { return nil }
    return CGRect(origin: начало, size: размер)
}
guard AXIsProcessTrusted(), let приложение = NSWorkspace.shared.frontmostApplication,
      приложение.bundleIdentifier == "com.openai.codex" else { print("Codex не активен или нет доступа"); exit(2) }
let процесс = AXUIElementCreateApplication(приложение.processIdentifier)
guard let ссылка = прочитать(процесс, kAXFocusedWindowAttribute),
      CFGetTypeID(ссылка) == AXUIElementGetTypeID() else { print("Нет окна"); exit(2) }
let окно = ссылка as! AXUIElement
var доступно = DarwinBoolean(false)
guard прочитать(окно, kAXSubroleAttribute) as? String == kAXStandardWindowSubrole,
      прочитать(окно, "AXFullScreen") as? Bool != true,
      AXUIElementIsAttributeSettable(окно, kAXSizeAttribute as CFString, &доступно) == .success,
      доступно.boolValue, let до = рамка(окно), до.width > 0, до.height > 0
else { print("Недоступно изменение размера"); exit(2) }
var размер = CGSize(width: (до.width * 0.9).rounded(), height: (до.height * 0.9).rounded())
guard let данные = AXValueCreate(.cgSize, &размер) else { exit(2) }
print("До", до, "Запрошено", размер)
let результат = AXUIElementSetAttributeValue(окно, kAXSizeAttribute as CFString, данные)
Thread.sleep(forTimeInterval: 0.4)
guard let после = рамка(окно) else { print("Нет подтверждения"); exit(3) }
print("Код", результат.rawValue, "После", после)
exit(результат == .success && после.size == размер && после.origin == до.origin ? 0 : 3)
```

<!-- FUM-MD-RECENCY:BEGIN -->
<!-- last-content-edit: 2026-12-02 15:04:08 MSK -->
<!-- content-sha256: sha256:5c568149bdb406a5ab49430fb5bdfa04f52a2cc49225a5bf89589caa94a5922e -->
<!-- FUM-MD-RECENCY:END -->
