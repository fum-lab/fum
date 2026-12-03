// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import networkext

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бadee9f0d3d178d6afd66cd07_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("networkext.NE_SOCKET_ATTRIBUTION_DEVELOPER() get", "ne_socket_attribution_t", "{ networkext.NE_SOCKET_ATTRIBUTION_DEVELOPER } as @Sendable () -> ne_socket_attribution_t", { networkext.NE_SOCKET_ATTRIBUTION_DEVELOPER } as @Sendable () -> ne_socket_attribution_t)
        добавить("networkext.NE_SOCKET_ATTRIBUTION_USER() get", "ne_socket_attribution_t", "{ networkext.NE_SOCKET_ATTRIBUTION_USER } as @Sendable () -> ne_socket_attribution_t", { networkext.NE_SOCKET_ATTRIBUTION_USER } as @Sendable () -> ne_socket_attribution_t)
        добавить("networkext.ne_socket_attribution_t.!=(ne_socket_attribution_t,ne_socket_attribution_t)", "Bool", "{ $0 != $1 } as @Sendable (ne_socket_attribution_t, ne_socket_attribution_t) -> Bool", { $0 != $1 } as @Sendable (ne_socket_attribution_t, ne_socket_attribution_t) -> Bool)
        добавить("networkext.ne_socket_attribution_t.hashValue(ne_socket_attribution_t)", "Int", "{ $0.hashValue } as @Sendable (ne_socket_attribution_t) -> Int", { $0.hashValue } as @Sendable (ne_socket_attribution_t) -> Int)
        добавить("networkext.ne_socket_attribution_t.init(UInt32)", "ne_socket_attribution_t", "{ ne_socket_attribution_t($0) } as @Sendable (UInt32) -> ne_socket_attribution_t", { ne_socket_attribution_t($0) } as @Sendable (UInt32) -> ne_socket_attribution_t)
        добавить("networkext.ne_socket_attribution_t.init(rawValue:UInt32)", "ne_socket_attribution_t", "{ ne_socket_attribution_t(rawValue: $0) } as @Sendable (UInt32) -> ne_socket_attribution_t", { ne_socket_attribution_t(rawValue: $0) } as @Sendable (UInt32) -> ne_socket_attribution_t)
        добавить("networkext.ne_socket_attribution_t.rawValue(ne_socket_attribution_t)", "UInt32", "{ $0.rawValue } as @Sendable (ne_socket_attribution_t) -> UInt32", { $0.rawValue } as @Sendable (ne_socket_attribution_t) -> UInt32)
        добавить("networkext.ne_socket_set_attribution(Int32,ne_socket_attribution_t)", "Int32", "networkext.ne_socket_set_attribution as @Sendable (Int32, ne_socket_attribution_t) -> Int32", networkext.ne_socket_set_attribution as @Sendable (Int32, ne_socket_attribution_t) -> Int32)
    }
}
#endif
