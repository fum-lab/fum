import AppKit
import Virtualization

private enum ProbeFailure: Error {
    case usage
    case frameUnavailable
}

#if !FUMA_FRAME_HELPER
@main
#endif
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
        let arguments = CommandLine.arguments
        let twoFrames = arguments.count == 4 && arguments[3] == "--два-кадра"
        guard arguments.count == 3 || arguments.count == 5 || twoFrames else { throw ProbeFailure.usage }
        let expected = arguments.count == 5 ? arguments[4] : nil
        let modes = ["лист-текст", "лист-пусто", "холст-2", "холст-выбор-1", "холст-выбор-2", "холст-выбор-3",
                     "холст-3-выбор-0", "холст-3-выбор-1", "холст-3-выбор-2", "холст-3-выбор-3",
                     "сеанс-строка", "сеанс-холст", "сеанс-выбор", "перенос-из-отчёта",
                     "полоса-каретка-начало", "полоса-каретка-перенос", "полоса-каретка-мягкий-перенос"]
        if let expected, !modes.contains(expected) {
            throw ProbeFailure.usage
        }
        let bootURL = URL(fileURLWithPath: CommandLine.arguments[1])
        let captureURL = URL(fileURLWithPath: CommandLine.arguments[2])
        let config = VZVirtualMachineConfiguration()
        config.bootLoader = VZLinuxBootLoader(kernelURL: bootURL)
        config.cpuCount = 1
        config.memorySize = 256 * 1024 * 1024
        let graphics = VZVirtioGraphicsDeviceConfiguration()
        graphics.scanouts = [VZVirtioGraphicsScanoutConfiguration(widthInPixels: 640, heightInPixels: 480)]
        config.graphicsDevices = [graphics]
        if expected != nil {
            let disk = try VZDiskImageStorageDeviceAttachment(url: URL(fileURLWithPath: arguments[3]),
                readOnly: false, cachingMode: .automatic, synchronizationMode: .full)
            config.storageDevices = [VZVirtioBlockDeviceConfiguration(attachment: disk)]
        }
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
        var firstFrameSeen = false
        while machine.state == .running && ContinuousClock.now < deadline {
            try await Task.sleep(for: .milliseconds(500))
            guard let (data, bitmap) = try captureWindow(window, to: captureURL) else { continue }
            let y = bitmap.pixelsHigh / 2
            let left = bitmap.colorAt(x: bitmap.pixelsWide / 4, y: y)?.usingColorSpace(.deviceRGB)
            let right = bitmap.colorAt(x: bitmap.pixelsWide * 3 / 4, y: y)?.usingColorSpace(.deviceRGB)
            let matches: Bool
            if let expected {
                matches = matchesSheet(bitmap, expected: expected)
            } else if let left, let right {
                let red = firstFrameSeen ? right : left
                let blue = firstFrameSeen ? left : right
                matches = red.redComponent > 0.6 && red.blueComponent < 0.5
                    && blue.blueComponent > 0.6 && blue.redComponent < 0.5
            } else {
                matches = false
            }
            if matches {
                print("FUMA:VZ:PIXELS:OK \(bitmap.pixelsWide)×\(bitmap.pixelsHigh)")
                if twoFrames && !firstFrameSeen {
                    let firstURL = captureURL.deletingPathExtension().appendingPathExtension("первый.png")
                    try data.write(to: firstURL, options: .atomic)
                    firstFrameSeen = true
                    continue
                }
                if machine.canStop { try await machine.stop() }
                return
            }
        }
        if machine.canStop { try await machine.stop() }
        throw ProbeFailure.frameUnavailable
    }

    @MainActor static func captureWindow(_ window: NSWindow, to url: URL) throws -> (Data, NSBitmapImageRep)? {
        let capture = Process()
        capture.executableURL = URL(fileURLWithPath: "/usr/sbin/screencapture")
        capture.arguments = ["-x", "-o", "-l", String(window.windowNumber), url.path]
        try capture.run()
        capture.waitUntilExit()
        guard capture.terminationStatus == 0,
              let data = try? Data(contentsOf: url),
              let bitmap = NSBitmapImageRep(data: data) else { return nil }
        return (data, bitmap)
    }

    static func matchesSheet(_ image: NSBitmapImageRep, expected: String) -> Bool {
        func color(_ x: Int, _ y: Int) -> NSColor? {
            image.colorAt(x: x * image.pixelsWide / 640, y: y * image.pixelsHigh / 480)?
                .usingColorSpace(.deviceRGB)
        }

        func brightness(_ x: Int, _ y: Int) -> CGFloat {
            guard let color = color(x, y) else { return -1 }
            return (color.redComponent + color.greenComponent + color.blueComponent) / 3
        }
        func glyphMask(cell: Int, top: Int) -> [Bool] {
            (0..<16).flatMap { row in
                (0..<8).map { column in
                    let pixel = brightness(72 + cell * 8 + column, top + row)
                    return pixel > 0.02 && pixel < 0.35
                }
            }
        }

        func hasText(top: Int) -> Bool {
            let first = glyphMask(cell: 0, top: top)
            let second = glyphMask(cell: 1, top: top)
            return first.contains(true) && second.contains(true) && first != second
                && !glyphMask(cell: 6, top: top).contains(true) // Пробел после «Первый».
        }

        let background = brightness(16, 200)
        func canvasSelectionMatches(cards: Int, selected: Int) -> Bool {
            guard let button = color(200, 440) else { return false }
            let cardsMatch = (1...cards).allSatisfy { row in
                guard let card = color(320, 40 + (row - 1) * 55) else { return false }
                if row == selected { return card.redComponent < 0.72 && card.blueComponent > 0.85 }
                return card.redComponent > 0.8
            }
            return background < 0.3 && cardsMatch && button.greenComponent > button.redComponent + 0.2
                && button.greenComponent > button.blueComponent + 0.04
                && glyphMask(cell: 0, top: 432).contains(true)
        }
        switch expected {
        case "лист-текст":
            return background > 0.9 && hasText(top: 96) && hasText(top: 112)
        case "полоса-каретка-начало":
            return background > 0.9 && brightness(73, 103) < 0.35
                && brightness(76, 103) > 0.9 && brightness(72, 119) > 0.9
        case "полоса-каретка-перенос":
            let secondLine = (112..<128).contains { row in
                (72..<79).contains { column in brightness(column, row) < 0.8 }
            }
            return background > 0.9 && glyphMask(cell: 0, top: 96).contains(true)
                && secondLine && brightness(81, 119) < 0.35
                && brightness(84, 119) > 0.9 && brightness(80, 103) > 0.9
        case "полоса-каретка-мягкий-перенос":
            return background > 0.9 && glyphMask(cell: 1, top: 112).contains(true)
                && (113..<127).allSatisfy { row in
                    brightness(73, row) < 0.35 && brightness(76, row) > 0.9
                        && brightness(638, row - 16) > 0.9
                }
        case "лист-пусто":
            return background > 0.9 && !glyphMask(cell: 0, top: 96).contains(true)
                && brightness(320, 90) > 0.9
        case "холст-2":
            return background > 0.02 && background < 0.3
                && brightness(320, 40) > 0.75 && brightness(320, 95) > 0.75
                && brightness(320, 150) < 0.3 && hasText(top: 32)
                && (48..<60).allSatisfy { y in (72..<80).allSatisfy { brightness($0, y) > 0.75 } }
                && !glyphMask(cell: 0, top: 87).contains(true)
        case "перенос-из-отчёта":
            return background > 0.9 && glyphMask(cell: 0, top: 96).contains(true)
                && !glyphMask(cell: 1, top: 96).contains(true)
                && glyphMask(cell: 0, top: 112).contains(true) && glyphMask(cell: 1, top: 112).contains(true)
        case "сеанс-строка":
            return background > 0.9 && glyphMask(cell: 0, top: 96).contains(true)
                && !glyphMask(cell: 0, top: 112).contains(true)
        case "сеанс-холст", "сеанс-выбор":
            guard let card = color(320, 40), let button = color(200, 440) else { return false }
            let selected = card.redComponent < 0.72 && card.blueComponent > 0.85
            return background < 0.3 && brightness(320, 95) < 0.3
                && card.redComponent > 0.5 && selected == (expected == "сеанс-выбор")
                && hasText(top: 32) && button.greenComponent > button.redComponent + 0.2
                && glyphMask(cell: 0, top: 432).contains(true)
        case "холст-без-выбора-3":
            return background < 0.3 && (0..<3).allSatisfy { row in
                brightness(320, 40 + row * 55) > 0.8
            } && brightness(320, 205) < 0.3
        case "холст-выбор-1", "холст-выбор-2", "холст-выбор-3":
            guard let selected = expected.last?.wholeNumberValue else { return false }
            return canvasSelectionMatches(cards: max(2, selected), selected: selected)
        case "холст-3-выбор-0", "холст-3-выбор-1", "холст-3-выбор-2", "холст-3-выбор-3":
            guard let selected = expected.last?.wholeNumberValue else { return false }
            return canvasSelectionMatches(cards: 3, selected: selected)
                && (0..<3).allSatisfy { hasText(top: 32 + $0 * 55) }
                && brightness(320, 205) < 0.3
        default:
            return false
        }
    }
}
