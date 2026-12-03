// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import AppKit
import Foundation
import SwiftUI

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б30af79ccf96c2af7475406bb_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("SwiftUI.Color.init(nsColor:AppKit.NSColor)", "SwiftUI.Color", "{ SwiftUI.Color(nsColor: $0) } as @Sendable (AppKit.NSColor) -> SwiftUI.Color", { SwiftUI.Color(nsColor: $0) } as @Sendable (AppKit.NSColor) -> SwiftUI.Color, зависимости: ["AppKit"])
        добавить("SwiftUI.DragSession.ID.matches(DragSession.ID,AppKit.NSDraggingSession)", "Bool", "{ $0.matches($1) } as @MainActor @Sendable (DragSession.ID, AppKit.NSDraggingSession) -> Bool", { $0.matches($1) } as @MainActor @Sendable (DragSession.ID, AppKit.NSDraggingSession) -> Bool, зависимости: ["AppKit"], главныйАктор: true)
        добавить("SwiftUI.Image.init(nsImage:AppKit.NSImage)", "SwiftUI.Image", "{ SwiftUI.Image(nsImage: $0) } as @Sendable (AppKit.NSImage) -> SwiftUI.Image", { SwiftUI.Image(nsImage: $0) } as @Sendable (AppKit.NSImage) -> SwiftUI.Image, зависимости: ["AppKit"])
    }
}
#endif
