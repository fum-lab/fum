// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import Foundation
import LocalAuthentication
@MainActor func часть11436(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "LocalAuthentication.LAAccessControlOperation.createItem()", { LAAccessControlOperation.createItem } as @Sendable () -> LAAccessControlOperation)
    } else {
        try обработать("LocalAuthentication.LAAccessControlOperation.createItem()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "LocalAuthentication.LAAccessControlOperation.rawValue(LAAccessControlOperation)", { $0.rawValue } as @Sendable (LAAccessControlOperation) -> Int)
    } else {
        try обработать("LocalAuthentication.LAAccessControlOperation.rawValue(LAAccessControlOperation)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть11439(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "LocalAuthentication.LAAccessControlOperation.init(rawValue:Int)", { LAAccessControlOperation(rawValue: $0) } as @Sendable (Int) -> LAAccessControlOperation?)
    } else {
        try обработать("LocalAuthentication.LAAccessControlOperation.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "LocalAuthentication.LAAccessControlOperation.rawValue(LAAccessControlOperation)", { $0.rawValue } as @Sendable (LAAccessControlOperation) -> Int)
    } else {
        try обработать("LocalAuthentication.LAAccessControlOperation.rawValue(LAAccessControlOperation)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть11442(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "LocalAuthentication.LABiometryType.faceID()", { LABiometryType.faceID } as @Sendable () -> LABiometryType)
    } else {
        try обработать("LocalAuthentication.LABiometryType.faceID()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "LocalAuthentication.LABiometryType.rawValue(LABiometryType)", { $0.rawValue } as @Sendable (LABiometryType) -> Int)
    } else {
        try обработать("LocalAuthentication.LABiometryType.rawValue(LABiometryType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть11445(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "LocalAuthentication.LABiometryType.init(rawValue:Int)", { LABiometryType(rawValue: $0) } as @Sendable (Int) -> LABiometryType?)
    } else {
        try обработать("LocalAuthentication.LABiometryType.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "LocalAuthentication.LABiometryType.rawValue(LABiometryType)", { $0.rawValue } as @Sendable (LABiometryType) -> Int)
    } else {
        try обработать("LocalAuthentication.LABiometryType.rawValue(LABiometryType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть11448(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "LocalAuthentication.LACompanionType.watch()", { LACompanionType.watch } as @Sendable () -> LACompanionType)
    } else {
        try обработать("LocalAuthentication.LACompanionType.watch()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "LocalAuthentication.LACompanionType.rawValue(LACompanionType)", { $0.rawValue } as @Sendable (LACompanionType) -> Int)
    } else {
        try обработать("LocalAuthentication.LACompanionType.rawValue(LACompanionType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть11451(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "LocalAuthentication.LACompanionType.init(rawValue:Int)", { LACompanionType(rawValue: $0) } as @Sendable (Int) -> LACompanionType?)
    } else {
        try обработать("LocalAuthentication.LACompanionType.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "LocalAuthentication.LACompanionType.rawValue(LACompanionType)", { $0.rawValue } as @Sendable (LACompanionType) -> Int)
    } else {
        try обработать("LocalAuthentication.LACompanionType.rawValue(LACompanionType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть11454(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "LocalAuthentication.LACredentialType.applicationPassword()", { LACredentialType.applicationPassword } as @Sendable () -> LACredentialType)
    } else {
        try обработать("LocalAuthentication.LACredentialType.applicationPassword()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "LocalAuthentication.LACredentialType.rawValue(LACredentialType)", { $0.rawValue } as @Sendable (LACredentialType) -> Int)
    } else {
        try обработать("LocalAuthentication.LACredentialType.rawValue(LACredentialType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть11457(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "LocalAuthentication.LACredentialType.init(rawValue:Int)", { LACredentialType(rawValue: $0) } as @Sendable (Int) -> LACredentialType?)
    } else {
        try обработать("LocalAuthentication.LACredentialType.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "LocalAuthentication.LACredentialType.rawValue(LACredentialType)", { $0.rawValue } as @Sendable (LACredentialType) -> Int)
    } else {
        try обработать("LocalAuthentication.LACredentialType.rawValue(LACredentialType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть11460(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "LocalAuthentication.LAError.Code.appCancel()", { LAError.Code.appCancel } as @Sendable () -> LAError.Code)
    } else {
        try обработать("LocalAuthentication.LAError.Code.appCancel()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "LocalAuthentication.LAError.Code.rawValue(LAError.Code)", { $0.rawValue } as @Sendable (LAError.Code) -> Int)
    } else {
        try обработать("LocalAuthentication.LAError.Code.rawValue(LAError.Code)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть11463(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "LocalAuthentication.LAError.Code.init(rawValue:Int)", { LAError.Code(rawValue: $0) } as @Sendable (Int) -> LAError.Code?)
    } else {
        try обработать("LocalAuthentication.LAError.Code.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "LocalAuthentication.LAError.Code.rawValue(LAError.Code)", { $0.rawValue } as @Sendable (LAError.Code) -> Int)
    } else {
        try обработать("LocalAuthentication.LAError.Code.rawValue(LAError.Code)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть11466(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "LocalAuthentication.LAPolicy.deviceOwnerAuthentication()", { LAPolicy.deviceOwnerAuthentication } as @Sendable () -> LAPolicy)
    } else {
        try обработать("LocalAuthentication.LAPolicy.deviceOwnerAuthentication()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "LocalAuthentication.LAPolicy.rawValue(LAPolicy)", { $0.rawValue } as @Sendable (LAPolicy) -> Int)
    } else {
        try обработать("LocalAuthentication.LAPolicy.rawValue(LAPolicy)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть11469(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "LocalAuthentication.LAPolicy.init(rawValue:Int)", { LAPolicy(rawValue: $0) } as @Sendable (Int) -> LAPolicy?)
    } else {
        try обработать("LocalAuthentication.LAPolicy.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "LocalAuthentication.LAPolicy.rawValue(LAPolicy)", { $0.rawValue } as @Sendable (LAPolicy) -> Int)
    } else {
        try обработать("LocalAuthentication.LAPolicy.rawValue(LAPolicy)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть11472(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "LocalAuthentication.LARight.State.authorized()", { LARight.State.authorized } as @Sendable () -> LARight.State)
    } else {
        try обработать("LocalAuthentication.LARight.State.authorized()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "LocalAuthentication.LARight.State.rawValue(LARight.State)", { $0.rawValue } as @Sendable (LARight.State) -> Int)
    } else {
        try обработать("LocalAuthentication.LARight.State.rawValue(LARight.State)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть11475(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "LocalAuthentication.LARight.State.init(rawValue:Int)", { LARight.State(rawValue: $0) } as @Sendable (Int) -> LARight.State?)
    } else {
        try обработать("LocalAuthentication.LARight.State.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "LocalAuthentication.LARight.State.rawValue(LARight.State)", { $0.rawValue } as @Sendable (LARight.State) -> Int)
    } else {
        try обработать("LocalAuthentication.LARight.State.rawValue(LARight.State)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
