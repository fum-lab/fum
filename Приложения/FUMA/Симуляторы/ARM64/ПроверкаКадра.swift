import AppKit
import Virtualization

private enum ProbeFailure: Error {
    case usage
    case frameUnavailable
}

@main
struct FrameProbe {
    @MainActor static func main() {
        let app = NSApplication.shared
        app.setActivationPolicy(.accessory)
        Task { @MainActor in
            do {
                try await run()
                exit(0)
            } catch {
                FileHandle.standardError.write(Data("\(error)\n".utf8))
                exit(1)
            }
        }
        app.run()
    }

    @MainActor static func run() async throws {
        guard CommandLine.arguments.count == 3 else { throw ProbeFailure.usage }
        let bootURL = URL(fileURLWithPath: CommandLine.arguments[1])
        let captureURL = URL(fileURLWithPath: CommandLine.arguments[2])
        let config = VZVirtualMachineConfiguration()
        config.bootLoader = VZLinuxBootLoader(kernelURL: bootURL)
        config.cpuCount = 1
        config.memorySize = 256 * 1024 * 1024
        let graphics = VZVirtioGraphicsDeviceConfiguration()
        graphics.scanouts = [VZVirtioGraphicsScanoutConfiguration(widthInPixels: 640, heightInPixels: 480)]
        config.graphicsDevices = [graphics]
        try config.validate()
        let machine = VZVirtualMachine(configuration: config)
        let rect = NSRect(x: 0, y: 0, width: 640, height: 480)
        let view = VZVirtualMachineView(frame: rect)
        view.virtualMachine = machine
        let window = NSWindow(contentRect: rect, styleMask: [.borderless], backing: .buffered, defer: false)
        window.contentView = view
        window.center()
        window.orderFrontRegardless()
        defer { window.orderOut(nil) }
        try await machine.start()
        let deadline = ContinuousClock.now.advanced(by: .seconds(10))
        while machine.state == .running && ContinuousClock.now < deadline {
            try await Task.sleep(for: .milliseconds(500))
            let capture = Process()
            capture.executableURL = URL(fileURLWithPath: "/usr/sbin/screencapture")
            capture.arguments = ["-x", "-o", "-l", String(window.windowNumber), captureURL.path]
            try capture.run()
            capture.waitUntilExit()
            guard capture.terminationStatus == 0,
                  let data = try? Data(contentsOf: captureURL),
                  let bitmap = NSBitmapImageRep(data: data) else { continue }
            let y = bitmap.pixelsHigh / 2
            let left = bitmap.colorAt(x: bitmap.pixelsWide / 4, y: y)?.usingColorSpace(.deviceRGB)
            let right = bitmap.colorAt(x: bitmap.pixelsWide * 3 / 4, y: y)?.usingColorSpace(.deviceRGB)
            if let left, let right, left.redComponent > 0.6, left.blueComponent < 0.5,
               right.blueComponent > 0.6, right.redComponent < 0.5 {
                print("FUMA:VZ:PIXELS:OK \(bitmap.pixelsWide)×\(bitmap.pixelsHigh)")
                if machine.canStop { try await machine.stop() }
                return
            }
        }
        if machine.canStop { try await machine.stop() }
        throw ProbeFailure.frameUnavailable
    }
}
