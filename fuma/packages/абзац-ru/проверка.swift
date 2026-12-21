import Foundation
import FUMStructuringOperatorMemory

func проверить() throws {
    let программа = try ОпределениеОператора.разобрать(Data(contentsOf: URL(fileURLWithPath: "определение.json")))
    var число = 0
    func пример(_ текст: String, _ ожидается: String? = nil, _ команда: String = "автодополнение", _ источник: String = "Keyboard") throws {
        let вход = ["текст": текст, "команда": команда, "источник": источник]
        let json = String(decoding: try JSONEncoder().encode(вход), as: UTF8.self)
        let ответ = try AutomationExecutor.выполнить(программа, вход: .текст(json)).результат
        guard case .текст(let строка) = ответ,
              try JSONDecoder().decode(String.self, from: Data(строка.utf8)).utf8.elementsEqual((ожидается ?? текст).utf8)
        else { print(текст, ответ); exit(1) }
        число += 1
    }
    try пример("🙂 hello ru \nPrivet, mir! ru ", "🙂 hello ru \nПривет, мир!")
    try пример("Shchuka ru ", "Шчука")
    try пример("sjhuka, yo, zh, kh, yi ru ", "щука, ё, ж, х, ы")
    try пример("e ye les moj solj ru ", "э е лес мой соль")
    try пример("PRIVET ru ", "ПРИВЕТ")
    try пример("da ru ", nil, "ввод")
    try пример("da ru ", nil, "автодополнение", "мышь")
    for текст in ["", " ru ", "123 ru ", "da ru", "da RU ", "da ru  ", "да ru ", "ok🙂 ru ", "da ru \nnet"] {
        try пример(текст)
    }
    try пример("obyyekt ru ", "объект")
    try пример("shyo ru ", "шё")
    try пример("zhiznj ru ", "жизнь")
    try пример("q ru ")
    for разделитель in ["\r", "\n", "\r\n", "\u{2029}"] {
        let начало = "e\u{301}🙂 ru " + разделитель
        try пример(начало + "da ru ", начало + "да")
    }
    try пример(String(repeating: "a", count: 128) + " ru ", String(repeating: "а", count: 128))
    try пример(String(repeating: "a", count: 129) + " ru ")
    print("Пройдено", число)
}
do { try проверить() } catch { print(error); exit(1) }
