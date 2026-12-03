// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import AppKit
import Foundation
import SceneKit

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б2fc4773e3b757f91b347c62d_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("SceneKit.SCNParticleSystem.particleColor(SCNParticleSystem)", "AppKit.NSColor", "{ $0.particleColor } as @MainActor @Sendable (SCNParticleSystem) -> AppKit.NSColor", { $0.particleColor } as @MainActor @Sendable (SCNParticleSystem) -> AppKit.NSColor, зависимости: ["AppKit"], главныйАктор: true)
        добавитьИзменение("SceneKit.SCNParticleSystem.particleColor(SCNParticleSystem,AppKit.NSColor) set", "Void", "{ $0.particleColor = $1 } as @MainActor @Sendable (inout SCNParticleSystem, AppKit.NSColor) -> Void", { $0.particleColor = $1 } as @MainActor @Sendable (inout SCNParticleSystem, AppKit.NSColor) -> Void, зависимости: ["AppKit"], главныйАктор: true)
        добавить("SceneKit.SCNShape.chamferProfile(SCNShape)", "AppKit.NSBezierPath?", "{ $0.chamferProfile } as @MainActor @Sendable (SCNShape) -> AppKit.NSBezierPath?", { $0.chamferProfile } as @MainActor @Sendable (SCNShape) -> AppKit.NSBezierPath?, зависимости: ["AppKit"], главныйАктор: true)
        добавитьИзменение("SceneKit.SCNShape.chamferProfile(SCNShape,AppKit.NSBezierPath?) set", "Void", "{ $0.chamferProfile = $1 } as @MainActor @Sendable (inout SCNShape, AppKit.NSBezierPath?) -> Void", { $0.chamferProfile = $1 } as @MainActor @Sendable (inout SCNShape, AppKit.NSBezierPath?) -> Void, зависимости: ["AppKit"], главныйАктор: true)
        добавить("SceneKit.SCNShape.init(path:AppKit.NSBezierPath?,extrusionDepth:CGFloat)", "SCNShape", "{ SCNShape(path: $0, extrusionDepth: $1) } as @MainActor @Sendable (AppKit.NSBezierPath?, CGFloat) -> SCNShape", { SCNShape(path: $0, extrusionDepth: $1) } as @MainActor @Sendable (AppKit.NSBezierPath?, CGFloat) -> SCNShape, зависимости: ["AppKit"], главныйАктор: true)
        добавить("SceneKit.SCNShape.path(SCNShape)", "AppKit.NSBezierPath?", "{ $0.path } as @MainActor @Sendable (SCNShape) -> AppKit.NSBezierPath?", { $0.path } as @MainActor @Sendable (SCNShape) -> AppKit.NSBezierPath?, зависимости: ["AppKit"], главныйАктор: true)
        добавитьИзменение("SceneKit.SCNShape.path(SCNShape,AppKit.NSBezierPath?) set", "Void", "{ $0.path = $1 } as @MainActor @Sendable (inout SCNShape, AppKit.NSBezierPath?) -> Void", { $0.path = $1 } as @MainActor @Sendable (inout SCNShape, AppKit.NSBezierPath?) -> Void, зависимости: ["AppKit"], главныйАктор: true)
        добавить("SceneKit.SCNText.chamferProfile(SCNText)", "AppKit.NSBezierPath?", "{ $0.chamferProfile } as @MainActor @Sendable (SCNText) -> AppKit.NSBezierPath?", { $0.chamferProfile } as @MainActor @Sendable (SCNText) -> AppKit.NSBezierPath?, зависимости: ["AppKit"], главныйАктор: true)
        добавитьИзменение("SceneKit.SCNText.chamferProfile(SCNText,AppKit.NSBezierPath?) set", "Void", "{ $0.chamferProfile = $1 } as @MainActor @Sendable (inout SCNText, AppKit.NSBezierPath?) -> Void", { $0.chamferProfile = $1 } as @MainActor @Sendable (inout SCNText, AppKit.NSBezierPath?) -> Void, зависимости: ["AppKit"], главныйАктор: true)
        добавить("SceneKit.SCNView.backgroundColor(SCNView)", "AppKit.NSColor", "{ $0.backgroundColor } as @MainActor @Sendable (SCNView) -> AppKit.NSColor", { $0.backgroundColor } as @MainActor @Sendable (SCNView) -> AppKit.NSColor, зависимости: ["AppKit"], главныйАктор: true)
        добавитьИзменение("SceneKit.SCNView.backgroundColor(SCNView,AppKit.NSColor) set", "Void", "{ $0.backgroundColor = $1 } as @MainActor @Sendable (inout SCNView, AppKit.NSColor) -> Void", { $0.backgroundColor = $1 } as @MainActor @Sendable (inout SCNView, AppKit.NSColor) -> Void, зависимости: ["AppKit"], главныйАктор: true)
        добавить("SceneKit.SCNView.snapshot(SCNView)", "AppKit.NSImage", "{ $0.snapshot() } as @MainActor @Sendable (SCNView) -> AppKit.NSImage", { $0.snapshot() } as @MainActor @Sendable (SCNView) -> AppKit.NSImage, зависимости: ["AppKit"], главныйАктор: true)
    }
}
#endif
