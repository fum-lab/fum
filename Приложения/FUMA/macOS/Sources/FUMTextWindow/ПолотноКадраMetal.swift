import MetalKit
import SwiftUI
import FUMStructuringOperatorMemory
import ИсторияВерсий

struct КвитанцияПоказаMetal: Encodable, Sendable {
    let номерКадра, ширина, высота: Int
}

@MainActor
struct ПолотноКадраMetal: NSViewRepresentable {
    let кадр: РастрMetal.Кадр
    let номерКадра: Int
    let версия: СсылкаНаВерсиюFUMA?
    let показ: ПредъявлениеМаскиMetal
    let предъявлено: (КвитанцияПоказаMetal) -> Void
    let записатьПоказ: @MainActor @Sendable (КвитанцияПоказаMetal, СсылкаНаВерсиюFUMA, Double, Double) -> Void
    let отказ: (String) -> Void
    let наблюдение: ((String) -> Void)?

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
            context.coordinator.разрешитьПовтор()
            вид.needsDisplay = true
        }
    }

    static func dismantleNSView(_ вид: MTKView, coordinator: Координатор) {
        coordinator.активен = false
        вид.delegate = nil
    }

    @MainActor
    private final class ВидКадра: MTKView {
        override func viewWillMove(toWindow новоеОкно: NSWindow?) {
            if let окно = window {
                NotificationCenter.default.removeObserver(self,
                    name: NSWindow.didChangeOcclusionStateNotification, object: окно)
            }
            super.viewWillMove(toWindow: новоеОкно)
        }

        override func viewDidMoveToWindow() {
            super.viewDidMoveToWindow()
            guard let окно = window else { return }
            NotificationCenter.default.addObserver(self, selector: #selector(видимостьОкнаИзменилась(_:)),
                name: NSWindow.didChangeOcclusionStateNotification, object: окно)
            обновитьПриВидимомОкне()
        }

        @objc private func видимостьОкнаИзменилась(_ уведомление: Notification) {
            обновитьПриВидимомОкне()
        }

        private func обновитьПриВидимомОкне() {
            if window?.occlusionState.contains(.visible) == true { needsDisplay = true }
        }
    }

    @MainActor
    final class Координатор: NSObject, MTKViewDelegate {
        var вход: ПолотноКадраMetal
        var активен = true
        private let очередь: (any MTLCommandQueue)?
        private var запрос = 0
        private var былПовтор = false

        init(_ вход: ПолотноКадраMetal) {
            self.вход = вход
            очередь = вход.кадр.устройство.makeCommandQueue()
        }

        func mtkView(_ view: MTKView, drawableSizeWillChange size: CGSize) {
            запрос += 1
            разрешитьПовтор()
            if size.width > 0, size.height > 0 { view.needsDisplay = true }
        }

        func разрешитьПовтор() {
            былПовтор = false
        }

        func draw(in вид: MTKView) {
            guard активен, вид.drawableSize.width > 0, вид.drawableSize.height > 0 else { return }
            guard let окно = вид.window, окно.occlusionState.contains(.visible) else {
                вход.наблюдение?("Ожидается видимое окно")
                return
            }
            guard let полотно = вид.currentDrawable else {
                вход.наблюдение?("Нет текстуры предъявления для видимого окна")
                return
            }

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
            let версия = вход.версия
            let масштаб = Double(окно.backingScaleFactor)
            let записатьПоказ = вход.записатьПоказ
            полотно.addPresentedHandler { [weak self, weak вид] показанное in
                let время = показанное.presentedTime
                Task { @MainActor in
                    guard let self, self.активен else { return }
                    if let версия, время.isFinite, время > 0 {
                        записатьПоказ(квитанция, версия, масштаб, время)
                    }
                    guard self.запрос == текущийЗапрос, self.вход.номерКадра == кадр else { return }
                    guard время > 0 else {
                        self.вход.наблюдение?("Система пропустила кадр \(кадр)")
                        guard !self.былПовтор else { return }
                        self.былПовтор = true
                        try? await Task.sleep(for: .milliseconds(150))
                        guard self.активен, self.запрос == текущийЗапрос, self.вход.номерКадра == кадр,
                              let вид, вид.window?.occlusionState.contains(.visible) == true else { return }
                        вид.needsDisplay = true
                        return
                    }
                    self.разрешитьПовтор()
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
