// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import Foundation
import dnssd
@MainActor func часть19434(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "dnssd.DNSServiceAAAAPolicy.init(rawValue:UInt32)", { DNSServiceAAAAPolicy(rawValue: $0) } as @Sendable (UInt32) -> DNSServiceAAAAPolicy)
    } else {
        try обработать("dnssd.DNSServiceAAAAPolicy.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "dnssd.DNSServiceAAAAPolicy.rawValue(DNSServiceAAAAPolicy)", { $0.rawValue } as @Sendable (DNSServiceAAAAPolicy) -> UInt32)
    } else {
        try обработать("dnssd.DNSServiceAAAAPolicy.rawValue(DNSServiceAAAAPolicy)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
