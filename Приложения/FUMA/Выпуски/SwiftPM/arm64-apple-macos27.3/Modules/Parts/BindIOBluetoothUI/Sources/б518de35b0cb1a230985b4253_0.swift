// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreVideo
import Foundation
import IOBluetoothUI

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б518de35b0cb1a230985b4253_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("IOBluetoothUI.BluetoothKeyboardReturnType.rawAttachmentValueRepresentation(BluetoothKeyboardReturnType)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (BluetoothKeyboardReturnType) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (BluetoothKeyboardReturnType) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
    }
}
#endif
