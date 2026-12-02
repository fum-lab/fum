// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import CoreVideo
import Foundation
import IOSurface

extension КаталогAPI {
    mutating func б9de26dbdda3abcc3aeeeff7f() {
        часть0()
    }

    private mutating func часть0() {
        добавить("CoreVideo.CVMutablePixelBuffer.init(unsafeBacking:IOSurface.IOSurface,matching:CVPixelBufferCreationAttributes) throws", "CVMutablePixelBuffer", "{ try ВладелецAPI(CVMutablePixelBuffer(unsafeBacking: $0, matching: $1)) } as @MainActor @Sendable (IOSurface, CVPixelBufferCreationAttributes) throws -> ВладелецAPI<CVMutablePixelBuffer>", { try ВладелецAPI(CVMutablePixelBuffer(unsafeBacking: $0, matching: $1)) } as @MainActor @Sendable (IOSurface, CVPixelBufferCreationAttributes) throws -> ВладелецAPI<CVMutablePixelBuffer>, зависимости: ["IOSurface"], главныйАктор: true)
    }
}
