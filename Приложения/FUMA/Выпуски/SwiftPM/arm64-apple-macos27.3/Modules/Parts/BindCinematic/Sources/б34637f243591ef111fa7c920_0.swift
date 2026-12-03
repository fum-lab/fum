// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Cinematic
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б34637f243591ef111fa7c920_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("Cinematic.CNAssetPreprocessConfiguration.destinationAssetURL(CNAssetPreprocessConfiguration)", "Foundation.URL", "{ $0.destinationAssetURL } as @MainActor @Sendable (CNAssetPreprocessConfiguration) -> Foundation.URL", { $0.destinationAssetURL } as @MainActor @Sendable (CNAssetPreprocessConfiguration) -> Foundation.URL, главныйАктор: true)
        добавить("Cinematic.CNAssetPreprocessConfiguration.init(destinationAssetURL:Foundation.URL)", "CNAssetPreprocessConfiguration", "{ CNAssetPreprocessConfiguration(destinationAssetURL: $0) } as @MainActor @Sendable (Foundation.URL) -> CNAssetPreprocessConfiguration", { CNAssetPreprocessConfiguration(destinationAssetURL: $0) } as @MainActor @Sendable (Foundation.URL) -> CNAssetPreprocessConfiguration, главныйАктор: true)
        добавить("Cinematic.CNAssetPreprocessConfiguration.referenceSourceAssetTracks(CNAssetPreprocessConfiguration)", "Bool", "{ $0.referenceSourceAssetTracks } as @MainActor @Sendable (CNAssetPreprocessConfiguration) -> Bool", { $0.referenceSourceAssetTracks } as @MainActor @Sendable (CNAssetPreprocessConfiguration) -> Bool, главныйАктор: true)
        добавитьИзменение("Cinematic.CNAssetPreprocessConfiguration.referenceSourceAssetTracks(CNAssetPreprocessConfiguration,Bool) set", "Void", "{ $0.referenceSourceAssetTracks = $1 } as @MainActor @Sendable (inout CNAssetPreprocessConfiguration, Bool) -> Void", { $0.referenceSourceAssetTracks = $1 } as @MainActor @Sendable (inout CNAssetPreprocessConfiguration, Bool) -> Void, главныйАктор: true)
    }
}
#endif
