import CoreGraphics

struct НавигацияСнимка {
    let рамка: CGRect
    private let масштаб: CGFloat

    init?(_ размер: CGSize, ширина: Int, высота: Int) {
        guard размер.width.isFinite, размер.height.isFinite, размер.width > 0, размер.height > 0,
              ширина > 0, высота > 0 else { return nil }
        масштаб = min(размер.width / CGFloat(ширина), размер.height / CGFloat(высота))
        let ширинаПоказа = CGFloat(ширина) * масштаб
        let высотаПоказа = CGFloat(высота) * масштаб
        рамка = CGRect(x: (размер.width - ширинаПоказа) / 2, y: (размер.height - высотаПоказа) / 2,
                       width: ширинаПоказа, height: высотаПоказа)
    }

    func показать(_ область: ОбластьДисплея.Пиксели) -> CGRect {
        CGRect(x: рамка.minX + CGFloat(область.слева) * масштаб,
               y: рамка.minY + CGFloat(область.сверху) * масштаб,
               width: CGFloat(область.справа - область.слева) * масштаб,
               height: CGFloat(область.снизу - область.сверху) * масштаб)
    }

    func выбрать(от начала: CGPoint, до конца: CGPoint, в границах: ОбластьДисплея.Пиксели)
        -> ОбластьДисплея.Пиксели? {
        let допустимаяРамка = показать(границах)
        guard допустимаяРамка.contains(начала), конца.x.isFinite, конца.y.isFinite else { return nil }
        let ограничение = CGRect(x: min(начала.x, конца.x), y: min(начала.y, конца.y),
                                 width: abs(конца.x - начала.x), height: abs(конца.y - начала.y))
            .intersection(допустимаяРамка)
        guard !ограничение.isEmpty else { return nil }
        let пиксели = ОбластьДисплея.Пиксели(
            слева: Int(floor((ограничение.minX - рамка.minX) / масштаб)),
            сверху: Int(floor((ограничение.minY - рамка.minY) / масштаб)),
            справа: Int(ceil((ограничение.maxX - рамка.minX) / масштаб)),
            снизу: Int(ceil((ограничение.maxY - рамка.minY) / масштаб)))
        return границах.пересечение(пиксели)
    }
}
