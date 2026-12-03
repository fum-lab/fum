// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import TipKit

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б67eccde241c78f31d219a3af_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("TipKit.TipNSPopover.cornerRadius(TipNSPopover)", "CGFloat", "{ $0.cornerRadius } as @MainActor @Sendable (TipNSPopover) -> CGFloat", { $0.cornerRadius } as @MainActor @Sendable (TipNSPopover) -> CGFloat, главныйАктор: true)
        добавитьИзменение("TipKit.TipNSPopover.cornerRadius(TipNSPopover,CGFloat) set", "Void", "{ $0.cornerRadius = $1 } as @MainActor @Sendable (inout TipNSPopover, CGFloat) -> Void", { $0.cornerRadius = $1 } as @MainActor @Sendable (inout TipNSPopover, CGFloat) -> Void, главныйАктор: true)
        добавить("TipKit.TipNSPopover.imageSize(TipNSPopover)", "CGSize", "{ $0.imageSize } as @MainActor @Sendable (TipNSPopover) -> CGSize", { $0.imageSize } as @MainActor @Sendable (TipNSPopover) -> CGSize, главныйАктор: true)
        добавитьИзменение("TipKit.TipNSPopover.imageSize(TipNSPopover,CGSize) set", "Void", "{ $0.imageSize = $1 } as @MainActor @Sendable (inout TipNSPopover, CGSize) -> Void", { $0.imageSize = $1 } as @MainActor @Sendable (inout TipNSPopover, CGSize) -> Void, главныйАктор: true)
        добавить("TipKit.TipNSView.cornerRadius(TipNSView)", "CGFloat", "{ $0.cornerRadius } as @MainActor @Sendable (TipNSView) -> CGFloat", { $0.cornerRadius } as @MainActor @Sendable (TipNSView) -> CGFloat, главныйАктор: true)
        добавитьИзменение("TipKit.TipNSView.cornerRadius(TipNSView,CGFloat) set", "Void", "{ $0.cornerRadius = $1 } as @MainActor @Sendable (inout TipNSView, CGFloat) -> Void", { $0.cornerRadius = $1 } as @MainActor @Sendable (inout TipNSView, CGFloat) -> Void, главныйАктор: true)
        добавить("TipKit.TipNSView.imageSize(TipNSView)", "CGSize", "{ $0.imageSize } as @MainActor @Sendable (TipNSView) -> CGSize", { $0.imageSize } as @MainActor @Sendable (TipNSView) -> CGSize, главныйАктор: true)
        добавитьИзменение("TipKit.TipNSView.imageSize(TipNSView,CGSize) set", "Void", "{ $0.imageSize = $1 } as @MainActor @Sendable (inout TipNSView, CGSize) -> Void", { $0.imageSize = $1 } as @MainActor @Sendable (inout TipNSView, CGSize) -> Void, главныйАктор: true)
    }
}
#endif
