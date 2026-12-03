// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreImage
import CreateMLComponents
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бe34ceafdce8c9dbad9244f5e_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("CreateMLComponents.ImageReader.read(url:Foundation.URL) throws", "CoreImage.CIImage", "{ try ImageReader.read(url: $0) } as @Sendable (Foundation.URL) throws -> CoreImage.CIImage", { try ImageReader.read(url: $0) } as @Sendable (Foundation.URL) throws -> CoreImage.CIImage, зависимости: ["CoreImage"])
    }
}
#endif
