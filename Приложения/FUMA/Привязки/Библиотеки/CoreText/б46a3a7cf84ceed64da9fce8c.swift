// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import CoreFoundation
import CoreText
import Foundation

extension КаталогAPI {
    mutating func б46a3a7cf84ceed64da9fce8c() {
        часть0()
    }

    private mutating func часть0() {
        добавить("CoreText.CTFontManagerCopyRegisteredFontDescriptors(CTFontManagerScope,Bool)", "CoreFoundation.CFArray", "CoreText.CTFontManagerCopyRegisteredFontDescriptors as @MainActor @Sendable (CTFontManagerScope, Bool) -> CoreFoundation.CFArray", CoreText.CTFontManagerCopyRegisteredFontDescriptors as @MainActor @Sendable (CTFontManagerScope, Bool) -> CoreFoundation.CFArray, зависимости: ["CoreFoundation"], главныйАктор: true)
        добавить("CoreText.kCTFontManagerErrorFontAssetNameKey() get", "CoreFoundation.CFString", "{ CoreText.kCTFontManagerErrorFontAssetNameKey } as @MainActor @Sendable () -> CoreFoundation.CFString", { CoreText.kCTFontManagerErrorFontAssetNameKey } as @MainActor @Sendable () -> CoreFoundation.CFString, зависимости: ["CoreFoundation"], главныйАктор: true)
        добавить("CoreText.kCTFontManagerErrorFontDescriptorsKey() get", "CoreFoundation.CFString", "{ CoreText.kCTFontManagerErrorFontDescriptorsKey } as @MainActor @Sendable () -> CoreFoundation.CFString", { CoreText.kCTFontManagerErrorFontDescriptorsKey } as @MainActor @Sendable () -> CoreFoundation.CFString, зависимости: ["CoreFoundation"], главныйАктор: true)
        добавить("CoreText.kCTFontRegistrationUserInfoAttribute() get", "CoreFoundation.CFString", "{ CoreText.kCTFontRegistrationUserInfoAttribute } as @MainActor @Sendable () -> CoreFoundation.CFString", { CoreText.kCTFontRegistrationUserInfoAttribute } as @MainActor @Sendable () -> CoreFoundation.CFString, зависимости: ["CoreFoundation"], главныйАктор: true)
    }
}
