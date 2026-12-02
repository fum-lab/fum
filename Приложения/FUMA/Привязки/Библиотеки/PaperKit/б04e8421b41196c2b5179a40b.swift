// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import AppKit
import Foundation
import PaperKit

extension КаталогAPI {
    mutating func б04e8421b41196c2b5179a40b() {
        часть0()
    }

    private mutating func часть0() {
        добавить("PaperKit.MarkupAdornment.ImageConfiguration.image(AppKit.NSImage,alignmentAnchor:CGPoint)", "MarkupAdornment.ImageConfiguration", "{ MarkupAdornment.ImageConfiguration.image($0, alignmentAnchor: $1) } as @Sendable (AppKit.NSImage, CGPoint) -> MarkupAdornment.ImageConfiguration", { MarkupAdornment.ImageConfiguration.image($0, alignmentAnchor: $1) } as @Sendable (AppKit.NSImage, CGPoint) -> MarkupAdornment.ImageConfiguration, зависимости: ["AppKit"])
        добавить("PaperKit.MarkupAdornment.ImageConfiguration.systemImage(String,tint:AppKit.NSColor,size:CGSize?,alignmentAnchor:CGPoint)", "MarkupAdornment.ImageConfiguration", "{ MarkupAdornment.ImageConfiguration.systemImage($0, tint: $1, size: $2, alignmentAnchor: $3) } as @Sendable (String, AppKit.NSColor, CGSize?, CGPoint) -> MarkupAdornment.ImageConfiguration", { MarkupAdornment.ImageConfiguration.systemImage($0, tint: $1, size: $2, alignmentAnchor: $3) } as @Sendable (String, AppKit.NSColor, CGSize?, CGPoint) -> MarkupAdornment.ImageConfiguration, зависимости: ["AppKit"])
        добавить("PaperKit.PaperMarkupViewController.contentView(PaperMarkupViewController)", "AppKit.NSView?", "{ $0.contentView } as @MainActor @Sendable (PaperMarkupViewController) -> AppKit.NSView?", { $0.contentView } as @MainActor @Sendable (PaperMarkupViewController) -> AppKit.NSView?, зависимости: ["AppKit"], главныйАктор: true)
        добавитьИзменение("PaperKit.PaperMarkupViewController.contentView(PaperMarkupViewController,AppKit.NSView?) set", "Void", "{ $0.contentView = $1 } as @MainActor @Sendable (inout PaperMarkupViewController, AppKit.NSView?) -> Void", { $0.contentView = $1 } as @MainActor @Sendable (inout PaperMarkupViewController, AppKit.NSView?) -> Void, зависимости: ["AppKit"], главныйАктор: true)
    }
}
