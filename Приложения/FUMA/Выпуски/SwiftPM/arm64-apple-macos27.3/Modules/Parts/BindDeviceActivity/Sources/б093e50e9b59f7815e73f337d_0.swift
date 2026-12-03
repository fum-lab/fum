// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import DeviceActivity
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б093e50e9b59f7815e73f337d_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("DeviceActivity.DeviceActivityAuthorization.authorizedClientIdentifiers()", "[String]", "{ DeviceActivityAuthorization.authorizedClientIdentifiers } as @Sendable () -> [String]", { DeviceActivityAuthorization.authorizedClientIdentifiers } as @Sendable () -> [String])
        добавить("DeviceActivity.DeviceActivityAuthorization.init()", "DeviceActivityAuthorization", "{ DeviceActivityAuthorization() } as @MainActor @Sendable () -> DeviceActivityAuthorization", { DeviceActivityAuthorization() } as @MainActor @Sendable () -> DeviceActivityAuthorization, главныйАктор: true)
        добавить("DeviceActivity.DeviceActivityAuthorization.isAuthorized()", "Bool", "{ DeviceActivityAuthorization.isAuthorized } as @Sendable () -> Bool", { DeviceActivityAuthorization.isAuthorized } as @Sendable () -> Bool)
        добавить("DeviceActivity.DeviceActivityAuthorization.isAuthorized(String)", "Bool", "{ DeviceActivityAuthorization.isAuthorized($0) } as @Sendable (String) -> Bool", { DeviceActivityAuthorization.isAuthorized($0) } as @Sendable (String) -> Bool)
        добавить("DeviceActivity.DeviceActivityAuthorization.isOverridden()", "Bool", "{ DeviceActivityAuthorization.isOverridden } as @Sendable () -> Bool", { DeviceActivityAuthorization.isOverridden } as @Sendable () -> Bool)
        добавить("DeviceActivity.DeviceActivityAuthorization.isOverridden(Bool) set", "Void", "{ DeviceActivityAuthorization.isOverridden = $0 } as @Sendable (Bool) -> Void", { DeviceActivityAuthorization.isOverridden = $0 } as @Sendable (Bool) -> Void)
        добавить("DeviceActivity.DeviceActivityAuthorization.sharingEnabled()", "Bool", "{ DeviceActivityAuthorization.sharingEnabled } as @Sendable () -> Bool", { DeviceActivityAuthorization.sharingEnabled } as @Sendable () -> Bool)
    }
}
#endif
