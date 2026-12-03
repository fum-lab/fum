// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreAI
import CoreVideo
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func дополнение_CoreAIRuntime_2() {
        часть0()
    }

    private mutating func часть0() {
        добавить("CoreAIRuntime.CVReadOnlyPixelBuffer.cleanRect(CoreVideo.CVReadOnlyPixelBuffer)", "CGRect", "{ $0.cleanRect } as @Sendable (CoreVideo.CVReadOnlyPixelBuffer) -> CGRect", { $0.cleanRect } as @Sendable (CoreVideo.CVReadOnlyPixelBuffer) -> CGRect, импорт: "CoreAI", зависимости: ["CoreVideo"])
        добавить("CoreAIRuntime.CVReadOnlyPixelBuffer.creationAttributes(CoreVideo.CVReadOnlyPixelBuffer)", "CoreVideo.CVPixelBufferCreationAttributes", "{ $0.creationAttributes } as @Sendable (CoreVideo.CVReadOnlyPixelBuffer) -> CoreVideo.CVPixelBufferCreationAttributes", { $0.creationAttributes } as @Sendable (CoreVideo.CVReadOnlyPixelBuffer) -> CoreVideo.CVPixelBufferCreationAttributes, импорт: "CoreAI", зависимости: ["CoreVideo"])
        добавить("CoreAIRuntime.CVReadOnlyPixelBuffer.displaySize(CoreVideo.CVReadOnlyPixelBuffer)", "CGSize", "{ $0.displaySize } as @Sendable (CoreVideo.CVReadOnlyPixelBuffer) -> CGSize", { $0.displaySize } as @Sendable (CoreVideo.CVReadOnlyPixelBuffer) -> CGSize, импорт: "CoreAI", зависимости: ["CoreVideo"])
        добавить("CoreAIRuntime.CVReadOnlyPixelBuffer.encodedSize(CoreVideo.CVReadOnlyPixelBuffer)", "CGSize", "{ $0.encodedSize } as @Sendable (CoreVideo.CVReadOnlyPixelBuffer) -> CGSize", { $0.encodedSize } as @Sendable (CoreVideo.CVReadOnlyPixelBuffer) -> CGSize, импорт: "CoreAI", зависимости: ["CoreVideo"])
        добавить("CoreAIRuntime.CVReadOnlyPixelBuffer.extendedPixels(CoreVideo.CVReadOnlyPixelBuffer)", "CoreVideo.CVPixelBufferPadding", "{ $0.extendedPixels } as @Sendable (CoreVideo.CVReadOnlyPixelBuffer) -> CoreVideo.CVPixelBufferPadding", { $0.extendedPixels } as @Sendable (CoreVideo.CVReadOnlyPixelBuffer) -> CoreVideo.CVPixelBufferPadding, импорт: "CoreAI", зависимости: ["CoreVideo"])
        добавить("CoreAIRuntime.CVReadOnlyPixelBuffer.isCompatibleWith(CoreVideo.CVReadOnlyPixelBuffer,CoreVideo.CVPixelBufferAttributes)", "Bool", "{ $0.isCompatibleWith($1) } as @Sendable (CoreVideo.CVReadOnlyPixelBuffer, CoreVideo.CVPixelBufferAttributes) -> Bool", { $0.isCompatibleWith($1) } as @Sendable (CoreVideo.CVReadOnlyPixelBuffer, CoreVideo.CVPixelBufferAttributes) -> Bool, импорт: "CoreAI", зависимости: ["CoreVideo"])
        добавить("CoreAIRuntime.CVReadOnlyPixelBuffer.isCompatibleWith(CoreVideo.CVReadOnlyPixelBuffer,CoreVideo.CVPixelBufferCreationAttributes)", "Bool", "{ $0.isCompatibleWith($1) } as @Sendable (CoreVideo.CVReadOnlyPixelBuffer, CoreVideo.CVPixelBufferCreationAttributes) -> Bool", { $0.isCompatibleWith($1) } as @Sendable (CoreVideo.CVReadOnlyPixelBuffer, CoreVideo.CVPixelBufferCreationAttributes) -> Bool, импорт: "CoreAI", зависимости: ["CoreVideo"])
        добавить("CoreAIRuntime.CVReadOnlyPixelBuffer.isPlanar(CoreVideo.CVReadOnlyPixelBuffer)", "Bool", "{ $0.isPlanar } as @Sendable (CoreVideo.CVReadOnlyPixelBuffer) -> Bool", { $0.isPlanar } as @Sendable (CoreVideo.CVReadOnlyPixelBuffer) -> Bool, импорт: "CoreAI", зависимости: ["CoreVideo"])
        добавить("CoreAIRuntime.CVReadOnlyPixelBuffer.originPosition(CoreVideo.CVReadOnlyPixelBuffer)", "CoreVideo.CVImageBufferOriginPosition", "{ $0.originPosition } as @Sendable (CoreVideo.CVReadOnlyPixelBuffer) -> CoreVideo.CVImageBufferOriginPosition", { $0.originPosition } as @Sendable (CoreVideo.CVReadOnlyPixelBuffer) -> CoreVideo.CVImageBufferOriginPosition, импорт: "CoreAI", зависимости: ["CoreVideo"])
        добавить("CoreAIRuntime.CVReadOnlyPixelBuffer.pixelFormatType(CoreVideo.CVReadOnlyPixelBuffer)", "CoreVideo.CVPixelFormatType", "{ $0.pixelFormatType } as @Sendable (CoreVideo.CVReadOnlyPixelBuffer) -> CoreVideo.CVPixelFormatType", { $0.pixelFormatType } as @Sendable (CoreVideo.CVReadOnlyPixelBuffer) -> CoreVideo.CVPixelFormatType, импорт: "CoreAI", зависимости: ["CoreVideo"])
        добавить("CoreAIRuntime.CVReadOnlyPixelBuffer.planeCount(CoreVideo.CVReadOnlyPixelBuffer)", "Int", "{ $0.planeCount } as @Sendable (CoreVideo.CVReadOnlyPixelBuffer) -> Int", { $0.planeCount } as @Sendable (CoreVideo.CVReadOnlyPixelBuffer) -> Int, импорт: "CoreAI", зависимости: ["CoreVideo"])
        добавить("CoreAIRuntime.CVReadOnlyPixelBuffer.planeProperties(CoreVideo.CVReadOnlyPixelBuffer)", "[CoreVideo.CVPixelBufferPlaneProperties]", "{ $0.planeProperties } as @Sendable (CoreVideo.CVReadOnlyPixelBuffer) -> [CoreVideo.CVPixelBufferPlaneProperties]", { $0.planeProperties } as @Sendable (CoreVideo.CVReadOnlyPixelBuffer) -> [CoreVideo.CVPixelBufferPlaneProperties], импорт: "CoreAI", зависимости: ["CoreVideo"])
        добавить("CoreAIRuntime.CVReadOnlyPixelBuffer.size(CoreVideo.CVReadOnlyPixelBuffer)", "CoreVideo.CVImageSize", "{ $0.size } as @Sendable (CoreVideo.CVReadOnlyPixelBuffer) -> CoreVideo.CVImageSize", { $0.size } as @Sendable (CoreVideo.CVReadOnlyPixelBuffer) -> CoreVideo.CVImageSize, импорт: "CoreAI", зависимости: ["CoreVideo"])
        добавить("CoreAIRuntime.InferenceFunction.AsyncValue.init(CoreVideo.CVReadOnlyPixelBuffer)", "InferenceFunction.AsyncValue", "{ InferenceFunction.AsyncValue($0) } as @Sendable (CoreVideo.CVReadOnlyPixelBuffer) -> InferenceFunction.AsyncValue", { InferenceFunction.AsyncValue($0) } as @Sendable (CoreVideo.CVReadOnlyPixelBuffer) -> InferenceFunction.AsyncValue, импорт: "CoreAI", зависимости: ["CoreVideo"])
        добавитьОжидание("CoreAIRuntime.InferenceFunction.AsyncValue.pixelBuffer(InferenceFunction.AsyncValue) async throws", "CoreVideo.CVReadOnlyPixelBuffer?", "{ try await $0.pixelBuffer } as @Sendable (InferenceFunction.AsyncValue) async throws -> CoreVideo.CVReadOnlyPixelBuffer?", { try await $0.pixelBuffer } as @Sendable (InferenceFunction.AsyncValue) async throws -> CoreVideo.CVReadOnlyPixelBuffer?, импорт: "CoreAI", зависимости: ["CoreVideo"])
    }
}
#endif
