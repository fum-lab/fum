import Foundation
import МодельГлифа
import Testing
@testable import FUMStructuringOperatorMemory

@Test func редакцииШрифтаПовторяютПрежнийЭкспорт() throws {
    var корень = URL(fileURLWithPath: #filePath)
    for _ in 0..<5 { корень.deleteLastPathComponent() }
    let графы = корень.appendingPathComponent("Приложения/FUMA/Операторы/Шрифт")
    let пример = графы.appendingPathComponent("образец-экспорта-ttf.json")
    let снимок = try JSONDecoder().decode(ЭкспортШрифтаTTF.Вход.self, from: Data(contentsOf: пример))
    let экспорт = try ЭкспортШрифтаTTF(каталогОпределений: графы)
    var история = ИсторияШрифтаTTF()
    let первая = try история.начать(снимок)
    let вторая = try история.править(первая) { модель in
        try модель.переместитьТочку(идентификаторГлифа: .init(100), идентификаторТочки: .init(2),
                                    вИкс: 120, игрек: 240)
    }
    let архив = try каноническиеДанные(история)
    let повтор = try JSONDecoder().decode(ИсторияШрифтаTTF.self, from: архив)
    let исходная = try повтор.редакция(первая)
    let изменённая = try повтор.редакция(вторая)
    #expect(исходная.предыдущая == nil)
    #expect(изменённая.предыдущая == первая)
    #expect(изменённая.глифы[0] == исходная.глифы[0])
    #expect(изменённая.глифы[1] != исходная.глифы[1])
    let прежде = try экспорт.данные(редакция: первая, история: повтор)
    let после = try экспорт.данные(редакция: вторая, история: повтор)
    #expect(sha256Digest(прежде) == "sha256:6304b38bc41828d3bdf6387ebefd90eb4090de85771467a99485d487b9888d28")
    #expect(после != прежде)
    #expect(try экспорт.данные(редакция: первая, история: повтор) == прежде)
}
