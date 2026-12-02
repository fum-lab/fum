// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import MediaIntents

extension КаталогAPI {
    mutating func модуль461() {
        часть0()
    }

    private mutating func часть0() {
        добавить("MediaIntents.AudioSearch.!=(AudioSearch,AudioSearch)", "Bool", "{ $0 != $1 } as @Sendable (AudioSearch, AudioSearch) -> Bool", { $0 != $1 } as @Sendable (AudioSearch, AudioSearch) -> Bool)
        добавить("MediaIntents.AudioSearch.==(AudioSearch,AudioSearch)", "Bool", "{ $0 == $1 } as @Sendable (AudioSearch, AudioSearch) -> Bool", { $0 == $1 } as @Sendable (AudioSearch, AudioSearch) -> Bool)
        добавить("MediaIntents.AudioSearch.Criteria.!=(AudioSearch.Criteria,AudioSearch.Criteria)", "Bool", "{ $0 != $1 } as @Sendable (AudioSearch.Criteria, AudioSearch.Criteria) -> Bool", { $0 != $1 } as @Sendable (AudioSearch.Criteria, AudioSearch.Criteria) -> Bool)
        добавить("MediaIntents.AudioSearch.Criteria.==(AudioSearch.Criteria,AudioSearch.Criteria)", "Bool", "{ $0 == $1 } as @Sendable (AudioSearch.Criteria, AudioSearch.Criteria) -> Bool", { $0 == $1 } as @Sendable (AudioSearch.Criteria, AudioSearch.Criteria) -> Bool)
        добавить("MediaIntents.AudioSearch.Criteria.hashValue(AudioSearch.Criteria)", "Int", "{ $0.hashValue } as @Sendable (AudioSearch.Criteria) -> Int", { $0.hashValue } as @Sendable (AudioSearch.Criteria) -> Int)
        добавить("MediaIntents.AudioSearch.Criteria.searchQuery(String)", "AudioSearch.Criteria", "{ AudioSearch.Criteria.searchQuery($0) } as @Sendable (String) -> AudioSearch.Criteria", { AudioSearch.Criteria.searchQuery($0) } as @Sendable (String) -> AudioSearch.Criteria)
        добавить("MediaIntents.AudioSearch.Criteria.unspecified()", "AudioSearch.Criteria", "{ AudioSearch.Criteria.unspecified } as @Sendable () -> AudioSearch.Criteria", { AudioSearch.Criteria.unspecified } as @Sendable () -> AudioSearch.Criteria)
        добавить("MediaIntents.AudioSearch.Criteria.url([Foundation.URL])", "AudioSearch.Criteria", "{ AudioSearch.Criteria.url($0) } as @Sendable ([Foundation.URL]) -> AudioSearch.Criteria", { AudioSearch.Criteria.url($0) } as @Sendable ([Foundation.URL]) -> AudioSearch.Criteria)
        добавить("MediaIntents.AudioSearch.criteria(AudioSearch)", "AudioSearch.Criteria", "{ $0.criteria } as @Sendable (AudioSearch) -> AudioSearch.Criteria", { $0.criteria } as @Sendable (AudioSearch) -> AudioSearch.Criteria)
        добавить("MediaIntents.AudioSearch.hashValue(AudioSearch)", "Int", "{ $0.hashValue } as @Sendable (AudioSearch) -> Int", { $0.hashValue } as @Sendable (AudioSearch) -> Int)
        добавить("MediaIntents.AudioSearch.init(criteria:AudioSearch.Criteria)", "AudioSearch", "{ AudioSearch(criteria: $0) } as @Sendable (AudioSearch.Criteria) -> AudioSearch", { AudioSearch(criteria: $0) } as @Sendable (AudioSearch.Criteria) -> AudioSearch)
        добавить("MediaIntents.VideoSearch.!=(VideoSearch,VideoSearch)", "Bool", "{ $0 != $1 } as @Sendable (VideoSearch, VideoSearch) -> Bool", { $0 != $1 } as @Sendable (VideoSearch, VideoSearch) -> Bool)
        добавить("MediaIntents.VideoSearch.==(VideoSearch,VideoSearch)", "Bool", "{ $0 == $1 } as @Sendable (VideoSearch, VideoSearch) -> Bool", { $0 == $1 } as @Sendable (VideoSearch, VideoSearch) -> Bool)
        добавить("MediaIntents.VideoSearch.Criteria.!=(VideoSearch.Criteria,VideoSearch.Criteria)", "Bool", "{ $0 != $1 } as @Sendable (VideoSearch.Criteria, VideoSearch.Criteria) -> Bool", { $0 != $1 } as @Sendable (VideoSearch.Criteria, VideoSearch.Criteria) -> Bool)
        добавить("MediaIntents.VideoSearch.Criteria.==(VideoSearch.Criteria,VideoSearch.Criteria)", "Bool", "{ $0 == $1 } as @Sendable (VideoSearch.Criteria, VideoSearch.Criteria) -> Bool", { $0 == $1 } as @Sendable (VideoSearch.Criteria, VideoSearch.Criteria) -> Bool)
        добавить("MediaIntents.VideoSearch.Criteria.hashValue(VideoSearch.Criteria)", "Int", "{ $0.hashValue } as @Sendable (VideoSearch.Criteria) -> Int", { $0.hashValue } as @Sendable (VideoSearch.Criteria) -> Int)
        добавить("MediaIntents.VideoSearch.Criteria.searchQuery(String)", "VideoSearch.Criteria", "{ VideoSearch.Criteria.searchQuery($0) } as @Sendable (String) -> VideoSearch.Criteria", { VideoSearch.Criteria.searchQuery($0) } as @Sendable (String) -> VideoSearch.Criteria)
        добавить("MediaIntents.VideoSearch.Criteria.unspecified()", "VideoSearch.Criteria", "{ VideoSearch.Criteria.unspecified } as @Sendable () -> VideoSearch.Criteria", { VideoSearch.Criteria.unspecified } as @Sendable () -> VideoSearch.Criteria)
        добавить("MediaIntents.VideoSearch.Criteria.urls([Foundation.URL])", "VideoSearch.Criteria", "{ VideoSearch.Criteria.urls($0) } as @Sendable ([Foundation.URL]) -> VideoSearch.Criteria", { VideoSearch.Criteria.urls($0) } as @Sendable ([Foundation.URL]) -> VideoSearch.Criteria)
        добавить("MediaIntents.VideoSearch.criteria(VideoSearch)", "VideoSearch.Criteria", "{ $0.criteria } as @Sendable (VideoSearch) -> VideoSearch.Criteria", { $0.criteria } as @Sendable (VideoSearch) -> VideoSearch.Criteria)
        добавить("MediaIntents.VideoSearch.hashValue(VideoSearch)", "Int", "{ $0.hashValue } as @Sendable (VideoSearch) -> Int", { $0.hashValue } as @Sendable (VideoSearch) -> Int)
        добавить("MediaIntents.VideoSearch.init(criteria:VideoSearch.Criteria)", "VideoSearch", "{ VideoSearch(criteria: $0) } as @Sendable (VideoSearch.Criteria) -> VideoSearch", { VideoSearch(criteria: $0) } as @Sendable (VideoSearch.Criteria) -> VideoSearch)
    }
}
