import AppKit
import Metal
import QuartzCore
import Virtualization

@main @MainActor
final class ВидеоFUMOS: NSObject, NSApplicationDelegate, NSWindowDelegate {
    private let слой = CAMetalLayer()
    private var временныйКаталог: URL?
    private var адаптер: ПробаVirtIO?
    private var окно: NSWindow?
    private var машина: VZVirtualMachine?

    static func main() {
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
        let пути = [импорт.path, каталог.appendingPathComponent("guest.mp4").path,
                    каталог.appendingPathComponent("video.raw").path]
        let устройство = ПробаVirtIO.медиа(пути) { @Sendable [weak self] кадры, номер in
            Thread.sleep(forTimeInterval: 1.0 / 12)
            return DispatchQueue.main.sync {
                guard let полотно = self?.слой.nextDrawable(), let команда = очередь.makeCommandBuffer(),
                      let копия = команда.makeBlitCommandEncoder(),
                      let данные = кадры.withUnsafeBytes({ адрес in
                          gpu.makeBuffer(bytes: адрес.baseAddress!.advanced(by: номер * 1228800),
                                         length: 1228800, options: .storageModeShared)
                      }) else { return false }
                копия.copy(from: данные, sourceOffset: 0, sourceBytesPerRow: 2560, sourceBytesPerImage: 1228800,
                           sourceSize: .init(width: 640, height: 480, depth: 1),
                           to: полотно.texture, destinationSlice: 0, destinationLevel: 0,
                           destinationOrigin: .init(x: 0, y: 0, z: 0))
                копия.endEncoding()
                команда.present(полотно)
                команда.commit()
                return true
            }
        }
        адаптер = устройство
        конфигурация.customVirtioDevices = [устройство.подключить()]
        try конфигурация.validate()
        let гость = VZVirtualMachine(configuration: конфигурация)
        машина = гость
        let размер = NSRect(x: 0, y: 0, width: 800, height: 600)
        let вид = NSView(frame: размер)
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
        новое.center()
        слой.drawableSize = CGSize(width: 640, height: 480)
        try await гость.start()
        новое.makeKeyAndOrderFront(nil)
        NSApp.activate()
    }

    func applicationWillTerminate(_ notification: Notification) {
        if let временныйКаталог { try? FileManager.default.removeItem(at: временныйКаталог) }
    }

    func windowWillClose(_ notification: Notification) {
        NSApp.terminate(nil)
    }
}
