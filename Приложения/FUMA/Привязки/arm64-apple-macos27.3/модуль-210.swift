// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import CoreWLAN
import Darwin
import Foundation
import Security

extension КаталогAPI {
    mutating func модуль210() {
        часть0()
    }

    private mutating func часть0() {
        добавить("CoreWLAN.CWKeychainSetWiFiEAPIdentity(CWKeychainDomain,Foundation.Data,Security.SecIdentity?)", "Darwin.OSStatus", "CoreWLAN.CWKeychainSetWiFiEAPIdentity as @MainActor @Sendable (CWKeychainDomain, Foundation.Data, Security.SecIdentity?) -> Darwin.OSStatus", CoreWLAN.CWKeychainSetWiFiEAPIdentity as @MainActor @Sendable (CWKeychainDomain, Foundation.Data, Security.SecIdentity?) -> Darwin.OSStatus, зависимости: ["Darwin", "Security"], главныйАктор: true)
    }
}
