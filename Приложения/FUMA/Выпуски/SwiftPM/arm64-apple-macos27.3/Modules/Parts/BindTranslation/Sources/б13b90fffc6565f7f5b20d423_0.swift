// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import Translation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б13b90fffc6565f7f5b20d423_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("Translation.AttributeScopes.TranslationAttributes.SkipTranslationAttribute.inheritedByAddedText()", "Bool", "{ AttributeScopes.TranslationAttributes.SkipTranslationAttribute.inheritedByAddedText } as @Sendable () -> Bool", { AttributeScopes.TranslationAttributes.SkipTranslationAttribute.inheritedByAddedText } as @Sendable () -> Bool)
        добавить("Translation.AttributeScopes.TranslationAttributes.SkipTranslationAttribute.name()", "String", "{ AttributeScopes.TranslationAttributes.SkipTranslationAttribute.name } as @Sendable () -> String", { AttributeScopes.TranslationAttributes.SkipTranslationAttribute.name } as @Sendable () -> String)
        добавить("Translation.AttributeScopes.TranslationAttributes.decodingConfiguration()", "Foundation.AttributeScopeCodableConfiguration", "{ AttributeScopes.TranslationAttributes.decodingConfiguration } as @Sendable () -> Foundation.AttributeScopeCodableConfiguration", { AttributeScopes.TranslationAttributes.decodingConfiguration } as @Sendable () -> Foundation.AttributeScopeCodableConfiguration)
        добавить("Translation.AttributeScopes.TranslationAttributes.encodingConfiguration()", "Foundation.AttributeScopeCodableConfiguration", "{ AttributeScopes.TranslationAttributes.encodingConfiguration } as @Sendable () -> Foundation.AttributeScopeCodableConfiguration", { AttributeScopes.TranslationAttributes.encodingConfiguration } as @Sendable () -> Foundation.AttributeScopeCodableConfiguration)
        добавить("Translation.AttributeScopes.TranslationAttributes.skipsTranslation(AttributeScopes.TranslationAttributes)", "AttributeScopes.TranslationAttributes.SkipTranslationAttribute", "{ $0.skipsTranslation } as @MainActor @Sendable (AttributeScopes.TranslationAttributes) -> AttributeScopes.TranslationAttributes.SkipTranslationAttribute", { $0.skipsTranslation } as @MainActor @Sendable (AttributeScopes.TranslationAttributes) -> AttributeScopes.TranslationAttributes.SkipTranslationAttribute, главныйАктор: true)
    }
}
#endif
