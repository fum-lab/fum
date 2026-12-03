// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import Foundation
import rpc
@MainActor func часть17196(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "rpc.accept_stat.init(rawValue:UInt32)", { accept_stat(rawValue: $0) } as @Sendable (UInt32) -> accept_stat)
    } else {
        try обработать("rpc.accept_stat.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "rpc.accept_stat.rawValue(accept_stat)", { $0.rawValue } as @Sendable (accept_stat) -> UInt32)
    } else {
        try обработать("rpc.accept_stat.rawValue(accept_stat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть17199(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "rpc.auth_stat.init(rawValue:UInt32)", { auth_stat(rawValue: $0) } as @Sendable (UInt32) -> auth_stat)
    } else {
        try обработать("rpc.auth_stat.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "rpc.auth_stat.rawValue(auth_stat)", { $0.rawValue } as @Sendable (auth_stat) -> UInt32)
    } else {
        try обработать("rpc.auth_stat.rawValue(auth_stat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть17202(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "rpc.clnt_stat.init(rawValue:UInt32)", { clnt_stat(rawValue: $0) } as @Sendable (UInt32) -> clnt_stat)
    } else {
        try обработать("rpc.clnt_stat.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "rpc.clnt_stat.rawValue(clnt_stat)", { $0.rawValue } as @Sendable (clnt_stat) -> UInt32)
    } else {
        try обработать("rpc.clnt_stat.rawValue(clnt_stat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть17205(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "rpc.msg_type.init(rawValue:UInt32)", { msg_type(rawValue: $0) } as @Sendable (UInt32) -> msg_type)
    } else {
        try обработать("rpc.msg_type.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "rpc.msg_type.rawValue(msg_type)", { $0.rawValue } as @Sendable (msg_type) -> UInt32)
    } else {
        try обработать("rpc.msg_type.rawValue(msg_type)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть17208(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "rpc.reject_stat.init(rawValue:UInt32)", { reject_stat(rawValue: $0) } as @Sendable (UInt32) -> reject_stat)
    } else {
        try обработать("rpc.reject_stat.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "rpc.reject_stat.rawValue(reject_stat)", { $0.rawValue } as @Sendable (reject_stat) -> UInt32)
    } else {
        try обработать("rpc.reject_stat.rawValue(reject_stat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть17211(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "rpc.reply_stat.init(rawValue:UInt32)", { reply_stat(rawValue: $0) } as @Sendable (UInt32) -> reply_stat)
    } else {
        try обработать("rpc.reply_stat.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "rpc.reply_stat.rawValue(reply_stat)", { $0.rawValue } as @Sendable (reply_stat) -> UInt32)
    } else {
        try обработать("rpc.reply_stat.rawValue(reply_stat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть17214(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "rpc.xdr_op.init(rawValue:UInt32)", { xdr_op(rawValue: $0) } as @Sendable (UInt32) -> xdr_op)
    } else {
        try обработать("rpc.xdr_op.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "rpc.xdr_op.rawValue(xdr_op)", { $0.rawValue } as @Sendable (xdr_op) -> UInt32)
    } else {
        try обработать("rpc.xdr_op.rawValue(xdr_op)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть17217(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "rpc.xprt_stat.init(rawValue:UInt32)", { xprt_stat(rawValue: $0) } as @Sendable (UInt32) -> xprt_stat)
    } else {
        try обработать("rpc.xprt_stat.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "rpc.xprt_stat.rawValue(xprt_stat)", { $0.rawValue } as @Sendable (xprt_stat) -> UInt32)
    } else {
        try обработать("rpc.xprt_stat.rawValue(xprt_stat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
