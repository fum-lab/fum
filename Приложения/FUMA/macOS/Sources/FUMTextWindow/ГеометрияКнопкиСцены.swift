/// Доли поверхности отсчитываются от её левого верхнего угла.
enum ГеометрияКнопкиСцены {
    static let слойПоВысоте = 0.5..<1.0
    static let поШирине = 0.25..<0.75
    static let поВысотеСлоя = 0.25..<0.75

    static var поВысоте: Range<Double> {
        let масштаб = слойПоВысоте.upperBound - слойПоВысоте.lowerBound
        let верх = слойПоВысоте.lowerBound
        return (верх + поВысотеСлоя.lowerBound * масштаб)..<(верх + поВысотеСлоя.upperBound * масштаб)
    }

    static func содержит(x: Double, y: Double) -> Bool {
        поШирине.contains(x) && поВысоте.contains(y)
    }

    static func содержитТексель(x: Int, y: Int, сторона: Int) -> Bool {
        let масштаб = Double(сторона)
        return поШирине.contains((Double(x) + 0.5) / масштаб)
            && поВысотеСлоя.contains((Double(y) + 0.5) / масштаб)
    }
}
