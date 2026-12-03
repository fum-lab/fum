// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import Intents

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бcb70ac7aa4db2f48b9c97dc1_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("Intents.INSendMessageIntent.groupName(INSendMessageIntent)", "String?", "{ $0.groupName } as @MainActor @Sendable (INSendMessageIntent) -> String?", { $0.groupName } as @MainActor @Sendable (INSendMessageIntent) -> String?, главныйАктор: true)
        добавить("Intents.INSendMessageIntent.init(recipients:[INPerson]?,content:String?,groupName:String?,serviceName:String?,sender:INPerson?)", "INSendMessageIntent", "{ INSendMessageIntent(recipients: $0, content: $1, groupName: $2, serviceName: $3, sender: $4) } as @MainActor @Sendable ([INPerson]?, String?, String?, String?, INPerson?) -> INSendMessageIntent", { INSendMessageIntent(recipients: $0, content: $1, groupName: $2, serviceName: $3, sender: $4) } as @MainActor @Sendable ([INPerson]?, String?, String?, String?, INPerson?) -> INSendMessageIntent, главныйАктор: true)
    }
}
#endif
