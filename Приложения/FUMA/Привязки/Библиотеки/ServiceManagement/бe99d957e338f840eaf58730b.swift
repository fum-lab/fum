// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import CoreFoundation
import Foundation
import ServiceManagement

extension КаталогAPI {
    mutating func бe99d957e338f840eaf58730b() {
        часть0()
    }

    private mutating func часть0() {
        добавить("ServiceManagement.kSMDomainSystemLaunchd() get", "CoreFoundation.CFString?", "{ ServiceManagement.kSMDomainSystemLaunchd } as @MainActor @Sendable () -> CoreFoundation.CFString?", { ServiceManagement.kSMDomainSystemLaunchd } as @MainActor @Sendable () -> CoreFoundation.CFString?, зависимости: ["CoreFoundation"], главныйАктор: true)
        добавить("ServiceManagement.kSMDomainUserLaunchd() get", "CoreFoundation.CFString?", "{ ServiceManagement.kSMDomainUserLaunchd } as @MainActor @Sendable () -> CoreFoundation.CFString?", { ServiceManagement.kSMDomainUserLaunchd } as @MainActor @Sendable () -> CoreFoundation.CFString?, зависимости: ["CoreFoundation"], главныйАктор: true)
    }
}
