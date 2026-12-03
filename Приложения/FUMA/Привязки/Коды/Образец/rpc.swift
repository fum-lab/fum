// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Foundation
import rpc

@MainActor func примерrpc(_ числа: inout [String: String]) {
    числа["rpc.accept_stat.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in accept_stat(rawValue: n).rawValue }
    числа["rpc.auth_stat.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in auth_stat(rawValue: n).rawValue }
    числа["rpc.clnt_stat.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in clnt_stat(rawValue: n).rawValue }
    числа["rpc.msg_type.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in msg_type(rawValue: n).rawValue }
    числа["rpc.reject_stat.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in reject_stat(rawValue: n).rawValue }
    числа["rpc.reply_stat.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in reply_stat(rawValue: n).rawValue }
    числа["rpc.xdr_op.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in xdr_op(rawValue: n).rawValue }
    числа["rpc.xprt_stat.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in xprt_stat(rawValue: n).rawValue }
}
