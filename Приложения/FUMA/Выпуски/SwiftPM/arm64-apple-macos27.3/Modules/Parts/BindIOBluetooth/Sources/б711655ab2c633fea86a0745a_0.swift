// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreFoundation
import Foundation
import IOBluetooth

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б711655ab2c633fea86a0745a_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("IOBluetooth.OBEXAddCountHeader(UInt32,CoreFoundation.CFMutableDictionary)", "OBEXError", "IOBluetooth.OBEXAddCountHeader as @MainActor @Sendable (UInt32, CoreFoundation.CFMutableDictionary) -> OBEXError", IOBluetooth.OBEXAddCountHeader as @MainActor @Sendable (UInt32, CoreFoundation.CFMutableDictionary) -> OBEXError, зависимости: ["CoreFoundation"], главныйАктор: true)
        добавить("IOBluetooth.OBEXAddDescriptionHeader(CoreFoundation.CFString,CoreFoundation.CFMutableDictionary)", "OBEXError", "IOBluetooth.OBEXAddDescriptionHeader as @MainActor @Sendable (CoreFoundation.CFString, CoreFoundation.CFMutableDictionary) -> OBEXError", IOBluetooth.OBEXAddDescriptionHeader as @MainActor @Sendable (CoreFoundation.CFString, CoreFoundation.CFMutableDictionary) -> OBEXError, зависимости: ["CoreFoundation"], главныйАктор: true)
        добавить("IOBluetooth.OBEXAddLengthHeader(UInt32,CoreFoundation.CFMutableDictionary)", "OBEXError", "IOBluetooth.OBEXAddLengthHeader as @MainActor @Sendable (UInt32, CoreFoundation.CFMutableDictionary) -> OBEXError", IOBluetooth.OBEXAddLengthHeader as @MainActor @Sendable (UInt32, CoreFoundation.CFMutableDictionary) -> OBEXError, зависимости: ["CoreFoundation"], главныйАктор: true)
        добавить("IOBluetooth.OBEXAddNameHeader(CoreFoundation.CFString,CoreFoundation.CFMutableDictionary)", "OBEXError", "IOBluetooth.OBEXAddNameHeader as @MainActor @Sendable (CoreFoundation.CFString, CoreFoundation.CFMutableDictionary) -> OBEXError", IOBluetooth.OBEXAddNameHeader as @MainActor @Sendable (CoreFoundation.CFString, CoreFoundation.CFMutableDictionary) -> OBEXError, зависимости: ["CoreFoundation"], главныйАктор: true)
        добавить("IOBluetooth.OBEXAddTime4ByteHeader(UInt32,CoreFoundation.CFMutableDictionary)", "OBEXError", "IOBluetooth.OBEXAddTime4ByteHeader as @MainActor @Sendable (UInt32, CoreFoundation.CFMutableDictionary) -> OBEXError", IOBluetooth.OBEXAddTime4ByteHeader as @MainActor @Sendable (UInt32, CoreFoundation.CFMutableDictionary) -> OBEXError, зависимости: ["CoreFoundation"], главныйАктор: true)
        добавить("IOBluetooth.OBEXAddTypeHeader(CoreFoundation.CFString,CoreFoundation.CFMutableDictionary)", "OBEXError", "IOBluetooth.OBEXAddTypeHeader as @MainActor @Sendable (CoreFoundation.CFString, CoreFoundation.CFMutableDictionary) -> OBEXError", IOBluetooth.OBEXAddTypeHeader as @MainActor @Sendable (CoreFoundation.CFString, CoreFoundation.CFMutableDictionary) -> OBEXError, зависимости: ["CoreFoundation"], главныйАктор: true)
    }
}
#endif
