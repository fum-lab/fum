// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import AppKit
extension КаталогAPI {
    mutating func подключитьСцену() {
        добавить("FUMA.Scene.window(CGRect)", "NSWindow", "{ rect in\nguard rect.origin.x.isFinite, rect.origin.y.isFinite,\n      abs(rect.origin.x) <= 65536, abs(rect.origin.y) <= 65536,\n      (1...4096).contains(rect.size.width), (1...4096).contains(rect.size.height)\nelse { throw NSError(domain: \"FUMA.Scene\", code: 1) }\nlet window = NSWindow(contentRect: rect, styleMask: [.titled, .closable, .miniaturizable],\n                      backing: .buffered, defer: false)\nwindow.isReleasedWhenClosed = false\nwindow.isRestorable = false\nreturn window } as @MainActor @Sendable (CGRect) throws -> NSWindow", { rect in
guard rect.origin.x.isFinite, rect.origin.y.isFinite,
      abs(rect.origin.x) <= 65536, abs(rect.origin.y) <= 65536,
      (1...4096).contains(rect.size.width), (1...4096).contains(rect.size.height)
else { throw NSError(domain: "FUMA.Scene", code: 1) }
let window = NSWindow(contentRect: rect, styleMask: [.titled, .closable, .miniaturizable],
                      backing: .buffered, defer: false)
window.isReleasedWhenClosed = false
window.isRestorable = false
return window } as @MainActor @Sendable (CGRect) throws -> NSWindow, импорт: "AppKit", главныйАктор: true)
        добавить("FUMA.Scene.mount(NSWindow,NSScrollView)", "Void", "{ window, scroll in\nguard scroll.superview == nil, scroll.window == nil else { throw NSError(domain: \"FUMA.Scene\", code: 2) }\nwindow.contentView = scroll } as @MainActor @Sendable (NSWindow, NSScrollView) throws -> Void", { window, scroll in
guard scroll.superview == nil, scroll.window == nil else { throw NSError(domain: "FUMA.Scene", code: 2) }
window.contentView = scroll } as @MainActor @Sendable (NSWindow, NSScrollView) throws -> Void, импорт: "AppKit", главныйАктор: true)
        добавить("FUMA.Scene.rgba(NSColor)", "[CGFloat]", "{ color in\nguard let rgb = color.usingColorSpace(.sRGB) else { throw NSError(domain: \"FUMA.Scene\", code: 3) }\nreturn [rgb.redComponent, rgb.greenComponent, rgb.blueComponent, rgb.alphaComponent] } as @MainActor @Sendable (NSColor) throws -> [CGFloat]", { color in
guard let rgb = color.usingColorSpace(.sRGB) else { throw NSError(domain: "FUMA.Scene", code: 3) }
return [rgb.redComponent, rgb.greenComponent, rgb.blueComponent, rgb.alphaComponent] } as @MainActor @Sendable (NSColor) throws -> [CGFloat], импорт: "AppKit", главныйАктор: true)
        добавить("FUMA.Scene.textView(NSView)", "NSTextView", "{ view in\nguard let editor = view as? NSTextView else { throw NSError(domain: \"FUMA.Scene\", code: 3) }\nreturn editor } as @MainActor @Sendable (NSView) throws -> NSTextView", { view in
guard let editor = view as? NSTextView else { throw NSError(domain: "FUMA.Scene", code: 3) }
return editor } as @MainActor @Sendable (NSView) throws -> NSTextView, импорт: "AppKit", главныйАктор: true)
        добавить("FUMA.Scene.attach(NSWindow,NSToolbar)", "Void", "{ window, bar in\nguard window.toolbar == nil, !NSApplication.shared.windows.contains(where: { $0.toolbar === bar })\nelse { throw NSError(domain: \"FUMA.Scene\", code: 2) }\nwindow.toolbar = bar } as @MainActor @Sendable (NSWindow, NSToolbar) throws -> Void", { window, bar in
guard window.toolbar == nil, !NSApplication.shared.windows.contains(where: { $0.toolbar === bar })
else { throw NSError(domain: "FUMA.Scene", code: 2) }
window.toolbar = bar } as @MainActor @Sendable (NSWindow, NSToolbar) throws -> Void, импорт: "AppKit", главныйАктор: true)
        добавить("FUMA.Scene.append(NSToolbar,NSToolbarItem.Identifier)", "NSToolbarItem", "{ bar, id in\nguard id == .showFonts || id == .showColors else { throw NSError(domain: \"FUMA.Scene\", code: 1) }\nguard !bar.items.contains(where: { $0.itemIdentifier == id }) else { throw NSError(domain: \"FUMA.Scene\", code: 2) }\nlet index = bar.items.count\nbar.insertItem(withItemIdentifier: id, at: index)\nlet items = bar.items\nguard items.count == index + 1, items[index].itemIdentifier == id\nelse { throw NSError(domain: \"FUMA.Scene\", code: 4) }\nreturn items[index] } as @MainActor @Sendable (NSToolbar, NSToolbarItem.Identifier) throws -> NSToolbarItem", { bar, id in
guard id == .showFonts || id == .showColors else { throw NSError(domain: "FUMA.Scene", code: 1) }
guard !bar.items.contains(where: { $0.itemIdentifier == id }) else { throw NSError(domain: "FUMA.Scene", code: 2) }
let index = bar.items.count
bar.insertItem(withItemIdentifier: id, at: index)
let items = bar.items
guard items.count == index + 1, items[index].itemIdentifier == id
else { throw NSError(domain: "FUMA.Scene", code: 4) }
return items[index] } as @MainActor @Sendable (NSToolbar, NSToolbarItem.Identifier) throws -> NSToolbarItem, импорт: "AppKit", главныйАктор: true)
        добавить("FUMA.Scene.items(NSToolbar)", "[String]", "{ $0.items.map { $0.itemIdentifier.rawValue } } as @MainActor @Sendable (NSToolbar) throws -> [String]", { $0.items.map { $0.itemIdentifier.rawValue } } as @MainActor @Sendable (NSToolbar) throws -> [String], импорт: "AppKit", главныйАктор: true)
    }
}
