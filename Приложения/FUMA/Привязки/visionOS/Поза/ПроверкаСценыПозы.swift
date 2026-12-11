import Foundation
import RealityKit
import SwiftUI
import simd

@main
struct ПроверкаСценыПозы: App {
    struct Кадр: Codable, Equatable {
        let качество: НаблюдениеПозы.Качество
        let поколение: UInt64
        let включён: Bool
        let положение: SIMD3<Float>?
        let осьX: SIMD3<Float>?
    }

    enum Ошибка: Error {
        case вход, результат
    }

    var body: some SwiftUI.Scene {
        WindowGroup {
            RealityView { сцена in
                let маркер = МаркерПозы()
                сцена.add(маркер.сущность)
                let документы = URL.documentsDirectory
                do {
                    let кадры = try проверить(маркер, документы: документы)
                    let кодировщик = JSONEncoder()
                    кодировщик.outputFormatting = [.sortedKeys]
                    try кодировщик.encode(кадры).write(to: документы.appending(path: "кадры.json"), options: .atomic)
                } catch {
                    try? String(describing: error).write(
                        to: документы.appending(path: "ошибка.txt"), atomically: true, encoding: .utf8)
                }
            }
        }
    }

    @MainActor
    private func проверить(_ маркер: МаркерПозы, документы: URL) throws -> [Кадр] {
        let каталог = документы.appending(path: "Архив-позы", directoryHint: .isDirectory)
        var кадры: [Кадр] = []
        func предъявить(_ поза: НаблюдениеПозы, _ матрица: [Float]?) {
            маркер.применить(матрица)
            let сущность = маркер.сущность
            let включён = сущность.isEnabled
            let столбец = сущность.transformMatrix(relativeTo: nil).columns.0
            кадры.append(.init(качество: поза.качество, поколение: поза.поколениеНачала,
                включён: включён, положение: включён ? сущность.position(relativeTo: nil) : nil,
                осьX: включён ? SIMD3(столбец.x, столбец.y, столбец.z) : nil))
        }

        switch ProcessInfo.processInfo.environment["FUMA_POSE_PHASE"] {
        case "запись":
            guard let граф = Bundle.main.url(forResource: "переход", withExtension: "json"),
                  let фикстура = Bundle.main.url(forResource: "позы", withExtension: "jsonl")
            else { throw Ошибка.вход }
            try FileManager.default.createDirectory(at: каталог, withIntermediateDirectories: false)
            let слой = try ПамятьПозыСцены(каталог: каталог, определение: Data(contentsOf: граф))
            for строка in try String(contentsOf: фикстура, encoding: .utf8).split(separator: "\n") {
                guard try слой.принять(Data(строка.utf8)), let поза = слой.наблюдение else { throw Ошибка.результат }
                предъявить(поза, слой.преобразованиеУстройства)
            }
        case "повтор":
            try ПамятьПозыСцены.повторить(каталог: каталог, предъявить: предъявить)
        default:
            throw Ошибка.вход
        }

        let ожидания: [Кадр] = [
            .init(качество: .отслеживается, поколение: 1, включён: true,
                  положение: SIMD3(2, 3, -4), осьX: SIMD3(0, 1, 0)),
            .init(качество: .потеряно, поколение: 1, включён: false, положение: nil, осьX: nil),
            .init(качество: .отсутствует, поколение: 2, включён: false, положение: nil, осьX: nil)
        ]
        guard кадры.count == ожидания.count else { throw Ошибка.результат }
        for (кадр, ожидается) in zip(кадры, ожидания) {
            guard кадр.качество == ожидается.качество, кадр.поколение == ожидается.поколение,
                  кадр.включён == ожидается.включён, кадр.положение == ожидается.положение,
                  близко(кадр.осьX, ожидается.осьX)
            else { throw Ошибка.результат }
        }
        return кадры
    }

    private func близко(_ a: SIMD3<Float>?, _ b: SIMD3<Float>?) -> Bool {
        guard let a, let b else { return a == b }
        return simd_distance(a, b) < 0.00001
    }
}
