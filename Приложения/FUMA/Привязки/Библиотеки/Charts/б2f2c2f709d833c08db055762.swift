// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Charts
import Foundation

extension КаталогAPI {
    mutating func б2f2c2f709d833c08db055762() {
        часть0()
    }

    private mutating func часть0() {
        добавить("Charts.Chart3DRenderingStyle.!=(Chart3DRenderingStyle,Chart3DRenderingStyle)", "Bool", "{ $0 != $1 } as @MainActor @Sendable (Chart3DRenderingStyle, Chart3DRenderingStyle) -> Bool", { $0 != $1 } as @MainActor @Sendable (Chart3DRenderingStyle, Chart3DRenderingStyle) -> Bool, главныйАктор: true)
        добавить("Charts.Chart3DRenderingStyle.==(Chart3DRenderingStyle,Chart3DRenderingStyle)", "Bool", "{ $0 == $1 } as @MainActor @Sendable (Chart3DRenderingStyle, Chart3DRenderingStyle) -> Bool", { $0 == $1 } as @MainActor @Sendable (Chart3DRenderingStyle, Chart3DRenderingStyle) -> Bool, главныйАктор: true)
        добавить("Charts.Chart3DRenderingStyle.automatic()", "Chart3DRenderingStyle", "{ Chart3DRenderingStyle.automatic } as @MainActor @Sendable () -> Chart3DRenderingStyle", { Chart3DRenderingStyle.automatic } as @MainActor @Sendable () -> Chart3DRenderingStyle, главныйАктор: true)
        добавить("Charts.Chart3DRenderingStyle.flat()", "Chart3DRenderingStyle", "{ Chart3DRenderingStyle.flat } as @MainActor @Sendable () -> Chart3DRenderingStyle", { Chart3DRenderingStyle.flat } as @MainActor @Sendable () -> Chart3DRenderingStyle, главныйАктор: true)
        добавить("Charts.Chart3DRenderingStyle.hashValue(Chart3DRenderingStyle)", "Int", "{ $0.hashValue } as @MainActor @Sendable (Chart3DRenderingStyle) -> Int", { $0.hashValue } as @MainActor @Sendable (Chart3DRenderingStyle) -> Int, главныйАктор: true)
        добавить("Charts.Chart3DRenderingStyle.volumetric()", "Chart3DRenderingStyle", "{ Chart3DRenderingStyle.volumetric } as @MainActor @Sendable () -> Chart3DRenderingStyle", { Chart3DRenderingStyle.volumetric } as @MainActor @Sendable () -> Chart3DRenderingStyle, главныйАктор: true)
    }
}
