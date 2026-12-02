// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Charts
import Foundation

extension КаталогAPI {
    mutating func б731a86a4f203673921dfa36e() {
        часть0()
    }

    private mutating func часть0() {
        добавить("Charts.Chart3DCameraProjection.!=(Chart3DCameraProjection,Chart3DCameraProjection)", "Bool", "{ $0 != $1 } as @MainActor @Sendable (Chart3DCameraProjection, Chart3DCameraProjection) -> Bool", { $0 != $1 } as @MainActor @Sendable (Chart3DCameraProjection, Chart3DCameraProjection) -> Bool, главныйАктор: true)
        добавить("Charts.Chart3DCameraProjection.==(Chart3DCameraProjection,Chart3DCameraProjection)", "Bool", "{ $0 == $1 } as @MainActor @Sendable (Chart3DCameraProjection, Chart3DCameraProjection) -> Bool", { $0 == $1 } as @MainActor @Sendable (Chart3DCameraProjection, Chart3DCameraProjection) -> Bool, главныйАктор: true)
        добавить("Charts.Chart3DCameraProjection.automatic()", "Chart3DCameraProjection", "{ Chart3DCameraProjection.automatic } as @MainActor @Sendable () -> Chart3DCameraProjection", { Chart3DCameraProjection.automatic } as @MainActor @Sendable () -> Chart3DCameraProjection, главныйАктор: true)
        добавить("Charts.Chart3DCameraProjection.hashValue(Chart3DCameraProjection)", "Int", "{ $0.hashValue } as @MainActor @Sendable (Chart3DCameraProjection) -> Int", { $0.hashValue } as @MainActor @Sendable (Chart3DCameraProjection) -> Int, главныйАктор: true)
        добавить("Charts.Chart3DCameraProjection.orthographic()", "Chart3DCameraProjection", "{ Chart3DCameraProjection.orthographic } as @MainActor @Sendable () -> Chart3DCameraProjection", { Chart3DCameraProjection.orthographic } as @MainActor @Sendable () -> Chart3DCameraProjection, главныйАктор: true)
        добавить("Charts.Chart3DCameraProjection.perspective()", "Chart3DCameraProjection", "{ Chart3DCameraProjection.perspective } as @MainActor @Sendable () -> Chart3DCameraProjection", { Chart3DCameraProjection.perspective } as @MainActor @Sendable () -> Chart3DCameraProjection, главныйАктор: true)
    }
}
