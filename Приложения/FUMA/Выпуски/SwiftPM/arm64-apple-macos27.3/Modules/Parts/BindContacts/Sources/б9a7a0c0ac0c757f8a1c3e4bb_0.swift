// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Contacts
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б9a7a0c0ac0c757f8a1c3e4bb_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("Contacts.CNGroup.predicateForSubgroupsInGroup(withIdentifier:String)", "Foundation.NSPredicate", "{ CNGroup.predicateForSubgroupsInGroup(withIdentifier: $0) } as @MainActor @Sendable (String) -> Foundation.NSPredicate", { CNGroup.predicateForSubgroupsInGroup(withIdentifier: $0) } as @MainActor @Sendable (String) -> Foundation.NSPredicate, главныйАктор: true)
        добавить("Contacts.CNSaveRequest.addSubgroup(CNSaveRequest,CNGroup,CNGroup)", "Void", "{ $0.addSubgroup($1, to: $2) } as @MainActor @Sendable (CNSaveRequest, CNGroup, CNGroup) -> Void", { $0.addSubgroup($1, to: $2) } as @MainActor @Sendable (CNSaveRequest, CNGroup, CNGroup) -> Void, главныйАктор: true)
        добавить("Contacts.CNSaveRequest.removeSubgroup(CNSaveRequest,CNGroup,CNGroup)", "Void", "{ $0.removeSubgroup($1, from: $2) } as @MainActor @Sendable (CNSaveRequest, CNGroup, CNGroup) -> Void", { $0.removeSubgroup($1, from: $2) } as @MainActor @Sendable (CNSaveRequest, CNGroup, CNGroup) -> Void, главныйАктор: true)
    }
}
#endif
