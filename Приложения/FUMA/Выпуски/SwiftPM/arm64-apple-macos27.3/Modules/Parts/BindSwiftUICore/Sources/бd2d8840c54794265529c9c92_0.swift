// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreGraphics
import Foundation
import SwiftUI

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бd2d8840c54794265529c9c92_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("SwiftUICore.Color.Resolved.cgColor(Color.Resolved)", "CoreGraphics.CGColor", "{ $0.cgColor } as @Sendable (Color.Resolved) -> CoreGraphics.CGColor", { $0.cgColor } as @Sendable (Color.Resolved) -> CoreGraphics.CGColor, импорт: "SwiftUI", зависимости: ["CoreGraphics"])
        добавить("SwiftUICore.Color.init(cgColor:CoreGraphics.CGColor)", "Color", "{ Color(cgColor: $0) } as @Sendable (CoreGraphics.CGColor) -> Color", { Color(cgColor: $0) } as @Sendable (CoreGraphics.CGColor) -> Color, импорт: "SwiftUI", зависимости: ["CoreGraphics"])
        добавить("SwiftUICore.Image.init(CoreGraphics.CGImage,scale:CGFloat,orientation:Image.Orientation,label:Text)", "Image", "{ Image($0, scale: $1, orientation: $2, label: $3) } as @Sendable (CoreGraphics.CGImage, CGFloat, Image.Orientation, Text) -> Image", { Image($0, scale: $1, orientation: $2, label: $3) } as @Sendable (CoreGraphics.CGImage, CGFloat, Image.Orientation, Text) -> Image, импорт: "SwiftUI", зависимости: ["CoreGraphics"])
        добавить("SwiftUICore.Image.init(decorative:CoreGraphics.CGImage,scale:CGFloat,orientation:Image.Orientation)", "Image", "{ Image(decorative: $0, scale: $1, orientation: $2) } as @Sendable (CoreGraphics.CGImage, CGFloat, Image.Orientation) -> Image", { Image(decorative: $0, scale: $1, orientation: $2) } as @Sendable (CoreGraphics.CGImage, CGFloat, Image.Orientation) -> Image, импорт: "SwiftUI", зависимости: ["CoreGraphics"])
        добавить("SwiftUICore.Path.cgPath(Path)", "CoreGraphics.CGPath", "{ $0.cgPath } as @MainActor @Sendable (Path) -> CoreGraphics.CGPath", { $0.cgPath } as @MainActor @Sendable (Path) -> CoreGraphics.CGPath, импорт: "SwiftUI", зависимости: ["CoreGraphics"], главныйАктор: true)
        добавить("SwiftUICore.Path.init(CoreGraphics.CGMutablePath)", "Path", "{ Path($0) } as @MainActor @Sendable (CoreGraphics.CGMutablePath) -> Path", { Path($0) } as @MainActor @Sendable (CoreGraphics.CGMutablePath) -> Path, импорт: "SwiftUI", зависимости: ["CoreGraphics"], главныйАктор: true)
        добавить("SwiftUICore.Path.init(CoreGraphics.CGPath)", "Path", "{ Path($0) } as @MainActor @Sendable (CoreGraphics.CGPath) -> Path", { Path($0) } as @MainActor @Sendable (CoreGraphics.CGPath) -> Path, импорт: "SwiftUI", зависимости: ["CoreGraphics"], главныйАктор: true)
    }
}
#endif
