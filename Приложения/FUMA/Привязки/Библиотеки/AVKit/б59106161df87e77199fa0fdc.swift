// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import AVFoundation
import AVKit
import Foundation

extension КаталогAPI {
    mutating func б59106161df87e77199fa0fdc() {
        часть0()
    }

    private mutating func часть0() {
        добавить("AVKit.AVContentProposal.metadata(AVContentProposal)", "[AVFoundation.AVMetadataItem]", "{ $0.metadata } as @MainActor @Sendable (AVContentProposal) -> [AVFoundation.AVMetadataItem]", { $0.metadata } as @MainActor @Sendable (AVContentProposal) -> [AVFoundation.AVMetadataItem], зависимости: ["AVFoundation"], главныйАктор: true)
        добавитьИзменение("AVKit.AVContentProposal.metadata(AVContentProposal,[AVFoundation.AVMetadataItem]) set", "Void", "{ $0.metadata = $1 } as @MainActor @Sendable (inout AVContentProposal, [AVFoundation.AVMetadataItem]) -> Void", { $0.metadata = $1 } as @MainActor @Sendable (inout AVContentProposal, [AVFoundation.AVMetadataItem]) -> Void, зависимости: ["AVFoundation"], главныйАктор: true)
        добавить("AVKit.AVNavigationMarkersGroup.dateRangeNavigationMarkers(AVNavigationMarkersGroup)", "[AVFoundation.AVDateRangeMetadataGroup]?", "{ $0.dateRangeNavigationMarkers } as @MainActor @Sendable (AVNavigationMarkersGroup) -> [AVFoundation.AVDateRangeMetadataGroup]?", { $0.dateRangeNavigationMarkers } as @MainActor @Sendable (AVNavigationMarkersGroup) -> [AVFoundation.AVDateRangeMetadataGroup]?, зависимости: ["AVFoundation"], главныйАктор: true)
        добавить("AVKit.AVNavigationMarkersGroup.init(title:String?,dateRangeNavigationMarkers:[AVFoundation.AVDateRangeMetadataGroup])", "AVNavigationMarkersGroup", "{ AVNavigationMarkersGroup(title: $0, dateRangeNavigationMarkers: $1) } as @MainActor @Sendable (String?, [AVFoundation.AVDateRangeMetadataGroup]) -> AVNavigationMarkersGroup", { AVNavigationMarkersGroup(title: $0, dateRangeNavigationMarkers: $1) } as @MainActor @Sendable (String?, [AVFoundation.AVDateRangeMetadataGroup]) -> AVNavigationMarkersGroup, зависимости: ["AVFoundation"], главныйАктор: true)
        добавить("AVKit.AVNavigationMarkersGroup.init(title:String?,timedNavigationMarkers:[AVFoundation.AVTimedMetadataGroup])", "AVNavigationMarkersGroup", "{ AVNavigationMarkersGroup(title: $0, timedNavigationMarkers: $1) } as @MainActor @Sendable (String?, [AVFoundation.AVTimedMetadataGroup]) -> AVNavigationMarkersGroup", { AVNavigationMarkersGroup(title: $0, timedNavigationMarkers: $1) } as @MainActor @Sendable (String?, [AVFoundation.AVTimedMetadataGroup]) -> AVNavigationMarkersGroup, зависимости: ["AVFoundation"], главныйАктор: true)
        добавить("AVKit.AVNavigationMarkersGroup.timedNavigationMarkers(AVNavigationMarkersGroup)", "[AVFoundation.AVTimedMetadataGroup]?", "{ $0.timedNavigationMarkers } as @MainActor @Sendable (AVNavigationMarkersGroup) -> [AVFoundation.AVTimedMetadataGroup]?", { $0.timedNavigationMarkers } as @MainActor @Sendable (AVNavigationMarkersGroup) -> [AVFoundation.AVTimedMetadataGroup]?, зависимости: ["AVFoundation"], главныйАктор: true)
        добавить("AVKit.AVPlayerItem.cancelPlaybackRestrictionsAuthorizationRequest(AVFoundation.AVPlayerItem)", "Void", "{ $0.cancelPlaybackRestrictionsAuthorizationRequest() } as @MainActor @Sendable (AVFoundation.AVPlayerItem) -> Void", { $0.cancelPlaybackRestrictionsAuthorizationRequest() } as @MainActor @Sendable (AVFoundation.AVPlayerItem) -> Void, зависимости: ["AVFoundation"], главныйАктор: true)
        добавитьОжидание("AVKit.AVPlayerItem.requestPlaybackRestrictionsAuthorization(AVFoundation.AVPlayerItem) async throws", "Bool", "{ try await $0.requestPlaybackRestrictionsAuthorization() } as @Sendable (AVFoundation.AVPlayerItem) async throws -> Bool", { try await $0.requestPlaybackRestrictionsAuthorization() } as @Sendable (AVFoundation.AVPlayerItem) async throws -> Bool, зависимости: ["AVFoundation"])
        добавить("AVKit.AVPlayerItem.translatesPlayerInterstitialEvents(AVFoundation.AVPlayerItem)", "Bool", "{ $0.translatesPlayerInterstitialEvents } as @MainActor @Sendable (AVFoundation.AVPlayerItem) -> Bool", { $0.translatesPlayerInterstitialEvents } as @MainActor @Sendable (AVFoundation.AVPlayerItem) -> Bool, зависимости: ["AVFoundation"], главныйАктор: true)
        добавитьИзменение("AVKit.AVPlayerItem.translatesPlayerInterstitialEvents(AVFoundation.AVPlayerItem,Bool) set", "Void", "{ $0.translatesPlayerInterstitialEvents = $1 } as @MainActor @Sendable (inout AVFoundation.AVPlayerItem, Bool) -> Void", { $0.translatesPlayerInterstitialEvents = $1 } as @MainActor @Sendable (inout AVFoundation.AVPlayerItem, Bool) -> Void, зависимости: ["AVFoundation"], главныйАктор: true)
    }
}
