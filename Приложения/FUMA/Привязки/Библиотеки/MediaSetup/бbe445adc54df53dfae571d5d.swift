// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import MediaSetup

extension КаталогAPI {
    mutating func бbe445adc54df53dfae571d5d() {
        часть0()
    }

    private mutating func часть0() {
        добавить("MediaSetup.MSServiceAccount.accountName(MSServiceAccount)", "String", "{ $0.accountName } as @MainActor @Sendable (MSServiceAccount) -> String", { $0.accountName } as @MainActor @Sendable (MSServiceAccount) -> String, главныйАктор: true)
        добавить("MediaSetup.MSServiceAccount.authorizationScope(MSServiceAccount)", "String?", "{ $0.authorizationScope } as @MainActor @Sendable (MSServiceAccount) -> String?", { $0.authorizationScope } as @MainActor @Sendable (MSServiceAccount) -> String?, главныйАктор: true)
        добавитьИзменение("MediaSetup.MSServiceAccount.authorizationScope(MSServiceAccount,String?) set", "Void", "{ $0.authorizationScope = $1 } as @MainActor @Sendable (inout MSServiceAccount, String?) -> Void", { $0.authorizationScope = $1 } as @MainActor @Sendable (inout MSServiceAccount, String?) -> Void, главныйАктор: true)
        добавить("MediaSetup.MSServiceAccount.authorizationTokenURL(MSServiceAccount)", "Foundation.URL?", "{ $0.authorizationTokenURL } as @MainActor @Sendable (MSServiceAccount) -> Foundation.URL?", { $0.authorizationTokenURL } as @MainActor @Sendable (MSServiceAccount) -> Foundation.URL?, главныйАктор: true)
        добавитьИзменение("MediaSetup.MSServiceAccount.authorizationTokenURL(MSServiceAccount,Foundation.URL?) set", "Void", "{ $0.authorizationTokenURL = $1 } as @MainActor @Sendable (inout MSServiceAccount, Foundation.URL?) -> Void", { $0.authorizationTokenURL = $1 } as @MainActor @Sendable (inout MSServiceAccount, Foundation.URL?) -> Void, главныйАктор: true)
        добавить("MediaSetup.MSServiceAccount.clientID(MSServiceAccount)", "String?", "{ $0.clientID } as @MainActor @Sendable (MSServiceAccount) -> String?", { $0.clientID } as @MainActor @Sendable (MSServiceAccount) -> String?, главныйАктор: true)
        добавитьИзменение("MediaSetup.MSServiceAccount.clientID(MSServiceAccount,String?) set", "Void", "{ $0.clientID = $1 } as @MainActor @Sendable (inout MSServiceAccount, String?) -> Void", { $0.clientID = $1 } as @MainActor @Sendable (inout MSServiceAccount, String?) -> Void, главныйАктор: true)
        добавить("MediaSetup.MSServiceAccount.clientSecret(MSServiceAccount)", "String?", "{ $0.clientSecret } as @MainActor @Sendable (MSServiceAccount) -> String?", { $0.clientSecret } as @MainActor @Sendable (MSServiceAccount) -> String?, главныйАктор: true)
        добавитьИзменение("MediaSetup.MSServiceAccount.clientSecret(MSServiceAccount,String?) set", "Void", "{ $0.clientSecret = $1 } as @MainActor @Sendable (inout MSServiceAccount, String?) -> Void", { $0.clientSecret = $1 } as @MainActor @Sendable (inout MSServiceAccount, String?) -> Void, главныйАктор: true)
        добавить("MediaSetup.MSServiceAccount.configurationURL(MSServiceAccount)", "Foundation.URL?", "{ $0.configurationURL } as @MainActor @Sendable (MSServiceAccount) -> Foundation.URL?", { $0.configurationURL } as @MainActor @Sendable (MSServiceAccount) -> Foundation.URL?, главныйАктор: true)
        добавитьИзменение("MediaSetup.MSServiceAccount.configurationURL(MSServiceAccount,Foundation.URL?) set", "Void", "{ $0.configurationURL = $1 } as @MainActor @Sendable (inout MSServiceAccount, Foundation.URL?) -> Void", { $0.configurationURL = $1 } as @MainActor @Sendable (inout MSServiceAccount, Foundation.URL?) -> Void, главныйАктор: true)
        добавить("MediaSetup.MSServiceAccount.init(serviceName:String,accountName:String)", "MSServiceAccount", "{ MSServiceAccount(serviceName: $0, accountName: $1) } as @MainActor @Sendable (String, String) -> MSServiceAccount", { MSServiceAccount(serviceName: $0, accountName: $1) } as @MainActor @Sendable (String, String) -> MSServiceAccount, главныйАктор: true)
        добавить("MediaSetup.MSServiceAccount.serviceName(MSServiceAccount)", "String", "{ $0.serviceName } as @MainActor @Sendable (MSServiceAccount) -> String", { $0.serviceName } as @MainActor @Sendable (MSServiceAccount) -> String, главныйАктор: true)
        добавить("MediaSetup.MSSetupSession.account(MSSetupSession)", "MSServiceAccount", "{ $0.account } as @MainActor @Sendable (MSSetupSession) -> MSServiceAccount", { $0.account } as @MainActor @Sendable (MSSetupSession) -> MSServiceAccount, главныйАктор: true)
        добавить("MediaSetup.MSSetupSession.init(serviceAccount:MSServiceAccount)", "MSSetupSession", "{ MSSetupSession(serviceAccount: $0) } as @MainActor @Sendable (MSServiceAccount) -> MSSetupSession", { MSSetupSession(serviceAccount: $0) } as @MainActor @Sendable (MSServiceAccount) -> MSSetupSession, главныйАктор: true)
        добавить("MediaSetup.MSSetupSession.start(MSSetupSession) throws", "Void", "{ try $0.start() } as @MainActor @Sendable (MSSetupSession) throws -> Void", { try $0.start() } as @MainActor @Sendable (MSSetupSession) throws -> Void, главныйАктор: true)
    }
}
