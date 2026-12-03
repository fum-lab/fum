import CoreGraphics
import Foundation

let вход = CommandLine.arguments
guard вход.count == 6, let pid = Int32(вход[1]), pid > 0, let номер = UInt32(вход[2]),
      let доляX = Double(вход[3]), let доляY = Double(вход[4]), let высота = Double(вход[5]),
      (0..<1).contains(доляX), (0..<1).contains(доляY), (1...4096).contains(высота)
else { exit(2) }

guard CGPreflightPostEventAccess(),
      let окна = CGWindowListCopyWindowInfo([.optionOnScreenOnly, .excludeDesktopElements],
                                              kCGNullWindowID) as? [[String: Any]],
      let окно = окна.first(where: { $0[kCGWindowNumber as String] as? UInt32 == номер }),
      окно[kCGWindowOwnerPID as String] as? Int32 == pid,
      let область = окно[kCGWindowBounds as String] as? [String: CGFloat],
      let x = область["X"], let y = область["Y"], let ширина = область["Width"], let полнаяВысота = область["Height"],
      ширина > 0, полнаяВысота >= высота
else { exit(4) }

let точка = CGPoint(x: x + ширина * доляX, y: y + полнаяВысота - высота * доляY)
let верхнее = окна.first { запись in
    guard let рамка = запись[kCGWindowBounds as String] as? [String: CGFloat],
          let x = рамка["X"], let y = рамка["Y"], let w = рамка["Width"], let h = рамка["Height"],
          (запись[kCGWindowAlpha as String] as? Double ?? 0) > 0 else { return false }
    return CGRect(x: x, y: y, width: w, height: h).contains(точка)
}
guard верхнее?[kCGWindowNumber as String] as? UInt32 == номер else { exit(6) }

guard let нажать = CGEvent(mouseEventSource: nil, mouseType: .leftMouseDown, mouseCursorPosition: точка, mouseButton: .left),
      let отпустить = CGEvent(mouseEventSource: nil, mouseType: .leftMouseUp, mouseCursorPosition: точка, mouseButton: .left)
else { exit(5) }
for событие in [нажать, отпустить] {
    событие.setIntegerValueField(.mouseEventClickState, value: 1)
    событие.setIntegerValueField(.mouseEventWindowUnderMousePointer, value: Int64(номер))
    событие.setIntegerValueField(.mouseEventWindowUnderMousePointerThatCanHandleThisEvent, value: Int64(номер))
    событие.post(tap: .cghidEventTap)
}
