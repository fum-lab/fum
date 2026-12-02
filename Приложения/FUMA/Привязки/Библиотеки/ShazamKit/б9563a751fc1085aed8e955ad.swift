// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import AVFoundation
import Foundation
import ShazamKit

extension КаталогAPI {
    mutating func б9563a751fc1085aed8e955ad() {
        часть0()
    }

    private mutating func часть0() {
        добавитьОжидание("ShazamKit.SHSignatureGenerator.signature(from:AVFoundation.AVAsset) async throws", "SHSignature", "{ try await SHSignatureGenerator.signature(from: $0) } as @MainActor @Sendable (AVFoundation.AVAsset) async throws -> SHSignature", { try await SHSignatureGenerator.signature(from: $0) } as @MainActor @Sendable (AVFoundation.AVAsset) async throws -> SHSignature, зависимости: ["AVFoundation"], главныйАктор: true)
    }
}
