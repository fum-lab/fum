// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Accelerate
import CoreFoundation
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б66f57fe3584c305457e57935_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("Accelerate.vImageCVImageFormat_SetChromaSiting(vImageCVImageFormat,CoreFoundation.CFString)", "vImage_Error", "Accelerate.vImageCVImageFormat_SetChromaSiting as @MainActor @Sendable (vImageCVImageFormat, CoreFoundation.CFString) -> vImage_Error", Accelerate.vImageCVImageFormat_SetChromaSiting as @MainActor @Sendable (vImageCVImageFormat, CoreFoundation.CFString) -> vImage_Error, зависимости: ["CoreFoundation"], главныйАктор: true)
    }
}
#endif
