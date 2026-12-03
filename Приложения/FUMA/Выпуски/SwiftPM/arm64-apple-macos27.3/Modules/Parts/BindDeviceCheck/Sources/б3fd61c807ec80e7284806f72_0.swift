// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import DeviceCheck
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б3fd61c807ec80e7284806f72_0() {
        часть0()
    }

    private mutating func часть0() {
        добавитьОжидание("DeviceCheck.DCAppAttestService.attestKey(DCAppAttestService,String,Foundation.Data) async throws", "Foundation.Data", "{ try await $0.attestKey($1, clientDataHash: $2) } as @MainActor @Sendable (DCAppAttestService, String, Foundation.Data) async throws -> Foundation.Data", { try await $0.attestKey($1, clientDataHash: $2) } as @MainActor @Sendable (DCAppAttestService, String, Foundation.Data) async throws -> Foundation.Data, главныйАктор: true)
        добавитьОжидание("DeviceCheck.DCAppAttestService.generateAssertion(DCAppAttestService,String,Foundation.Data) async throws", "Foundation.Data", "{ try await $0.generateAssertion($1, clientDataHash: $2) } as @MainActor @Sendable (DCAppAttestService, String, Foundation.Data) async throws -> Foundation.Data", { try await $0.generateAssertion($1, clientDataHash: $2) } as @MainActor @Sendable (DCAppAttestService, String, Foundation.Data) async throws -> Foundation.Data, главныйАктор: true)
        добавитьОжидание("DeviceCheck.DCAppAttestService.generateKey(DCAppAttestService) async throws", "String", "{ try await $0.generateKey() } as @MainActor @Sendable (DCAppAttestService) async throws -> String", { try await $0.generateKey() } as @MainActor @Sendable (DCAppAttestService) async throws -> String, главныйАктор: true)
        добавить("DeviceCheck.DCAppAttestService.isSupported(DCAppAttestService)", "Bool", "{ $0.isSupported } as @MainActor @Sendable (DCAppAttestService) -> Bool", { $0.isSupported } as @MainActor @Sendable (DCAppAttestService) -> Bool, главныйАктор: true)
        добавить("DeviceCheck.DCAppAttestService.shared()", "DCAppAttestService", "{ DCAppAttestService.shared } as @MainActor @Sendable () -> DCAppAttestService", { DCAppAttestService.shared } as @MainActor @Sendable () -> DCAppAttestService, главныйАктор: true)
        добавить("DeviceCheck.DCDevice.current()", "DCDevice", "{ DCDevice.current } as @MainActor @Sendable () -> DCDevice", { DCDevice.current } as @MainActor @Sendable () -> DCDevice, главныйАктор: true)
        добавитьОжидание("DeviceCheck.DCDevice.generateToken(DCDevice) async throws", "Foundation.Data", "{ try await $0.generateToken() } as @MainActor @Sendable (DCDevice) async throws -> Foundation.Data", { try await $0.generateToken() } as @MainActor @Sendable (DCDevice) async throws -> Foundation.Data, главныйАктор: true)
        добавить("DeviceCheck.DCDevice.isSupported(DCDevice)", "Bool", "{ $0.isSupported } as @MainActor @Sendable (DCDevice) -> Bool", { $0.isSupported } as @MainActor @Sendable (DCDevice) -> Bool, главныйАктор: true)
        добавить("DeviceCheck.DCError.!=(DCError,DCError)", "Bool", "{ $0 != $1 } as @Sendable (DCError, DCError) -> Bool", { $0 != $1 } as @Sendable (DCError, DCError) -> Bool)
        добавить("DeviceCheck.DCError.==(DCError,DCError)", "Bool", "{ $0 == $1 } as @Sendable (DCError, DCError) -> Bool", { $0 == $1 } as @Sendable (DCError, DCError) -> Bool)
        добавить("DeviceCheck.DCError.Code.!=(DCError.Code,DCError.Code)", "Bool", "{ $0 != $1 } as @Sendable (DCError.Code, DCError.Code) -> Bool", { $0 != $1 } as @Sendable (DCError.Code, DCError.Code) -> Bool)
        добавить("DeviceCheck.DCError.Code.featureUnsupported()", "DCError.Code", "{ DCError.Code.featureUnsupported } as @Sendable () -> DCError.Code", { DCError.Code.featureUnsupported } as @Sendable () -> DCError.Code)
        добавить("DeviceCheck.DCError.Code.hashValue(DCError.Code)", "Int", "{ $0.hashValue } as @Sendable (DCError.Code) -> Int", { $0.hashValue } as @Sendable (DCError.Code) -> Int)
        добавить("DeviceCheck.DCError.Code.init(rawValue:Int)", "DCError.Code?", "{ DCError.Code(rawValue: $0) } as @Sendable (Int) -> DCError.Code?", { DCError.Code(rawValue: $0) } as @Sendable (Int) -> DCError.Code?)
        добавить("DeviceCheck.DCError.Code.invalidInput()", "DCError.Code", "{ DCError.Code.invalidInput } as @Sendable () -> DCError.Code", { DCError.Code.invalidInput } as @Sendable () -> DCError.Code)
        добавить("DeviceCheck.DCError.Code.invalidKey()", "DCError.Code", "{ DCError.Code.invalidKey } as @Sendable () -> DCError.Code", { DCError.Code.invalidKey } as @Sendable () -> DCError.Code)
        добавить("DeviceCheck.DCError.Code.serverUnavailable()", "DCError.Code", "{ DCError.Code.serverUnavailable } as @Sendable () -> DCError.Code", { DCError.Code.serverUnavailable } as @Sendable () -> DCError.Code)
        добавить("DeviceCheck.DCError.Code.unknownSystemFailure()", "DCError.Code", "{ DCError.Code.unknownSystemFailure } as @Sendable () -> DCError.Code", { DCError.Code.unknownSystemFailure } as @Sendable () -> DCError.Code)
        добавить("DeviceCheck.DCError.errorCode(DCError)", "Int", "{ $0.errorCode } as @Sendable (DCError) -> Int", { $0.errorCode } as @Sendable (DCError) -> Int)
        добавить("DeviceCheck.DCError.errorDomain()", "String", "{ DCError.errorDomain } as @Sendable () -> String", { DCError.errorDomain } as @Sendable () -> String)
        добавить("DeviceCheck.DCError.featureUnsupported()", "DCError.Code", "{ DCError.featureUnsupported } as @Sendable () -> DCError.Code", { DCError.featureUnsupported } as @Sendable () -> DCError.Code)
        добавить("DeviceCheck.DCError.hashValue(DCError)", "Int", "{ $0.hashValue } as @Sendable (DCError) -> Int", { $0.hashValue } as @Sendable (DCError) -> Int)
        добавить("DeviceCheck.DCError.invalidInput()", "DCError.Code", "{ DCError.invalidInput } as @Sendable () -> DCError.Code", { DCError.invalidInput } as @Sendable () -> DCError.Code)
        добавить("DeviceCheck.DCError.invalidKey()", "DCError.Code", "{ DCError.invalidKey } as @Sendable () -> DCError.Code", { DCError.invalidKey } as @Sendable () -> DCError.Code)
        добавить("DeviceCheck.DCError.localizedDescription(DCError)", "String", "{ $0.localizedDescription } as @Sendable (DCError) -> String", { $0.localizedDescription } as @Sendable (DCError) -> String)
        добавить("DeviceCheck.DCError.serverUnavailable()", "DCError.Code", "{ DCError.serverUnavailable } as @Sendable () -> DCError.Code", { DCError.serverUnavailable } as @Sendable () -> DCError.Code)
        добавить("DeviceCheck.DCError.unknownSystemFailure()", "DCError.Code", "{ DCError.unknownSystemFailure } as @Sendable () -> DCError.Code", { DCError.unknownSystemFailure } as @Sendable () -> DCError.Code)
        добавить("DeviceCheck.DCErrorDomain() get", "String", "{ DeviceCheck.DCErrorDomain } as @Sendable () -> String", { DeviceCheck.DCErrorDomain } as @Sendable () -> String)
    }
}
#endif
