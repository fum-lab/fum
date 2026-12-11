struct ЦветКнопкиСцены {
    let красный: UInt8
    let зелёный: UInt8
    let синий: UInt8

    init(редакция: Int) {
        красный = 16
        зелёный = редакция.isMultiple(of: 2) ? 48 : 144
        синий = редакция.isMultiple(of: 2) ? 96 : 64
    }
}
