// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import CoreImage
import CreateMLComponents
import Foundation

extension КаталогAPI {
    mutating func модуль203() {
        часть0()
    }

    private mutating func часть0() {
        добавить("CreateMLComponents.ImageReader.read(url:Foundation.URL) throws", "CoreImage.CIImage", "{ try ImageReader.read(url: $0) } as @Sendable (Foundation.URL) throws -> CoreImage.CIImage", { try ImageReader.read(url: $0) } as @Sendable (Foundation.URL) throws -> CoreImage.CIImage, зависимости: ["CoreImage"])
    }
}
