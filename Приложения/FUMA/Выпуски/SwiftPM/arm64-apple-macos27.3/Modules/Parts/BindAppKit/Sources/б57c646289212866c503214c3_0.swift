// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import AppKit
import DeveloperToolsSupport
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б57c646289212866c503214c3_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("AppKit.NSColor.init(resource:DeveloperToolsSupport.ColorResource)", "NSColor", "{ NSColor(resource: $0) } as @Sendable (DeveloperToolsSupport.ColorResource) -> NSColor", { NSColor(resource: $0) } as @Sendable (DeveloperToolsSupport.ColorResource) -> NSColor, зависимости: ["DeveloperToolsSupport"])
        добавить("AppKit.NSImage.init(resource:DeveloperToolsSupport.ImageResource)", "NSImage", "{ NSImage(resource: $0) } as @Sendable (DeveloperToolsSupport.ImageResource) -> NSImage", { NSImage(resource: $0) } as @Sendable (DeveloperToolsSupport.ImageResource) -> NSImage, зависимости: ["DeveloperToolsSupport"])
    }
}
#endif
