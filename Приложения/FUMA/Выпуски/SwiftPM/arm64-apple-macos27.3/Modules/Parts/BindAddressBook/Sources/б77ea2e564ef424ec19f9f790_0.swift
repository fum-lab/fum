// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import AddressBook
import CoreVideo
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б77ea2e564ef424ec19f9f790_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("AddressBook.ABPeoplePickerSelectionBehavior.rawAttachmentValueRepresentation(ABPeoplePickerSelectionBehavior)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (ABPeoplePickerSelectionBehavior) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (ABPeoplePickerSelectionBehavior) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
    }
}
#endif
