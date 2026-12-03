// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Foundation
import dnssd

@MainActor func примерdnssd(_ значения: inout [String: String]) {
    значения["dnssd.DNSServiceAAAAPolicy.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in DNSServiceAAAAPolicy(rawValue: n).rawValue }
}
