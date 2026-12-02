// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import IdentityLookupUI

extension КаталогAPI {
    mutating func бde498c65a3faca69079d86b3() {
        часть0()
    }

    private mutating func часть0() {
        добавить("IdentityLookupUI.ILClassificationUIExtensionContext.isReadyForClassificationResponse(ILClassificationUIExtensionContext)", "Bool", "{ $0.isReadyForClassificationResponse } as @MainActor @Sendable (ILClassificationUIExtensionContext) -> Bool", { $0.isReadyForClassificationResponse } as @MainActor @Sendable (ILClassificationUIExtensionContext) -> Bool, главныйАктор: true)
        добавитьИзменение("IdentityLookupUI.ILClassificationUIExtensionContext.isReadyForClassificationResponse(ILClassificationUIExtensionContext,Bool) set", "Void", "{ $0.isReadyForClassificationResponse = $1 } as @MainActor @Sendable (inout ILClassificationUIExtensionContext, Bool) -> Void", { $0.isReadyForClassificationResponse = $1 } as @MainActor @Sendable (inout ILClassificationUIExtensionContext, Bool) -> Void, главныйАктор: true)
        добавить("IdentityLookupUI.ILClassificationUIExtensionViewController.extensionContext(ILClassificationUIExtensionViewController)", "ILClassificationUIExtensionContext", "{ $0.extensionContext } as @MainActor @Sendable (ILClassificationUIExtensionViewController) -> ILClassificationUIExtensionContext", { $0.extensionContext } as @MainActor @Sendable (ILClassificationUIExtensionViewController) -> ILClassificationUIExtensionContext, главныйАктор: true)
    }
}
