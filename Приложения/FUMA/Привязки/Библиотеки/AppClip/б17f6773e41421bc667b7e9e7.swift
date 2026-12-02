// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import AppClip
import Foundation

extension КаталогAPI {
    mutating func б17f6773e41421bc667b7e9e7() {
        часть0()
    }

    private mutating func часть0() {
        добавить("AppClip.APActivationPayload.init(coder:Foundation.NSCoder)", "APActivationPayload?", "{ APActivationPayload(coder: $0) } as @MainActor @Sendable (Foundation.NSCoder) -> APActivationPayload?", { APActivationPayload(coder: $0) } as @MainActor @Sendable (Foundation.NSCoder) -> APActivationPayload?, главныйАктор: true)
        добавить("AppClip.APActivationPayload.url(APActivationPayload)", "Foundation.URL?", "{ $0.url } as @MainActor @Sendable (APActivationPayload) -> Foundation.URL?", { $0.url } as @MainActor @Sendable (APActivationPayload) -> Foundation.URL?, главныйАктор: true)
        добавить("AppClip.APActivationPayloadError.!=(APActivationPayloadError,APActivationPayloadError)", "Bool", "{ $0 != $1 } as @Sendable (APActivationPayloadError, APActivationPayloadError) -> Bool", { $0 != $1 } as @Sendable (APActivationPayloadError, APActivationPayloadError) -> Bool)
        добавить("AppClip.APActivationPayloadError.==(APActivationPayloadError,APActivationPayloadError)", "Bool", "{ $0 == $1 } as @Sendable (APActivationPayloadError, APActivationPayloadError) -> Bool", { $0 == $1 } as @Sendable (APActivationPayloadError, APActivationPayloadError) -> Bool)
        добавить("AppClip.APActivationPayloadError.Code.!=(APActivationPayloadError.Code,APActivationPayloadError.Code)", "Bool", "{ $0 != $1 } as @Sendable (APActivationPayloadError.Code, APActivationPayloadError.Code) -> Bool", { $0 != $1 } as @Sendable (APActivationPayloadError.Code, APActivationPayloadError.Code) -> Bool)
        добавить("AppClip.APActivationPayloadError.Code.disallowed()", "APActivationPayloadError.Code", "{ APActivationPayloadError.Code.disallowed } as @Sendable () -> APActivationPayloadError.Code", { APActivationPayloadError.Code.disallowed } as @Sendable () -> APActivationPayloadError.Code)
        добавить("AppClip.APActivationPayloadError.Code.doesNotMatch()", "APActivationPayloadError.Code", "{ APActivationPayloadError.Code.doesNotMatch } as @Sendable () -> APActivationPayloadError.Code", { APActivationPayloadError.Code.doesNotMatch } as @Sendable () -> APActivationPayloadError.Code)
        добавить("AppClip.APActivationPayloadError.Code.hashValue(APActivationPayloadError.Code)", "Int", "{ $0.hashValue } as @Sendable (APActivationPayloadError.Code) -> Int", { $0.hashValue } as @Sendable (APActivationPayloadError.Code) -> Int)
        добавить("AppClip.APActivationPayloadError.Code.init(rawValue:Int)", "APActivationPayloadError.Code?", "{ APActivationPayloadError.Code(rawValue: $0) } as @Sendable (Int) -> APActivationPayloadError.Code?", { APActivationPayloadError.Code(rawValue: $0) } as @Sendable (Int) -> APActivationPayloadError.Code?)
        добавить("AppClip.APActivationPayloadError.disallowed()", "APActivationPayloadError.Code", "{ APActivationPayloadError.disallowed } as @Sendable () -> APActivationPayloadError.Code", { APActivationPayloadError.disallowed } as @Sendable () -> APActivationPayloadError.Code)
        добавить("AppClip.APActivationPayloadError.doesNotMatch()", "APActivationPayloadError.Code", "{ APActivationPayloadError.doesNotMatch } as @Sendable () -> APActivationPayloadError.Code", { APActivationPayloadError.doesNotMatch } as @Sendable () -> APActivationPayloadError.Code)
        добавить("AppClip.APActivationPayloadError.errorCode(APActivationPayloadError)", "Int", "{ $0.errorCode } as @Sendable (APActivationPayloadError) -> Int", { $0.errorCode } as @Sendable (APActivationPayloadError) -> Int)
        добавить("AppClip.APActivationPayloadError.errorDomain()", "String", "{ APActivationPayloadError.errorDomain } as @Sendable () -> String", { APActivationPayloadError.errorDomain } as @Sendable () -> String)
        добавить("AppClip.APActivationPayloadError.hashValue(APActivationPayloadError)", "Int", "{ $0.hashValue } as @Sendable (APActivationPayloadError) -> Int", { $0.hashValue } as @Sendable (APActivationPayloadError) -> Int)
        добавить("AppClip.APActivationPayloadError.localizedDescription(APActivationPayloadError)", "String", "{ $0.localizedDescription } as @Sendable (APActivationPayloadError) -> String", { $0.localizedDescription } as @Sendable (APActivationPayloadError) -> String)
        добавить("AppClip.APActivationPayloadErrorDomain() get", "String", "{ AppClip.APActivationPayloadErrorDomain } as @Sendable () -> String", { AppClip.APActivationPayloadErrorDomain } as @Sendable () -> String)
    }
}
