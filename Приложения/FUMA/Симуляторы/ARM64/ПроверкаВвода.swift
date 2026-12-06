import AppKit
import os
import Virtualization

private enum ProbeError: Error { case arguments, guest, timeout, event }

@available(macOS 27.0, *)
private final class KeyboardDevice: NSObject, VZCustomVirtioDeviceConfigurationDelegate, VZCustomVirtioDeviceDelegate {
    private struct Input {
        var requested = false
        var packets: [[UInt8]] = []
    }
    private let input = OSAllocatedUnfairLock(initialState: Input())
    private let ready = DispatchSemaphore(value: 0)
    private let queue = DispatchQueue(label: "fum.vz.keyboard-probe")

    var requested: Bool { input.withLock { $0.requested } }

    func append(_ packet: [UInt8]) {
        let complete = input.withLock { state in
            guard state.packets.count < 4 else { return false }
            state.packets.append(packet)
            return state.packets.count == 4
        }
        if complete { ready.signal() }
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
            let first = input.withLock { state in
                guard !state.requested else { return false }
                state.requested = true
                return true
            }
            guard first, ready.wait(timeout: .now() + .seconds(3)) == .success else { continue }
            let bytes = input.withLock { $0.packets.flatMap { $0 } }
            var answer = Data(repeating: 0, count: 513)
            answer[0] = 52
            answer.replaceSubrange(1..<(1 + bytes.count), with: bytes)
            try? request.write(answer)
        }
    }
}

@available(macOS 27.0, *)
private final class KeyboardView: NSView {
    let device: KeyboardDevice
    init(_ device: KeyboardDevice) {
        self.device = device
        super.init(frame: .zero)
    }

    required init?(coder: NSCoder) { nil }
    override var acceptsFirstResponder: Bool { true }
    private var keys: Set<UInt8> = []

    override func keyDown(with event: NSEvent) { handle(event, pressed: true) }
    override func keyUp(with event: NSEvent) { handle(event, pressed: false) }

    private func handle(_ event: NSEvent, pressed: Bool) {
        let usage: UInt8
        switch event.keyCode {
        case 36: usage = 40
        case 53: usage = 41
        default: return
        }
        let changed = pressed ? keys.insert(usage).inserted : keys.remove(usage) != nil
        guard changed else { return }
        let active = keys.sorted()
        device.append([0, 0] + active + Array(repeating: 0, count: 6 - active.count))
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

    @available(macOS 27.0, *)
    @MainActor private static func run() async throws {
        let arguments = CommandLine.arguments
        let mode = arguments.count == 3 ? arguments[2] : nil
        let control = mode == "--контроль"
        let disk = mode.flatMap { $0.hasPrefix("/") ? URL(fileURLWithPath: $0) : nil }
        guard arguments.count == 2 || control || disk != nil else { throw ProbeError.arguments }
        let device = KeyboardDevice()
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
        try config.validate()
        let machine = VZVirtualMachine(configuration: config)
        defer { withExtendedLifetime(device) {} }
        let outcome = Outcome()
        machine.delegate = outcome
        let window = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 320, height: 100),
                              styleMask: [.titled], backing: .buffered, defer: false)
        window.title = "FUMA — проверка клавиатуры"
        let view = KeyboardView(device)
        window.contentView = view
        guard window.makeFirstResponder(view) else { throw ProbeError.event }
        try await machine.start()
        let deadline = ContinuousClock.now.advanced(by: .seconds(5))
        while !device.requested {
            if let error = outcome.error { throw error }
            guard ContinuousClock.now < deadline, !outcome.stopped else { throw ProbeError.timeout }
            try await Task.sleep(for: .milliseconds(20))
        }
        let lastKey: UInt16 = control ? 36 : 53
        let lastText = control ? "\r" : "\u{1b}"
        let events: [(NSEvent.EventType, UInt16, String)] = [
            (.keyDown, 36, "\r"), (.keyUp, 36, "\r"),
            (.keyDown, lastKey, lastText), (.keyUp, lastKey, lastText)
        ]
        for (type, key, text) in events {
            guard let event = NSEvent.keyEvent(with: type, location: .zero, modifierFlags: [],
                timestamp: ProcessInfo.processInfo.systemUptime, windowNumber: window.windowNumber,
                context: nil, characters: text, charactersIgnoringModifiers: text,
                isARepeat: false, keyCode: key) else { throw ProbeError.event }
            window.sendEvent(event)
        }
        while !outcome.stopped {
            if let error = outcome.error { throw error }
            guard ContinuousClock.now < deadline else {
                if machine.canStop { try await machine.stop() }
                throw ProbeError.timeout
            }
            try await Task.sleep(for: .milliseconds(20))
        }
        print("FUMA:VZ:HID:OK")
    }
}
