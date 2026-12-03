// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import Foundation
import MusicKit
import SwiftUI
@MainActor func часть15378(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "MusicKit.MusicSubscriptionOffer.Action.subscribe()", { MusicSubscriptionOffer.Action.subscribe } as @Sendable () -> MusicSubscriptionOffer.Action)
    } else {
        try обработать("MusicKit.MusicSubscriptionOffer.Action.subscribe()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "MusicKit.MusicSubscriptionOffer.Action.rawValue(MusicSubscriptionOffer.Action)", { $0.rawValue } as @Sendable (MusicSubscriptionOffer.Action) -> String)
    } else {
        try обработать("MusicKit.MusicSubscriptionOffer.Action.rawValue(MusicSubscriptionOffer.Action)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть15381(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "MusicKit.MusicSubscriptionOffer.Action.init(rawValue:String)", { MusicSubscriptionOffer.Action(rawValue: $0) } as @Sendable (String) -> MusicSubscriptionOffer.Action)
    } else {
        try обработать("MusicKit.MusicSubscriptionOffer.Action.init(rawValue:String)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "MusicKit.MusicSubscriptionOffer.Action.rawValue(MusicSubscriptionOffer.Action)", { $0.rawValue } as @Sendable (MusicSubscriptionOffer.Action) -> String)
    } else {
        try обработать("MusicKit.MusicSubscriptionOffer.Action.rawValue(MusicSubscriptionOffer.Action)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть15384(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "MusicKit.MusicSubscriptionOffer.MessageIdentifier.addMusic()", { MusicSubscriptionOffer.MessageIdentifier.addMusic } as @Sendable () -> MusicSubscriptionOffer.MessageIdentifier)
    } else {
        try обработать("MusicKit.MusicSubscriptionOffer.MessageIdentifier.addMusic()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "MusicKit.MusicSubscriptionOffer.MessageIdentifier.rawValue(MusicSubscriptionOffer.MessageIdentifier)", { $0.rawValue } as @Sendable (MusicSubscriptionOffer.MessageIdentifier) -> String)
    } else {
        try обработать("MusicKit.MusicSubscriptionOffer.MessageIdentifier.rawValue(MusicSubscriptionOffer.MessageIdentifier)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть15387(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "MusicKit.MusicSubscriptionOffer.MessageIdentifier.init(rawValue:String)", { MusicSubscriptionOffer.MessageIdentifier(rawValue: $0) } as @Sendable (String) -> MusicSubscriptionOffer.MessageIdentifier)
    } else {
        try обработать("MusicKit.MusicSubscriptionOffer.MessageIdentifier.init(rawValue:String)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "MusicKit.MusicSubscriptionOffer.MessageIdentifier.rawValue(MusicSubscriptionOffer.MessageIdentifier)", { $0.rawValue } as @Sendable (MusicSubscriptionOffer.MessageIdentifier) -> String)
    } else {
        try обработать("MusicKit.MusicSubscriptionOffer.MessageIdentifier.rawValue(MusicSubscriptionOffer.MessageIdentifier)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
