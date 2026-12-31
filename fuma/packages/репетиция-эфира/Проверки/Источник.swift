import Foundation
import ScreenCaptureKit
import Testing
@testable import FUMRehearsal

func выполнитьГраф(_ имя: String, входные: Data) throws -> Data {
    try вызватьКонструктор("исполнить-план", имя, входные)
}

private func вызватьКонструктор(_ команда: String, _ имя: String, _ входные: Data) throws -> Data {
    let каталог = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
    let граф = каталог.appendingPathComponent(имя)
    let корень = каталог.deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
    let процесс = Process()
    процесс.executableURL = корень.appendingPathComponent(".build/release/fum-konstruktor")
    процесс.currentDirectoryURL = корень
    процесс.arguments = [команда, граф.path]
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

let выпускДопуска = Result {
    try ДопускЭфира(выпуск: вызватьКонструктор("выпустить-план", "допуск-кодирования.fuma", Data()))
}

@Test func допускЗаписи() throws {
    let граф = try выпускДопуска.get()
    for окно in ["A", "B"] {
        let вход: [Any] = [[1,"A"] as [Any], [1,окно] as [Any], 2,8,8,3,5,[[4,8],[5,9]]]
        let ответ = try выполнитьГраф("допуск-кодирования.fuma", входные: JSONSerialization.data(withJSONObject: вход))
        let ожидание = try JSONDecoder().decode(Bool.self, from: ответ)
        #expect(ожидание == (окно == "A"))
        let снимок = СнимокУправления(выбор: (1,"A"), сейчас: (1,окно), начало: 2, конец: 8,
                                     подтверждено: 8, учтено: 3, издано: 5, изменения: [(4,8),(5,9)])
        let результат = try граф.проверить(снимок)
        #expect(результат == ожидание)
    }
}

@available(macOS 26, *)
@Test(arguments: [true, false]) func отзывПриОжидании(отзыв: Bool) async throws {
    let граф = try выпускДопуска.get()
    let журнал = try ЖурналВыдачи(.init(выбор: (1,"A"), сейчас: (1,"A"), начало: 2, конец: 8,
                                   подтверждено: 8, учтено: 3, издано: 3, изменения: []), буферы: БуферыЭфира(глубина: 1))
    var попытки = 0
    let принято = try await журнал.передать(граф, ожидание: {
        if отзыв { журнал.опубликовать(номер: 4, время: 7, сейчас: (1,"A")) }
    }) {
        попытки += 1
        return попытки == 2
    }
    #expect(принято == !отзыв)
    #expect(попытки == (отзыв ? 1 : 2))
}
