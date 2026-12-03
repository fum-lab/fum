// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Carbon
import CoreFoundation
import Darwin
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б5d19ebb0baef879500ffa863_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("Carbon.AHGotoPage(CoreFoundation.CFString,CoreFoundation.CFString,CoreFoundation.CFString)", "Darwin.OSStatus", "Carbon.AHGotoPage as @MainActor @Sendable (CoreFoundation.CFString, CoreFoundation.CFString, CoreFoundation.CFString) -> Darwin.OSStatus", Carbon.AHGotoPage as @MainActor @Sendable (CoreFoundation.CFString, CoreFoundation.CFString, CoreFoundation.CFString) -> Darwin.OSStatus, зависимости: ["CoreFoundation", "Darwin"], главныйАктор: true)
        добавить("Carbon.AHLookupAnchor(CoreFoundation.CFString,CoreFoundation.CFString)", "Darwin.OSStatus", "Carbon.AHLookupAnchor as @MainActor @Sendable (CoreFoundation.CFString, CoreFoundation.CFString) -> Darwin.OSStatus", Carbon.AHLookupAnchor as @MainActor @Sendable (CoreFoundation.CFString, CoreFoundation.CFString) -> Darwin.OSStatus, зависимости: ["CoreFoundation", "Darwin"], главныйАктор: true)
        добавить("Carbon.AHRegisterHelpBookWithURL(CoreFoundation.CFURL)", "Darwin.OSStatus", "Carbon.AHRegisterHelpBookWithURL as @MainActor @Sendable (CoreFoundation.CFURL) -> Darwin.OSStatus", Carbon.AHRegisterHelpBookWithURL as @MainActor @Sendable (CoreFoundation.CFURL) -> Darwin.OSStatus, зависимости: ["CoreFoundation", "Darwin"], главныйАктор: true)
        добавить("Carbon.AHSearch(CoreFoundation.CFString,CoreFoundation.CFString)", "Darwin.OSStatus", "Carbon.AHSearch as @MainActor @Sendable (CoreFoundation.CFString, CoreFoundation.CFString) -> Darwin.OSStatus", Carbon.AHSearch as @MainActor @Sendable (CoreFoundation.CFString, CoreFoundation.CFString) -> Darwin.OSStatus, зависимости: ["CoreFoundation", "Darwin"], главныйАктор: true)
        добавить("Carbon.FCAddFontDescriptorToCollection(FCFontDescriptor,CoreFoundation.CFString)", "Darwin.OSStatus", "Carbon.FCAddFontDescriptorToCollection as @MainActor @Sendable (FCFontDescriptor, CoreFoundation.CFString) -> Darwin.OSStatus", Carbon.FCAddFontDescriptorToCollection as @MainActor @Sendable (FCFontDescriptor, CoreFoundation.CFString) -> Darwin.OSStatus, зависимости: ["CoreFoundation", "Darwin"], главныйАктор: true)
        добавить("Carbon.FCRemoveCollection(CoreFoundation.CFString)", "Darwin.OSStatus", "Carbon.FCRemoveCollection as @MainActor @Sendable (CoreFoundation.CFString) -> Darwin.OSStatus", Carbon.FCRemoveCollection as @MainActor @Sendable (CoreFoundation.CFString) -> Darwin.OSStatus, зависимости: ["CoreFoundation", "Darwin"], главныйАктор: true)
        добавить("Carbon.FCRemoveFontDescriptorFromCollection(FCFontDescriptor,CoreFoundation.CFString)", "Darwin.OSStatus", "Carbon.FCRemoveFontDescriptorFromCollection as @MainActor @Sendable (FCFontDescriptor, CoreFoundation.CFString) -> Darwin.OSStatus", Carbon.FCRemoveFontDescriptorFromCollection as @MainActor @Sendable (FCFontDescriptor, CoreFoundation.CFString) -> Darwin.OSStatus, зависимости: ["CoreFoundation", "Darwin"], главныйАктор: true)
        добавить("Carbon.TISRegisterInputSource(CoreFoundation.CFURL)", "Darwin.OSStatus", "Carbon.TISRegisterInputSource as @MainActor @Sendable (CoreFoundation.CFURL) -> Darwin.OSStatus", Carbon.TISRegisterInputSource as @MainActor @Sendable (CoreFoundation.CFURL) -> Darwin.OSStatus, зависимости: ["CoreFoundation", "Darwin"], главныйАктор: true)
    }
}
#endif
