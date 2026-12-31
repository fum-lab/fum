import Foundation
import ScreenCaptureKit
import Testing
@testable import FUMRehearsal

func выполнитьГраф(_ имя: String, входные: Data) throws -> Data {
    let каталог = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
    let граф = каталог.appendingPathComponent(имя)
    let корень = каталог.deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
    let процесс = Process()
    процесс.executableURL = корень.appendingPathComponent(".build/release/fum-konstruktor")
    процесс.currentDirectoryURL = корень
    процесс.arguments = ["исполнить-план", граф.path]
    let вход = Pipe(), выход = Pipe()
    процесс.standardInput = вход
    процесс.standardOutput = выход
    try процесс.run()
    try вход.fileHandleForWriting.write(contentsOf: входные)
    try вход.fileHandleForWriting.close()
    let данные = try #require(try выход.fileHandleForReading.readToEnd())
    процесс.waitUntilExit()
    try #require(процесс.terminationStatus == 0)
    return данные
}

@available(macOS 15, *)
@MainActor @Test func привязкаЭфира() throws {
    let данные = try выполнитьГраф("источник-окна.fuma", входные: Data(#"[[31,42,"A"],[31,42,"A"],"fixture",640,360,30]"#.utf8))
    let источник = try JSONDecoder().decode(ИсточникЭфира.self, from: данные)
    let c = источник.настройки()
    #expect(c.width == 640 && c.height == 360)
    #expect(c.minimumFrameInterval == CMTime(value: 1, timescale: 30))
    #expect(c.captureMicrophone && c.microphoneCaptureDeviceID == "fixture")
    #expect(!c.capturesAudio)
    #expect(!c.includeChildWindows)
    #expect(c.ignoreShadowsSingleWindow)
    #expect(throws: ИсточникЭфира.Ошибка.отказ) {
        try JSONDecoder().decode(ИсточникЭфира.self, from: Data(#"[false,0,0,"","",0,0,0]"#.utf8))
    }
}
