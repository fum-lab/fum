import SwiftUI
import КонтейнерНаблюдений

@MainActor
struct ПросмотрОбластейВнимания: View {
    let снимок: СнимокОбластейВнимания
    let сегмент: Сегмент
    let изображение: CGImage
    @State private var выбор: Int?
    @State private var границы: ОбластьДисплея.Адрес?
    @State private var фрагмент: ОбластьДисплея.Адрес?
    @State private var увеличение: CGImage?
    @State private var сообщение = "Выберите окно в списке"

    var body: some View {
        VStack(alignment: .leading) {
            if снимок.статусAX != "ok" {
                Text("Системный доступ к Accessibility закрыт")
            }
            HStack {
                List(selection: $выбор) {
                    ForEach(снимок.окна.indices, id: \.self) { индекс in
                        let окно = снимок.окна[индекс]
                        VStack(alignment: .leading) {
                            Text(окно.номер.map { "PID \(окно.pid), окно \($0 + 1)" } ?? "PID \(окно.pid)")
                            Text(описание(окно.состояние)).font(.caption).foregroundStyle(.secondary)
                        }
                        .tag(индекс)
                    }
                }
                .frame(minWidth: 210, maxWidth: 260)
                VStack(alignment: .leading) {
                    GeometryReader { пространство in
                        if let навигация = НавигацияСнимка(пространство.size,
                            ширина: изображение.width, высота: изображение.height) {
                            полеСнимка(навигация)
                        }
                    }
                    .frame(minWidth: 360, minHeight: 230)
                    if let увеличение {
                        ScrollView([.horizontal, .vertical]) {
                            Image(decorative: увеличение, scale: 1)
                                .accessibilityLabel("Увеличенный фрагмент сцены")
                        }
                        .frame(maxHeight: 200)
                    }
                    Text(сообщение)
                }
            }
        }
        .padding()
        .onChange(of: выбор) { выбратьОкно() }
    }

    private func полеСнимка(_ навигация: НавигацияСнимка) -> some View {
        Canvas { контекст, _ in
            контекст.draw(Image(decorative: изображение, scale: 1), in: навигация.рамка)
            for (индекс, окно) in снимок.окна.enumerated() {
                guard let адрес = окно.адрес else { continue }
                контекст.stroke(Path(навигация.показать(адрес.область)),
                                with: .color(индекс == выбор ? .yellow : .cyan),
                                lineWidth: индекс == выбор ? 3 : 1)
            }
            if let фрагмент {
                контекст.stroke(Path(навигация.показать(фрагмент.область)), with: .color(.orange), lineWidth: 2)
            }
        }
        .accessibilityLabel("Снимок дисплея с рамками окон")
        .gesture(DragGesture(minimumDistance: 1).onEnded { проход in
            guard let границы, let окно = выбранноеОкно,
                  let область = навигация.выбрать(от: проход.startLocation, до: проход.location, в: границы.область)
            else { return }
            показать(.init(снимок: границы.снимок, область: область), окно: окно)
        })
    }

    private var выбранноеОкно: СценаДляУвеличения.Окно? {
        guard let выбор, снимок.окна.indices.contains(выбор), let номер = снимок.окна[выбор].номер else { return nil }
        return .init(pid: снимок.окна[выбор].pid, номер: номер)
    }

    private func выбратьОкно() {
        увеличение = nil
        границы = nil
        фрагмент = nil
        guard let окно = выбранноеОкно, let адрес = try? снимок.границыУвеличения(окно: окно, из: сегмент)
        else { сообщение = "Геометрия сцены этого окна недоступна"; return }
        границы = адрес
        // Начальный образец ограничен, чтобы открытие большого кадра было быстрым.
        let p = адрес.область
        показать(.init(снимок: адрес.снимок, область: .init(слева: p.слева, сверху: p.сверху,
            справа: min(p.справа, p.слева + 256), снизу: min(p.снизу, p.сверху + 128))), окно: окно)
    }

    private func показать(_ адрес: ОбластьДисплея.Адрес, окно: СценаДляУвеличения.Окно) {
        do {
            let рендер = try снимок.увеличитьОбластьСцены(адрес, окно: окно, из: сегмент, масштаб: 4)
            let данные = CGDataProvider(data: рендер.bgra as CFData)
            let формат = CGBitmapInfo.byteOrder32Little.union(.init(rawValue: CGImageAlphaInfo.premultipliedFirst.rawValue))
            guard let данные, let изображение = CGImage(width: рендер.ширина, height: рендер.высота, bitsPerComponent: 8,
                bitsPerPixel: 32, bytesPerRow: рендер.ширина * 4, space: CGColorSpaceCreateDeviceRGB(),
                bitmapInfo: формат, provider: данные, decode: nil, shouldInterpolate: false, intent: .defaultIntent)
            else { throw СценаДляУвеличения.Ошибка.размер }
            увеличение = изображение
            фрагмент = адрес
            сообщение = "4× · перетащите указатель внутри окна для выбора фрагмента сцены"
        } catch {
            увеличение = nil
            фрагмент = nil
            сообщение = "Фрагмент не показан. Выберите меньшую область внутри сцены."
        }
    }

    private func описание(_ состояние: СнимокОбластейВнимания.Состояние) -> String {
        switch состояние {
        case .область: "Рамка на снимке"
        case .внеДисплея: "Вне дисплея"
        case .рамкаНедоступна: "Нет доступа к рамке"
        case .окнаНедоступны: "Нет доступа к списку окон"
        }
    }
}
