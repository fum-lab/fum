import AppKit
import Virtualization

@main @MainActor
final class ВидеоFUMOS: NSObject, NSApplicationDelegate, NSWindowDelegate {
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
        let экран = VZVirtioGraphicsDeviceConfiguration()
        экран.scanouts = [VZVirtioGraphicsScanoutConfiguration(widthInPixels: 640, heightInPixels: 480)]
        конфигурация.graphicsDevices = [экран]
        try конфигурация.validate()
        let гость = VZVirtualMachine(configuration: конфигурация)
        машина = гость
        let размер = NSRect(x: 0, y: 0, width: 800, height: 600)
        let вид = VZVirtualMachineView(frame: размер)
        вид.virtualMachine = гость
        let новое = NSWindow(contentRect: размер, styleMask: [.titled, .closable, .resizable, .miniaturizable],
                             backing: .buffered, defer: false)
        окно = новое
        новое.isReleasedWhenClosed = false
        новое.delegate = self
        новое.title = "FUMA — FUMOS · Apple VM · Squirrel / RFART419 · CC0"
        новое.contentAspectRatio = размер.size
        новое.contentView = вид
        новое.center()
        try await гость.start()
        новое.makeKeyAndOrderFront(nil)
        NSApp.activate()
    }

    func windowWillClose(_ notification: Notification) {
        NSApp.terminate(nil)
    }
}
