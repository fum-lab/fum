// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import Darwin
import Foundation
import ImageIO
@MainActor func часть11100(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ImageIO.CGImageAnimationStatus.init(rawValue:Darwin.OSStatus)", { CGImageAnimationStatus(rawValue: $0) } as @Sendable (Darwin.OSStatus) -> CGImageAnimationStatus?)
    } else {
        try обработать("ImageIO.CGImageAnimationStatus.init(rawValue:Darwin.OSStatus)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
