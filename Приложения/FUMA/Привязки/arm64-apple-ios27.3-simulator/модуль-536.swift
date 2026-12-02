// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import PushKit

extension КаталогAPI {
    mutating func модуль536() {
        часть0()
    }

    private mutating func часть0() {
        добавить("PushKit.PKPushCredentials.token(PKPushCredentials)", "Foundation.Data", "{ $0.token } as @MainActor @Sendable (PKPushCredentials) -> Foundation.Data", { $0.token } as @MainActor @Sendable (PKPushCredentials) -> Foundation.Data, главныйАктор: true)
        добавить("PushKit.PKPushCredentials.type(PKPushCredentials)", "PKPushType", "{ $0.type } as @MainActor @Sendable (PKPushCredentials) -> PKPushType", { $0.type } as @MainActor @Sendable (PKPushCredentials) -> PKPushType, главныйАктор: true)
        добавить("PushKit.PKPushPayload.type(PKPushPayload)", "PKPushType", "{ $0.type } as @MainActor @Sendable (PKPushPayload) -> PKPushType", { $0.type } as @MainActor @Sendable (PKPushPayload) -> PKPushType, главныйАктор: true)
        добавить("PushKit.PKPushRegistry.desiredPushTypes(PKPushRegistry)", "Set<PKPushType>?", "{ $0.desiredPushTypes } as @MainActor @Sendable (PKPushRegistry) -> Set<PKPushType>?", { $0.desiredPushTypes } as @MainActor @Sendable (PKPushRegistry) -> Set<PKPushType>?, главныйАктор: true)
        добавитьИзменение("PushKit.PKPushRegistry.desiredPushTypes(PKPushRegistry,Set<PKPushType>?) set", "Void", "{ $0.desiredPushTypes = $1 } as @MainActor @Sendable (inout PKPushRegistry, Set<PKPushType>?) -> Void", { $0.desiredPushTypes = $1 } as @MainActor @Sendable (inout PKPushRegistry, Set<PKPushType>?) -> Void, главныйАктор: true)
        добавить("PushKit.PKPushRegistry.pushToken(PKPushRegistry,PKPushType)", "Foundation.Data?", "{ $0.pushToken(for: $1) } as @MainActor @Sendable (PKPushRegistry, PKPushType) -> Foundation.Data?", { $0.pushToken(for: $1) } as @MainActor @Sendable (PKPushRegistry, PKPushType) -> Foundation.Data?, главныйАктор: true)
        добавить("PushKit.PKPushType.!=(PKPushType,PKPushType)", "Bool", "{ $0 != $1 } as @Sendable (PKPushType, PKPushType) -> Bool", { $0 != $1 } as @Sendable (PKPushType, PKPushType) -> Bool)
        добавить("PushKit.PKPushType.fileProvider()", "PKPushType", "{ PKPushType.fileProvider } as @Sendable () -> PKPushType", { PKPushType.fileProvider } as @Sendable () -> PKPushType)
        добавить("PushKit.PKPushType.hashValue(PKPushType)", "Int", "{ $0.hashValue } as @Sendable (PKPushType) -> Int", { $0.hashValue } as @Sendable (PKPushType) -> Int)
        добавить("PushKit.PKPushType.init(rawValue:String)", "PKPushType", "{ PKPushType(rawValue: $0) } as @Sendable (String) -> PKPushType", { PKPushType(rawValue: $0) } as @Sendable (String) -> PKPushType)
        добавить("PushKit.PKPushType.voIP()", "PKPushType", "{ PKPushType.voIP } as @Sendable () -> PKPushType", { PKPushType.voIP } as @Sendable () -> PKPushType)
        добавить("PushKit.PKVoIPPushMetadata.mustReport(PKVoIPPushMetadata)", "Bool", "{ $0.mustReport } as @Sendable (PKVoIPPushMetadata) -> Bool", { $0.mustReport } as @Sendable (PKVoIPPushMetadata) -> Bool)
    }
}
