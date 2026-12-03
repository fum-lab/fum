// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Charts
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б731a86a4f203673921dfa36e_0() {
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
#endif
