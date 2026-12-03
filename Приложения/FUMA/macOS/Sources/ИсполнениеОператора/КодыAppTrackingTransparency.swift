// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if compiler(>=6.4) && canImport(AccessoryAccess) && arch(arm64)
// Создано генератором фум-привязки из карточек API.
import AppTrackingTransparency
import Foundation

extension КаталогAPI {
    @available(macOS 27.3, *)
    mutating func подключитьКодыAppTrackingTransparency() {
        часть0()
    }

    @available(macOS 27.3, *)
    private mutating func часть0() {
        добавить("AppTrackingTransparency.ATTrackingManager.AuthorizationStatus.rawValue(ATTrackingManager.AuthorizationStatus)", "UInt", "{ $0.rawValue } as @Sendable (ATTrackingManager.AuthorizationStatus) -> UInt", { $0.rawValue } as @Sendable (ATTrackingManager.AuthorizationStatus) -> UInt)
    }
}
#endif
