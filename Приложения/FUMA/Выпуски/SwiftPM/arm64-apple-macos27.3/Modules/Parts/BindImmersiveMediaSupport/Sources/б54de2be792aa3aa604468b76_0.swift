// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreMedia
import Foundation
import ImmersiveMediaSupport

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б54de2be792aa3aa604468b76_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("ImmersiveMediaSupport.ParametricImmersiveAssetInfo.requiredFormatDescription(ParametricImmersiveAssetInfo)", "CoreMedia.CMFormatDescription?", "{ $0.requiredFormatDescription } as @MainActor @Sendable (ParametricImmersiveAssetInfo) -> CoreMedia.CMFormatDescription?", { $0.requiredFormatDescription } as @MainActor @Sendable (ParametricImmersiveAssetInfo) -> CoreMedia.CMFormatDescription?, зависимости: ["CoreMedia"], главныйАктор: true)
    }
}
#endif
