// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreFoundation
import Foundation
import GLKit

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б85fe4b061df4d224496b7e1e_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("GLKit.GLKMatrixStackGetTypeID()", "CoreFoundation.CFTypeID", "GLKit.GLKMatrixStackGetTypeID as @Sendable () -> CoreFoundation.CFTypeID", GLKit.GLKMatrixStackGetTypeID as @Sendable () -> CoreFoundation.CFTypeID, зависимости: ["CoreFoundation"])
    }
}
#endif
