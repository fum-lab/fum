// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreFoundation
import Foundation
import OpenDirectory

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б1150adddc439d34e5ea08af3_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("OpenDirectory.ODContextGetTypeID()", "CoreFoundation.CFTypeID", "OpenDirectory.ODContextGetTypeID as @Sendable () -> CoreFoundation.CFTypeID", OpenDirectory.ODContextGetTypeID as @Sendable () -> CoreFoundation.CFTypeID, зависимости: ["CoreFoundation"])
        добавить("OpenDirectory.ODNodeGetTypeID()", "CoreFoundation.CFTypeID", "OpenDirectory.ODNodeGetTypeID as @Sendable () -> CoreFoundation.CFTypeID", OpenDirectory.ODNodeGetTypeID as @Sendable () -> CoreFoundation.CFTypeID, зависимости: ["CoreFoundation"])
        добавить("OpenDirectory.ODQueryGetTypeID()", "CoreFoundation.CFTypeID", "OpenDirectory.ODQueryGetTypeID as @Sendable () -> CoreFoundation.CFTypeID", OpenDirectory.ODQueryGetTypeID as @Sendable () -> CoreFoundation.CFTypeID, зависимости: ["CoreFoundation"])
        добавить("OpenDirectory.ODQueryScheduleWithRunLoop(ODQueryRef,CoreFoundation.CFRunLoop,CoreFoundation.CFString)", "Void", "OpenDirectory.ODQueryScheduleWithRunLoop as @MainActor @Sendable (ODQueryRef, CoreFoundation.CFRunLoop, CoreFoundation.CFString) -> Void", OpenDirectory.ODQueryScheduleWithRunLoop as @MainActor @Sendable (ODQueryRef, CoreFoundation.CFRunLoop, CoreFoundation.CFString) -> Void, зависимости: ["CoreFoundation"], главныйАктор: true)
        добавить("OpenDirectory.ODQueryUnscheduleFromRunLoop(ODQueryRef,CoreFoundation.CFRunLoop,CoreFoundation.CFString)", "Void", "OpenDirectory.ODQueryUnscheduleFromRunLoop as @MainActor @Sendable (ODQueryRef, CoreFoundation.CFRunLoop, CoreFoundation.CFString) -> Void", OpenDirectory.ODQueryUnscheduleFromRunLoop as @MainActor @Sendable (ODQueryRef, CoreFoundation.CFRunLoop, CoreFoundation.CFString) -> Void, зависимости: ["CoreFoundation"], главныйАктор: true)
        добавить("OpenDirectory.ODRecordGetTypeID()", "CoreFoundation.CFTypeID", "OpenDirectory.ODRecordGetTypeID as @Sendable () -> CoreFoundation.CFTypeID", OpenDirectory.ODRecordGetTypeID as @Sendable () -> CoreFoundation.CFTypeID, зависимости: ["CoreFoundation"])
        добавить("OpenDirectory.ODSessionGetTypeID()", "CoreFoundation.CFTypeID", "OpenDirectory.ODSessionGetTypeID as @Sendable () -> CoreFoundation.CFTypeID", OpenDirectory.ODSessionGetTypeID as @Sendable () -> CoreFoundation.CFTypeID, зависимости: ["CoreFoundation"])
        добавить("OpenDirectory.kODErrorDomainFramework() get", "CoreFoundation.CFString?", "{ OpenDirectory.kODErrorDomainFramework } as @MainActor @Sendable () -> CoreFoundation.CFString?", { OpenDirectory.kODErrorDomainFramework } as @MainActor @Sendable () -> CoreFoundation.CFString?, зависимости: ["CoreFoundation"], главныйАктор: true)
        добавить("OpenDirectory.kODModuleConfigOptionConnectionIdleDisconnect() get", "CoreFoundation.CFString?", "{ OpenDirectory.kODModuleConfigOptionConnectionIdleDisconnect } as @MainActor @Sendable () -> CoreFoundation.CFString?", { OpenDirectory.kODModuleConfigOptionConnectionIdleDisconnect } as @MainActor @Sendable () -> CoreFoundation.CFString?, зависимости: ["CoreFoundation"], главныйАктор: true)
        добавить("OpenDirectory.kODModuleConfigOptionConnectionSetupTimeout() get", "CoreFoundation.CFString?", "{ OpenDirectory.kODModuleConfigOptionConnectionSetupTimeout } as @MainActor @Sendable () -> CoreFoundation.CFString?", { OpenDirectory.kODModuleConfigOptionConnectionSetupTimeout } as @MainActor @Sendable () -> CoreFoundation.CFString?, зависимости: ["CoreFoundation"], главныйАктор: true)
        добавить("OpenDirectory.kODModuleConfigOptionManInTheMiddle() get", "CoreFoundation.CFString?", "{ OpenDirectory.kODModuleConfigOptionManInTheMiddle } as @MainActor @Sendable () -> CoreFoundation.CFString?", { OpenDirectory.kODModuleConfigOptionManInTheMiddle } as @MainActor @Sendable () -> CoreFoundation.CFString?, зависимости: ["CoreFoundation"], главныйАктор: true)
        добавить("OpenDirectory.kODModuleConfigOptionPacketEncryption() get", "CoreFoundation.CFString?", "{ OpenDirectory.kODModuleConfigOptionPacketEncryption } as @MainActor @Sendable () -> CoreFoundation.CFString?", { OpenDirectory.kODModuleConfigOptionPacketEncryption } as @MainActor @Sendable () -> CoreFoundation.CFString?, зависимости: ["CoreFoundation"], главныйАктор: true)
        добавить("OpenDirectory.kODModuleConfigOptionPacketSigning() get", "CoreFoundation.CFString?", "{ OpenDirectory.kODModuleConfigOptionPacketSigning } as @MainActor @Sendable () -> CoreFoundation.CFString?", { OpenDirectory.kODModuleConfigOptionPacketSigning } as @MainActor @Sendable () -> CoreFoundation.CFString?, зависимости: ["CoreFoundation"], главныйАктор: true)
        добавить("OpenDirectory.kODModuleConfigOptionQueryTimeout() get", "CoreFoundation.CFString?", "{ OpenDirectory.kODModuleConfigOptionQueryTimeout } as @MainActor @Sendable () -> CoreFoundation.CFString?", { OpenDirectory.kODModuleConfigOptionQueryTimeout } as @MainActor @Sendable () -> CoreFoundation.CFString?, зависимости: ["CoreFoundation"], главныйАктор: true)
        добавить("OpenDirectory.kODNodeOptionsQuerySkippedSubnode() get", "CoreFoundation.CFString?", "{ OpenDirectory.kODNodeOptionsQuerySkippedSubnode } as @MainActor @Sendable () -> CoreFoundation.CFString?", { OpenDirectory.kODNodeOptionsQuerySkippedSubnode } as @MainActor @Sendable () -> CoreFoundation.CFString?, зависимости: ["CoreFoundation"], главныйАктор: true)
        добавить("OpenDirectory.kODSessionProxyAddress() get", "CoreFoundation.CFString?", "{ OpenDirectory.kODSessionProxyAddress } as @MainActor @Sendable () -> CoreFoundation.CFString?", { OpenDirectory.kODSessionProxyAddress } as @MainActor @Sendable () -> CoreFoundation.CFString?, зависимости: ["CoreFoundation"], главныйАктор: true)
        добавить("OpenDirectory.kODSessionProxyPassword() get", "CoreFoundation.CFString?", "{ OpenDirectory.kODSessionProxyPassword } as @MainActor @Sendable () -> CoreFoundation.CFString?", { OpenDirectory.kODSessionProxyPassword } as @MainActor @Sendable () -> CoreFoundation.CFString?, зависимости: ["CoreFoundation"], главныйАктор: true)
        добавить("OpenDirectory.kODSessionProxyPort() get", "CoreFoundation.CFString?", "{ OpenDirectory.kODSessionProxyPort } as @MainActor @Sendable () -> CoreFoundation.CFString?", { OpenDirectory.kODSessionProxyPort } as @MainActor @Sendable () -> CoreFoundation.CFString?, зависимости: ["CoreFoundation"], главныйАктор: true)
        добавить("OpenDirectory.kODSessionProxyUsername() get", "CoreFoundation.CFString?", "{ OpenDirectory.kODSessionProxyUsername } as @MainActor @Sendable () -> CoreFoundation.CFString?", { OpenDirectory.kODSessionProxyUsername } as @MainActor @Sendable () -> CoreFoundation.CFString?, зависимости: ["CoreFoundation"], главныйАктор: true)
    }
}
#endif
