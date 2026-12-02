// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import WidgetKit

extension КаталогAPI {
    mutating func б59417940620bbb694f5122f8() {
        часть0()
    }

    private mutating func часть0() {
        добавить("WidgetKit.LevelOfDetail.!=(LevelOfDetail,LevelOfDetail)", "Bool", "{ $0 != $1 } as @MainActor @Sendable (LevelOfDetail, LevelOfDetail) -> Bool", { $0 != $1 } as @MainActor @Sendable (LevelOfDetail, LevelOfDetail) -> Bool, главныйАктор: true)
        добавить("WidgetKit.LevelOfDetail.==(LevelOfDetail,LevelOfDetail)", "Bool", "{ $0 == $1 } as @MainActor @Sendable (LevelOfDetail, LevelOfDetail) -> Bool", { $0 == $1 } as @MainActor @Sendable (LevelOfDetail, LevelOfDetail) -> Bool, главныйАктор: true)
        добавить("WidgetKit.LevelOfDetail.default()", "LevelOfDetail", "{ LevelOfDetail.default } as @MainActor @Sendable () -> LevelOfDetail", { LevelOfDetail.default } as @MainActor @Sendable () -> LevelOfDetail, главныйАктор: true)
        добавить("WidgetKit.LevelOfDetail.simplified()", "LevelOfDetail", "{ LevelOfDetail.simplified } as @MainActor @Sendable () -> LevelOfDetail", { LevelOfDetail.simplified } as @MainActor @Sendable () -> LevelOfDetail, главныйАктор: true)
        добавить("WidgetKit.WidgetFamily.accessoryCircular()", "WidgetFamily", "{ WidgetFamily.accessoryCircular } as @Sendable () -> WidgetFamily", { WidgetFamily.accessoryCircular } as @Sendable () -> WidgetFamily)
        добавить("WidgetKit.WidgetFamily.accessoryRectangular()", "WidgetFamily", "{ WidgetFamily.accessoryRectangular } as @Sendable () -> WidgetFamily", { WidgetFamily.accessoryRectangular } as @Sendable () -> WidgetFamily)
        добавить("WidgetKit.WidgetMountingStyle.!=(WidgetMountingStyle,WidgetMountingStyle)", "Bool", "{ $0 != $1 } as @Sendable (WidgetMountingStyle, WidgetMountingStyle) -> Bool", { $0 != $1 } as @Sendable (WidgetMountingStyle, WidgetMountingStyle) -> Bool)
        добавить("WidgetKit.WidgetMountingStyle.==(WidgetMountingStyle,WidgetMountingStyle)", "Bool", "{ $0 == $1 } as @Sendable (WidgetMountingStyle, WidgetMountingStyle) -> Bool", { $0 == $1 } as @Sendable (WidgetMountingStyle, WidgetMountingStyle) -> Bool)
        добавить("WidgetKit.WidgetMountingStyle.elevated()", "WidgetMountingStyle", "{ WidgetMountingStyle.elevated } as @Sendable () -> WidgetMountingStyle", { WidgetMountingStyle.elevated } as @Sendable () -> WidgetMountingStyle)
        добавить("WidgetKit.WidgetMountingStyle.hashValue(WidgetMountingStyle)", "Int", "{ $0.hashValue } as @Sendable (WidgetMountingStyle) -> Int", { $0.hashValue } as @Sendable (WidgetMountingStyle) -> Int)
        добавить("WidgetKit.WidgetMountingStyle.recessed()", "WidgetMountingStyle", "{ WidgetMountingStyle.recessed } as @Sendable () -> WidgetMountingStyle", { WidgetMountingStyle.recessed } as @Sendable () -> WidgetMountingStyle)
    }
}
