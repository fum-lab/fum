// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import ApplicationServices
import CoreText
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бd81de5471209fced6e06b33a_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("ApplicationServices.ATSFlatDataFontSpecRawNameData.fontNameLanguage(ATSFlatDataFontSpecRawNameData)", "CoreText.FontLanguageCode", "{ $0.fontNameLanguage } as @Sendable (ATSFlatDataFontSpecRawNameData) -> CoreText.FontLanguageCode", { $0.fontNameLanguage } as @Sendable (ATSFlatDataFontSpecRawNameData) -> CoreText.FontLanguageCode, зависимости: ["CoreText"])
        добавить("ApplicationServices.ATSFlatDataFontSpecRawNameData.fontNamePlatform(ATSFlatDataFontSpecRawNameData)", "CoreText.FontPlatformCode", "{ $0.fontNamePlatform } as @Sendable (ATSFlatDataFontSpecRawNameData) -> CoreText.FontPlatformCode", { $0.fontNamePlatform } as @Sendable (ATSFlatDataFontSpecRawNameData) -> CoreText.FontPlatformCode, зависимости: ["CoreText"])
        добавить("ApplicationServices.ATSFlatDataFontSpecRawNameData.fontNameScript(ATSFlatDataFontSpecRawNameData)", "CoreText.FontScriptCode", "{ $0.fontNameScript } as @Sendable (ATSFlatDataFontSpecRawNameData) -> CoreText.FontScriptCode", { $0.fontNameScript } as @Sendable (ATSFlatDataFontSpecRawNameData) -> CoreText.FontScriptCode, зависимости: ["CoreText"])
        добавить("ApplicationServices.ATSFlatDataFontSpecRawNameData.fontNameType(ATSFlatDataFontSpecRawNameData)", "CoreText.FontNameCode", "{ $0.fontNameType } as @Sendable (ATSFlatDataFontSpecRawNameData) -> CoreText.FontNameCode", { $0.fontNameType } as @Sendable (ATSFlatDataFontSpecRawNameData) -> CoreText.FontNameCode, зависимости: ["CoreText"])
        добавить("ApplicationServices.ATSFlatDataFontSpecRawNameData.init(fontNameType:CoreText.FontNameCode,fontNamePlatform:CoreText.FontPlatformCode,fontNameScript:CoreText.FontScriptCode,fontNameLanguage:CoreText.FontLanguageCode,fontNameLength:UInt32)", "ATSFlatDataFontSpecRawNameData", "{ ATSFlatDataFontSpecRawNameData(fontNameType: $0, fontNamePlatform: $1, fontNameScript: $2, fontNameLanguage: $3, fontNameLength: $4) } as @Sendable (CoreText.FontNameCode, CoreText.FontPlatformCode, CoreText.FontScriptCode, CoreText.FontLanguageCode, UInt32) -> ATSFlatDataFontSpecRawNameData", { ATSFlatDataFontSpecRawNameData(fontNameType: $0, fontNamePlatform: $1, fontNameScript: $2, fontNameLanguage: $3, fontNameLength: $4) } as @Sendable (CoreText.FontNameCode, CoreText.FontPlatformCode, CoreText.FontScriptCode, CoreText.FontLanguageCode, UInt32) -> ATSFlatDataFontSpecRawNameData, зависимости: ["CoreText"])
        добавить("ApplicationServices.ATSJustWidthDeltaEntryOverride.growFlags(ATSJustWidthDeltaEntryOverride)", "CoreText.JustificationFlags", "{ $0.growFlags } as @Sendable (ATSJustWidthDeltaEntryOverride) -> CoreText.JustificationFlags", { $0.growFlags } as @Sendable (ATSJustWidthDeltaEntryOverride) -> CoreText.JustificationFlags, зависимости: ["CoreText"])
        добавить("ApplicationServices.ATSJustWidthDeltaEntryOverride.shrinkFlags(ATSJustWidthDeltaEntryOverride)", "CoreText.JustificationFlags", "{ $0.shrinkFlags } as @Sendable (ATSJustWidthDeltaEntryOverride) -> CoreText.JustificationFlags", { $0.shrinkFlags } as @Sendable (ATSJustWidthDeltaEntryOverride) -> CoreText.JustificationFlags, зависимости: ["CoreText"])
    }
}
#endif
