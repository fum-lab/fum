import Foundation
import FUMStructuringOperatorMemory

func сравнить(_ программа: ОпределениеОператора) throws {
    let владелец = Array(0..<16).description.replacingOccurrences(of: " ", with: "")
    let хэш = Array(String(repeating: "ab", count: 32).utf8).description.replacingOccurrences(of: " ", with: "")
    let ссылка = "[2,0,[1,\(хэш)]]"
    func интерпретировать(_ вход: String) throws -> String {
        let ответ = try AutomationExecutor.выполнить(программа, вход: .текст(вход)).результат
        guard case .текст(let текст) = ответ else { throw CocoaError(.coderInvalidValue) }
        return текст
    }

    var времена = Array(repeating: [UInt64](), count: 4)
    var число = 0
    for шаг in -8..<512 {
        let номер = max(0, шаг)
        for режим in 0..<2 {
            let адрес = режим == 0 ? 592 : 80 + номер
            let конец = режим == 0 ? 1104 : 592
            let вход = "[[\(владелец),\(ссылка),\(режим + 1)],[\(адрес),\(конец)],[0,\(ссылка),2,\(номер)]]"
            let эталон = режим == 0 ? "[0,592,[]]" : "[1,\(адрес + 1),[\(адрес),\(владелец),\(ссылка),2,\(номер)]]"
            for очередь in 0..<2 {
                let исполнитель = (номер + очередь) % 2
                let начало = DispatchTime.now().uptimeNanoseconds
                let ответ = try исполнитель == 0 ? интерпретировать(вход) : выполнитьГраф(вход)
                let время = DispatchTime.now().uptimeNanoseconds - начало
                guard ответ.utf8.elementsEqual(эталон.utf8) else {
                    print("Расхождение на шаге \(шаг), режим \(режим), исполнитель \(исполнитель)")
                    exit(1)
                }
                if шаг >= 0 { времена[2 * режим + исполнитель].append(время) }
            }
            if шаг >= 0 { число += 1 }
        }
    }
    for (индекс, ряд) in времена.enumerated() {
        let данные = ряд.sorted()
        guard данные.count == 512 else { exit(1) }
        let режим = индекс < 2 ? "пропуск" : "отбор"
        let имя = индекс % 2 == 0 ? "интерпретатор" : "Swift"
        print("\(режим) \(имя), нс, медиана \((данные[255] + данные[256]) / 2), p95 \(данные[486])")
    }
    print("Совпадений с эталоном \(число) из 1024 у каждого исполнителя")
}

let файл = URL(fileURLWithPath: CommandLine.arguments[1])
try сравнить(ОпределениеОператора.разобрать(Data(contentsOf: файл)))
