// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import ScreenCaptureKit

extension КаталогAPI {
    mutating func бb818944d57064d61982dc3a2() {
        часть0()
    }

    private mutating func часть0() {
        добавить("ScreenCaptureKit.SCContentFilter.isCameraEnabled(SCContentFilter)", "Bool", "{ $0.isCameraEnabled } as @MainActor @Sendable (SCContentFilter) -> Bool", { $0.isCameraEnabled } as @MainActor @Sendable (SCContentFilter) -> Bool, главныйАктор: true)
        добавить("ScreenCaptureKit.SCStream.addVideoEffectOutput(SCStream,SCVideoEffectOutput) throws", "Void", "{ try $0.addVideoEffectOutput($1) } as @MainActor @Sendable (SCStream, SCVideoEffectOutput) throws -> Void", { try $0.addVideoEffectOutput($1) } as @MainActor @Sendable (SCStream, SCVideoEffectOutput) throws -> Void, главныйАктор: true)
        добавить("ScreenCaptureKit.SCStream.removeVideoEffectOutput(SCStream,SCVideoEffectOutput) throws", "Void", "{ try $0.removeVideoEffectOutput($1) } as @MainActor @Sendable (SCStream, SCVideoEffectOutput) throws -> Void", { try $0.removeVideoEffectOutput($1) } as @MainActor @Sendable (SCStream, SCVideoEffectOutput) throws -> Void, главныйАктор: true)
    }
}
