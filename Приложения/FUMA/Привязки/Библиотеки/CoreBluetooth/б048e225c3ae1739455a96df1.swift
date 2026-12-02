// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import CoreBluetooth
import Foundation

extension КаталогAPI {
    mutating func б048e225c3ae1739455a96df1() {
        часть0()
    }

    private mutating func часть0() {
        добавить("CoreBluetooth.CBCentralManager.Feature.channelSounding()", "CBCentralManager.Feature", "{ CBCentralManager.Feature.channelSounding } as @Sendable () -> CBCentralManager.Feature", { CBCentralManager.Feature.channelSounding } as @Sendable () -> CBCentralManager.Feature)
        добавить("CoreBluetooth.CBChannelSoundingProcedureResults.distance(CBChannelSoundingProcedureResults)", "Double", "{ $0.distance } as @MainActor @Sendable (CBChannelSoundingProcedureResults) -> Double", { $0.distance } as @MainActor @Sendable (CBChannelSoundingProcedureResults) -> Double, главныйАктор: true)
        добавить("CoreBluetooth.CBChannelSoundingSessionConfiguration.Role.!=(CBChannelSoundingSessionConfiguration.Role,CBChannelSoundingSessionConfiguration.Role)", "Bool", "{ $0 != $1 } as @Sendable (CBChannelSoundingSessionConfiguration.Role, CBChannelSoundingSessionConfiguration.Role) -> Bool", { $0 != $1 } as @Sendable (CBChannelSoundingSessionConfiguration.Role, CBChannelSoundingSessionConfiguration.Role) -> Bool)
        добавить("CoreBluetooth.CBChannelSoundingSessionConfiguration.Role.hashValue(CBChannelSoundingSessionConfiguration.Role)", "Int", "{ $0.hashValue } as @Sendable (CBChannelSoundingSessionConfiguration.Role) -> Int", { $0.hashValue } as @Sendable (CBChannelSoundingSessionConfiguration.Role) -> Int)
        добавить("CoreBluetooth.CBChannelSoundingSessionConfiguration.Role.init(rawValue:Int)", "CBChannelSoundingSessionConfiguration.Role?", "{ CBChannelSoundingSessionConfiguration.Role(rawValue: $0) } as @Sendable (Int) -> CBChannelSoundingSessionConfiguration.Role?", { CBChannelSoundingSessionConfiguration.Role(rawValue: $0) } as @Sendable (Int) -> CBChannelSoundingSessionConfiguration.Role?)
        добавить("CoreBluetooth.CBChannelSoundingSessionConfiguration.Role.initiator()", "CBChannelSoundingSessionConfiguration.Role", "{ CBChannelSoundingSessionConfiguration.Role.initiator } as @Sendable () -> CBChannelSoundingSessionConfiguration.Role", { CBChannelSoundingSessionConfiguration.Role.initiator } as @Sendable () -> CBChannelSoundingSessionConfiguration.Role)
        добавить("CoreBluetooth.CBChannelSoundingSessionConfiguration.init(role:CBChannelSoundingSessionConfiguration.Role)", "CBChannelSoundingSessionConfiguration", "{ CBChannelSoundingSessionConfiguration(role: $0) } as @MainActor @Sendable (CBChannelSoundingSessionConfiguration.Role) -> CBChannelSoundingSessionConfiguration", { CBChannelSoundingSessionConfiguration(role: $0) } as @MainActor @Sendable (CBChannelSoundingSessionConfiguration.Role) -> CBChannelSoundingSessionConfiguration, главныйАктор: true)
        добавить("CoreBluetooth.CBChannelSoundingSessionConfiguration.role(CBChannelSoundingSessionConfiguration)", "CBChannelSoundingSessionConfiguration.Role", "{ $0.role } as @MainActor @Sendable (CBChannelSoundingSessionConfiguration) -> CBChannelSoundingSessionConfiguration.Role", { $0.role } as @MainActor @Sendable (CBChannelSoundingSessionConfiguration) -> CBChannelSoundingSessionConfiguration.Role, главныйАктор: true)
        добавить("CoreBluetooth.CBError.Code.channelSoundingConfigurationFailed()", "CBError.Code", "{ CBError.Code.channelSoundingConfigurationFailed } as @Sendable () -> CBError.Code", { CBError.Code.channelSoundingConfigurationFailed } as @Sendable () -> CBError.Code)
        добавить("CoreBluetooth.CBError.Code.channelSoundingProcedureFailed()", "CBError.Code", "{ CBError.Code.channelSoundingProcedureFailed } as @Sendable () -> CBError.Code", { CBError.Code.channelSoundingProcedureFailed } as @Sendable () -> CBError.Code)
        добавить("CoreBluetooth.CBError.channelSoundingConfigurationFailed()", "CBError.Code", "{ CBError.channelSoundingConfigurationFailed } as @Sendable () -> CBError.Code", { CBError.channelSoundingConfigurationFailed } as @Sendable () -> CBError.Code)
        добавить("CoreBluetooth.CBError.channelSoundingProcedureFailed()", "CBError.Code", "{ CBError.channelSoundingProcedureFailed } as @Sendable () -> CBError.Code", { CBError.channelSoundingProcedureFailed } as @Sendable () -> CBError.Code)
        добавить("CoreBluetooth.CBPeripheral.cancelChannelSoundingSession(CBPeripheral)", "Void", "{ $0.cancelChannelSoundingSession() } as @MainActor @Sendable (CBPeripheral) -> Void", { $0.cancelChannelSoundingSession() } as @MainActor @Sendable (CBPeripheral) -> Void, главныйАктор: true)
        добавить("CoreBluetooth.CBPeripheral.startChannelSoundingSession(CBPeripheral,CBChannelSoundingSessionConfiguration)", "Void", "{ $0.startChannelSoundingSession($1) } as @MainActor @Sendable (CBPeripheral, CBChannelSoundingSessionConfiguration) -> Void", { $0.startChannelSoundingSession($1) } as @MainActor @Sendable (CBPeripheral, CBChannelSoundingSessionConfiguration) -> Void, главныйАктор: true)
    }
}
