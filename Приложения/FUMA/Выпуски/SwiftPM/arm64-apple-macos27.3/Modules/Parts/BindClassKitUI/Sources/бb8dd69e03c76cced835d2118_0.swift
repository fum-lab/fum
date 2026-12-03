// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import ClassKitUI
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бb8dd69e03c76cced835d2118_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("ClassKitUI.AssignedDocumentLabel.Role.!=(AssignedDocumentLabel.Role,AssignedDocumentLabel.Role)", "Bool", "{ $0 != $1 } as @Sendable (AssignedDocumentLabel.Role, AssignedDocumentLabel.Role) -> Bool", { $0 != $1 } as @Sendable (AssignedDocumentLabel.Role, AssignedDocumentLabel.Role) -> Bool)
        добавить("ClassKitUI.AssignedDocumentLabel.Role.==(AssignedDocumentLabel.Role,AssignedDocumentLabel.Role)", "Bool", "{ $0 == $1 } as @Sendable (AssignedDocumentLabel.Role, AssignedDocumentLabel.Role) -> Bool", { $0 == $1 } as @Sendable (AssignedDocumentLabel.Role, AssignedDocumentLabel.Role) -> Bool)
        добавить("ClassKitUI.AssignedDocumentLabel.Role.date()", "AssignedDocumentLabel.Role", "{ AssignedDocumentLabel.Role.date } as @Sendable () -> AssignedDocumentLabel.Role", { AssignedDocumentLabel.Role.date } as @Sendable () -> AssignedDocumentLabel.Role)
        добавить("ClassKitUI.AssignedDocumentLabel.Role.hashValue(AssignedDocumentLabel.Role)", "Int", "{ $0.hashValue } as @Sendable (AssignedDocumentLabel.Role) -> Int", { $0.hashValue } as @Sendable (AssignedDocumentLabel.Role) -> Int)
        добавить("ClassKitUI.AssignedDocumentLabel.Role.status()", "AssignedDocumentLabel.Role", "{ AssignedDocumentLabel.Role.status } as @Sendable () -> AssignedDocumentLabel.Role", { AssignedDocumentLabel.Role.status } as @Sendable () -> AssignedDocumentLabel.Role)
        добавить("ClassKitUI.AssignedDocumentLabel.init(role:AssignedDocumentLabel.Role,documentURL:Foundation.URL)", "AssignedDocumentLabel", "{ AssignedDocumentLabel(role: $0, documentURL: $1) } as @MainActor @Sendable (AssignedDocumentLabel.Role, Foundation.URL) -> AssignedDocumentLabel", { AssignedDocumentLabel(role: $0, documentURL: $1) } as @MainActor @Sendable (AssignedDocumentLabel.Role, Foundation.URL) -> AssignedDocumentLabel, главныйАктор: true)
        добавить("ClassKitUI.AssignedDocumentSubmissionButton.init(documentURL:Foundation.URL)", "AssignedDocumentSubmissionButton", "{ AssignedDocumentSubmissionButton(documentURL: $0) } as @MainActor @Sendable (Foundation.URL) -> AssignedDocumentSubmissionButton", { AssignedDocumentSubmissionButton(documentURL: $0) } as @MainActor @Sendable (Foundation.URL) -> AssignedDocumentSubmissionButton, главныйАктор: true)
    }
}
#endif
