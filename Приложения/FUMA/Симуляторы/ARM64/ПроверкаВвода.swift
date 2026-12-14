import AppKit
import Carbon.HIToolbox
import CryptoKit
import IOKit.hidsystem
import os
import Virtualization

private enum ProbeError: Error {
    case arguments, guest, timeout, event, sessionCloseTimeout
    case initialInputUnavailable(reports: Int, stopped: Bool)
    case frameTimeout(expected: String, requests: Int, reports: Int, captured: Bool, stopped: Bool)
}

@available(macOS 27.0, *)
private final class WindowInputDevice: NSObject, VZCustomVirtioDeviceConfigurationDelegate, VZCustomVirtioDeviceDelegate {
    private struct Input {
        var requestCount = 0
        var deliveredCount = 0
        var packets: [[UInt8]] = []
        var sealedEnds: [Int] = []
        var saturated = false
        var complete = false
    }
    private let input = OSAllocatedUnfairLock(initialState: Input())
    private let ready = DispatchSemaphore(value: 0)
    private let queue = DispatchQueue(label: "fum.vz.input-probe")
    private let reportCount: Int
    private let inputTimeout: Int?
    private let waitForRelease: Bool
    private let typedReports: Bool

    let streaming: Bool

    init(reportCount: Int, inputTimeout: Int?, waitForRelease: Bool, typedReports: Bool, streaming: Bool = false) {
        self.streaming = streaming
        self.reportCount = reportCount
        self.inputTimeout = inputTimeout
        self.waitForRelease = waitForRelease
        self.typedReports = typedReports
        super.init()
    }

    var requestCount: Int { input.withLock { $0.requestCount } }
    var receivedCount: Int { input.withLock { $0.packets.count } }
    var receivedReports: Data { input.withLock { Data($0.packets.flatMap { $0 }) } }
    var complete: Bool { input.withLock { $0.complete } }

    var capacityReached: Bool { input.withLock { [streaming] in $0.saturated || (!streaming && $0.packets.count == 30) } }

    func finishSession() {
        let discarded: [[UInt8]]? = input.withLock { state in
            guard !state.complete else { return nil }
            state.complete = true
            let last = state.sealedEnds.last ?? 0
            let pending = Array(state.packets[last...])
            state.packets.removeSubrange(last..<state.packets.count)
            return pending
        }
        guard let discarded else { return }
        ready.signal()
        guard typedReports, !discarded.isEmpty else { return }
        // Текстовые данные остаются вне диагностики. Нужны только состояния аккорда.
        let chord = discarded.compactMap { report -> String? in
            guard report.count == 16, report[0] == 0 else { return nil }
            let keys = Array(report[10..<16])
            return "Пробел=\(keys.contains(44) ? 1 : 0),Command=\(report[8] & 8 == 8 ? 1 : 0),J=\(keys.contains(13) ? 1 : 0)"
        }.joined(separator: " → ")
        FileHandle.standardError.write(Data(
            "Незавершённые отчёты Apple VM при закрытии: \(discarded.count). \(chord)\n".utf8))
    }

    func append(_ packet: [UInt8], kind: UInt8 = 0, released: Bool = false) {
        let report = typedReports ? [kind, 0, 0, 0, 0, 0, 0, 0] + packet : packet
        let batchReady = input.withLock { [reportCount, waitForRelease, typedReports, streaming] state in
            guard !state.complete, !state.saturated else { return false }
            if typedReports {
                let start = streaming ? (state.sealedEnds.last ?? 0) : 0
                guard state.packets.count - start < 30 else { return false }
                state.packets.append(report)
                if released {
                    state.sealedEnds.append(state.packets.count)
                } else if state.packets.count - start == 30 {
                    state.saturated = true
                }
                return released
            }
            state.packets.append(report)
            if waitForRelease {
                state.complete = state.packets.count == 32
                    || (state.packets.count >= reportCount && released)
            } else {
                state.complete = state.packets.count == reportCount
            }
            return state.complete
        }
        if batchReady { ready.signal() }
    }

    static func acceptsText(_ text: String) -> Bool {
        !text.isEmpty && text.unicodeScalars.allSatisfy {
            $0.value >= 0x20 && !(0x7f...0x9f).contains($0.value)
        }
    }

    func appendText(_ text: String) {
        guard typedReports, Self.acceptsText(text) else { return }
        let scalars = text.unicodeScalars.map(\.value)
        let accepted = input.withLock { [streaming, ready] state in
            guard !state.complete, !state.saturated else { return false }
            guard streaming || scalars.count <= 30 - state.packets.count else {
                state.saturated = true
                return false
            }
            for (index, scalar) in scalars.enumerated() {
                if index > 0 && index % 30 == 0 {
                    state.sealedEnds.append(state.packets.count)
                    ready.signal()
                }
                let payload = (0..<4).map { UInt8(truncatingIfNeeded: scalar >> ($0 * 8)) }
                state.packets.append([2, 0, 0, 0, 0, 0, 0, 0] + payload + [0, 0, 0, 0])
            }
            state.sealedEnds.append(state.packets.count)
            return true
        }
        if accepted { ready.signal() }
    }

    func writeStream(to url: URL) throws {
        let frames = try input.withLock { state in
            guard state.complete, state.deliveredCount == state.packets.count else { throw ProbeError.event }
            var frames = Data()
            var start = 0
            for end in state.sealedEnds {
                guard (1...30).contains(end - start) else { throw ProbeError.event }
                var frame = Data(repeating: 0, count: 512)
                frame.replaceSubrange(0..<8, with: "FUMAINP2".utf8)
                frame[8] = UInt8(end - start)
                frame.replaceSubrange(16..<(16 + 16 * (end - start)), with: state.packets[start..<end].flatMap { $0 })
                frames.append(frame)
                start = end
            }
            return frames
        }
        try frames.write(to: url, options: .withoutOverwriting)
    }

    func configuration() -> VZCustomVirtioDeviceConfiguration {
        let device = VZCustomVirtioDeviceConfiguration()
        device.deviceID = 63
        device.pciClassID = 0xff
        device.virtioQueueCount = 1
        device.provider = VZCustomVirtioDeviceDelegateProvider(deviceQueue: queue, delegate: self)
        return device
    }

    func customVirtioConfiguration(_ deviceConfiguration: VZCustomVirtioDeviceConfiguration,
                                   didCreateDevice device: VZCustomVirtioDevice) {
        device.delegate = self
    }

    func customVirtioDevice(_ device: VZCustomVirtioDevice, didReceiveNotificationFor queue: VZVirtioQueue) {
        while let request = queue.nextElement() {
            defer { request.returnToQueue() }
            guard request.readBuffersByteCount == 16, request.writeBuffersByteCount == 513,
                  let header = try? request.readBytes(withExactLength: 16),
                  header.allSatisfy({ $0 == 0 }) else { continue }
            let index = input.withLock { [typedReports] state -> Int? in
                guard typedReports || state.requestCount == 0 else { return nil }
                defer { state.requestCount += 1 }
                return state.requestCount
            }
            guard let index, ready.wait(timeout: inputTimeout.map { .now() + .seconds($0) } ?? .distantFuture) == .success else { continue }
            let bytes = input.withLock { [typedReports] state in
                let end = typedReports
                    ? (index < state.sealedEnds.count ? state.sealedEnds[index] : state.deliveredCount)
                    : state.packets.count
                let packets = state.packets[state.deliveredCount..<end]
                state.deliveredCount = end
                return packets.flatMap { $0 }
            }
            var answer = Data(repeating: 0, count: 513)
            answer[0] = reportCount == 4 ? 52 : UInt8(bytes.count / (typedReports ? 16 : 8))
            answer.replaceSubrange(1..<(1 + bytes.count), with: bytes)
            try? request.write(answer)
        }
    }
}

@available(macOS 27.0, *)
private final class InputView: NSView {
    let device: WindowInputDevice
    private let pointer: Bool
    private let keyboard: Bool
    private let optionLayout: [UInt16: String]?
    init(_ device: WindowInputDevice, pointer: Bool, keyboard: Bool, optionLayout: [UInt16: String]?) {
        self.device = device
        self.pointer = pointer
        self.keyboard = keyboard
        self.optionLayout = optionLayout
        super.init(frame: .zero)
    }

    required init?(coder: NSCoder) { nil }
    override var acceptsFirstResponder: Bool { true }

    override func hitTest(_ point: NSPoint) -> NSView? {
        super.hitTest(point) == nil ? nil : self
    }

    override func mouseDown(with event: NSEvent) {
        window?.makeFirstResponder(self)
        guard pointer else { return }
        let point = convert(event.locationInWindow, from: nil)
        guard bounds.contains(point) else { return }
        let x = UInt32(point.x)
        let y = UInt32(bounds.height) - 1 - UInt32(point.y)
        let packet = [x, y].flatMap { axis in
            (0..<4).map { UInt8(truncatingIfNeeded: axis >> ($0 * 8)) }
        }
        device.append(packet, kind: 1, released: keys.isEmpty && !command)
    }
    private var keys: Set<UInt8> = []
    private var command = false
    private var spaceUsedForChord = false
    private var textWaitingForSpaceRelease = ""

    override func keyDown(with event: NSEvent) { handle(event, pressed: true) }
    override func keyUp(with event: NSEvent) { handle(event, pressed: false) }

    override func flagsChanged(with event: NSEvent) {
        guard keyboard, event.keyCode == kVK_Command else { return }
        let sides = event.modifierFlags.rawValue & UInt(NX_DEVICELCMDKEYMASK | NX_DEVICERCMDKEYMASK)
        let pressed = sides & UInt(NX_DEVICELCMDKEYMASK) != 0
            || (sides == 0 && event.modifierFlags.contains(.command))
        guard command != pressed else { return }
        // Если AppKit пропустил отпускание J, передаём его до отпускания
        // Command. Гостевой журнал принимает по одному переходу в отчёте.
        if !pressed, spaceUsedForChord { release(13) }
        command = pressed
        emitReport()
    }

    private func handle(_ event: NSEvent, pressed: Bool) {
        guard keyboard else { return }
        if optionLayout != nil, [51, 123, 124].contains(event.keyCode) {
            guard pressed, keys.isEmpty, !command,
                event.modifierFlags.intersection([.command, .control, .option, .shift]).isEmpty else { return }
            let usage: UInt8 = event.keyCode == 51 ? 42 : event.keyCode == 123 ? 80 : 79
            device.append([usage, 0, 0, 0, 0, 0, 0, 0], kind: 5, released: true)
            return
        }
        if let optionLayout, !command, keys.isEmpty || keys == [44], pressed, !event.isARepeat,
           !event.modifierFlags.contains(.control), !event.modifierFlags.contains(.command),
           event.keyCode != 36, event.keyCode != 76, event.keyCode != 53, event.keyCode != 49, event.keyCode != 51, event.keyCode != 123, event.keyCode != 124 {
            let text = event.modifierFlags.contains(.option) ? optionLayout[event.keyCode] : event.characters
            if let text, WindowInputDevice.acceptsText(text),
               !text.unicodeScalars.contains(where: { (0xf700...0xf8ff).contains($0.value) }) {
                if keys.isEmpty {
                    device.appendText(text)
                } else if device.streaming || textWaitingForSpaceRelease.unicodeScalars.count + text.unicodeScalars.count <= 29 {
                    textWaitingForSpaceRelease.append(text)
                }
            }
            return
        }
        let usage: UInt8
        switch event.keyCode {
        case 36, 76: usage = 40
        case 53: usage = 41
        case 49: usage = 44
        case 38: usage = 13
        default: return
        }
        guard pressed else {
            release(usage)
            return
        }
        guard keys.count < 2, keys.insert(usage).inserted else { return }
        if optionLayout != nil {
            if usage == 44 { spaceUsedForChord = command }
            if usage == 13, command, keys.contains(44) { spaceUsedForChord = true }
        }
        emitReport()
    }

    private func release(_ usage: UInt8) {
        guard keys.remove(usage) != nil else { return }
        if optionLayout != nil, usage == 44, !spaceUsedForChord, !command {
            textWaitingForSpaceRelease.insert(" ", at: textWaitingForSpaceRelease.startIndex)
        }
        emitReport()
    }

    func releaseOnFocusLoss() {
        for usage in keys.sorted() where usage != 44 { release(usage) }
        if command {
            command = false
            emitReport()
        }
        release(44)
    }

    private func emitReport() {
        let active = keys.sorted()
        let released = active.isEmpty && !command
        device.append([command ? 8 : 0, 0] + active + Array(repeating: 0, count: 6 - active.count),
                      released: released)
        if released, !textWaitingForSpaceRelease.isEmpty {
            device.appendText(textWaitingForSpaceRelease)
            textWaitingForSpaceRelease.removeAll(keepingCapacity: true)
        }
    }
}

@MainActor private final class Outcome: NSObject, VZVirtualMachineDelegate {
    var stopped = false
    var error: (any Error)?
    nonisolated func guestDidStop(_ virtualMachine: VZVirtualMachine) {
        Task { @MainActor in stopped = true }
    }
    nonisolated func virtualMachine(_ virtualMachine: VZVirtualMachine, didStopWithError error: any Error) {
        Task { @MainActor in self.error = error }
    }
}

@available(macOS 27.0, *)
@MainActor private final class SessionWindow: NSObject, NSWindowDelegate {
    private let view: InputView
    private(set) var closeDeadline: ContinuousClock.Instant?

    init(view: InputView) { self.view = view }

    func windowDidResignKey(_ notification: Notification) {
        if closeDeadline == nil { view.releaseOnFocusLoss() }
    }

    func windowShouldClose(_ sender: NSWindow) -> Bool {
        if closeDeadline == nil {
            closeDeadline = ContinuousClock.now.advanced(by: .seconds(5))
            sender.title = "FUMA ARM64 — сохранение журнала"
            view.device.finishSession()
        }
        return false
    }
}

@main
struct KeyboardProbe {
    @MainActor static func main() {
        let app = NSApplication.shared
        app.setActivationPolicy(.accessory)
        Task { @MainActor in
            do {
                guard #available(macOS 27.0, *) else { throw ProbeError.guest }
                try await run()
                exit(0)
            } catch {
                FileHandle.standardError.write(Data("\(error)\n".utf8))
                exit(1)
            }
        }
        app.run()
    }

    private static func loadOptionLayout() throws -> [UInt16: String] {
        struct Binding: Decodable {
            let операция: String
            let текст: String
        }
        guard let path = ProcessInfo.processInfo.environment["FUMA_A64_OPTION_LAYOUT"], path.hasPrefix("/") else {
            throw ProbeError.arguments
        }
        let bindings = try JSONDecoder().decode([String: Binding].self, from: Data(contentsOf: URL(fileURLWithPath: path)))
        let letters = [
            kVK_ANSI_A, kVK_ANSI_B, kVK_ANSI_C, kVK_ANSI_D, kVK_ANSI_E, kVK_ANSI_F,
            kVK_ANSI_G, kVK_ANSI_H, kVK_ANSI_I, kVK_ANSI_J, kVK_ANSI_K, kVK_ANSI_L,
            kVK_ANSI_M, kVK_ANSI_N, kVK_ANSI_O, kVK_ANSI_P, kVK_ANSI_Q, kVK_ANSI_R,
            kVK_ANSI_S, kVK_ANSI_T, kVK_ANSI_U, kVK_ANSI_V, kVK_ANSI_W, kVK_ANSI_X, kVK_ANSI_Y, kVK_ANSI_Z,
        ]
        return Dictionary(uniqueKeysWithValues: letters.enumerated().compactMap { index, key in
            guard let binding = bindings[String(index + 4)], binding.операция == "вставить" else { return nil }
            return (UInt16(key), binding.текст)
        })
    }

    @available(macOS 27.0, *)
    @MainActor private static func checkTextReports(chordReports: URL?, spaceFirstReports: URL?) throws {
        let device = WindowInputDevice(reportCount: 0, inputTimeout: 1, waitForRelease: false, typedReports: true)
        let view = InputView(device, pointer: false, keyboard: true, optionLayout: try loadOptionLayout())
        func key(_ code: Int, _ text: String, _ flags: NSEvent.ModifierFlags = [], pressed: Bool = true,
                 to target: InputView? = nil) throws {
            guard let event = NSEvent.keyEvent(with: pressed ? .keyDown : .keyUp, location: .zero, modifierFlags: flags,
                timestamp: 0, windowNumber: 0, context: nil, characters: text,
                charactersIgnoringModifiers: text, isARepeat: false, keyCode: UInt16(code)) else {
                throw ProbeError.event
            }
            let receiver = target ?? view
            if pressed { receiver.keyDown(with: event) } else { receiver.keyUp(with: event) }
        }
        try key(kVK_ANSI_4, "4")
        try key(kVK_ANSI_J, "∆", .option)
        try key(kVK_ANSI_F, "ё")
        try key(kVK_Space, " ")
        try key(kVK_ANSI_J, "j")
        try key(kVK_Tab, "\t")
        try key(kVK_Space, " ", pressed: false)
        func textReport(_ scalar: UInt32) -> [UInt8] {
            let bytes = withUnsafeBytes(of: scalar.littleEndian) { Array($0) }
            return [2, 0, 0, 0, 0, 0, 0, 0] + bytes + [0, 0, 0, 0]
        }
        let spaceDown: [UInt8] = [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 44, 0, 0, 0, 0, 0]
        let released = Array(repeating: UInt8(0), count: 16)
        let expected = [0x34, 0x34, 0x451].flatMap(textReport) + spaceDown + released
            + [0x20, 0x6a].flatMap(textReport)
        guard device.receivedReports == Data(expected) else { throw ProbeError.event }

        let command = NSEvent.ModifierFlags.command.rawValue
        let left = UInt(NX_DEVICELCMDKEYMASK), right = UInt(NX_DEVICERCMDKEYMASK)
        for (code, flags) in [(kVK_Command, command | left), (kVK_RightCommand, command | left | right),
                              (kVK_Command, command | right), (kVK_RightCommand, 0)] {
            guard let event = NSEvent.keyEvent(with: .flagsChanged, location: .zero,
                modifierFlags: NSEvent.ModifierFlags(rawValue: flags), timestamp: 0, windowNumber: 0,
                context: nil, characters: "", charactersIgnoringModifiers: "", isARepeat: false,
                keyCode: UInt16(code)) else { throw ProbeError.event }
            view.flagsChanged(with: event)
        }
        let leftDown: [UInt8] = [0, 0, 0, 0, 0, 0, 0, 0, 8, 0, 0, 0, 0, 0, 0, 0]
        guard device.receivedReports == Data(expected + leftDown + released) else { throw ProbeError.event }
        try key(kVK_Space, " ")
        device.finishSession()
        guard device.receivedReports == Data(expected + leftDown + released) else { throw ProbeError.event }

        let chord = WindowInputDevice(reportCount: 0, inputTimeout: 1, waitForRelease: false, typedReports: true)
        let chordView = InputView(chord, pointer: false, keyboard: true, optionLayout: try loadOptionLayout())
        func sendCommand(_ flags: UInt, to target: InputView) throws {
            guard let event = NSEvent.keyEvent(with: .flagsChanged, location: .zero,
                modifierFlags: NSEvent.ModifierFlags(rawValue: flags), timestamp: 0, windowNumber: 0,
                context: nil, characters: "", charactersIgnoringModifiers: "", isARepeat: false,
                keyCode: UInt16(kVK_Command)) else { throw ProbeError.event }
            target.flagsChanged(with: event)
        }
        try key(kVK_Space, " ", to: chordView)
        try sendCommand(command | left, to: chordView)
        try key(kVK_ANSI_J, "j", .command, to: chordView)
        // AppKit иногда поглощает keyUp для Command+J.
        try sendCommand(0, to: chordView)
        try key(kVK_Space, " ", pressed: false, to: chordView)
        try key(kVK_ANSI_X, "x", to: chordView)
        let spaceCommand: [UInt8] = [0, 0, 0, 0, 0, 0, 0, 0, 8, 0, 44, 0, 0, 0, 0, 0]
        let allDown: [UInt8] = [0, 0, 0, 0, 0, 0, 0, 0, 8, 0, 13, 44, 0, 0, 0, 0]
        let close = SessionWindow(view: chordView)
        let window = NSWindow(contentRect: .zero, styleMask: [.titled, .closable], backing: .buffered, defer: true)
        guard !close.windowShouldClose(window), let closeDeadline = close.closeDeadline,
              !close.windowShouldClose(window), close.closeDeadline == closeDeadline, chord.complete,
              chord.receivedReports == Data(spaceDown + spaceCommand + allDown + spaceCommand + spaceDown + released + textReport(0x78))
        else { throw ProbeError.event }
        if let chordReports { try chord.receivedReports.write(to: chordReports, options: .withoutOverwriting) }
        let focus = WindowInputDevice(reportCount: 0, inputTimeout: 1, waitForRelease: false, typedReports: true)
        let focusView = InputView(focus, pointer: false, keyboard: true, optionLayout: try loadOptionLayout())
        let focusSession: NSWindowDelegate = SessionWindow(view: focusView)
        try key(kVK_Space, " ", to: focusView)
        try sendCommand(command | left, to: focusView)
        try key(kVK_ANSI_J, "j", .command, to: focusView)
        let focusLoss = Notification(name: NSWindow.didResignKeyNotification)
        focusSession.windowDidResignKey?(focusLoss)
        focusSession.windowDidResignKey?(focusLoss)
        try key(kVK_ANSI_X, "x", to: focusView)
        guard focus.receivedReports == Data(spaceDown + spaceCommand + allDown + spaceCommand + spaceDown + released
                                            + textReport(0x78))
        else { throw ProbeError.event }

        let nearCapacity = WindowInputDevice(reportCount: 0, inputTimeout: 1, waitForRelease: false, typedReports: true)
        nearCapacity.appendText(String(repeating: "x", count: 29))
        let accepted = nearCapacity.receivedReports
        nearCapacity.appendText("ёz")
        guard nearCapacity.capacityReached, nearCapacity.receivedReports == accepted else { throw ProbeError.event }
        nearCapacity.appendText("w")
        nearCapacity.finishSession()
        guard nearCapacity.complete, nearCapacity.receivedReports == accepted, accepted.count == 29 * 16
        else { throw ProbeError.event }

        let spaceFirst = WindowInputDevice(reportCount: 0, inputTimeout: 1, waitForRelease: false, typedReports: true)
        let spaceFirstView = InputView(spaceFirst, pointer: false, keyboard: true, optionLayout: try loadOptionLayout())
        try key(kVK_Space, " ", to: spaceFirstView)
        try sendCommand(command | left, to: spaceFirstView)
        try key(kVK_ANSI_J, "j", .command, to: spaceFirstView)
        try key(kVK_Space, " ", .command, pressed: false, to: spaceFirstView)
        try sendCommand(0, to: spaceFirstView)
        try key(kVK_ANSI_X, "x", to: spaceFirstView)
        let commandJ: [UInt8] = [0, 0, 0, 0, 0, 0, 0, 0, 8, 0, 13, 0, 0, 0, 0, 0]
        guard spaceFirst.receivedReports == Data(spaceDown + spaceCommand + allDown + commandJ + leftDown + released
                                                 + textReport(0x78))
        else { throw ProbeError.event }
        if let spaceFirstReports {
            try spaceFirst.receivedReports.write(to: spaceFirstReports, options: .withoutOverwriting)
        }
        print("FUMA:VZ:TEXT:OK")
    }

    @available(macOS 27.0, *)
    @MainActor private static func run() async throws {
        let arguments = CommandLine.arguments
        if arguments.dropFirst().first == "--проверить-символьные-отчёты" {
            let paths = arguments.dropFirst(2)
            guard paths.count <= 2, paths.allSatisfy({ $0.hasPrefix("/") }) else { throw ProbeError.arguments }
            try checkTextReports(
                chordReports: paths.first.map { URL(fileURLWithPath: $0) },
                spaceFirstReports: paths.dropFirst().first.map { URL(fileURLWithPath: $0) })
            return
        }
        let scriptedLive = arguments.count == 5 && arguments[3] == "--живой-сеанс"
            && ["--проверить-поток-ввода", "--проверить-паузу-сеанса"].contains(arguments[4])
        let modeArgument = arguments.count == 4 || scriptedLive ? arguments[3] : nil
        let manual = modeArgument == "--ручной-аккорд"
        let pointer = modeArgument == "--указатель-и-экран"
        let streamCheck = modeArgument == "--проверить-поток-ввода"
        let pauseCheck = scriptedLive || streamCheck || modeArgument == "--проверить-паузу-сеанса"
        let live = modeArgument == "--живой-сеанс" || pauseCheck
        let closeTimeoutCheck = modeArgument == "--проверить-таймаут-закрытия"
        let emptySession = modeArgument == "--сеанс-без-ввода"
        let resumeSession = modeArgument == "--продолжить-сеанс"
        let canvasCheckpoint = modeArgument == "--сохранить-холст"
        let canvasResume = modeArgument == "--возобновить-холст"
        let canvasSession = modeArgument == "--сеанс-холста" || canvasCheckpoint || canvasResume
        let longGraphemeCheck = modeArgument == "--графемная-правка-длинная"
        let graphemeCheck = modeArgument == "--графемная-правка" || longGraphemeCheck
        let mixed = modeArgument == "--сеанс-и-экран" || live || graphemeCheck || emptySession
            || resumeSession || canvasSession || closeTimeoutCheck
        let chord = modeArgument == "--аккорд" || modeArgument == "--аккорд-и-экран" || manual || mixed
        let showDisplay = modeArgument == "--аккорд-и-экран" || manual || pointer || mixed
        let mode = arguments.count == 3 || chord || pointer ? arguments[2] : nil
        let control = mode == "--контроль"
        let disk = mode.flatMap { $0.hasPrefix("/") ? URL(fileURLWithPath: $0) : nil }
        guard arguments.count == 2 || (control && !chord) || disk != nil else { throw ProbeError.arguments }
        if manual || (live && !pauseCheck) { NSApplication.shared.setActivationPolicy(.regular) }
        let reportCount = mixed ? 13 : chord ? 6 : pointer ? 3 : 4
        let device = WindowInputDevice(reportCount: reportCount, inputTimeout: live ? nil : manual ? 90 : mixed ? 8 : 3,
                                      waitForRelease: manual, typedReports: mixed, streaming: live)
        defer { if live { device.finishSession() } }
        let config = VZVirtualMachineConfiguration()
        config.bootLoader = VZLinuxBootLoader(kernelURL: URL(fileURLWithPath: CommandLine.arguments[1]))
        config.cpuCount = 1
        config.memorySize = 256 * 1024 * 1024
        config.customVirtioDevices = [device.configuration()]
        if let disk {
            let attachment = try VZDiskImageStorageDeviceAttachment(url: disk,
                readOnly: false, cachingMode: .automatic, synchronizationMode: .full)
            config.storageDevices = [VZVirtioBlockDeviceConfiguration(attachment: attachment)]
        }
        if showDisplay {
            let graphics = VZVirtioGraphicsDeviceConfiguration()
            graphics.scanouts = [VZVirtioGraphicsScanoutConfiguration(widthInPixels: 640, heightInPixels: 480)]
            config.graphicsDevices = [graphics]
        }
        try config.validate()
        let machine = VZVirtualMachine(configuration: config)
        defer { withExtendedLifetime(device) {} }
        let outcome = Outcome()
        machine.delegate = outcome
        let bounds = NSRect(x: 0, y: 0, width: showDisplay ? 640 : 320, height: showDisplay ? 480 : 100)
        let closable = live || closeTimeoutCheck
        let style: NSWindow.StyleMask = closable ? [.titled, .closable] : mixed ? [.borderless] : [.titled]
        let window = NSWindow(contentRect: bounds, styleMask: style, backing: .buffered, defer: false)
        if manual {
            window.title = "FUMA ARM64 — Пробел → левый Command → J"
        } else {
            window.title = mixed ? "FUMA — проверка сеанса" : pointer ? "FUMA — проверка указателя" : "FUMA — проверка клавиатуры"
        }
        let optionLayout = live || graphemeCheck ? try loadOptionLayout() : nil
        let view = InputView(device, pointer: pointer || mixed, keyboard: !pointer, optionLayout: optionLayout)
        window.contentView = view
        let sessionWindow = closable ? SessionWindow(view: view) : nil
        window.delegate = sessionWindow
        defer { withExtendedLifetime(sessionWindow) {} }
        if showDisplay {
            let display = VZVirtualMachineView(frame: bounds)
            display.virtualMachine = machine
            view.addSubview(display)
            window.center()
            if !manual && !closable { window.orderFrontRegardless() }
        }
        defer { window.orderOut(nil) }
        guard window.makeFirstResponder(view) else { throw ProbeError.event }
        try await machine.start()
        let deadline = ContinuousClock.now.advanced(by: .seconds(live ? 301 : manual ? 105 : showDisplay ? 14 : 5))
        while device.requestCount < 1 {
            if let error = outcome.error { throw error }
            guard ContinuousClock.now < deadline, !outcome.stopped else {
                let stopped = outcome.stopped
                if machine.canStop { try await machine.stop() }
                throw ProbeError.initialInputUnavailable(reports: device.receivedCount, stopped: stopped)
            }
            try await Task.sleep(for: .milliseconds(20))
        }
        typealias KeyEvent = (NSEvent.EventType, UInt16, String, NSEvent.ModifierFlags)
        func sendKeys(_ events: [KeyEvent]) throws {
            for (type, key, text, modifiers) in events {
                guard let event = NSEvent.keyEvent(with: type, location: .zero, modifierFlags: modifiers,
                    timestamp: ProcessInfo.processInfo.systemUptime, windowNumber: window.windowNumber,
                    context: nil, characters: text, charactersIgnoringModifiers: text,
                    isARepeat: false, keyCode: key) else { throw ProbeError.event }
                window.sendEvent(event)
            }
        }

        let clicks = [(320, 95), (200, 440), (620, 95)]
        func sendClicks(_ points: [(Int, Int)]) throws {
            for (x, y) in points {
                let location = NSPoint(x: x, y: 479 - y)
                guard let event = NSEvent.mouseEvent(with: .leftMouseDown, location: location, modifierFlags: [],
                    timestamp: ProcessInfo.processInfo.systemUptime, windowNumber: window.windowNumber,
                    context: nil, eventNumber: 0, clickCount: 1, pressure: 1)
                else { throw ProbeError.event }
                view.mouseDown(with: event)
            }
        }

        let chordEvents: [KeyEvent] = [
            (.keyDown, 49, " ", []), (.flagsChanged, 55, "", .command),
            (.keyDown, 38, "j", .command), (.keyUp, 38, "j", .command),
            (.flagsChanged, 55, "", []), (.keyUp, 49, " ", [])
        ]
        let enter: [KeyEvent] = [(.keyDown, 36, "\r", []), (.keyUp, 36, "\r", [])]
        let escape: [KeyEvent] = [(.keyDown, 53, "\u{1b}", []), (.keyUp, 53, "\u{1b}", [])]
        if graphemeCheck {
            if !longGraphemeCheck {
                try sendKeys([(.keyDown, 0, "A\u{030a}B", []), (.keyUp, 0, "A\u{030a}B", [])])
                try sendClicks([(80, 96)])
            }
            let direction: UInt16 = longGraphemeCheck ? 123 : 124
            try sendKeys([(.keyDown, direction, "", []), (.keyUp, direction, "", []),
                (.keyDown, 51, "", []), (.keyUp, 51, "", []),
                (.keyDown, 124, "", []), (.keyUp, 124, "", [])])
            if longGraphemeCheck { try sendClicks([(72, 112)]) }
            device.finishSession()
        } else if closeTimeoutCheck {
            // Неизвестный вид отчёта останавливает гостевую обработку без PSCI.
            device.append(Array(repeating: 0, count: 8), kind: 127, released: true)
            window.performClose(nil)
        } else if emptySession {
            device.finishSession()
        } else if pauseCheck {
            // Отсчёт от старта сдвинут только для проверки работающего окна.
        } else if live {
            NSApplication.shared.activate()
            window.title = "FUMA ARM64 — закройте окно, чтобы сохранить журнал"
            window.makeKeyAndOrderFront(nil)
        } else if manual {
            NSApplication.shared.activate()
            window.makeKeyAndOrderFront(nil)
            FileHandle.standardError.write(Data(
                "Окно FUMA ARM64 готово. Нажмите Пробел, левый Command и J, затем отпустите J, Command и Пробел.\n".utf8
            ))
        } else if pointer {
            try sendClicks(clicks)
        } else if chord {
            if mixed {
                guard let disk else { throw ProbeError.arguments }
                let folder = disk.deletingLastPathComponent()
                func checkFrame(after batch: Int, expected: String, filename: String) async throws {
                    let capture = folder.appendingPathComponent(filename)
                    var captured = false
                    while true {
                        let requests = device.requestCount
                        if requests > batch,
                           let (_, image) = try FrameProbe.captureWindow(window, to: capture) {
                            captured = true
                            if FrameProbe.matchesSheet(image, expected: expected) { return }
                        }
                        if let error = outcome.error { throw error }
                        guard ContinuousClock.now < deadline, !outcome.stopped else {
                            throw ProbeError.frameTimeout(expected: expected, requests: requests,
                                reports: device.receivedCount, captured: captured, stopped: outcome.stopped)
                        }
                        try await Task.sleep(for: .milliseconds(50))
                    }
                }
                if canvasResume {
                    try await checkFrame(after: 0, expected: "холст-3-выбор-1", filename: "холст-повтор-00.png")
                    try sendKeys(enter)
                    try await checkFrame(after: 1, expected: "перенос-из-отчёта", filename: "холст-повтор-01.png")
                } else if canvasSession {
                    try await checkFrame(after: 0, expected: "сеанс-строка", filename: "холст-сеанс-00.png")
                    try sendClicks([(320, 95)])
                    try await checkFrame(after: 1, expected: "сеанс-строка", filename: "холст-сеанс-01.png")
                    try sendKeys(escape)
                    try await checkFrame(after: 2, expected: "холст-3-выбор-0", filename: "холст-сеанс-02.png")
                    let selectionSteps = [(320, 95, 2), (320, 115, 2), (200, 440, 3), (240, 440, 3), (200, 440, 1)]
                    for (index, (x, y, selection)) in selectionSteps.enumerated() {
                        try sendClicks([(x, y)])
                        try await checkFrame(after: index + 3, expected: "холст-3-выбор-\(selection)",
                                             filename: "холст-сеанс-0\(index + 3).png")
                    }
                    if !canvasCheckpoint {
                        try sendKeys(enter)
                        try await checkFrame(after: 8, expected: "перенос-из-отчёта", filename: "холст-сеанс-08.png")
                    }
                } else if resumeSession {
                    try await checkFrame(after: 0, expected: "лист-пусто", filename: "исходный-кадр-сеанса.png")
                    try sendKeys(escape)
                    try await checkFrame(after: 1, expected: "холст-выбор-3", filename: "холст-сеанса.png")
                    try sendClicks([clicks[0]])
                    try await checkFrame(after: 2, expected: "холст-выбор-2", filename: "щелчок-сеанса-1.png")
                    try sendKeys(enter)
                    try await checkFrame(after: 3, expected: "лист-пусто", filename: "последний-кадр-сеанса.png")
                } else {
                    try await checkFrame(after: 0, expected: "сеанс-строка", filename: "исходный-кадр-сеанса.png")
                    try sendKeys(chordEvents)
                    try await checkFrame(after: 1, expected: "перенос-из-отчёта", filename: "первый-кадр-сеанса.png")
                    try sendKeys(escape)
                    try await checkFrame(after: 2, expected: "холст-без-выбора-3", filename: "холст-сеанса.png")
                    let selections = [2, 3, 3]
                    for (index, point) in clicks.enumerated() {
                        try sendClicks([point])
                        try await checkFrame(after: index + 3, expected: "холст-выбор-\(selections[index])",
                                             filename: "щелчок-сеанса-\(index + 1).png")
                    }
                    try sendKeys(enter)
                    try await checkFrame(after: 6, expected: "лист-пусто", filename: "последний-кадр-сеанса.png")
                }
                device.finishSession()
            } else {
                try sendKeys(chordEvents)
            }
        } else {
            try sendKeys(enter + (control ? enter : escape))
        }
        var received = -1
        var focused = false
        let sessionDeadline = pauseCheck ? deadline.advanced(by: .seconds(-600)) : deadline
        while !outcome.stopped {
            if live && device.capacityReached && !device.complete {
                window.title = "FUMA ARM64 — журнал заполнен. Закройте окно, чтобы сохранить"
            }
            if let error = outcome.error { throw error }
            if manual {
                let current = device.receivedCount
                focused = focused || window.isKeyWindow
                if current != received {
                    window.title = "FUMA ARM64 — Пробел → левый Command → J · отчётов: \(current)"
                    received = current
                    if device.complete, let disk {
                        let reports = disk.deletingLastPathComponent().appendingPathComponent("отчёты-окна.raw")
                        try device.receivedReports.write(to: reports, options: .atomic)
                    }
                }
            }
            if let closeDeadline = sessionWindow?.closeDeadline, ContinuousClock.now >= closeDeadline {
                if machine.canStop { try await machine.stop() }
                throw ProbeError.sessionCloseTimeout
            }
            guard live || ContinuousClock.now < sessionDeadline else {
                if machine.canStop { try await machine.stop() }
                if manual {
                    let info = "Отчётов: \(device.receivedCount). Фокус окна: \(focused ? "да" : "нет").\n"
                    FileHandle.standardError.write(Data(info.utf8))
                }
                throw ProbeError.timeout
            }
            if pauseCheck && sessionWindow?.closeDeadline == nil {
                guard !device.complete else { throw ProbeError.event }
                if streamCheck || (scriptedLive && arguments[4] == "--проверить-поток-ввода") {
                    device.appendText(String(repeating: "x", count: 28))
                    try sendKeys(chordEvents)
                    device.appendText(String(repeating: "y", count: 31))
                } else {
                    try sendKeys(enter)
                }
                window.performClose(nil)
            }
            try await Task.sleep(for: .milliseconds(20))
        }
        if mixed, let disk {
            if device.streaming && device.receivedCount > 30 {
                try device.writeStream(to: disk.appendingPathExtension("frames"))
            }
            let reports = device.receivedReports
            let digest = SHA256.hash(data: reports).map { String(format: "%02x", $0) }.joined()
            let encoded = "\(reports.count / 16) \(digest)\n"
            let evidence = disk.appendingPathExtension("hid.sha256")
            try Data(encoded.utf8).write(to: evidence, options: .atomic)
        }
        print("FUMA:VZ:HID:OK")
    }
}
