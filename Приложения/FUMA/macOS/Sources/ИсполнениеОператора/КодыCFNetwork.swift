// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if compiler(>=6.4) && canImport(AccessoryAccess) && arch(arm64)
// Создано генератором фум-привязки из карточек API.
import CFNetwork
import CoreFoundation
import Foundation

extension КаталогAPI {
    @available(macOS 27.3, *)
    mutating func подключитьКодыCFNetwork() {
        часть0()
    }

    @available(macOS 27.3, *)
    private mutating func часть0() {
        добавить("CFNetwork.CFHostInfoType.rawValue(CFHostInfoType)", "Int32", "{ $0.rawValue } as @Sendable (CFHostInfoType) -> Int32", { $0.rawValue } as @Sendable (CFHostInfoType) -> Int32)
        добавить("CFNetwork.CFNetServiceBrowserFlags.rawValue(CFNetServiceBrowserFlags)", "UInt", "{ $0.rawValue } as @Sendable (CFNetServiceBrowserFlags) -> UInt", { $0.rawValue } as @Sendable (CFNetServiceBrowserFlags) -> UInt)
        добавить("CFNetwork.CFNetServiceMonitorType.rawValue(CFNetServiceMonitorType)", "Int32", "{ $0.rawValue } as @Sendable (CFNetServiceMonitorType) -> Int32", { $0.rawValue } as @Sendable (CFNetServiceMonitorType) -> Int32)
        добавить("CFNetwork.CFNetServiceRegisterFlags.rawValue(CFNetServiceRegisterFlags)", "UInt", "{ $0.rawValue } as @Sendable (CFNetServiceRegisterFlags) -> UInt", { $0.rawValue } as @Sendable (CFNetServiceRegisterFlags) -> UInt)
        добавить("CFNetwork.CFNetServicesError.rawValue(CFNetServicesError)", "Int32", "{ $0.rawValue } as @Sendable (CFNetServicesError) -> Int32", { $0.rawValue } as @Sendable (CFNetServicesError) -> Int32)
        добавить("CFNetwork.CFNetworkErrors.rawValue(CFNetworkErrors)", "Int32", "{ $0.rawValue } as @Sendable (CFNetworkErrors) -> Int32", { $0.rawValue } as @Sendable (CFNetworkErrors) -> Int32)
        добавить("CFNetwork.CFStreamErrorHTTP.rawValue(CFStreamErrorHTTP)", "Int32", "{ $0.rawValue } as @Sendable (CFStreamErrorHTTP) -> Int32", { $0.rawValue } as @Sendable (CFStreamErrorHTTP) -> Int32)
        добавить("CFNetwork.CFStreamErrorHTTPAuthentication.rawValue(CFStreamErrorHTTPAuthentication)", "Int32", "{ $0.rawValue } as @Sendable (CFStreamErrorHTTPAuthentication) -> Int32", { $0.rawValue } as @Sendable (CFStreamErrorHTTPAuthentication) -> Int32)
    }
}
#endif
