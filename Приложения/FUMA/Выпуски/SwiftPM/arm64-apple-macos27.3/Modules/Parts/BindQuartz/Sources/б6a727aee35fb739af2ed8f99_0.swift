// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreImage
import Foundation
import Quartz

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б6a727aee35fb739af2ed8f99_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("Quartz.IKFilterUIView.filter(IKFilterUIView)", "CoreImage.CIFilter?", "{ $0.filter() } as @MainActor @Sendable (IKFilterUIView) -> CoreImage.CIFilter?", { $0.filter() } as @MainActor @Sendable (IKFilterUIView) -> CoreImage.CIFilter?, зависимости: ["CoreImage"], главныйАктор: true)
    }
}
#endif
