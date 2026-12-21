import SwiftUI

/// Адаптер выводит готовые линии FUMA в цвете подписи клавиши.
struct ЗнакиКлавиш: View {
    let текст: String
    let размер: CGFloat

    var body: some View {
        if текст.contains(where: { рисункиКлавиш[String($0)] != nil }) {
            HStack(spacing: 0) {
                ForEach(Array(текст.enumerated()), id: \.offset) { _, знак in
                    if let (толщина, линии) = рисункиКлавиш[String(знак)] {
                        Canvas { контекст, поле in
                            let шаг = min(поле.width, поле.height) / 64
                            let ширина = CGFloat(толщина) * шаг
                            for линия in линии {
                                let точки = линия.map { CGPoint(x: CGFloat($0[0]) * шаг, y: CGFloat($0[1]) * шаг) }
                                if let центр = точки.first, точки.allSatisfy({ $0 == центр }) {
                                    let круг = CGRect(origin: центр, size: .zero)
                                        .insetBy(dx: -ширина / 2, dy: -ширина / 2)
                                    контекст.fill(Path(ellipseIn: круг), with: .foreground)
                                } else {
                                    var путь = Path()
                                    путь.addLines(точки)
                                    контекст.stroke(путь, with: .foreground,
                                        style: StrokeStyle(lineWidth: ширина, lineCap: .round, lineJoin: .round))
                                }
                            }
                        }.frame(width: размер, height: размер)
                    } else {
                        Text(String(знак))
                    }
                }
            }.accessibilityElement(children: .ignore).accessibilityLabel(Text(текст))
        } else {
            Text(текст)
        }
    }
}
