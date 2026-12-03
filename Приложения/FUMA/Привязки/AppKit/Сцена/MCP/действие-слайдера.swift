import ApplicationServices
import Foundation

let вход = CommandLine.arguments
guard вход.count == 4, let pid = Int32(вход[1]), pid > 0, !вход[2].isEmpty,
      ["увеличить", "уменьшить"].contains(вход[3]) else { exit(2) }
let app = AXUIElementCreateApplication(pid)
func attribute(_ element: AXUIElement, _ key: String) -> CFTypeRef? {
    var value: CFTypeRef?
    return AXUIElementCopyAttributeValue(element, key as CFString, &value) == .success ? value : nil
}
func sliders(_ element: AXUIElement, depth: Int) -> [AXUIElement] {
    if attribute(element, kAXRoleAttribute) as? String == kAXSliderRole { return [element] }
    guard depth > 0 else { return [] }
    return (attribute(element, kAXChildrenAttribute) as? [AXUIElement] ?? []).flatMap { sliders($0, depth: depth - 1) }
}
guard AXIsProcessTrusted(),
      let window = (attribute(app, kAXWindowsAttribute) as? [AXUIElement])?.first(where: {
          attribute($0, kAXTitleAttribute) as? String == вход[2]
      }) else { exit(4) }
let controls = sliders(window, depth: 6)
guard controls.count == 1, let slider = controls.first else { exit(5) }
let action = вход[3] == "увеличить" ? kAXIncrementAction : kAXDecrementAction
let result = AXUIElementPerformAction(slider, action as CFString)
print(result.rawValue)
if result != .success { exit(6) }
