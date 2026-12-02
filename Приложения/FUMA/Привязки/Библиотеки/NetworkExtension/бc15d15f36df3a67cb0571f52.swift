// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import NetworkExtension
import Security

extension КаталогAPI {
    mutating func бc15d15f36df3a67cb0571f52() {
        часть0()
    }

    private mutating func часть0() {
        добавить("NetworkExtension.NEHotspotEAPSettings.setIdentity(NEHotspotEAPSettings,Security.SecIdentity)", "Bool", "{ $0.setIdentity($1) } as @MainActor @Sendable (NEHotspotEAPSettings, Security.SecIdentity) -> Bool", { $0.setIdentity($1) } as @MainActor @Sendable (NEHotspotEAPSettings, Security.SecIdentity) -> Bool, зависимости: ["Security"], главныйАктор: true)
    }
}
