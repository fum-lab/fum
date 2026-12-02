// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import AppKit
import DeveloperToolsSupport
import Foundation

extension КаталогAPI {
    mutating func б57c646289212866c503214c3() {
        часть0()
    }

    private mutating func часть0() {
        добавить("AppKit.NSColor.init(resource:DeveloperToolsSupport.ColorResource)", "NSColor", "{ NSColor(resource: $0) } as @Sendable (DeveloperToolsSupport.ColorResource) -> NSColor", { NSColor(resource: $0) } as @Sendable (DeveloperToolsSupport.ColorResource) -> NSColor, зависимости: ["DeveloperToolsSupport"])
        добавить("AppKit.NSImage.init(resource:DeveloperToolsSupport.ImageResource)", "NSImage", "{ NSImage(resource: $0) } as @Sendable (DeveloperToolsSupport.ImageResource) -> NSImage", { NSImage(resource: $0) } as @Sendable (DeveloperToolsSupport.ImageResource) -> NSImage, зависимости: ["DeveloperToolsSupport"])
    }
}
