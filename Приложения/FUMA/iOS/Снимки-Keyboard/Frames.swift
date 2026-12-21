import SwiftUI
import KeyboardModule
@main struct Frames: App {
    @State var height: CGFloat = 500
    var body: some Scene {
        WindowGroup {
            KeyboardView()
                .environmentObject(KeyboardViewController.shared)
                .environmentObject(Keyboard.default)
                .environmentObject(Settings.current)
                .frame(height: height).ignoresSafeArea()
                .onAppear {
                    Keyboard.default.layout = KeyboardLayout(rawValue: "Dvorak")!
                    Task { @MainActor in
                        for name in ["vertical","horizontal"] {
                            Keyboard.default.layoutMode = name == "vertical" ? .vertical : .horizontal
                            KeyboardViewController.shared.updateSizes(keyboardViewMaxWidth: UIScreen.main.bounds.width)
                            height = KeyboardViewController.shared.keyboardSize.height
                            try await Task.sleep(nanoseconds: 900000000)
                            let window = (UIApplication.shared.connectedScenes.first as! UIWindowScene).windows.first!
                            let rect = CGRect(x: 0, y: (window.bounds.height-height + window.safeAreaInsets.top - window.safeAreaInsets.bottom)/2 - 6, width: window.bounds.width, height: height + 12)
                            let image = UIGraphicsImageRenderer(bounds: rect).pngData { _ in
                                window.drawHierarchy(in: window.bounds, afterScreenUpdates: true)
                            }
                            try image.write(to: URL.documentsDirectory.appending(path: name + ".png"))
                        }
                    }
                }
        }
    }
}
