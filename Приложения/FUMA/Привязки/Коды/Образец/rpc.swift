// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Foundation
import rpc

@MainActor func примерrpc(_ значения: inout [String: String]) {
    значения["rpc.accept_stat.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in accept_stat(rawValue: n).rawValue }
    значения["rpc.auth_stat.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in auth_stat(rawValue: n).rawValue }
    значения["rpc.clnt_stat.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in clnt_stat(rawValue: n).rawValue }
    значения["rpc.msg_type.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in msg_type(rawValue: n).rawValue }
    значения["rpc.reject_stat.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in reject_stat(rawValue: n).rawValue }
    значения["rpc.reply_stat.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in reply_stat(rawValue: n).rawValue }
    значения["rpc.xdr_op.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in xdr_op(rawValue: n).rawValue }
    значения["rpc.xprt_stat.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in xprt_stat(rawValue: n).rawValue }
}
