// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import Foundation
import SharedWithYouCore
@MainActor func часть17922(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SharedWithYouCore.SWCollaborationIdentifier.init(rawValue:String)", { SWCollaborationIdentifier(rawValue: $0) } as @Sendable (String) -> SWCollaborationIdentifier)
    } else {
        try обработать("SharedWithYouCore.SWCollaborationIdentifier.init(rawValue:String)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SharedWithYouCore.SWCollaborationIdentifier.rawValue(SWCollaborationIdentifier)", { $0.rawValue } as @Sendable (SWCollaborationIdentifier) -> String)
    } else {
        try обработать("SharedWithYouCore.SWCollaborationIdentifier.rawValue(SWCollaborationIdentifier)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть17925(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SharedWithYouCore.SWLocalCollaborationIdentifier.init(rawValue:String)", { SWLocalCollaborationIdentifier(rawValue: $0) } as @Sendable (String) -> SWLocalCollaborationIdentifier)
    } else {
        try обработать("SharedWithYouCore.SWLocalCollaborationIdentifier.init(rawValue:String)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SharedWithYouCore.SWLocalCollaborationIdentifier.rawValue(SWLocalCollaborationIdentifier)", { $0.rawValue } as @Sendable (SWLocalCollaborationIdentifier) -> String)
    } else {
        try обработать("SharedWithYouCore.SWLocalCollaborationIdentifier.rawValue(SWLocalCollaborationIdentifier)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
