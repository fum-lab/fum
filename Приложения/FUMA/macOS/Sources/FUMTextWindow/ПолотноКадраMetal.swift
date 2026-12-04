import MetalKit
import SwiftUI
import FUMStructuringOperatorMemory

struct КвитанцияПоказаMetal: Encodable, Sendable {
    let номерКадра, ширина, высота: Int
}

@MainActor
struct ПолотноКадраMetal: NSViewRepresentable {
    let кадр: РастрMetal.Кадр
    let номерКадра: Int
    let показ: ПредъявлениеМаскиMetal
    let предъявлено: (КвитанцияПоказаMetal) -> Void
    let отказ: (String) -> Void

    func makeCoordinator() -> Координатор {
        Координатор(self)
    }

    func makeNSView(context: Context) -> MTKView {
        let вид = ВидКадра(frame: .zero, device: кадр.устройство)
        вид.colorPixelFormat = .bgra8Unorm
        вид.framebufferOnly = false
        вид.enableSetNeedsDisplay = true
        вид.isPaused = true
        вид.delegate = context.coordinator
        вид.needsDisplay = true
        return вид
    }

    func updateNSView(_ вид: MTKView, context: Context) {
        let прежнийНомер = context.coordinator.вход.номерКадра
        context.coordinator.вход = self
        if прежнийНомер != номерКадра {
            вид.needsDisplay = true
        }
    }

    static func dismantleNSView(_ вид: MTKView, coordinator: Координатор) {
        coordinator.активен = false
        вид.delegate = nil
    }

    @MainActor
    private final class ВидКадра: MTKView {
        override func viewDidMoveToWindow() {
            super.viewDidMoveToWindow()
            if window != nil { needsDisplay = true }
        }
    }

    @MainActor
    final class Координатор: NSObject, MTKViewDelegate {
        var вход: ПолотноКадраMetal
        var активен = true
        private let очередь: (any MTLCommandQueue)?
        private var запрос = 0

        init(_ вход: ПолотноКадраMetal) {
            self.вход = вход
            очередь = вход.кадр.устройство.makeCommandQueue()
        }

        func mtkView(_ view: MTKView, drawableSizeWillChange size: CGSize) {
            запрос += 1
            if size.width > 0, size.height > 0 { view.needsDisplay = true }
        }

        func draw(in вид: MTKView) {
            guard активен, вид.drawableSize.width > 0, вид.drawableSize.height > 0 else { return }
            guard let полотно = вид.currentDrawable else { return }

            запрос += 1
            let текущийЗапрос = запрос
            let кадр = вход.номерКадра
            guard let команда = очередь?.makeCommandBuffer() else {
                сообщитьОтказ("Недоступна очередь команд Metal", для: текущийЗапрос)
                return
            }
            do {
                try вход.показ.записать(вход.кадр, в: полотно.texture, команда: команда)
            } catch {
                сообщитьОтказ(String(describing: error), для: текущийЗапрос)
                return
            }

            let квитанция = КвитанцияПоказаMetal(номерКадра: кадр,
                ширина: полотно.texture.width, высота: полотно.texture.height)
            полотно.addPresentedHandler { [weak self] показанное in
                guard показанное.presentedTime > 0 else { return }
                Task { @MainActor in
                    guard let self, self.активен, self.запрос == текущийЗапрос,
                          self.вход.номерКадра == кадр else { return }
                    self.вход.предъявлено(квитанция)
                }
            }
            команда.addCompletedHandler { [weak self] ответ in
                guard ответ.status == .error else { return }
                let сообщение = ответ.error.map { String(describing: $0) } ?? "Ошибка команды Metal"
                Task { @MainActor in
                    guard let self, self.активен, self.запрос == текущийЗапрос else { return }
                    self.вход.отказ(сообщение)
                }
            }
            команда.present(полотно)
            команда.commit()
        }

        private func сообщитьОтказ(_ сообщение: String, для номера: Int) {
            Task { @MainActor [weak self] in
                guard let self, self.активен, self.запрос == номера else { return }
                self.вход.отказ(сообщение)
            }
        }
    }
}
