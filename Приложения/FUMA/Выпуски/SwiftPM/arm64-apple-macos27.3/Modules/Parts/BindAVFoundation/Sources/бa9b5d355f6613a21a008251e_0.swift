// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import AVFoundation
import CoreImage
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бa9b5d355f6613a21a008251e_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("AVFoundation.AVMetadataMachineReadableCodeObject.descriptor(AVMetadataMachineReadableCodeObject)", "CoreImage.CIBarcodeDescriptor?", "{ $0.descriptor } as @MainActor @Sendable (AVMetadataMachineReadableCodeObject) -> CoreImage.CIBarcodeDescriptor?", { $0.descriptor } as @MainActor @Sendable (AVMetadataMachineReadableCodeObject) -> CoreImage.CIBarcodeDescriptor?, зависимости: ["CoreImage"], главныйАктор: true)
    }
}
#endif
