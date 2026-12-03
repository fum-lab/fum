// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import ManagedAppDistribution

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б19fe95d4607a855790b17a5a_0() {
        часть0()
        часть48()
    }

    private mutating func часть0() {
        добавить("ManagedAppDistribution.ManagedApp.!=(ManagedApp,ManagedApp)", "Bool", "{ $0 != $1 } as @Sendable (ManagedApp, ManagedApp) -> Bool", { $0 != $1 } as @Sendable (ManagedApp, ManagedApp) -> Bool)
        добавить("ManagedAppDistribution.ManagedApp.==(ManagedApp,ManagedApp)", "Bool", "{ $0 == $1 } as @Sendable (ManagedApp, ManagedApp) -> Bool", { $0 == $1 } as @Sendable (ManagedApp, ManagedApp) -> Bool)
        добавить("ManagedAppDistribution.ManagedApp.Platform.!=(ManagedApp.Platform,ManagedApp.Platform)", "Bool", "{ $0 != $1 } as @Sendable (ManagedApp.Platform, ManagedApp.Platform) -> Bool", { $0 != $1 } as @Sendable (ManagedApp.Platform, ManagedApp.Platform) -> Bool)
        добавить("ManagedAppDistribution.ManagedApp.Platform.==(ManagedApp.Platform,ManagedApp.Platform)", "Bool", "{ $0 == $1 } as @Sendable (ManagedApp.Platform, ManagedApp.Platform) -> Bool", { $0 == $1 } as @Sendable (ManagedApp.Platform, ManagedApp.Platform) -> Bool)
        добавить("ManagedAppDistribution.ManagedApp.Platform.description(ManagedApp.Platform)", "String", "{ $0.description } as @Sendable (ManagedApp.Platform) -> String", { $0.description } as @Sendable (ManagedApp.Platform) -> String)
        добавить("ManagedAppDistribution.ManagedApp.Platform.hashValue(ManagedApp.Platform)", "Int", "{ $0.hashValue } as @Sendable (ManagedApp.Platform) -> Int", { $0.hashValue } as @Sendable (ManagedApp.Platform) -> Int)
        добавить("ManagedAppDistribution.ManagedApp.Platform.iOS()", "ManagedApp.Platform", "{ ManagedApp.Platform.iOS } as @Sendable () -> ManagedApp.Platform", { ManagedApp.Platform.iOS } as @Sendable () -> ManagedApp.Platform)
        добавить("ManagedAppDistribution.ManagedApp.Platform.macOS()", "ManagedApp.Platform", "{ ManagedApp.Platform.macOS } as @Sendable () -> ManagedApp.Platform", { ManagedApp.Platform.macOS } as @Sendable () -> ManagedApp.Platform)
        добавить("ManagedAppDistribution.ManagedApp.Platform.visionOS()", "ManagedApp.Platform", "{ ManagedApp.Platform.visionOS } as @Sendable () -> ManagedApp.Platform", { ManagedApp.Platform.visionOS } as @Sendable () -> ManagedApp.Platform)
        добавить("ManagedAppDistribution.ManagedApp.contentRating(ManagedApp)", "String?", "{ $0.contentRating } as @Sendable (ManagedApp) -> String?", { $0.contentRating } as @Sendable (ManagedApp) -> String?)
        добавить("ManagedAppDistribution.ManagedApp.copyright(ManagedApp)", "String?", "{ $0.copyright } as @Sendable (ManagedApp) -> String?", { $0.copyright } as @Sendable (ManagedApp) -> String?)
        добавить("ManagedAppDistribution.ManagedApp.description(ManagedApp)", "String?", "{ $0.description } as @Sendable (ManagedApp) -> String?", { $0.description } as @Sendable (ManagedApp) -> String?)
        добавить("ManagedAppDistribution.ManagedApp.developerWebsite(ManagedApp)", "Foundation.URL?", "{ $0.developerWebsite } as @Sendable (ManagedApp) -> Foundation.URL?", { $0.developerWebsite } as @Sendable (ManagedApp) -> Foundation.URL?)
        добавить("ManagedAppDistribution.ManagedApp.genres(ManagedApp)", "[String]", "{ $0.genres } as @Sendable (ManagedApp) -> [String]", { $0.genres } as @Sendable (ManagedApp) -> [String])
        добавить("ManagedAppDistribution.ManagedApp.hashValue(ManagedApp)", "Int", "{ $0.hashValue } as @Sendable (ManagedApp) -> Int", { $0.hashValue } as @Sendable (ManagedApp) -> Int)
        добавить("ManagedAppDistribution.ManagedApp.iconURL(ManagedApp,CGSize)", "Foundation.URL?", "{ $0.iconURL(fitting: $1) } as @Sendable (ManagedApp, CGSize) -> Foundation.URL?", { $0.iconURL(fitting: $1) } as @Sendable (ManagedApp, CGSize) -> Foundation.URL?)
        добавить("ManagedAppDistribution.ManagedApp.id(ManagedApp)", "String", "{ $0.id } as @Sendable (ManagedApp) -> String", { $0.id } as @Sendable (ManagedApp) -> String)
        добавитьОжидание("ManagedAppDistribution.ManagedApp.licenseAgreementText(ManagedApp) async", "Foundation.AttributedString?", "{ await $0.licenseAgreementText } as @Sendable (ManagedApp) async -> Foundation.AttributedString?", { await $0.licenseAgreementText } as @Sendable (ManagedApp) async -> Foundation.AttributedString?)
        добавить("ManagedAppDistribution.ManagedApp.name(ManagedApp)", "String", "{ $0.name } as @Sendable (ManagedApp) -> String", { $0.name } as @Sendable (ManagedApp) -> String)
        добавить("ManagedAppDistribution.ManagedApp.platform(ManagedApp)", "Platform", "{ $0.platform } as @Sendable (ManagedApp) -> Platform", { $0.platform } as @Sendable (ManagedApp) -> Platform)
        добавить("ManagedAppDistribution.ManagedApp.privacyPolicy(ManagedApp)", "Foundation.URL?", "{ $0.privacyPolicy } as @Sendable (ManagedApp) -> Foundation.URL?", { $0.privacyPolicy } as @Sendable (ManagedApp) -> Foundation.URL?)
        добавить("ManagedAppDistribution.ManagedApp.releaseDate(ManagedApp)", "Foundation.Date?", "{ $0.releaseDate } as @Sendable (ManagedApp) -> Foundation.Date?", { $0.releaseDate } as @Sendable (ManagedApp) -> Foundation.Date?)
        добавить("ManagedAppDistribution.ManagedApp.releaseNotes(ManagedApp)", "String?", "{ $0.releaseNotes } as @Sendable (ManagedApp) -> String?", { $0.releaseNotes } as @Sendable (ManagedApp) -> String?)
        добавить("ManagedAppDistribution.ManagedApp.requirements(ManagedApp)", "String?", "{ $0.requirements } as @Sendable (ManagedApp) -> String?", { $0.requirements } as @Sendable (ManagedApp) -> String?)
        добавить("ManagedAppDistribution.ManagedApp.screenshotURLs(ManagedApp,CGSize)", "[Foundation.URL]", "{ $0.screenshotURLs(fitting: $1) } as @Sendable (ManagedApp, CGSize) -> [Foundation.URL]", { $0.screenshotURLs(fitting: $1) } as @Sendable (ManagedApp, CGSize) -> [Foundation.URL])
        добавить("ManagedAppDistribution.ManagedApp.seller(ManagedApp)", "String?", "{ $0.seller } as @Sendable (ManagedApp) -> String?", { $0.seller } as @Sendable (ManagedApp) -> String?)
        добавить("ManagedAppDistribution.ManagedApp.subtitle(ManagedApp)", "String?", "{ $0.subtitle } as @Sendable (ManagedApp) -> String?", { $0.subtitle } as @Sendable (ManagedApp) -> String?)
        добавить("ManagedAppDistribution.ManagedApp.version(ManagedApp)", "String?", "{ $0.version } as @Sendable (ManagedApp) -> String?", { $0.version } as @Sendable (ManagedApp) -> String?)
        добавить("ManagedAppDistribution.ManagedAppDistributionError.!=(ManagedAppDistributionError,ManagedAppDistributionError)", "Bool", "{ $0 != $1 } as @Sendable (ManagedAppDistributionError, ManagedAppDistributionError) -> Bool", { $0 != $1 } as @Sendable (ManagedAppDistributionError, ManagedAppDistributionError) -> Bool)
        добавить("ManagedAppDistribution.ManagedAppDistributionError.==(ManagedAppDistributionError,ManagedAppDistributionError)", "Bool", "{ $0 == $1 } as @Sendable (ManagedAppDistributionError, ManagedAppDistributionError) -> Bool", { $0 == $1 } as @Sendable (ManagedAppDistributionError, ManagedAppDistributionError) -> Bool)
        добавить("ManagedAppDistribution.ManagedAppDistributionError.appNotManaged()", "ManagedAppDistributionError", "{ ManagedAppDistributionError.appNotManaged } as @Sendable () -> ManagedAppDistributionError", { ManagedAppDistributionError.appNotManaged } as @Sendable () -> ManagedAppDistributionError)
        добавить("ManagedAppDistribution.ManagedAppDistributionError.attemptRecovery(ManagedAppDistributionError,Int)", "Bool", "{ $0.attemptRecovery(optionIndex: $1) } as @Sendable (ManagedAppDistributionError, Int) -> Bool", { $0.attemptRecovery(optionIndex: $1) } as @Sendable (ManagedAppDistributionError, Int) -> Bool)
        добавить("ManagedAppDistribution.ManagedAppDistributionError.description(ManagedAppDistributionError)", "String", "{ $0.description } as @Sendable (ManagedAppDistributionError) -> String", { $0.description } as @Sendable (ManagedAppDistributionError) -> String)
        добавить("ManagedAppDistribution.ManagedAppDistributionError.deviceNotManaged()", "ManagedAppDistributionError", "{ ManagedAppDistributionError.deviceNotManaged } as @Sendable () -> ManagedAppDistributionError", { ManagedAppDistributionError.deviceNotManaged } as @Sendable () -> ManagedAppDistributionError)
        добавить("ManagedAppDistribution.ManagedAppDistributionError.errorDescription(ManagedAppDistributionError)", "String?", "{ $0.errorDescription } as @Sendable (ManagedAppDistributionError) -> String?", { $0.errorDescription } as @Sendable (ManagedAppDistributionError) -> String?)
        добавить("ManagedAppDistribution.ManagedAppDistributionError.failureReason(ManagedAppDistributionError)", "String?", "{ $0.failureReason } as @Sendable (ManagedAppDistributionError) -> String?", { $0.failureReason } as @Sendable (ManagedAppDistributionError) -> String?)
        добавить("ManagedAppDistribution.ManagedAppDistributionError.hashValue(ManagedAppDistributionError)", "Int", "{ $0.hashValue } as @Sendable (ManagedAppDistributionError) -> Int", { $0.hashValue } as @Sendable (ManagedAppDistributionError) -> Int)
        добавить("ManagedAppDistribution.ManagedAppDistributionError.helpAnchor(ManagedAppDistributionError)", "String?", "{ $0.helpAnchor } as @Sendable (ManagedAppDistributionError) -> String?", { $0.helpAnchor } as @Sendable (ManagedAppDistributionError) -> String?)
        добавить("ManagedAppDistribution.ManagedAppDistributionError.licenseNotFound()", "ManagedAppDistributionError", "{ ManagedAppDistributionError.licenseNotFound } as @Sendable () -> ManagedAppDistributionError", { ManagedAppDistributionError.licenseNotFound } as @Sendable () -> ManagedAppDistributionError)
        добавить("ManagedAppDistribution.ManagedAppDistributionError.localizedDescription(ManagedAppDistributionError)", "String", "{ $0.localizedDescription } as @Sendable (ManagedAppDistributionError) -> String", { $0.localizedDescription } as @Sendable (ManagedAppDistributionError) -> String)
        добавить("ManagedAppDistribution.ManagedAppDistributionError.localizedStringResource(ManagedAppDistributionError)", "Foundation.LocalizedStringResource", "{ $0.localizedStringResource } as @Sendable (ManagedAppDistributionError) -> Foundation.LocalizedStringResource", { $0.localizedStringResource } as @Sendable (ManagedAppDistributionError) -> Foundation.LocalizedStringResource)
        добавить("ManagedAppDistribution.ManagedAppDistributionError.networkError()", "ManagedAppDistributionError", "{ ManagedAppDistributionError.networkError } as @Sendable () -> ManagedAppDistributionError", { ManagedAppDistributionError.networkError } as @Sendable () -> ManagedAppDistributionError)
        добавить("ManagedAppDistribution.ManagedAppDistributionError.recoveryOptions(ManagedAppDistributionError)", "[String]", "{ $0.recoveryOptions } as @Sendable (ManagedAppDistributionError) -> [String]", { $0.recoveryOptions } as @Sendable (ManagedAppDistributionError) -> [String])
        добавить("ManagedAppDistribution.ManagedAppDistributionError.recoverySuggestion(ManagedAppDistributionError)", "String?", "{ $0.recoverySuggestion } as @Sendable (ManagedAppDistributionError) -> String?", { $0.recoverySuggestion } as @Sendable (ManagedAppDistributionError) -> String?)
        добавить("ManagedAppDistribution.ManagedAppDistributionError.unrecoverableError()", "ManagedAppDistributionError", "{ ManagedAppDistributionError.unrecoverableError } as @Sendable () -> ManagedAppDistributionError", { ManagedAppDistributionError.unrecoverableError } as @Sendable () -> ManagedAppDistributionError)
        добавить("ManagedAppDistribution.ManagedAppDistributionError.unsupportedPlatform()", "ManagedAppDistributionError", "{ ManagedAppDistributionError.unsupportedPlatform } as @Sendable () -> ManagedAppDistributionError", { ManagedAppDistributionError.unsupportedPlatform } as @Sendable () -> ManagedAppDistributionError)
        добавить("ManagedAppDistribution.ManagedAppLibrary.ManagedApps.makeAsyncIterator(ManagedAppLibrary.ManagedApps)", "ManagedAppLibrary.ManagedApps.AsyncIterator", "{ $0.makeAsyncIterator() } as @MainActor @Sendable (ManagedAppLibrary.ManagedApps) -> ManagedAppLibrary.ManagedApps.AsyncIterator", { $0.makeAsyncIterator() } as @MainActor @Sendable (ManagedAppLibrary.ManagedApps) -> ManagedAppLibrary.ManagedApps.AsyncIterator, главныйАктор: true)
        добавить("ManagedAppDistribution.ManagedAppLibrary.availableApps(ManagedAppLibrary)", "ManagedAppLibrary.ManagedApps", "{ $0.availableApps } as @MainActor @Sendable (ManagedAppLibrary) -> ManagedAppLibrary.ManagedApps", { $0.availableApps } as @MainActor @Sendable (ManagedAppLibrary) -> ManagedAppLibrary.ManagedApps, главныйАктор: true)
    }

    private mutating func часть48() {
        добавить("ManagedAppDistribution.ManagedAppLibrary.currentDistributor()", "ManagedAppLibrary", "{ ManagedAppLibrary.currentDistributor } as @Sendable () -> ManagedAppLibrary", { ManagedAppLibrary.currentDistributor } as @Sendable () -> ManagedAppLibrary)
        добавить("ManagedAppDistribution.Platform.!=(Platform,Platform)", "Bool", "{ $0 != $1 } as @Sendable (Platform, Platform) -> Bool", { $0 != $1 } as @Sendable (Platform, Platform) -> Bool)
        добавить("ManagedAppDistribution.Platform.==(Platform,Platform)", "Bool", "{ $0 == $1 } as @Sendable (Platform, Platform) -> Bool", { $0 == $1 } as @Sendable (Platform, Platform) -> Bool)
        добавить("ManagedAppDistribution.Platform.description(Platform)", "String", "{ $0.description } as @Sendable (Platform) -> String", { $0.description } as @Sendable (Platform) -> String)
        добавить("ManagedAppDistribution.Platform.hashValue(Platform)", "Int", "{ $0.hashValue } as @Sendable (Platform) -> Int", { $0.hashValue } as @Sendable (Platform) -> Int)
        добавить("ManagedAppDistribution.Platform.iOS()", "Platform", "{ Platform.iOS } as @Sendable () -> Platform", { Platform.iOS } as @Sendable () -> Platform)
        добавить("ManagedAppDistribution.Platform.macOS()", "Platform", "{ Platform.macOS } as @Sendable () -> Platform", { Platform.macOS } as @Sendable () -> Platform)
        добавить("ManagedAppDistribution.Platform.visionOS()", "Platform", "{ Platform.visionOS } as @Sendable () -> Platform", { Platform.visionOS } as @Sendable () -> Platform)
    }
}
#endif
