// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import BrowserEngineKit
import Foundation
import SafariServices

extension КаталогAPI {
    mutating func модуль594() {
        часть0()
    }

    private mutating func часть0() {
        добавить("SafariServices.SFAddToHomeScreenInfo.init(manifest:BrowserEngineKit.BEWebAppManifest)", "SFAddToHomeScreenInfo", "{ SFAddToHomeScreenInfo(manifest: $0) } as @MainActor @Sendable (BrowserEngineKit.BEWebAppManifest) -> SFAddToHomeScreenInfo", { SFAddToHomeScreenInfo(manifest: $0) } as @MainActor @Sendable (BrowserEngineKit.BEWebAppManifest) -> SFAddToHomeScreenInfo, зависимости: ["BrowserEngineKit"], главныйАктор: true)
        добавить("SafariServices.SFAddToHomeScreenInfo.manifest(SFAddToHomeScreenInfo)", "BrowserEngineKit.BEWebAppManifest", "{ $0.manifest } as @MainActor @Sendable (SFAddToHomeScreenInfo) -> BrowserEngineKit.BEWebAppManifest", { $0.manifest } as @MainActor @Sendable (SFAddToHomeScreenInfo) -> BrowserEngineKit.BEWebAppManifest, зависимости: ["BrowserEngineKit"], главныйАктор: true)
    }
}
