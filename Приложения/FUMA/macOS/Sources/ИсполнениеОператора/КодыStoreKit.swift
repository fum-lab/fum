// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if compiler(>=6.4) && canImport(AccessoryAccess) && arch(arm64)
// Создано генератором фум-привязки из карточек API.
import Foundation
import StoreKit

extension КаталогAPI {
    @available(macOS 27.3, *)
    mutating func подключитьКодыStoreKit() {
        часть0()
    }

    @available(macOS 27.3, *)
    private mutating func часть0() {
        добавить("StoreKit.SKCloudServiceSetupAction.rawValue(SKCloudServiceSetupAction)", "String", "{ $0.rawValue } as @Sendable (SKCloudServiceSetupAction) -> String", { $0.rawValue } as @Sendable (SKCloudServiceSetupAction) -> String)
        добавить("StoreKit.SKCloudServiceSetupMessageIdentifier.rawValue(SKCloudServiceSetupMessageIdentifier)", "String", "{ $0.rawValue } as @Sendable (SKCloudServiceSetupMessageIdentifier) -> String", { $0.rawValue } as @Sendable (SKCloudServiceSetupMessageIdentifier) -> String)
        добавить("StoreKit.SKCloudServiceSetupOptionsKey.rawValue(SKCloudServiceSetupOptionsKey)", "String", "{ $0.rawValue } as @Sendable (SKCloudServiceSetupOptionsKey) -> String", { $0.rawValue } as @Sendable (SKCloudServiceSetupOptionsKey) -> String)
        добавить("StoreKit.SKError.Code.rawValue(SKError.Code)", "Int", "{ $0.rawValue } as @Sendable (SKError.Code) -> Int", { $0.rawValue } as @Sendable (SKError.Code) -> Int)
    }
}
#endif
