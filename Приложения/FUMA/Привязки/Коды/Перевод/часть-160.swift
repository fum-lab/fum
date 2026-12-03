// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import Foundation
import SceneKit
import SwiftUI
@MainActor func часть15351(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SceneKit.SceneView.Options.allowsCameraControl()", { SceneView.Options.allowsCameraControl } as @MainActor @Sendable () -> SceneView.Options)
    } else {
        try обработать("SceneKit.SceneView.Options.allowsCameraControl()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SceneKit.SceneView.Options.rawValue(SceneView.Options)", { $0.rawValue } as @MainActor @Sendable (SceneView.Options) -> Int)
    } else {
        try обработать("SceneKit.SceneView.Options.rawValue(SceneView.Options)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть15354(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SceneKit.SceneView.Options.init(rawValue:Int)", { SceneView.Options(rawValue: $0) } as @MainActor @Sendable (Int) -> SceneView.Options)
    } else {
        try обработать("SceneKit.SceneView.Options.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SceneKit.SceneView.Options.rawValue(SceneView.Options)", { $0.rawValue } as @MainActor @Sendable (SceneView.Options) -> Int)
    } else {
        try обработать("SceneKit.SceneView.Options.rawValue(SceneView.Options)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
