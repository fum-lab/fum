// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import AppKit
import DeclaredAgeRange
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бdef960324af9610598b0583f_0() {
        часть0()
    }

    private mutating func часть0() {
        добавитьОжидание("DeclaredAgeRange.AgeRangeService.requestAgeRange(AgeRangeService,Int,Int?,Int?,AppKit.NSWindow) async throws", "AgeRangeService.Response", "{ try await $0.requestAgeRange(ageGates: $1, $2, $3, in: $4) } as @MainActor @Sendable (AgeRangeService, Int, Int?, Int?, AppKit.NSWindow) async throws -> AgeRangeService.Response", { try await $0.requestAgeRange(ageGates: $1, $2, $3, in: $4) } as @MainActor @Sendable (AgeRangeService, Int, Int?, Int?, AppKit.NSWindow) async throws -> AgeRangeService.Response, зависимости: ["AppKit"], главныйАктор: true)
    }
}
#endif
