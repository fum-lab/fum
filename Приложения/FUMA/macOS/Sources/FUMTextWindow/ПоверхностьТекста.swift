import SwiftUI

@MainActor
struct ПоверхностьТекста: View {
    @ObservedObject var сеанс: СеансОкнаТекста
    @State private var клавиатура = ФизическаяКлавиатураMac()
    @FocusState private var фокус: Bool
    @Environment(\.scenePhase) private var фазаСцены

    private var слушатьКлавиатуру: Bool { фокус && фазаСцены == .active }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Picker("Раскладка FUMA", selection: $сеанс.раскладка) {
                Text("Латиница").tag(СеансОкнаТекста.Раскладка.латиница)
                Text("Кириллица").tag(СеансОкнаТекста.Раскладка.кириллица)
            }
            .pickerStyle(.segmented)
            .onChange(of: сеанс.раскладка) { фокус = true }

            Image(decorative: сеанс.кадр, scale: 1)
                .accessibilityLabel("Строка, отрисованная Metal")
                .focusable()
                .focusEffectDisabled()
                .focused($фокус)
                .onTapGesture { фокус = true }

            Text(сеанс.состояние).font(.caption.monospacedDigit())
        }
        .padding(20)
        .onAppear { фокус = true }
        .onDisappear { клавиатура.отключить() }
        .onChange(of: слушатьКлавиатуру, initial: true) { _, _ in настроитьКлавиатуру() }
    }

    private func настроитьКлавиатуру() {
        клавиатура.отключить()
        if слушатьКлавиатуру {
            клавиатура.подключить(сеанс.принять)
        }
    }
}
