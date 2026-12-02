// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import Intents

extension КаталогAPI {
    mutating func бcb70ac7aa4db2f48b9c97dc1() {
        часть0()
    }

    private mutating func часть0() {
        добавить("Intents.INSendMessageIntent.groupName(INSendMessageIntent)", "String?", "{ $0.groupName } as @MainActor @Sendable (INSendMessageIntent) -> String?", { $0.groupName } as @MainActor @Sendable (INSendMessageIntent) -> String?, главныйАктор: true)
        добавить("Intents.INSendMessageIntent.init(recipients:[INPerson]?,content:String?,groupName:String?,serviceName:String?,sender:INPerson?)", "INSendMessageIntent", "{ INSendMessageIntent(recipients: $0, content: $1, groupName: $2, serviceName: $3, sender: $4) } as @MainActor @Sendable ([INPerson]?, String?, String?, String?, INPerson?) -> INSendMessageIntent", { INSendMessageIntent(recipients: $0, content: $1, groupName: $2, serviceName: $3, sender: $4) } as @MainActor @Sendable ([INPerson]?, String?, String?, String?, INPerson?) -> INSendMessageIntent, главныйАктор: true)
    }
}
