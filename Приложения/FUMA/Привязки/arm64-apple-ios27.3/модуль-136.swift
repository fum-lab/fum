// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import CoreAudioKit
import Foundation

extension КаталогAPI {
    mutating func модуль136() {
        часть0()
    }

    private mutating func часть0() {
        добавить("CoreAudioKit.AUAppleCustomViewLoader.init()", "AUAppleCustomViewLoader", "{ AUAppleCustomViewLoader() } as @MainActor @Sendable () -> AUAppleCustomViewLoader", { AUAppleCustomViewLoader() } as @MainActor @Sendable () -> AUAppleCustomViewLoader, главныйАктор: true)
        добавить("CoreAudioKit.AUAudioUnitViewConfiguration.height(AUAudioUnitViewConfiguration)", "CGFloat", "{ $0.height } as @MainActor @Sendable (AUAudioUnitViewConfiguration) -> CGFloat", { $0.height } as @MainActor @Sendable (AUAudioUnitViewConfiguration) -> CGFloat, главныйАктор: true)
        добавить("CoreAudioKit.AUAudioUnitViewConfiguration.hostHasController(AUAudioUnitViewConfiguration)", "Bool", "{ $0.hostHasController } as @MainActor @Sendable (AUAudioUnitViewConfiguration) -> Bool", { $0.hostHasController } as @MainActor @Sendable (AUAudioUnitViewConfiguration) -> Bool, главныйАктор: true)
        добавить("CoreAudioKit.AUAudioUnitViewConfiguration.init(coder:Foundation.NSCoder)", "AUAudioUnitViewConfiguration?", "{ AUAudioUnitViewConfiguration(coder: $0) } as @MainActor @Sendable (Foundation.NSCoder) -> AUAudioUnitViewConfiguration?", { AUAudioUnitViewConfiguration(coder: $0) } as @MainActor @Sendable (Foundation.NSCoder) -> AUAudioUnitViewConfiguration?, главныйАктор: true)
        добавить("CoreAudioKit.AUAudioUnitViewConfiguration.init(width:CGFloat,height:CGFloat,hostHasController:Bool)", "AUAudioUnitViewConfiguration", "{ AUAudioUnitViewConfiguration(width: $0, height: $1, hostHasController: $2) } as @MainActor @Sendable (CGFloat, CGFloat, Bool) -> AUAudioUnitViewConfiguration", { AUAudioUnitViewConfiguration(width: $0, height: $1, hostHasController: $2) } as @MainActor @Sendable (CGFloat, CGFloat, Bool) -> AUAudioUnitViewConfiguration, главныйАктор: true)
        добавить("CoreAudioKit.AUAudioUnitViewConfiguration.width(AUAudioUnitViewConfiguration)", "CGFloat", "{ $0.width } as @MainActor @Sendable (AUAudioUnitViewConfiguration) -> CGFloat", { $0.width } as @MainActor @Sendable (AUAudioUnitViewConfiguration) -> CGFloat, главныйАктор: true)
        добавить("CoreAudioKit.AUGenericViewInternal.init(coder:Foundation.NSCoder)", "AUGenericViewInternal?", "{ AUGenericViewInternal(coder: $0) } as @MainActor @Sendable (Foundation.NSCoder) -> AUGenericViewInternal?", { AUGenericViewInternal(coder: $0) } as @MainActor @Sendable (Foundation.NSCoder) -> AUGenericViewInternal?, главныйАктор: true)
        добавить("CoreAudioKit.AUGenericViewInternal.init(frame:CGRect)", "AUGenericViewInternal", "{ AUGenericViewInternal(frame: $0) } as @MainActor @Sendable (CGRect) -> AUGenericViewInternal", { AUGenericViewInternal(frame: $0) } as @MainActor @Sendable (CGRect) -> AUGenericViewInternal, главныйАктор: true)
        добавить("CoreAudioKit.AUGenericViewInternal.removeFromSuperview(AUGenericViewInternal)", "Void", "{ $0.removeFromSuperview() } as @MainActor @Sendable (AUGenericViewInternal) -> Void", { $0.removeFromSuperview() } as @MainActor @Sendable (AUGenericViewInternal) -> Void, главныйАктор: true)
        добавить("CoreAudioKit.AUGenericViewInternal.removeScheduledUpdatesTimer(AUGenericViewInternal)", "Void", "{ $0.removeScheduledUpdatesTimer() } as @MainActor @Sendable (AUGenericViewInternal) -> Void", { $0.removeScheduledUpdatesTimer() } as @MainActor @Sendable (AUGenericViewInternal) -> Void, главныйАктор: true)
        добавить("CoreAudioKit.AUGenericViewInternal.showSingleClumpIndex(AUGenericViewInternal)", "Int?", "{ $0.showSingleClumpIndex } as @MainActor @Sendable (AUGenericViewInternal) -> Int?", { $0.showSingleClumpIndex } as @MainActor @Sendable (AUGenericViewInternal) -> Int?, главныйАктор: true)
        добавитьИзменение("CoreAudioKit.AUGenericViewInternal.showSingleClumpIndex(AUGenericViewInternal,Int?) set", "Void", "{ $0.showSingleClumpIndex = $1 } as @MainActor @Sendable (inout AUGenericViewInternal, Int?) -> Void", { $0.showSingleClumpIndex = $1 } as @MainActor @Sendable (inout AUGenericViewInternal, Int?) -> Void, главныйАктор: true)
    }
}
