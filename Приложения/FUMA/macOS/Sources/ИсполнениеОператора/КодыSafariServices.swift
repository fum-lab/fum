// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if compiler(>=6.4) && canImport(AccessoryAccess) && arch(arm64)
// Создано генератором фум-привязки из карточек API.
import Foundation
import SafariServices

extension КаталогAPI {
    @available(macOS 27.3, *)
    mutating func подключитьКодыSafariServices() {
        часть0()
    }

    @available(macOS 27.3, *)
    private mutating func часть0() {
        добавить("SafariServices.SFErrorCode.rawValue(SFErrorCode)", "Int", "{ $0.rawValue } as @Sendable (SFErrorCode) -> Int", { $0.rawValue } as @Sendable (SFErrorCode) -> Int)
        добавить("SafariServices.SFSafariServicesVersion.rawValue(SFSafariServicesVersion)", "Int", "{ $0.rawValue } as @Sendable (SFSafariServicesVersion) -> Int", { $0.rawValue } as @Sendable (SFSafariServicesVersion) -> Int)
        добавить("SafariServices.SFSafariSettingsError.rawValue(SFSafariSettingsError)", "Int", "{ $0.rawValue } as @Sendable (SFSafariSettingsError) -> Int", { $0.rawValue } as @Sendable (SFSafariSettingsError) -> Int)
    }
}
#endif
