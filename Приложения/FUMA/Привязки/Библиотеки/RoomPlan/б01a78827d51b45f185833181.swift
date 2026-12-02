// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import RoomPlan

extension КаталогAPI {
    mutating func б01a78827d51b45f185833181() {
        часть0()
    }

    private mutating func часть0() {
        добавить("RoomPlan.RoomCaptureView.encode(RoomCaptureView,Foundation.NSCoder)", "Void", "{ $0.encode(with: $1) } as @MainActor @Sendable (RoomCaptureView, Foundation.NSCoder) -> Void", { $0.encode(with: $1) } as @MainActor @Sendable (RoomCaptureView, Foundation.NSCoder) -> Void, главныйАктор: true)
        добавитьИзменение("RoomPlan.RoomCaptureView.isModelEnabled(RoomCaptureView,Bool) set", "Void", "{ $0.isModelEnabled = $1 } as @MainActor @Sendable (inout RoomCaptureView, Bool) -> Void", { $0.isModelEnabled = $1 } as @MainActor @Sendable (inout RoomCaptureView, Bool) -> Void, главныйАктор: true)
        добавить("RoomPlan.RoomCaptureView.layoutSubviews(RoomCaptureView)", "Void", "{ $0.layoutSubviews() } as @MainActor @Sendable (RoomCaptureView) -> Void", { $0.layoutSubviews() } as @MainActor @Sendable (RoomCaptureView) -> Void, главныйАктор: true)
    }
}
