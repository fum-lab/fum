import SwiftUI
import UIKit

@MainActor
struct ПространственноеПолотноСцены: View {
    private let полотно: ПолотноСценыUIKit
    private let наблюдатьЖест: (CGPoint, Bool) -> Void

    init(полотно: ПолотноСценыUIKit, наблюдатьЖест: @escaping (CGPoint, Bool) -> Void = { _, _ in }) {
        self.полотно = полотно
        self.наблюдатьЖест = наблюдатьЖест
        полотно.передаватьКасанияUIKit = false
    }

    var body: some View {
        Поверхность(полотно: полотно)
            .overlay {
                Color.clear
                    .contentShape(Rectangle())
                    .gesture(SpatialTapGesture(coordinateSpace: .local).onEnded { событие in
                        let принято = передатьПространственноеНажатие(событие.location)
                        наблюдатьЖест(событие.location, принято)
                    })
                    .accessibilityHidden(true)
            }
    }

    @discardableResult
    func передатьПространственноеНажатие(_ точка: CGPoint) -> Bool {
        let начало = полотно.bounds.origin
        return полотно.передатьКасание(CGPoint(x: начало.x + точка.x, y: начало.y + точка.y))
    }

    private struct Поверхность: UIViewRepresentable {
        let полотно: ПолотноСценыUIKit

        func makeUIView(context: Context) -> ПолотноСценыUIKit { полотно }
        func updateUIView(_ uiView: ПолотноСценыUIKit, context: Context) {}
    }
}
