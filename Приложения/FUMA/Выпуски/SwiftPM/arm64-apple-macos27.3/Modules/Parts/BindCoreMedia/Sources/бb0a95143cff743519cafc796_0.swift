// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreFoundation
import CoreMedia
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бb0a95143cff743519cafc796_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("CoreMedia.CMFormatDescription.Extensions.Value.HeroEye.init(rawValue:CoreFoundation.CFString)", "CMFormatDescription.Extensions.Value.HeroEye", "{ CMFormatDescription.Extensions.Value.HeroEye(rawValue: $0) } as @MainActor @Sendable (CoreFoundation.CFString) -> CMFormatDescription.Extensions.Value.HeroEye", { CMFormatDescription.Extensions.Value.HeroEye(rawValue: $0) } as @MainActor @Sendable (CoreFoundation.CFString) -> CMFormatDescription.Extensions.Value.HeroEye, зависимости: ["CoreFoundation"], главныйАктор: true)
        добавить("CoreMedia.CMFormatDescription.Extensions.Value.HeroEye.rawValue(CMFormatDescription.Extensions.Value.HeroEye)", "CoreFoundation.CFString", "{ $0.rawValue } as @MainActor @Sendable (CMFormatDescription.Extensions.Value.HeroEye) -> CoreFoundation.CFString", { $0.rawValue } as @MainActor @Sendable (CMFormatDescription.Extensions.Value.HeroEye) -> CoreFoundation.CFString, зависимости: ["CoreFoundation"], главныйАктор: true)
    }
}
#endif
