// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import AVFoundation
import Foundation
import ImmersiveMediaSupport

extension КаталогAPI {
    mutating func бa84d74e05e9a8bf3a522708c() {
        часть0()
    }

    private mutating func часть0() {
        добавитьОжидание("ImmersiveMediaSupport.ParametricImmersiveAssetInfo.init(asset:AVFoundation.AVURLAsset,computeFormatDescription:Bool) async throws", "ParametricImmersiveAssetInfo", "{ try await ParametricImmersiveAssetInfo(asset: $0, computeFormatDescription: $1) } as @MainActor @Sendable (AVFoundation.AVURLAsset, Bool) async throws -> ParametricImmersiveAssetInfo", { try await ParametricImmersiveAssetInfo(asset: $0, computeFormatDescription: $1) } as @MainActor @Sendable (AVFoundation.AVURLAsset, Bool) async throws -> ParametricImmersiveAssetInfo, зависимости: ["AVFoundation"], главныйАктор: true)
        добавитьОжидание("ImmersiveMediaSupport.ParametricImmersiveAssetInfo.isParametricImmersive(asset:AVFoundation.AVURLAsset) async", "Bool", "{ await ParametricImmersiveAssetInfo.isParametricImmersive(asset: $0) } as @Sendable (AVFoundation.AVURLAsset) async -> Bool", { await ParametricImmersiveAssetInfo.isParametricImmersive(asset: $0) } as @Sendable (AVFoundation.AVURLAsset) async -> Bool, зависимости: ["AVFoundation"])
    }
}
