import SwiftUI

@MainActor
struct ПоверхностьТекста: View {
    @ObservedObject var сеанс: СеансОкнаТекста
    @State private var клавиатура = ФизическаяКлавиатураMac()
    @FocusState private var фокус: Bool
    @Environment(\.scenePhase) private var фазаСцены

    private var слушатьКлавиатуру: Bool { фокус && фазаСцены == .active && !сеанс.синтетическийВвод }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Picker("Раскладка FUMA", selection: $сеанс.раскладка) {
                Text("Дворак").tag(СеансОкнаТекста.Раскладка.дворак)
                Text("QWERTY").tag(СеансОкнаТекста.Раскладка.латиница)
                Text("Кириллица").tag(СеансОкнаТекста.Раскладка.кириллица)
            }
            .pickerStyle(.segmented)
            .onChange(of: сеанс.раскладка) { фокус = true }

            HStack {
                Button("Отменить") {
                    сеанс.перейти(.отменить)
                    фокус = true
                }.disabled(!сеанс.можноОтменить)
                Button("Повторить") {
                    сеанс.перейти(.повторить)
                    фокус = true
                }.disabled(!сеанс.можноПовторить)
                let ветви = сеанс.продолжения
                if ветви.count > 1 {
                    Menu("Продолжения") {
                        ForEach(ветви, id: \.номер) { ветвь in
                            Button("\(ветвь.номер) · \(ветвь.снимок.текст.prefix(24))") {
                                сеанс.перейти(.повторить, ветвь: ветвь.номер)
                                фокус = true
                            }
                        }
                    }.disabled(сеанс.поиск != nil)
                }
                Text("Версия \(сеанс.номерВерсии)").font(.caption.monospacedDigit())
            }

            ПолотноКадраMetal(кадр: сеанс.кадр, номерКадра: сеанс.номерКадра,
                версия: сеанс.ссылкаНаВерсию, показ: сеанс.показ, предъявлено: сеанс.предъявлено,
                указать: сеанс.указать, записатьПоказ: сеанс.записатьПоказ, отказ: сеанс.отказПоказа,
                наблюдение: сеанс.наблюдениеПоказа)
                .frame(minWidth: 640, minHeight: 110)
                .accessibilityLabel("Строка, отрисованная Metal")
                .focusable()
                .focusEffectDisabled()
                .focused($фокус)
                .onTapGesture { фокус = true }

            Text(сеанс.состояние).font(.caption.monospacedDigit())
            if !сеанс.состояниеПоказа.isEmpty {
                Text(сеанс.состояниеПоказа).font(.caption.monospacedDigit())
            }
            if сеанс.отказИсторииПоказа {
                Text("История показа неполна").font(.caption)
            }
            if let поиск = сеанс.поиск {
                let направление = поиск.направление == 1 ? "вперёд" : "назад"
                if поиск.шаблон.isEmpty {
                    Text("LEAP \(направление) · наберите шаблон").font(.caption)
                } else {
                    let итог = поиск.совпадение == nil ? "нет совпадения" : "есть совпадение"
                    Text("LEAP \(направление) · \(поиск.шаблон) · \(итог)").font(.caption)
                }
            }
        }
        .padding(20)
        .onAppear { фокус = true }
        .onDisappear { отключитьВвод() }
        .onChange(of: слушатьКлавиатуру, initial: true) { _, слушать in
            if слушать {
                клавиатура.подключить(сеанс.принять)
            } else {
                отключитьВвод()
            }
        }
    }

    private func отключитьВвод() {
        клавиатура.отключить()
        сеанс.потерянФокус()
    }
}
