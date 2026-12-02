// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import ClockKit
import Foundation

extension КаталогAPI {
    mutating func бc101c4df64ea5ef84bf16f26() {
        часть0()
    }

    private mutating func часть0() {
        добавить("ClockKit.CLKWatchFaceLibrary.ErrorCode.!=(CLKWatchFaceLibrary.ErrorCode,CLKWatchFaceLibrary.ErrorCode)", "Bool", "{ $0 != $1 } as @Sendable (CLKWatchFaceLibrary.ErrorCode, CLKWatchFaceLibrary.ErrorCode) -> Bool", { $0 != $1 } as @Sendable (CLKWatchFaceLibrary.ErrorCode, CLKWatchFaceLibrary.ErrorCode) -> Bool)
        добавить("ClockKit.CLKWatchFaceLibrary.ErrorCode.faceNotAvailable()", "CLKWatchFaceLibrary.ErrorCode", "{ CLKWatchFaceLibrary.ErrorCode.faceNotAvailable } as @Sendable () -> CLKWatchFaceLibrary.ErrorCode", { CLKWatchFaceLibrary.ErrorCode.faceNotAvailable } as @Sendable () -> CLKWatchFaceLibrary.ErrorCode)
        добавить("ClockKit.CLKWatchFaceLibrary.ErrorCode.hashValue(CLKWatchFaceLibrary.ErrorCode)", "Int", "{ $0.hashValue } as @Sendable (CLKWatchFaceLibrary.ErrorCode) -> Int", { $0.hashValue } as @Sendable (CLKWatchFaceLibrary.ErrorCode) -> Int)
        добавить("ClockKit.CLKWatchFaceLibrary.ErrorCode.init(rawValue:Int)", "CLKWatchFaceLibrary.ErrorCode?", "{ CLKWatchFaceLibrary.ErrorCode(rawValue: $0) } as @Sendable (Int) -> CLKWatchFaceLibrary.ErrorCode?", { CLKWatchFaceLibrary.ErrorCode(rawValue: $0) } as @Sendable (Int) -> CLKWatchFaceLibrary.ErrorCode?)
        добавить("ClockKit.CLKWatchFaceLibrary.ErrorCode.invalidFile()", "CLKWatchFaceLibrary.ErrorCode", "{ CLKWatchFaceLibrary.ErrorCode.invalidFile } as @Sendable () -> CLKWatchFaceLibrary.ErrorCode", { CLKWatchFaceLibrary.ErrorCode.invalidFile } as @Sendable () -> CLKWatchFaceLibrary.ErrorCode)
        добавить("ClockKit.CLKWatchFaceLibrary.ErrorCode.noURL()", "CLKWatchFaceLibrary.ErrorCode", "{ CLKWatchFaceLibrary.ErrorCode.noURL } as @Sendable () -> CLKWatchFaceLibrary.ErrorCode", { CLKWatchFaceLibrary.ErrorCode.noURL } as @Sendable () -> CLKWatchFaceLibrary.ErrorCode)
        добавить("ClockKit.CLKWatchFaceLibrary.ErrorCode.notFileURL()", "CLKWatchFaceLibrary.ErrorCode", "{ CLKWatchFaceLibrary.ErrorCode.notFileURL } as @Sendable () -> CLKWatchFaceLibrary.ErrorCode", { CLKWatchFaceLibrary.ErrorCode.notFileURL } as @Sendable () -> CLKWatchFaceLibrary.ErrorCode)
        добавить("ClockKit.CLKWatchFaceLibrary.ErrorCode.permissionDenied()", "CLKWatchFaceLibrary.ErrorCode", "{ CLKWatchFaceLibrary.ErrorCode.permissionDenied } as @Sendable () -> CLKWatchFaceLibrary.ErrorCode", { CLKWatchFaceLibrary.ErrorCode.permissionDenied } as @Sendable () -> CLKWatchFaceLibrary.ErrorCode)
        добавить("ClockKit.CLKWatchFaceLibrary.ErrorDomain()", "String", "{ CLKWatchFaceLibrary.ErrorDomain } as @Sendable () -> String", { CLKWatchFaceLibrary.ErrorDomain } as @Sendable () -> String)
        добавитьОжидание("ClockKit.CLKWatchFaceLibrary.addWatchFace(CLKWatchFaceLibrary,Foundation.URL) async throws", "Void", "{ try await $0.addWatchFace(at: $1) } as @MainActor @Sendable (CLKWatchFaceLibrary, Foundation.URL) async throws -> Void", { try await $0.addWatchFace(at: $1) } as @MainActor @Sendable (CLKWatchFaceLibrary, Foundation.URL) async throws -> Void, главныйАктор: true)
    }
}
