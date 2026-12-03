// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreWLAN
import Darwin
import Foundation
import Security

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б331ed699804a299acb4a9e08_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("CoreWLAN.CWKeychainSetWiFiEAPIdentity(CWKeychainDomain,Foundation.Data,Security.SecIdentity?)", "Darwin.OSStatus", "CoreWLAN.CWKeychainSetWiFiEAPIdentity as @MainActor @Sendable (CWKeychainDomain, Foundation.Data, Security.SecIdentity?) -> Darwin.OSStatus", CoreWLAN.CWKeychainSetWiFiEAPIdentity as @MainActor @Sendable (CWKeychainDomain, Foundation.Data, Security.SecIdentity?) -> Darwin.OSStatus, зависимости: ["Darwin", "Security"], главныйАктор: true)
    }
}
#endif
