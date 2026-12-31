import Foundation
import ScreenCaptureKit

@available(macOS 15, *)
public struct ИсточникЭфира: Decodable, Sendable {
    public enum Ошибка: Error { case отказ, подмена }
    let номер: CGWindowID
    let процесс: pid_t
    let экземпляр, микрофон: String
    let ширина, высота: Int
    let частота: Int32

    public init(from decoder: Decoder) throws {
        var поля = try decoder.unkeyedContainer()
        guard try поля.decode(Bool.self) else { throw Ошибка.отказ }
        номер = try поля.decode(CGWindowID.self)
        процесс = try поля.decode(pid_t.self)
        экземпляр = try поля.decode(String.self)
        микрофон = try поля.decode(String.self)
        ширина = try поля.decode(Int.self)
        высота = try поля.decode(Int.self)
        частота = try поля.decode(Int32.self)
        guard поля.isAtEnd, номер != 0, процесс > 0, !экземпляр.isEmpty,
              !микрофон.isEmpty, ширина > 0, высота > 0, частота > 0 else { throw Ошибка.отказ }
    }

    @MainActor
    func настройки() -> SCStreamConfiguration {
        let c = SCStreamConfiguration()
        c.width = ширина
        c.height = высота
        c.minimumFrameInterval = CMTime(value: 1, timescale: частота)
        c.includeChildWindows = false
        c.ignoreShadowsSingleWindow = true
        c.showsCursor = false
        c.capturesAudio = false
        c.captureMicrophone = true
        c.microphoneCaptureDeviceID = микрофон
        return c
    }

    @MainActor
    public func подготовить(окно: SCWindow, метка: String, выход: any SCStreamOutput,
                            наблюдатель: any SCStreamDelegate) throws -> SCStream {
        guard окно.windowID == номер, окно.owningApplication?.processID == процесс,
              метка.utf8.elementsEqual(экземпляр.utf8) else { throw Ошибка.подмена }
        let поток = SCStream(filter: SCContentFilter(desktopIndependentWindow: окно),
                             configuration: настройки(), delegate: наблюдатель)
        let очередь = DispatchQueue(label: "fum.rehearsal")
        try поток.addStreamOutput(выход, type: .screen, sampleHandlerQueue: очередь)
        try поток.addStreamOutput(выход, type: .microphone, sampleHandlerQueue: очередь)
        return поток
    }
}
