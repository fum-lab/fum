// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CallKit
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бb753dcb2df0706aa4142c5e5_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("CallKit.CXCallDirectoryPhoneNumberMax() get", "CXCallDirectoryPhoneNumber", "{ CallKit.CXCallDirectoryPhoneNumberMax } as @Sendable () -> CXCallDirectoryPhoneNumber", { CallKit.CXCallDirectoryPhoneNumberMax } as @Sendable () -> CXCallDirectoryPhoneNumber)
        добавить("CallKit.CXProviderConfiguration.iconTemplateImageData(CXProviderConfiguration)", "Foundation.Data?", "{ $0.iconTemplateImageData } as @MainActor @Sendable (CXProviderConfiguration) -> Foundation.Data?", { $0.iconTemplateImageData } as @MainActor @Sendable (CXProviderConfiguration) -> Foundation.Data?, главныйАктор: true)
        добавитьИзменение("CallKit.CXProviderConfiguration.iconTemplateImageData(CXProviderConfiguration,Foundation.Data?) set", "Void", "{ $0.iconTemplateImageData = $1 } as @MainActor @Sendable (inout CXProviderConfiguration, Foundation.Data?) -> Void", { $0.iconTemplateImageData = $1 } as @MainActor @Sendable (inout CXProviderConfiguration, Foundation.Data?) -> Void, главныйАктор: true)
        добавить("CallKit.CXProviderConfiguration.includesCallsInRecents(CXProviderConfiguration)", "Bool", "{ $0.includesCallsInRecents } as @MainActor @Sendable (CXProviderConfiguration) -> Bool", { $0.includesCallsInRecents } as @MainActor @Sendable (CXProviderConfiguration) -> Bool, главныйАктор: true)
        добавитьИзменение("CallKit.CXProviderConfiguration.includesCallsInRecents(CXProviderConfiguration,Bool) set", "Void", "{ $0.includesCallsInRecents = $1 } as @MainActor @Sendable (inout CXProviderConfiguration, Bool) -> Void", { $0.includesCallsInRecents = $1 } as @MainActor @Sendable (inout CXProviderConfiguration, Bool) -> Void, главныйАктор: true)
        добавить("CallKit.CXProviderConfiguration.init()", "CXProviderConfiguration", "{ CXProviderConfiguration() } as @MainActor @Sendable () -> CXProviderConfiguration", { CXProviderConfiguration() } as @MainActor @Sendable () -> CXProviderConfiguration, главныйАктор: true)
        добавить("CallKit.CXProviderConfiguration.maximumCallGroups(CXProviderConfiguration)", "Int", "{ $0.maximumCallGroups } as @MainActor @Sendable (CXProviderConfiguration) -> Int", { $0.maximumCallGroups } as @MainActor @Sendable (CXProviderConfiguration) -> Int, главныйАктор: true)
        добавитьИзменение("CallKit.CXProviderConfiguration.maximumCallGroups(CXProviderConfiguration,Int) set", "Void", "{ $0.maximumCallGroups = $1 } as @MainActor @Sendable (inout CXProviderConfiguration, Int) -> Void", { $0.maximumCallGroups = $1 } as @MainActor @Sendable (inout CXProviderConfiguration, Int) -> Void, главныйАктор: true)
        добавить("CallKit.CXProviderConfiguration.maximumCallsPerCallGroup(CXProviderConfiguration)", "Int", "{ $0.maximumCallsPerCallGroup } as @MainActor @Sendable (CXProviderConfiguration) -> Int", { $0.maximumCallsPerCallGroup } as @MainActor @Sendable (CXProviderConfiguration) -> Int, главныйАктор: true)
        добавитьИзменение("CallKit.CXProviderConfiguration.maximumCallsPerCallGroup(CXProviderConfiguration,Int) set", "Void", "{ $0.maximumCallsPerCallGroup = $1 } as @MainActor @Sendable (inout CXProviderConfiguration, Int) -> Void", { $0.maximumCallsPerCallGroup = $1 } as @MainActor @Sendable (inout CXProviderConfiguration, Int) -> Void, главныйАктор: true)
        добавить("CallKit.CXProviderConfiguration.ringtoneSound(CXProviderConfiguration)", "String?", "{ $0.ringtoneSound } as @MainActor @Sendable (CXProviderConfiguration) -> String?", { $0.ringtoneSound } as @MainActor @Sendable (CXProviderConfiguration) -> String?, главныйАктор: true)
        добавитьИзменение("CallKit.CXProviderConfiguration.ringtoneSound(CXProviderConfiguration,String?) set", "Void", "{ $0.ringtoneSound = $1 } as @MainActor @Sendable (inout CXProviderConfiguration, String?) -> Void", { $0.ringtoneSound = $1 } as @MainActor @Sendable (inout CXProviderConfiguration, String?) -> Void, главныйАктор: true)
        добавить("CallKit.CXProviderConfiguration.supportsAudioTranslation(CXProviderConfiguration)", "Bool", "{ $0.supportsAudioTranslation } as @MainActor @Sendable (CXProviderConfiguration) -> Bool", { $0.supportsAudioTranslation } as @MainActor @Sendable (CXProviderConfiguration) -> Bool, главныйАктор: true)
        добавитьИзменение("CallKit.CXProviderConfiguration.supportsAudioTranslation(CXProviderConfiguration,Bool) set", "Void", "{ $0.supportsAudioTranslation = $1 } as @MainActor @Sendable (inout CXProviderConfiguration, Bool) -> Void", { $0.supportsAudioTranslation = $1 } as @MainActor @Sendable (inout CXProviderConfiguration, Bool) -> Void, главныйАктор: true)
        добавить("CallKit.CXProviderConfiguration.supportsVideo(CXProviderConfiguration)", "Bool", "{ $0.supportsVideo } as @MainActor @Sendable (CXProviderConfiguration) -> Bool", { $0.supportsVideo } as @MainActor @Sendable (CXProviderConfiguration) -> Bool, главныйАктор: true)
        добавитьИзменение("CallKit.CXProviderConfiguration.supportsVideo(CXProviderConfiguration,Bool) set", "Void", "{ $0.supportsVideo = $1 } as @MainActor @Sendable (inout CXProviderConfiguration, Bool) -> Void", { $0.supportsVideo = $1 } as @MainActor @Sendable (inout CXProviderConfiguration, Bool) -> Void, главныйАктор: true)
    }
}
#endif
