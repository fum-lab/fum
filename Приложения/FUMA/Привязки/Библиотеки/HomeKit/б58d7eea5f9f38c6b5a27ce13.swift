// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import HomeKit
import Matter

extension КаталогAPI {
    mutating func б58d7eea5f9f38c6b5a27ce13() {
        часть0()
    }

    private mutating func часть0() {
        добавить("HomeKit.HMAccessorySetupRequest.matterPayload(HMAccessorySetupRequest)", "Matter.MTRSetupPayload?", "{ $0.matterPayload } as @MainActor @Sendable (HMAccessorySetupRequest) -> Matter.MTRSetupPayload?", { $0.matterPayload } as @MainActor @Sendable (HMAccessorySetupRequest) -> Matter.MTRSetupPayload?, зависимости: ["Matter"], главныйАктор: true)
        добавитьИзменение("HomeKit.HMAccessorySetupRequest.matterPayload(HMAccessorySetupRequest,Matter.MTRSetupPayload?) set", "Void", "{ $0.matterPayload = $1 } as @MainActor @Sendable (inout HMAccessorySetupRequest, Matter.MTRSetupPayload?) -> Void", { $0.matterPayload = $1 } as @MainActor @Sendable (inout HMAccessorySetupRequest, Matter.MTRSetupPayload?) -> Void, зависимости: ["Matter"], главныйАктор: true)
    }
}
