// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import MediaToolbox

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бcced2f932ebaec8e77bd0a66_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("MediaToolbox.MTRegisterProfessionalVideoWorkflowFormatReaders()", "Void", "MediaToolbox.MTRegisterProfessionalVideoWorkflowFormatReaders as @Sendable () -> Void", MediaToolbox.MTRegisterProfessionalVideoWorkflowFormatReaders as @Sendable () -> Void)
    }
}
#endif
