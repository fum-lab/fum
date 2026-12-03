// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if compiler(>=6.4) && canImport(AccessoryAccess) && arch(arm64)
// Создано генератором фум-привязки из карточек API.
import ApplicationServices
import CoreFoundation
import Foundation

extension КаталогAPI {
    @available(macOS 27.3, *)
    mutating func подключитьКодыApplicationServices() {
        часть0()
    }

    @available(macOS 27.3, *)
    private mutating func часть0() {
        добавить("ApplicationServices.AXCopyMultipleAttributeOptions.rawValue(AXCopyMultipleAttributeOptions)", "UInt32", "{ $0.rawValue } as @Sendable (AXCopyMultipleAttributeOptions) -> UInt32", { $0.rawValue } as @Sendable (AXCopyMultipleAttributeOptions) -> UInt32)
        добавить("ApplicationServices.AXError.rawValue(AXError)", "Int32", "{ $0.rawValue } as @Sendable (AXError) -> Int32", { $0.rawValue } as @Sendable (AXError) -> Int32)
        добавить("ApplicationServices.AXMenuItemModifiers.rawValue(AXMenuItemModifiers)", "UInt32", "{ $0.rawValue } as @Sendable (AXMenuItemModifiers) -> UInt32", { $0.rawValue } as @Sendable (AXMenuItemModifiers) -> UInt32)
        добавить("ApplicationServices.AXPriority.rawValue(AXPriority)", "Int", "{ $0.rawValue } as @Sendable (AXPriority) -> Int", { $0.rawValue } as @Sendable (AXPriority) -> Int)
        добавить("ApplicationServices.AXUnderlineStyle.rawValue(AXUnderlineStyle)", "UInt32", "{ $0.rawValue } as @Sendable (AXUnderlineStyle) -> UInt32", { $0.rawValue } as @Sendable (AXUnderlineStyle) -> UInt32)
        добавить("ApplicationServices.AXValueType.rawValue(AXValueType)", "UInt32", "{ $0.rawValue } as @Sendable (AXValueType) -> UInt32", { $0.rawValue } as @Sendable (AXValueType) -> UInt32)
    }
}
#endif
