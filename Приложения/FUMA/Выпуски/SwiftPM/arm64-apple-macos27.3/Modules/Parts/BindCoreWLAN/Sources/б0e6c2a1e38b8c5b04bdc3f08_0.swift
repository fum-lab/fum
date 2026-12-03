// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreWLAN
import Darwin
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б0e6c2a1e38b8c5b04bdc3f08_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("CoreWLAN.CWKeychainDeleteWiFiEAPUsernameAndPassword(CWKeychainDomain,Foundation.Data)", "Darwin.OSStatus", "CoreWLAN.CWKeychainDeleteWiFiEAPUsernameAndPassword as @Sendable (CWKeychainDomain, Foundation.Data) -> Darwin.OSStatus", CoreWLAN.CWKeychainDeleteWiFiEAPUsernameAndPassword as @Sendable (CWKeychainDomain, Foundation.Data) -> Darwin.OSStatus, зависимости: ["Darwin"])
        добавить("CoreWLAN.CWKeychainDeleteWiFiPassword(CWKeychainDomain,Foundation.Data)", "Darwin.OSStatus", "CoreWLAN.CWKeychainDeleteWiFiPassword as @Sendable (CWKeychainDomain, Foundation.Data) -> Darwin.OSStatus", CoreWLAN.CWKeychainDeleteWiFiPassword as @Sendable (CWKeychainDomain, Foundation.Data) -> Darwin.OSStatus, зависимости: ["Darwin"])
        добавить("CoreWLAN.CWKeychainSetWiFiEAPUsernameAndPassword(CWKeychainDomain,Foundation.Data,String?,String?)", "Darwin.OSStatus", "CoreWLAN.CWKeychainSetWiFiEAPUsernameAndPassword as @Sendable (CWKeychainDomain, Foundation.Data, String?, String?) -> Darwin.OSStatus", CoreWLAN.CWKeychainSetWiFiEAPUsernameAndPassword as @Sendable (CWKeychainDomain, Foundation.Data, String?, String?) -> Darwin.OSStatus, зависимости: ["Darwin"])
        добавить("CoreWLAN.CWKeychainSetWiFiPassword(CWKeychainDomain,Foundation.Data,String)", "Darwin.OSStatus", "CoreWLAN.CWKeychainSetWiFiPassword as @Sendable (CWKeychainDomain, Foundation.Data, String) -> Darwin.OSStatus", CoreWLAN.CWKeychainSetWiFiPassword as @Sendable (CWKeychainDomain, Foundation.Data, String) -> Darwin.OSStatus, зависимости: ["Darwin"])
    }
}
#endif
