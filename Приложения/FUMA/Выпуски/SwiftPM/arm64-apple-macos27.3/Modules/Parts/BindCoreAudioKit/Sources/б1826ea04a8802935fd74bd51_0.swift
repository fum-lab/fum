// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreAudioKit
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б1826ea04a8802935fd74bd51_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("CoreAudioKit.AUAudioUnitViewConfiguration.height(AUAudioUnitViewConfiguration)", "CGFloat", "{ $0.height } as @MainActor @Sendable (AUAudioUnitViewConfiguration) -> CGFloat", { $0.height } as @MainActor @Sendable (AUAudioUnitViewConfiguration) -> CGFloat, главныйАктор: true)
        добавить("CoreAudioKit.AUAudioUnitViewConfiguration.hostHasController(AUAudioUnitViewConfiguration)", "Bool", "{ $0.hostHasController } as @MainActor @Sendable (AUAudioUnitViewConfiguration) -> Bool", { $0.hostHasController } as @MainActor @Sendable (AUAudioUnitViewConfiguration) -> Bool, главныйАктор: true)
        добавить("CoreAudioKit.AUAudioUnitViewConfiguration.init(coder:Foundation.NSCoder)", "AUAudioUnitViewConfiguration?", "{ AUAudioUnitViewConfiguration(coder: $0) } as @MainActor @Sendable (Foundation.NSCoder) -> AUAudioUnitViewConfiguration?", { AUAudioUnitViewConfiguration(coder: $0) } as @MainActor @Sendable (Foundation.NSCoder) -> AUAudioUnitViewConfiguration?, главныйАктор: true)
        добавить("CoreAudioKit.AUAudioUnitViewConfiguration.init(width:CGFloat,height:CGFloat,hostHasController:Bool)", "AUAudioUnitViewConfiguration", "{ AUAudioUnitViewConfiguration(width: $0, height: $1, hostHasController: $2) } as @MainActor @Sendable (CGFloat, CGFloat, Bool) -> AUAudioUnitViewConfiguration", { AUAudioUnitViewConfiguration(width: $0, height: $1, hostHasController: $2) } as @MainActor @Sendable (CGFloat, CGFloat, Bool) -> AUAudioUnitViewConfiguration, главныйАктор: true)
        добавить("CoreAudioKit.AUAudioUnitViewConfiguration.width(AUAudioUnitViewConfiguration)", "CGFloat", "{ $0.width } as @MainActor @Sendable (AUAudioUnitViewConfiguration) -> CGFloat", { $0.width } as @MainActor @Sendable (AUAudioUnitViewConfiguration) -> CGFloat, главныйАктор: true)
    }
}
#endif
