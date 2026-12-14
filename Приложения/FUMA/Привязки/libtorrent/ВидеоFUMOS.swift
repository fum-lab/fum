import AppKit
import Metal
import QuartzCore
import Virtualization

@MainActor
private final class Лист: NSView {
    var завершение = false
    var события = [Data]()
    override var acceptsFirstResponder: Bool { true }
    override func keyDown(with event: NSEvent) {
        guard !завершение, event.modifierFlags.intersection([.command, .control]).isEmpty else { return }
        if event.keyCode == 51 {
            события.append(Data([5] + Array(repeating: 0, count: 7) + [42] + Array(repeating: 0, count: 7)))
            return
        }
        for символ in (event.characters ?? "").unicodeScalars where символ.value >= 32 && символ.value < 0xf700 {
            var запись = Data(repeating: 0, count: 16)
            запись[0] = 2
            withUnsafeBytes(of: символ.value.littleEndian) { запись.replaceSubrange(8..<12, with: $0) }
            события.append(запись)
        }
    }
}

@main @MainActor
final class ВидеоFUMOS: NSObject, NSApplicationDelegate, NSWindowDelegate {
    private let слой = CAMetalLayer()
    private var временныйКаталог: URL?
    private var адаптер: ПробаVirtIO?
    private var окно: NSWindow?
    private var машина: VZVirtualMachine?

    static func main() {
        if let id = Bundle.main.bundleIdentifier,
           let другое = NSRunningApplication.runningApplications(withBundleIdentifier: id).first(where: {
               $0.processIdentifier != ProcessInfo.processInfo.processIdentifier && !$0.isTerminated
           }) {
            другое.activate(options: [])
            return
        }
        let приложение = NSApplication.shared
        let делегат = ВидеоFUMOS()
        приложение.delegate = делегат
        приложение.setActivationPolicy(.regular)
        withExtendedLifetime(делегат) { приложение.run() }
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        Task {
            do { try await показать() }
            catch {
                NSAlert(error: error).runModal()
                NSApp.terminate(nil)
            }
        }
    }

    private func показать() async throws {
        guard let образ = Bundle.main.url(forResource: "FUMOS", withExtension: "Image") else {
            throw CocoaError(.fileNoSuchFile)
        }
        let конфигурация = VZVirtualMachineConfiguration()
        конфигурация.bootLoader = VZLinuxBootLoader(kernelURL: образ)
        конфигурация.cpuCount = 1
        конфигурация.memorySize = 256 * 1024 * 1024
        guard let gpu = MTLCreateSystemDefaultDevice(), let очередь = gpu.makeCommandQueue(),
              let импорт = Bundle.main.url(forAuxiliaryExecutable: "import") else { throw CocoaError(.featureUnsupported) }
        let каталог = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: каталог, withIntermediateDirectories: false,
                                                attributes: [.posixPermissions: 0o700])
        временныйКаталог = каталог
        слой.device = gpu
        слой.pixelFormat = .bgra8Unorm
        слой.framebufferOnly = false
        let библиотека = try await gpu.makeLibrary(source: """
        #include <metal_stdlib>
        using namespace metal;
        kernel void compose(device const uchar4 *video [[buffer(0)]], device const uchar *ink [[buffer(1)]],
                            texture2d<float, access::write> canvas [[texture(0)]], uint2 p [[thread_position_in_grid]]) {
            float3 color;
            if (p.y < 900) {
                uint i = (60 + p.y * 2 / 5) * 640 + p.x * 2 / 5;
                color = float3(video[i].zyx) / 255.0;
            } else {
                float a = float(ink[(p.y - 900) * 1600 + p.x]) / 255.0;
                color = mix(float3(0.98), float3(0.094, 0.149, 0.208), a);
            }
            canvas.write(float4(color, 1.0), p);
        }
        """, options: nil)
        guard let функция = библиотека.makeFunction(name: "compose") else { throw CocoaError(.featureUnsupported) }
        let конвейер = try await gpu.makeComputePipelineState(function: функция)
        let пути = [импорт.path, каталог.appendingPathComponent("guest.mp4").path,
                    каталог.appendingPathComponent("video.raw").path]
        let диск = Bundle.main.bundleURL.deletingLastPathComponent().appendingPathComponent("live.raw")
        let файл = try VZDiskImageStorageDeviceAttachment(url: диск, readOnly: false, cachingMode: .automatic, synchronizationMode: .full)
        конфигурация.storageDevices = [VZVirtioBlockDeviceConfiguration(attachment: файл)]
        let экран = VZVirtioGraphicsDeviceConfiguration()
        экран.scanouts = [VZVirtioGraphicsScanoutConfiguration(widthInPixels: 640, heightInPixels: 480)]
        конфигурация.graphicsDevices = [экран]
        let размер = NSRect(x: 0, y: 0, width: 800, height: 570)
        let вид = Лист(frame: размер)
        let устройство = ПробаVirtIO.медиа(пути) { @Sendable [weak self] кадры, номер, текст in
            Thread.sleep(forTimeInterval: 1.0 / 12)
            return DispatchQueue.main.sync {
                if вид.завершение && вид.события.isEmpty { return Data(repeating: 0, count: 512) }
                guard let полотно = self?.слой.nextDrawable(), let команда = очередь.makeCommandBuffer(),
                      let код = команда.makeComputeCommandEncoder(),
                      let маска = текст.withUnsafeBytes({ gpu.makeBuffer(bytes: $0.baseAddress!, length: $0.count) }),
                      let данные = кадры.withUnsafeBytes({ адрес in
                          gpu.makeBuffer(bytes: адрес.baseAddress!.advanced(by: номер * 1228800),
                                         length: 1228800, options: .storageModeShared)
                      }) else { return nil }
                код.setComputePipelineState(конвейер)
                код.setBuffer(данные, offset: 0, index: 0)
                код.setBuffer(маска, offset: 0, index: 1)
                код.setTexture(полотно.texture, index: 0)
                код.dispatchThreads(.init(width: 1600, height: 1140, depth: 1),
                                    threadsPerThreadgroup: .init(width: 16, height: 16, depth: 1))
                код.endEncoding()
                команда.present(полотно)
                команда.commit()
                var ответ = Data(repeating: 0, count: 512)
                ответ[0] = вид.завершение ? 0 : 255
                if !вид.события.isEmpty {
                    ответ[0] = 1
                    ответ.replaceSubrange(1..<17, with: вид.события.removeFirst())
                }
                return ответ
            }
        }
        адаптер = устройство
        конфигурация.customVirtioDevices = [устройство.подключить()]
        try конфигурация.validate()
        let гость = VZVirtualMachine(configuration: конфигурация)
        машина = гость
        вид.layer = слой
        вид.wantsLayer = true
        let новое = NSWindow(contentRect: размер, styleMask: [.titled, .closable, .resizable, .miniaturizable],
                             backing: .buffered, defer: false)
        окно = новое
        новое.isReleasedWhenClosed = false
        новое.delegate = self
        новое.title = "FUMA — FUMOS · Apple VM · Squirrel / RFART419 · CC0"
        новое.contentAspectRatio = размер.size
        новое.contentView = вид
        новое.makeFirstResponder(вид)
        новое.center()
        слой.drawableSize = CGSize(width: 1600, height: 1140)
        try await гость.start()
        новое.makeKeyAndOrderFront(nil)
        NSApp.activate()
    }

    func applicationWillTerminate(_ notification: Notification) {
        if let временныйКаталог { try? FileManager.default.removeItem(at: временныйКаталог) }
    }

    func windowShouldClose(_ sender: NSWindow) -> Bool {
        NSApp.terminate(nil)
        return false
    }

    func applicationShouldTerminate(_ sender: NSApplication) -> NSApplication.TerminateReply {
        guard let машина, машина.state == .running, let лист = окно?.contentView as? Лист else { return .terminateNow }
        лист.завершение = true
        Task {
            let срок = ContinuousClock.now.advanced(by: .seconds(5))
            while машина.state != .stopped && машина.state != .error && ContinuousClock.now < срок {
                try? await Task.sleep(for: .milliseconds(25))
            }
            if машина.state != .stopped {
                лист.завершение = false
                окно?.title = "FUMA — сохранение не подтверждено"
            }
            sender.reply(toApplicationShouldTerminate: машина.state == .stopped)
        }
        return .terminateLater
    }
}
