// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreData
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бfe458ce31d6b17b42c0635b8_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("CoreData.NSPersistentStore.StoreType.xml()", "NSPersistentStore.StoreType", "{ NSPersistentStore.StoreType.xml } as @MainActor @Sendable () -> NSPersistentStore.StoreType", { NSPersistentStore.StoreType.xml } as @MainActor @Sendable () -> NSPersistentStore.StoreType, главныйАктор: true)
        добавить("CoreData.NSValidateXMLStoreOption() get", "String", "{ CoreData.NSValidateXMLStoreOption } as @Sendable () -> String", { CoreData.NSValidateXMLStoreOption } as @Sendable () -> String)
        добавить("CoreData.NSXMLStoreType() get", "String", "{ CoreData.NSXMLStoreType } as @Sendable () -> String", { CoreData.NSXMLStoreType } as @Sendable () -> String)
    }
}
#endif
