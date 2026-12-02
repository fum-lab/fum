// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import AppKit
import CoreFoundation
import Foundation
import SceneKit

extension КаталогAPI {
    mutating func бfe4ae2bb5d6f11c61f80f268() {
        часть0()
    }

    private mutating func часть0() {
        добавить("SceneKit.SCNRenderer.snapshot(SCNRenderer,CoreFoundation.CFTimeInterval,CGSize,SCNAntialiasingMode)", "AppKit.NSImage", "{ $0.snapshot(atTime: $1, with: $2, antialiasingMode: $3) } as @MainActor @Sendable (SCNRenderer, CoreFoundation.CFTimeInterval, CGSize, SCNAntialiasingMode) -> AppKit.NSImage", { $0.snapshot(atTime: $1, with: $2, antialiasingMode: $3) } as @MainActor @Sendable (SCNRenderer, CoreFoundation.CFTimeInterval, CGSize, SCNAntialiasingMode) -> AppKit.NSImage, зависимости: ["AppKit", "CoreFoundation"], главныйАктор: true)
    }
}
