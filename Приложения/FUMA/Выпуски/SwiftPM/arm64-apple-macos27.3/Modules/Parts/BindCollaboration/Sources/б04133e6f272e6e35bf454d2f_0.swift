// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Collaboration
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б04133e6f272e6e35bf454d2f_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("Collaboration.CBGroupIdentity.memberIdentities(CBGroupIdentity)", "[CBIdentity]", "{ $0.memberIdentities } as @MainActor @Sendable (CBGroupIdentity) -> [CBIdentity]", { $0.memberIdentities } as @MainActor @Sendable (CBGroupIdentity) -> [CBIdentity], главныйАктор: true)
        добавить("Collaboration.CBIdentity.aliases(CBIdentity)", "[String]", "{ $0.aliases } as @MainActor @Sendable (CBIdentity) -> [String]", { $0.aliases } as @MainActor @Sendable (CBIdentity) -> [String], главныйАктор: true)
        добавить("Collaboration.CBIdentity.authority(CBIdentity)", "CBIdentityAuthority", "{ $0.authority } as @MainActor @Sendable (CBIdentity) -> CBIdentityAuthority", { $0.authority } as @MainActor @Sendable (CBIdentity) -> CBIdentityAuthority, главныйАктор: true)
        добавить("Collaboration.CBIdentity.emailAddress(CBIdentity)", "String?", "{ $0.emailAddress } as @MainActor @Sendable (CBIdentity) -> String?", { $0.emailAddress } as @MainActor @Sendable (CBIdentity) -> String?, главныйАктор: true)
        добавить("Collaboration.CBIdentity.fullName(CBIdentity)", "String", "{ $0.fullName } as @MainActor @Sendable (CBIdentity) -> String", { $0.fullName } as @MainActor @Sendable (CBIdentity) -> String, главныйАктор: true)
        добавить("Collaboration.CBIdentity.init(coder:Foundation.NSCoder)", "CBIdentity?", "{ CBIdentity(coder: $0) } as @MainActor @Sendable (Foundation.NSCoder) -> CBIdentity?", { CBIdentity(coder: $0) } as @MainActor @Sendable (Foundation.NSCoder) -> CBIdentity?, главныйАктор: true)
        добавить("Collaboration.CBIdentity.init(name:String,authority:CBIdentityAuthority)", "CBIdentity?", "{ CBIdentity(name: $0, authority: $1) } as @MainActor @Sendable (String, CBIdentityAuthority) -> CBIdentity?", { CBIdentity(name: $0, authority: $1) } as @MainActor @Sendable (String, CBIdentityAuthority) -> CBIdentity?, главныйАктор: true)
        добавить("Collaboration.CBIdentity.init(persistentReference:Foundation.Data)", "CBIdentity?", "{ CBIdentity(persistentReference: $0) } as @MainActor @Sendable (Foundation.Data) -> CBIdentity?", { CBIdentity(persistentReference: $0) } as @MainActor @Sendable (Foundation.Data) -> CBIdentity?, главныйАктор: true)
        добавить("Collaboration.CBIdentity.init(uniqueIdentifier:Foundation.UUID,authority:CBIdentityAuthority)", "CBIdentity?", "{ CBIdentity(uniqueIdentifier: $0, authority: $1) } as @MainActor @Sendable (Foundation.UUID, CBIdentityAuthority) -> CBIdentity?", { CBIdentity(uniqueIdentifier: $0, authority: $1) } as @MainActor @Sendable (Foundation.UUID, CBIdentityAuthority) -> CBIdentity?, главныйАктор: true)
        добавить("Collaboration.CBIdentity.isHidden(CBIdentity)", "Bool", "{ $0.isHidden } as @MainActor @Sendable (CBIdentity) -> Bool", { $0.isHidden } as @MainActor @Sendable (CBIdentity) -> Bool, главныйАктор: true)
        добавить("Collaboration.CBIdentity.isMember(CBIdentity,CBGroupIdentity)", "Bool", "{ $0.isMember(ofGroup: $1) } as @MainActor @Sendable (CBIdentity, CBGroupIdentity) -> Bool", { $0.isMember(ofGroup: $1) } as @MainActor @Sendable (CBIdentity, CBGroupIdentity) -> Bool, главныйАктор: true)
        добавить("Collaboration.CBIdentity.persistentReference(CBIdentity)", "Foundation.Data?", "{ $0.persistentReference } as @MainActor @Sendable (CBIdentity) -> Foundation.Data?", { $0.persistentReference } as @MainActor @Sendable (CBIdentity) -> Foundation.Data?, главныйАктор: true)
        добавить("Collaboration.CBIdentity.posixName(CBIdentity)", "String", "{ $0.posixName } as @MainActor @Sendable (CBIdentity) -> String", { $0.posixName } as @MainActor @Sendable (CBIdentity) -> String, главныйАктор: true)
        добавить("Collaboration.CBIdentity.uniqueIdentifier(CBIdentity)", "Foundation.UUID", "{ $0.uniqueIdentifier } as @MainActor @Sendable (CBIdentity) -> Foundation.UUID", { $0.uniqueIdentifier } as @MainActor @Sendable (CBIdentity) -> Foundation.UUID, главныйАктор: true)
        добавить("Collaboration.CBIdentityAuthority.default()", "CBIdentityAuthority", "{ CBIdentityAuthority.`default`() } as @MainActor @Sendable () -> CBIdentityAuthority", { CBIdentityAuthority.`default`() } as @MainActor @Sendable () -> CBIdentityAuthority, главныйАктор: true)
        добавить("Collaboration.CBIdentityAuthority.local()", "CBIdentityAuthority", "{ CBIdentityAuthority.local() } as @MainActor @Sendable () -> CBIdentityAuthority", { CBIdentityAuthority.local() } as @MainActor @Sendable () -> CBIdentityAuthority, главныйАктор: true)
        добавить("Collaboration.CBIdentityAuthority.localizedName(CBIdentityAuthority)", "String", "{ $0.localizedName } as @MainActor @Sendable (CBIdentityAuthority) -> String", { $0.localizedName } as @MainActor @Sendable (CBIdentityAuthority) -> String, главныйАктор: true)
        добавить("Collaboration.CBIdentityAuthority.managed()", "CBIdentityAuthority", "{ CBIdentityAuthority.managed() } as @MainActor @Sendable () -> CBIdentityAuthority", { CBIdentityAuthority.managed() } as @MainActor @Sendable () -> CBIdentityAuthority, главныйАктор: true)
        добавить("Collaboration.CBIdentityPicker.allowsMultipleSelection(CBIdentityPicker)", "Bool", "{ $0.allowsMultipleSelection } as @MainActor @Sendable (CBIdentityPicker) -> Bool", { $0.allowsMultipleSelection } as @MainActor @Sendable (CBIdentityPicker) -> Bool, главныйАктор: true)
        добавитьИзменение("Collaboration.CBIdentityPicker.allowsMultipleSelection(CBIdentityPicker,Bool) set", "Void", "{ $0.allowsMultipleSelection = $1 } as @MainActor @Sendable (inout CBIdentityPicker, Bool) -> Void", { $0.allowsMultipleSelection = $1 } as @MainActor @Sendable (inout CBIdentityPicker, Bool) -> Void, главныйАктор: true)
        добавить("Collaboration.CBIdentityPicker.identities(CBIdentityPicker)", "[CBIdentity]", "{ $0.identities } as @MainActor @Sendable (CBIdentityPicker) -> [CBIdentity]", { $0.identities } as @MainActor @Sendable (CBIdentityPicker) -> [CBIdentity], главныйАктор: true)
        добавить("Collaboration.CBIdentityPicker.runModal(CBIdentityPicker)", "Int", "{ $0.runModal() } as @MainActor @Sendable (CBIdentityPicker) -> Int", { $0.runModal() } as @MainActor @Sendable (CBIdentityPicker) -> Int, главныйАктор: true)
        добавить("Collaboration.CBIdentityPicker.title(CBIdentityPicker)", "String?", "{ $0.title } as @MainActor @Sendable (CBIdentityPicker) -> String?", { $0.title } as @MainActor @Sendable (CBIdentityPicker) -> String?, главныйАктор: true)
        добавитьИзменение("Collaboration.CBIdentityPicker.title(CBIdentityPicker,String?) set", "Void", "{ $0.title = $1 } as @MainActor @Sendable (inout CBIdentityPicker, String?) -> Void", { $0.title = $1 } as @MainActor @Sendable (inout CBIdentityPicker, String?) -> Void, главныйАктор: true)
        добавить("Collaboration.CBUserIdentity.authenticate(CBUserIdentity,String)", "Bool", "{ $0.authenticate(withPassword: $1) } as @MainActor @Sendable (CBUserIdentity, String) -> Bool", { $0.authenticate(withPassword: $1) } as @MainActor @Sendable (CBUserIdentity, String) -> Bool, главныйАктор: true)
        добавить("Collaboration.CBUserIdentity.isEnabled(CBUserIdentity)", "Bool", "{ $0.isEnabled } as @MainActor @Sendable (CBUserIdentity) -> Bool", { $0.isEnabled } as @MainActor @Sendable (CBUserIdentity) -> Bool, главныйАктор: true)
    }
}
#endif
