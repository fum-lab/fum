// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if compiler(>=6.4) && canImport(AccessoryAccess) && arch(arm64)
// Создано генератором фум-привязки из карточек API.
import Foundation
import SharedWithYou

extension КаталогAPI {
    @available(macOS 27.3, *)
    mutating func подключитьКодыSharedWithYou() {
        часть0()
    }

    @available(macOS 27.3, *)
    private mutating func часть0() {
        добавить("SharedWithYou.SWAttributionView.BackgroundStyle.rawValue(SWAttributionView.BackgroundStyle)", "Int", "{ $0.rawValue } as @Sendable (SWAttributionView.BackgroundStyle) -> Int", { $0.rawValue } as @Sendable (SWAttributionView.BackgroundStyle) -> Int)
        добавить("SharedWithYou.SWAttributionView.DisplayContext.rawValue(SWAttributionView.DisplayContext)", "Int", "{ $0.rawValue } as @Sendable (SWAttributionView.DisplayContext) -> Int", { $0.rawValue } as @Sendable (SWAttributionView.DisplayContext) -> Int)
        добавить("SharedWithYou.SWAttributionView.HorizontalAlignment.rawValue(SWAttributionView.HorizontalAlignment)", "Int", "{ $0.rawValue } as @Sendable (SWAttributionView.HorizontalAlignment) -> Int", { $0.rawValue } as @Sendable (SWAttributionView.HorizontalAlignment) -> Int)
        добавить("SharedWithYou.SWHighlightCenterErrorCode.rawValue(SWHighlightCenterErrorCode)", "Int", "{ $0.rawValue } as @Sendable (SWHighlightCenterErrorCode) -> Int", { $0.rawValue } as @Sendable (SWHighlightCenterErrorCode) -> Int)
        добавить("SharedWithYou.SWHighlightChangeEventTrigger.rawValue(SWHighlightChangeEventTrigger)", "Int", "{ $0.rawValue } as @Sendable (SWHighlightChangeEventTrigger) -> Int", { $0.rawValue } as @Sendable (SWHighlightChangeEventTrigger) -> Int)
        добавить("SharedWithYou.SWHighlightMembershipEventTrigger.rawValue(SWHighlightMembershipEventTrigger)", "Int", "{ $0.rawValue } as @Sendable (SWHighlightMembershipEventTrigger) -> Int", { $0.rawValue } as @Sendable (SWHighlightMembershipEventTrigger) -> Int)
        добавить("SharedWithYou.SWHighlightPersistenceEventTrigger.rawValue(SWHighlightPersistenceEventTrigger)", "Int", "{ $0.rawValue } as @Sendable (SWHighlightPersistenceEventTrigger) -> Int", { $0.rawValue } as @Sendable (SWHighlightPersistenceEventTrigger) -> Int)
    }
}
#endif
