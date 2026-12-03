// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import xcselect

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бd8a2e9d7730232f3e88c9d78_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("xcselect.HostSDKPolicy.!=(HostSDKPolicy,HostSDKPolicy)", "Bool", "{ $0 != $1 } as @Sendable (HostSDKPolicy, HostSDKPolicy) -> Bool", { $0 != $1 } as @Sendable (HostSDKPolicy, HostSDKPolicy) -> Bool)
        добавить("xcselect.HostSDKPolicy.hashValue(HostSDKPolicy)", "Int", "{ $0.hashValue } as @Sendable (HostSDKPolicy) -> Int", { $0.hashValue } as @Sendable (HostSDKPolicy) -> Int)
        добавить("xcselect.HostSDKPolicy.init(rawValue:UInt32)", "HostSDKPolicy?", "{ HostSDKPolicy(rawValue: $0) } as @Sendable (UInt32) -> HostSDKPolicy?", { HostSDKPolicy(rawValue: $0) } as @Sendable (UInt32) -> HostSDKPolicy?)
        добавить("xcselect.HostSDKPolicy.latest()", "HostSDKPolicy", "{ HostSDKPolicy.latest } as @Sendable () -> HostSDKPolicy", { HostSDKPolicy.latest } as @Sendable () -> HostSDKPolicy)
        добавить("xcselect.HostSDKPolicy.matchingOnly()", "HostSDKPolicy", "{ HostSDKPolicy.matchingOnly } as @Sendable () -> HostSDKPolicy", { HostSDKPolicy.matchingOnly } as @Sendable () -> HostSDKPolicy)
        добавить("xcselect.HostSDKPolicy.matchingPreferred()", "HostSDKPolicy", "{ HostSDKPolicy.matchingPreferred } as @Sendable () -> HostSDKPolicy", { HostSDKPolicy.matchingPreferred } as @Sendable () -> HostSDKPolicy)
    }
}
#endif
