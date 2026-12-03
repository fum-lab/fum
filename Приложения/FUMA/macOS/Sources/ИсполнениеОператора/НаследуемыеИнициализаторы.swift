// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
// Создано генератором фум-привязки из карточек API.
import AppKit
import Foundation
import QuartzCore
@available(macOS 27.3, *)

extension КаталогAPI {
    mutating func подключитьНаследуемыеSDK() {
        часть0()
    }

    private mutating func часть0() {
        добавить("AppKit.NSButton(NSButton)->NSControl", "NSControl", "{ $0 as NSControl } as @Sendable (NSButton) -> NSControl", { $0 as NSControl } as @Sendable (NSButton) -> NSControl)
        добавить("AppKit.NSButton.init(frame:Foundation.NSRect)", "NSButton", "{ NSButton(frame: $0) } as @MainActor @Sendable (Foundation.NSRect) -> NSButton", { NSButton(frame: $0) } as @MainActor @Sendable (Foundation.NSRect) -> NSButton, главныйАктор: true)
        добавить("AppKit.NSControl(NSControl)->NSView", "NSView", "{ $0 as NSView } as @Sendable (NSControl) -> NSView", { $0 as NSView } as @Sendable (NSControl) -> NSView)
        добавить("AppKit.NSScrollView(NSScrollView)->NSView", "NSView", "{ $0 as NSView } as @Sendable (NSScrollView) -> NSView", { $0 as NSView } as @Sendable (NSScrollView) -> NSView)
        добавить("AppKit.NSSwitch(NSSwitch)->NSControl", "NSControl", "{ $0 as NSControl } as @Sendable (NSSwitch) -> NSControl", { $0 as NSControl } as @Sendable (NSSwitch) -> NSControl)
        добавить("AppKit.NSSwitch.init(frame:Foundation.NSRect)", "NSSwitch", "{ NSSwitch(frame: $0) } as @MainActor @Sendable (Foundation.NSRect) -> NSSwitch", { NSSwitch(frame: $0) } as @MainActor @Sendable (Foundation.NSRect) -> NSSwitch, главныйАктор: true)
        добавить("QuartzCore.CAShapeLayer(CAShapeLayer)->CALayer", "CALayer", "{ $0 as CALayer } as @MainActor @Sendable (CAShapeLayer) -> CALayer", { $0 as CALayer } as @MainActor @Sendable (CAShapeLayer) -> CALayer, главныйАктор: true)
        добавить("QuartzCore.CAShapeLayer.init()", "CAShapeLayer", "{ CAShapeLayer() } as @MainActor @Sendable () -> CAShapeLayer", { CAShapeLayer() } as @MainActor @Sendable () -> CAShapeLayer, главныйАктор: true)
        добавить("QuartzCore.CASpringAnimation.init(keyPath:String?)", "CASpringAnimation", "{ CASpringAnimation(keyPath: $0) } as @MainActor @Sendable (String?) -> CASpringAnimation", { CASpringAnimation(keyPath: $0) } as @MainActor @Sendable (String?) -> CASpringAnimation, главныйАктор: true)
    }
}
#endif
