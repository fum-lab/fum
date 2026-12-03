// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import AppKit
import Metal
import QuartzCore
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
        добавить("FUMA.Scene.metalMount(NSWindow)", "NSView", "{ window in\nguard let content = window.contentView, content.subviews.isEmpty, !(content.layer is CAMetalLayer)\nelse { throw NSError(domain: \"FUMA.Scene\", code: 2) }\nguard let device = MTLCreateSystemDefaultDevice()\nelse { throw NSError(domain: \"FUMA.Scene\", code: 5) }\nlet view = NSView(frame: content.bounds)\nlet layer = CAMetalLayer()\nlayer.device = device\nlayer.pixelFormat = .bgra8Unorm\nlayer.colorspace = CGColorSpace(name: CGColorSpace.sRGB)\nview.layer = layer\nview.wantsLayer = true\nwindow.contentView = view\nreturn view } as @MainActor @Sendable (NSWindow) throws -> NSView", { window in
guard let content = window.contentView, content.subviews.isEmpty, !(content.layer is CAMetalLayer)
else { throw NSError(domain: "FUMA.Scene", code: 2) }
guard let device = MTLCreateSystemDefaultDevice()
else { throw NSError(domain: "FUMA.Scene", code: 5) }
let view = NSView(frame: content.bounds)
let layer = CAMetalLayer()
layer.device = device
layer.pixelFormat = .bgra8Unorm
layer.colorspace = CGColorSpace(name: CGColorSpace.sRGB)
view.layer = layer
view.wantsLayer = true
window.contentView = view
return view } as @MainActor @Sendable (NSWindow) throws -> NSView, импорт: "AppKit", зависимости: ["Metal", "QuartzCore"], главныйАктор: true)
        добавить("FUMA.Scene.metalQueue(NSView)", "any MTLCommandQueue", "{ view in\nguard let layer = view.layer as? CAMetalLayer, let queue = layer.device?.makeCommandQueue()\nelse { throw NSError(domain: \"FUMA.Scene\", code: 5) }\nreturn queue } as @MainActor @Sendable (NSView) throws -> any MTLCommandQueue", { view in
guard let layer = view.layer as? CAMetalLayer, let queue = layer.device?.makeCommandQueue()
else { throw NSError(domain: "FUMA.Scene", code: 5) }
return queue } as @MainActor @Sendable (NSView) throws -> any MTLCommandQueue, импорт: "AppKit", зависимости: ["Metal", "QuartzCore"], главныйАктор: true)
        добавить("FUMA.Scene.metalClear(NSView,any MTLCommandQueue,Double,Double,Double)", "[Int]", "{ view, queue, red, green, blue in\nguard [red, green, blue].allSatisfy({ (0...1).contains($0) }),\n      let window = view.window, let layer = view.layer as? CAMetalLayer,\n      layer.device === queue.device\nelse { throw NSError(domain: \"FUMA.Scene\", code: 1) }\nlet size = view.convertToBacking(view.bounds).integral.size\nguard (1...8192).contains(size.width), (1...8192).contains(size.height)\nelse { throw NSError(domain: \"FUMA.Scene\", code: 1) }\nlayer.contentsScale = window.backingScaleFactor\nlayer.drawableSize = size\nguard let drawable = layer.nextDrawable(), let buffer = queue.makeCommandBuffer()\nelse { throw NSError(domain: \"FUMA.Scene\", code: 5) }\nlet pass = MTLRenderPassDescriptor()\npass.colorAttachments[0].texture = drawable.texture\npass.colorAttachments[0].loadAction = .clear\npass.colorAttachments[0].storeAction = .store\npass.colorAttachments[0].clearColor = MTLClearColor(red: red, green: green, blue: blue, alpha: 1)\nguard let encoder = buffer.makeRenderCommandEncoder(descriptor: pass)\nelse { throw NSError(domain: \"FUMA.Scene\", code: 5) }\nencoder.endEncoding()\nbuffer.present(drawable)\nbuffer.commit()\nreturn [drawable.texture.width, drawable.texture.height] } as @MainActor @Sendable (NSView, any MTLCommandQueue, Double, Double, Double) throws -> [Int]", { view, queue, red, green, blue in
guard [red, green, blue].allSatisfy({ (0...1).contains($0) }),
      let window = view.window, let layer = view.layer as? CAMetalLayer,
      layer.device === queue.device
else { throw NSError(domain: "FUMA.Scene", code: 1) }
let size = view.convertToBacking(view.bounds).integral.size
guard (1...8192).contains(size.width), (1...8192).contains(size.height)
else { throw NSError(domain: "FUMA.Scene", code: 1) }
layer.contentsScale = window.backingScaleFactor
layer.drawableSize = size
guard let drawable = layer.nextDrawable(), let buffer = queue.makeCommandBuffer()
else { throw NSError(domain: "FUMA.Scene", code: 5) }
let pass = MTLRenderPassDescriptor()
pass.colorAttachments[0].texture = drawable.texture
pass.colorAttachments[0].loadAction = .clear
pass.colorAttachments[0].storeAction = .store
pass.colorAttachments[0].clearColor = MTLClearColor(red: red, green: green, blue: blue, alpha: 1)
guard let encoder = buffer.makeRenderCommandEncoder(descriptor: pass)
else { throw NSError(domain: "FUMA.Scene", code: 5) }
encoder.endEncoding()
buffer.present(drawable)
buffer.commit()
return [drawable.texture.width, drawable.texture.height] } as @MainActor @Sendable (NSView, any MTLCommandQueue, Double, Double, Double) throws -> [Int], импорт: "AppKit", зависимости: ["Metal", "QuartzCore"], главныйАктор: true)
    }
}
