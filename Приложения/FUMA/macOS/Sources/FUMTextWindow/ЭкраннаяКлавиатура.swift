import AppKit
import SwiftUI
import FUMStructuringOperatorMemory

@MainActor
func подключитьКлавиши(к полотно: NSView, сеанс: СеансОкнаТекста) {
    let слой = СлойКлавиш(rootView: ЭкраннаяКлавиатура(сеанс: сеанс))
    слой.translatesAutoresizingMaskIntoConstraints = false
    слой.sizingOptions = []
    полотно.addSubview(слой)
    NSLayoutConstraint.activate([
        слой.leadingAnchor.constraint(equalTo: полотно.centerXAnchor),
        слой.trailingAnchor.constraint(equalTo: полотно.trailingAnchor),
        слой.bottomAnchor.constraint(equalTo: полотно.bottomAnchor),
        слой.topAnchor.constraint(equalTo: полотно.topAnchor)
    ])
    слой.сеанс = сеанс
}

private final class СлойКлавиш: NSHostingView<ЭкраннаяКлавиатура> {
    weak var сеанс: СеансОкнаТекста?
    override func hitTest(_ point: NSPoint) -> NSView? {
        guard сеанс?.разделение == .рядом else { return nil }
        let точка = convert(point, from: superview)
        let высота = rootView.режим.видна ? min(bounds.height, 260) : 48
        guard (isFlipped ? bounds.maxY - точка.y : точка.y) <= высота else { return nil }
        if !rootView.режим.видна && точка.x < bounds.maxX - 56 { return nil }
        return super.hitTest(point)
    }
}

@MainActor private final class РежимПоказа: ObservableObject {
    @Published var видна = true
}

private struct ЭкраннаяКлавиатура: View {
    @ObservedObject var сеанс: СеансОкнаТекста
    @ObservedObject var режим = РежимПоказа()
    @State private var маска = 0
    @State private var подписи = [Int: String]()
    @Environment(\.accessibilityReduceMotion) private var безАнимации
    private let ряды = позицииДворака
    private let фон = ProcessInfo.processInfo.environment["FUMA_CANVAS_PNG"].flatMap { путь in
        путь.hasPrefix("/") ? NSImage(contentsOfFile: путь) : nil
    }

    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            if сеанс.разделение == .рядом {
                if let фон {
                    GeometryReader { область in
                        Image(nsImage: фон).resizable().scaledToFill()
                            .frame(width: область.size.width, height: область.size.height)
                            .clipped()
                    }.allowsHitTesting(false).accessibilityHidden(true)
                }
                if режим.видна {
                    VStack(spacing: 5) {
                        ForEach(ряды.indices, id: \.self) { ряд in
                            HStack(spacing: 4) {
                                ForEach(ряды[ряд], id: \.self) { код in
                                    if let знак = подписи[код] {
                                        кнопка(знак) { нажать(код) }
                                    }
                                }
                            }.padding(.horizontal, CGFloat(ряд) * 9)
                        }
                        HStack(spacing: 4) {
                            кнопка("⇧", маска == 1) { маска = маска == 1 ? 0 : 1 }
                            кнопка("⌥", маска == 4) { маска = маска == 4 ? 0 : 4 }
                            кнопка("␣") { нажать(44) }.frame(minWidth: 64)
                            кнопка("⌫") { нажать(42) }
                            кнопка("↵") { нажать(40) }
                            кнопка("⌄") { режим.видна = false }
                        }
                    }
                    .padding(9).frame(maxHeight: 260)
                    .transition(.opacity)
                    .task(id: "\(сеанс.раскладка.rawValue)-\(маска)") {
                        подписи = (try? сеанс.подписи(ряды.flatMap { $0 }, маска: маска)) ?? [:]
                    }
                } else {
                    Button { режим.видна = true } label: {
                        Image(systemName: "keyboard").padding(9)
                    }.buttonStyle(.plain).padding(5).help("Показать клавиатуру")
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomTrailing)
        .animation(безАнимации ? nil : .easeInOut(duration: 0.18), value: режим.видна)
    }

    private func нажать(_ код: Int) {
        сеанс.экранноеНажатие(код, маска: код == 42 || код == 40 ? 0 : маска)
        маска = 0
    }

    private func кнопка(_ имя: String, _ выбрана: Bool = false, действие: @escaping () -> Void) -> some View {
        Button(action: действие) {
            ЗнакиКлавиш(текст: имя, размер: 17).font(.system(size: имя.count > 2 ? 11 : 17, weight: .medium))
                .lineLimit(1).minimumScaleFactor(0.65)
                .foregroundStyle(выбрана ? Color.white : Color.black)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(выбрана ? Color.indigo : Color.white.opacity(фон == nil ? 0.76 : 0.85), in: RoundedRectangle(cornerRadius: 7))
                .overlay(RoundedRectangle(cornerRadius: 7).stroke(.black.opacity(0.13)))
                .contentShape(Rectangle())
        }.buttonStyle(.plain)
    }
}

@MainActor
func проверитьСлойКлавиш(_ сеанс: СеансОкнаТекста) throws -> [String: Int] {
    _ = NSApplication.shared
    let окно = NSWindow(contentRect: .init(x: 0, y: 0, width: 820, height: 360),
                        styleMask: .borderless, backing: .buffered, defer: false)
    guard let вид = окно.contentView else { throw CocoaError(.coderInvalidValue) }
    подключитьКлавиши(к: вид, сеанс: сеанс)
    guard let слой = вид.subviews.last as? СлойКлавиш else { throw CocoaError(.coderInvalidValue) }
    for ширина in [820, 1024] {
        окно.setContentSize(.init(width: ширина, height: 360))
        вид.layoutSubtreeIfNeeded()
        guard слой.frame.minX == CGFloat(ширина / 2), слой.frame.maxX == CGFloat(ширина),
              слой.hitTest(.init(x: 12, y: 40)) == nil,
              слой.hitTest(.init(x: ширина - 24, y: 24)) != nil else { throw CocoaError(.coderInvalidValue) }
    }
    слой.rootView.режим.видна = false
    guard слой.hitTest(.init(x: 600, y: 40)) == nil else { throw CocoaError(.coderInvalidValue) }
    let подписи = try сеанс.подписи(позицииДворака.flatMap { $0 }, маска: 0)
    guard подписи.count == 30, позицииДворака.map({ ряд in ряд.compactMap { подписи[$0] }.joined() }) == рядыДворака
    else { throw CocoaError(.coderInvalidValue) }
    for маска in [0, 1, 4] {
        сеанс.экранноеНажатие(20, маска: маска)
    }
    guard сеанс.текстДляДоступности == "'\"*" else { throw CocoaError(.coderInvalidValue) }
    return ["размеры": 2, "слои": 3]
}
