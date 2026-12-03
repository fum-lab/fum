// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import Foundation
import ObjectiveC
@MainActor func часть14061(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ObjectiveC.objc_AssociationPolicy.OBJC_ASSOCIATION_ASSIGN()", { objc_AssociationPolicy.OBJC_ASSOCIATION_ASSIGN } as @Sendable () -> objc_AssociationPolicy)
    } else {
        try обработать("ObjectiveC.objc_AssociationPolicy.OBJC_ASSOCIATION_ASSIGN()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ObjectiveC.objc_AssociationPolicy.rawValue(objc_AssociationPolicy)", { $0.rawValue } as @Sendable (objc_AssociationPolicy) -> UInt)
    } else {
        try обработать("ObjectiveC.objc_AssociationPolicy.rawValue(objc_AssociationPolicy)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть14064(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ObjectiveC.objc_AssociationPolicy.init(rawValue:UInt)", { objc_AssociationPolicy(rawValue: $0) } as @Sendable (UInt) -> objc_AssociationPolicy?)
    } else {
        try обработать("ObjectiveC.objc_AssociationPolicy.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ObjectiveC.objc_AssociationPolicy.rawValue(objc_AssociationPolicy)", { $0.rawValue } as @Sendable (objc_AssociationPolicy) -> UInt)
    } else {
        try обработать("ObjectiveC.objc_AssociationPolicy.rawValue(objc_AssociationPolicy)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
