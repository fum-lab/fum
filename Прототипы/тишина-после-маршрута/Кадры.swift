import Foundation

struct Shot {
    let light: String
    let bus: Int?
    let door: Bool
    let nina: Int?
    let lamp: Bool
    let detail: String

    init(_ light: String, _ bus: Int?, _ door: Bool, _ nina: Int?, _ lamp: Bool, _ detail: String = "") {
        self.light = light
        self.bus = bus
        self.door = door
        self.nina = nina
        self.lamp = lamp
        self.detail = detail
    }
}

let dusk = "#283345"
let blue = "#1e2941"
let night = "#10182b"
let shots = [
    Shot(dusk, 900, false, nil, true),
    Shot(dusk, 365, true, nil, true),
    Shot(dusk, 755, false, nil, true, "ПОСЁЛОК ЭВАКУИРОВАН"),
    Shot(blue, nil, false, 288, true, "ДВЕ КРУЖКИ"),
    Shot(blue, 365, true, 430, true),
    Shot(blue, 365, true, 430, true, "ПОСЛЕДНИЙ РЕЙС"),
    Shot(blue, 365, true, 460, true, "УДЕРЖАНИЕ ДВЕРИ"),
    Shot(night, 365, true, 288, true, "ЗАПАС УМЕНЬШАЕТСЯ"),
    Shot(night, 365, false, 460, true, "РЕЗЕРВ ДО ДЕПО"),
    Shot(night, 830, false, 288, true, "ОДНА КРУЖКА"),
    Shot("#536475", nil, false, 185, false, "РАСПИСАНИЕ СНЯТО"),
    Shot("#536475", nil, false, 185, false, "МЕСТНЫЙ РЕЙС ПОДТВЕРЖДЁН"),
    Shot(night, nil, false, 288, false),
    Shot(night, 365, true, 288, false, "МЕСТНЫЙ РЕЙС"),
    Shot(night, 365, true, 185, true),
    Shot(night, 365, true, 288, true),
]

func paint(_ shot: Shot, number: Int) -> String {
    var layers = [
        "<rect width='960' height='540' fill='\(shot.light)'/>",
        "<path d='M0 250 L100 212 198 241 300 192 430 235 587 198 750 240 960 193 V540 H0Z' fill='#263140'/>",
        "<path d='M0 391 L960 322 V540 H0Z' fill='#141a24'/>",
        "<path d='M0 463 L960 381 M440 407 L440 449' stroke='#68717c' stroke-width='3'/>",
        "<path d='M90 364 V232 H332 V364 M96 245 H326' fill='none' stroke='#76858b' stroke-width='5'/>",
        "<path d='M133 341 H304 M147 342 V363 M289 342 V363' stroke='#9d7c61' stroke-width='6'/>",
        "<path d='M174 248 V348' stroke='#b6b2a1' stroke-width='4'/>",
        "<rect x='163' y='254' width='22' height='14' rx='2' fill='#ded1ac'/>",
    ]
    if shot.lamp {
        layers.append("<path d='M175 270 L105 370 H325Z' fill='#ffcb70' opacity='.15'/>")
    }
    if let x = shot.bus {
        if shot.door {
            layers.append("<path d='M\(x + 101) 312 L\(x + 135) 312 L315 390 H254Z' fill='#ffcf81' opacity='.23'/>")
        }
        let route = number < 14 ? "4" : ""
        layers.append("""
        <g transform='translate(\(x) 248)'>
          <rect y='6' width='202' height='105' rx='21' fill='#718986'/>
          <path d='M6 82 H198' stroke='#b79465' stroke-width='5'/>
          <rect x='12' y='25' width='73' height='36' rx='5' fill='#233747'/>
          <rect x='98' y='22' width='38' height='84' rx='3' fill='\(shot.door ? "#e5b16a" : "#354655")'/>
          <rect x='149' y='25' width='40' height='35' rx='5' fill='#233747'/>
          <circle cx='39' cy='106' r='17' fill='#171e29'/>
          <circle cx='165' cy='106' r='17' fill='#171e29'/>
          <rect x='181' y='77' width='19' height='8' rx='3' fill='#ffd689'/>
          <text x='165' y='49' fill='#ffdda0' font-family='Verdana' font-size='19'>\(route)</text>
        </g>
        """)
    }
    if let x = shot.nina {
        layers.append("<g transform='translate(\(x) 288)'><circle r='11' fill='#c1ab9a'/><path d='M-11 12 Q0 5 11 12 L17 52 H-17Z' fill='#994f57'/><path d='M-8 51 L-10 73 M8 51 L10 73' stroke='#222735' stroke-width='7'/></g>")
        layers.append("<path d='M223 333 h8 v7 h-8Z M238 333 h8 v7 h-8Z' fill='#d9c6a9'/>")
    }
    if !shot.detail.isEmpty {
        layers.append("<rect x='54' y='54' width='436' height='49' rx='5' fill='#151f2c' opacity='.95'/><text x='73' y='85' fill='#f8e6c6' font-family='Verdana' font-size='20'>\(shot.detail)</text>")
    }
    if (6...9).contains(number) {
        let charge = [6: 118, 7: 106, 8: 84, 9: 68][number]!
        layers.append("<rect x='74' y='114' width='152' height='14' fill='#283546'/><rect x='74' y='114' width='\(charge)' height='14' fill='#e7b365'/><path d='M142 109 V133' stroke='#f6ead1' stroke-width='3'/>")
    }
    return "<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 960 540' width='960' height='540'>\(layers.joined(separator: "\n"))</svg>\n"
}

guard CommandLine.arguments.count == 2 else {
    FileHandle.standardError.write(Data("Укажите новый каталог кадров.\n".utf8))
    exit(2)
}
let destination = URL(fileURLWithPath: CommandLine.arguments[1], isDirectory: true)
guard !FileManager.default.fileExists(atPath: destination.path) else {
    FileHandle.standardError.write(Data("Каталог кадров уже существует.\n".utf8))
    exit(2)
}
try FileManager.default.createDirectory(at: destination, withIntermediateDirectories: false)
for (index, shot) in shots.enumerated() {
    let number = index + 1
    let url = destination.appendingPathComponent(String(format: "%02d.svg", number))
    try paint(shot, number: number).write(to: url, atomically: true, encoding: .utf8)
}
