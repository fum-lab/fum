import SwiftUI

@main
struct СтендЛиста: App {
    var body: some Scene {
        WindowGroup { Лист() }
    }
}

struct Лист: View {
    @State private var текст = ""
    @State private var ввод = true
    @State private var латиница = true
    @State private var штрихи: [[CGPoint]] = []
    @State private var рисуем = false
    @Environment(\.accessibilityReduceMotion) private var безАнимации
    @Environment(\.displayScale) private var масштаб

    private var ряды: [String] {
        return латиница ? ["qwertyuiop", "asdfghjkl", "zxcvbnm"]
            : ["йцукенгшщзхъ", "фывапролджэ", "ячсмитьбюё"]
    }

    var body: some View {
        GeometryReader { окно in
            let размер = SIMD2(Int(окно.size.width * масштаб), Int(окно.size.height * масштаб))
            let верх = РазделениеПоверхностиFUMA.штатное.размерТекста(размер)
            VStack(spacing: 0) {
                ScrollView {
                    Text(текст.isEmpty ? "Коснитесь для ввода" : текст)
                        .foregroundStyle(текст.isEmpty ? Color.secondary : Color.primary)
                        .frame(maxWidth: .infinity, alignment: .leading).padding()
                }
                .frame(height: CGFloat(верх.y) / масштаб)
                .contentShape(Rectangle()).onTapGesture { ввод = true }
                холст.overlay {
                    клавиатура.opacity(ввод ? 1 : 0)
                        .animation(безАнимации ? nil : .easeInOut(duration: 0.18), value: ввод)
                        .allowsHitTesting(ввод).accessibilityHidden(!ввод)
                }
                .clipped()
            }
        }
    }

    private var холст: some View {
        Canvas { контекст, размер in
            for y in stride(from: 10.0, to: размер.height, by: 18) {
                for x in stride(from: 10.0, to: размер.width, by: 18) {
                    контекст.fill(Path(ellipseIn: CGRect(x: x, y: y, width: 2, height: 2)),
                                  with: .color(.secondary.opacity(0.45)))
                }
            }
            for штрих in штрихи {
                var путь = Path()
                путь.addLines(штрих)
                контекст.stroke(путь, with: .color(.indigo), lineWidth: 3)
            }
        }
        .background(Color.secondary.opacity(0.09))
        .contentShape(Rectangle())
        .gesture(DragGesture(minimumDistance: 0).onChanged { событие in
            if !рисуем { штрихи.append([событие.startLocation]); рисуем = true }
            штрихи[штрихи.count - 1].append(событие.location)
        }.onEnded { _ in рисуем = false })
    }

    private func клавиша(_ метка: String, _ действие: @escaping () -> Void) -> some View {
        Button(action: действие) {
            Text(метка).lineLimit(1).minimumScaleFactor(0.6)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color.primary.opacity(0.12), in: RoundedRectangle(cornerRadius: 7))
                .contentShape(Rectangle())
        }.buttonStyle(.plain)
    }

    private var клавиатура: some View {
        VStack(spacing: 7) {
            ForEach(ряды, id: \.self) { ряд in
                HStack(spacing: 4) {
                    ForEach(Array(ряд), id: \.self) { знак in
                        Буква(знак: знак, текст: $текст)
                    }
                }
            }
            HStack(spacing: 4) {
                клавиша(латиница ? "РУ" : "EN") { латиница.toggle() }
                клавиша("␣") { текст.append(" ") }
                клавиша("↵") { текст.append("\n") }
                клавиша("⌫") { if !текст.isEmpty { текст.removeLast() } }
                клавиша("⌄") { ввод = false }
            }
        }.padding(6)
    }
}

private struct Буква: View {
    let знак: Character
    @Binding var текст: String
    @State private var жест = ЖестКлавиши()
    @GestureState private var нажата = false

    var body: some View {
        VStack(spacing: 3) {
            Text(String(знак)).font(.title3)
            Text(ЖестКлавиши.варианты(знак)).font(.caption2).foregroundStyle(.secondary)
                .lineLimit(1).minimumScaleFactor(0.6)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(нажата ? Color.indigo.opacity(0.32) : Color.primary.opacity(0.12),
                    in: RoundedRectangle(cornerRadius: 7))
        .contentShape(Rectangle())
        .gesture(DragGesture(minimumDistance: 0)
            .updating($нажата) { _, состояние, _ in состояние = true }
            .onChanged { жест.принять($0.translation) }
            .onEnded {
                жест.принять($0.translation)
                жест.применить(знак, к: &текст)
                жест = ЖестКлавиши()
            })
        .onChange(of: нажата) { if !нажата { жест = ЖестКлавиши() } }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(String(знак))
        .accessibilityAddTraits(.isButton)
        .accessibilityAction { текст.append(знак) }
    }
}
