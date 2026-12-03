// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if compiler(>=6.4) && canImport(AccessoryAccess) && arch(arm64)
// Создано генератором фум-привязки из карточек API.
import AutomaticAssessmentConfiguration
import Foundation

extension КаталогAPI {
    @available(macOS 27.3, *)
    mutating func подключитьКодыAutomaticAssessmentConfiguration() {
        часть0()
    }

    @available(macOS 27.3, *)
    private mutating func часть0() {
        добавить("AutomaticAssessmentConfiguration.AEAppleMenuItem.rawValue(AEAppleMenuItem)", "String", "{ $0.rawValue } as @Sendable (AEAppleMenuItem) -> String", { $0.rawValue } as @Sendable (AEAppleMenuItem) -> String)
        добавить("AutomaticAssessmentConfiguration.AEAssessmentConfiguration.AutocorrectMode.rawValue(AEAssessmentConfiguration.AutocorrectMode)", "UInt", "{ $0.rawValue } as @Sendable (AEAssessmentConfiguration.AutocorrectMode) -> UInt", { $0.rawValue } as @Sendable (AEAssessmentConfiguration.AutocorrectMode) -> UInt)
        добавить("AutomaticAssessmentConfiguration.AEAssessmentError.Code.rawValue(AEAssessmentError.Code)", "Int", "{ $0.rawValue } as @Sendable (AEAssessmentError.Code) -> Int", { $0.rawValue } as @Sendable (AEAssessmentError.Code) -> Int)
        добавить("AutomaticAssessmentConfiguration.AEMenuBarItem.rawValue(AEMenuBarItem)", "String", "{ $0.rawValue } as @Sendable (AEMenuBarItem) -> String", { $0.rawValue } as @Sendable (AEMenuBarItem) -> String)
        добавить("AutomaticAssessmentConfiguration.AEUserAccountType.rawValue(AEUserAccountType)", "Int", "{ $0.rawValue } as @Sendable (AEUserAccountType) -> Int", { $0.rawValue } as @Sendable (AEUserAccountType) -> Int)
    }
}
#endif
