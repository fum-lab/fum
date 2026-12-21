import CoreGraphics

/// Смещения в пунктах относительно первого касания.
struct ЖестКлавиши {
    enum Направление { case вверх, вниз, вправо, влево, влевоВверх, влевоВниз }
    private var опора = CGSize.zero
    private(set) var путь: [Направление] = []

    mutating func принять(_ сдвиг: CGSize) {
        let x = сдвиг.width - опора.width
        let y = сдвиг.height - опора.height
        guard max(abs(x), abs(y)) >= 12 else { return }
        let шаг: Направление
        if x < -6 && abs(y) > 6 && abs(y) < -2 * x && abs(x) < 2 * abs(y) {
            шаг = y < 0 ? .влевоВверх : .влевоВниз
        } else if abs(x) > abs(y) {
            шаг = x < 0 ? .влево : .вправо
        } else {
            шаг = y < 0 ? .вверх : .вниз
        }
        if путь.last != шаг && путь.count < 3 { путь.append(шаг) }
        опора = сдвиг
    }

    static func варианты(_ знак: Character) -> String {
        switch знак {
        case "d": return "×⋅∗"
        case "u": return "%7"
        case "й", "q": return "1!"
        case "ц", "w": return "2@"
        case "у", "e": return "3#"
        case "к", "r": return "4$"
        case "е", "t": return "5~"
        case "н", "y": return "6÷"
        case "г": return "7%"
        case "ш", "i": return "8*"
        case "щ", "o": return "9("
        case "з", "p": return "0)"
        default:
            let ряд = Array("asfghjklzxcvbnmфывапролджэячсмитьбюёхъ")
            let знаки = Array("+-=/:;?!.,'«»_@+-×=/:;?!.,'«»_@₽&[]{}№")
            guard let i = ряд.firstIndex(of: знак), i < знаки.count else { return "" }
            return String(знаки[i])
        }
    }

    func применить(_ знак: Character, к текст: inout String) {
        let варианты = Array(Self.варианты(знак))
        switch путь {
        case []: текст.append(знак)
        case [.вверх]: текст += знак.uppercased()
        case [.вниз], [.вниз, .вправо], [.вниз, .вправо, .вниз]:
            if варианты.count >= путь.count { текст.append(варианты[путь.count - 1]) }
        case [.влево]:
            guard let предыдущий = текст.last,
                  let замена = ["ae":"æ", "oe":"œ", "ss":"ß", "sh":"ʃ", "zh":"ʒ", "gh":"ɣ"][String(предыдущий) + String(знак)]
            else { return }
            текст.removeLast()
            текст += замена
        case [.влевоВверх], [.влевоВниз]:
            let метки: [Character: String] = ["e":"\u{308}", "a":"\u{301}", "g":"\u{300}", "u":"\u{306}", "v":"\u{30c}"]
            let метка = путь == [.влевоВниз] ? (знак == "s" ? "\u{327}" : nil) : метки[знак]
            guard let метка, let буква = текст.last, буква.isLetter else { return }
            текст.removeLast()
            текст += (String(буква) + метка).precomposedStringWithCanonicalMapping
        default: break
        }
    }
}
