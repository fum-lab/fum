// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if compiler(>=6.4) && canImport(AccessoryAccess) && arch(arm64)
// Создано генератором фум-привязки из карточек API.
import Foundation
import SystemConfiguration

extension КаталогAPI {
    @available(macOS 27.3, *)
    mutating func подключитьКодыSystemConfiguration() {
        часть0()
    }

    @available(macOS 27.3, *)
    private mutating func часть0() {
        добавить("SystemConfiguration.SCNetworkConnectionPPPStatus.rawValue(SCNetworkConnectionPPPStatus)", "Int32", "{ $0.rawValue } as @Sendable (SCNetworkConnectionPPPStatus) -> Int32", { $0.rawValue } as @Sendable (SCNetworkConnectionPPPStatus) -> Int32)
        добавить("SystemConfiguration.SCNetworkConnectionStatus.rawValue(SCNetworkConnectionStatus)", "Int32", "{ $0.rawValue } as @Sendable (SCNetworkConnectionStatus) -> Int32", { $0.rawValue } as @Sendable (SCNetworkConnectionStatus) -> Int32)
        добавить("SystemConfiguration.SCNetworkReachabilityFlags.rawValue(SCNetworkReachabilityFlags)", "UInt32", "{ $0.rawValue } as @Sendable (SCNetworkReachabilityFlags) -> UInt32", { $0.rawValue } as @Sendable (SCNetworkReachabilityFlags) -> UInt32)
        добавить("SystemConfiguration.SCPreferencesNotification.rawValue(SCPreferencesNotification)", "UInt32", "{ $0.rawValue } as @Sendable (SCPreferencesNotification) -> UInt32", { $0.rawValue } as @Sendable (SCPreferencesNotification) -> UInt32)
    }
}
#endif
