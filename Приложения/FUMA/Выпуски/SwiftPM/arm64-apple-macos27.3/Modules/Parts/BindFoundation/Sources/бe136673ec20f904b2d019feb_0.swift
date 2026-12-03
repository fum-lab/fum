// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бe136673ec20f904b2d019feb_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("Foundation.SocketPort.address(SocketPort)", "Data", "{ $0.address } as @MainActor @Sendable (SocketPort) -> Data", { $0.address } as @MainActor @Sendable (SocketPort) -> Data, главныйАктор: true)
        добавить("Foundation.SocketPort.init()", "SocketPort", "{ SocketPort() } as @MainActor @Sendable () -> SocketPort", { SocketPort() } as @MainActor @Sendable () -> SocketPort, главныйАктор: true)
        добавить("Foundation.SocketPort.init(protocolFamily:Int32,socketType:Int32,protocol:Int32,address:Data)", "SocketPort?", "{ SocketPort(protocolFamily: $0, socketType: $1, protocol: $2, address: $3) } as @MainActor @Sendable (Int32, Int32, Int32, Data) -> SocketPort?", { SocketPort(protocolFamily: $0, socketType: $1, protocol: $2, address: $3) } as @MainActor @Sendable (Int32, Int32, Int32, Data) -> SocketPort?, главныйАктор: true)
        добавить("Foundation.SocketPort.init(protocolFamily:Int32,socketType:Int32,protocol:Int32,socket:SocketNativeHandle)", "SocketPort?", "{ SocketPort(protocolFamily: $0, socketType: $1, protocol: $2, socket: $3) } as @MainActor @Sendable (Int32, Int32, Int32, SocketNativeHandle) -> SocketPort?", { SocketPort(protocolFamily: $0, socketType: $1, protocol: $2, socket: $3) } as @MainActor @Sendable (Int32, Int32, Int32, SocketNativeHandle) -> SocketPort?, главныйАктор: true)
        добавить("Foundation.SocketPort.init(remoteWithProtocolFamily:Int32,socketType:Int32,protocol:Int32,address:Data)", "SocketPort", "{ SocketPort(remoteWithProtocolFamily: $0, socketType: $1, protocol: $2, address: $3) } as @MainActor @Sendable (Int32, Int32, Int32, Data) -> SocketPort", { SocketPort(remoteWithProtocolFamily: $0, socketType: $1, protocol: $2, address: $3) } as @MainActor @Sendable (Int32, Int32, Int32, Data) -> SocketPort, главныйАктор: true)
        добавить("Foundation.SocketPort.init(remoteWithTCPPort:UInt16,host:String?)", "SocketPort?", "{ SocketPort(remoteWithTCPPort: $0, host: $1) } as @MainActor @Sendable (UInt16, String?) -> SocketPort?", { SocketPort(remoteWithTCPPort: $0, host: $1) } as @MainActor @Sendable (UInt16, String?) -> SocketPort?, главныйАктор: true)
        добавить("Foundation.SocketPort.init(tcpPort:UInt16)", "SocketPort?", "{ SocketPort(tcpPort: $0) } as @MainActor @Sendable (UInt16) -> SocketPort?", { SocketPort(tcpPort: $0) } as @MainActor @Sendable (UInt16) -> SocketPort?, главныйАктор: true)
        добавить("Foundation.SocketPort.protocol(SocketPort)", "Int32", "{ $0.protocol } as @MainActor @Sendable (SocketPort) -> Int32", { $0.protocol } as @MainActor @Sendable (SocketPort) -> Int32, главныйАктор: true)
        добавить("Foundation.SocketPort.protocolFamily(SocketPort)", "Int32", "{ $0.protocolFamily } as @MainActor @Sendable (SocketPort) -> Int32", { $0.protocolFamily } as @MainActor @Sendable (SocketPort) -> Int32, главныйАктор: true)
        добавить("Foundation.SocketPort.socket(SocketPort)", "SocketNativeHandle", "{ $0.socket } as @MainActor @Sendable (SocketPort) -> SocketNativeHandle", { $0.socket } as @MainActor @Sendable (SocketPort) -> SocketNativeHandle, главныйАктор: true)
        добавить("Foundation.SocketPort.socketType(SocketPort)", "Int32", "{ $0.socketType } as @MainActor @Sendable (SocketPort) -> Int32", { $0.socketType } as @MainActor @Sendable (SocketPort) -> Int32, главныйАктор: true)
    }
}
#endif
