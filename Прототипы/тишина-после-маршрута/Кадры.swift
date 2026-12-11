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
    Shot(blue, nil, false, 288, true),
    Shot(blue, 365, true, 430, true),
    Shot(blue, 365, true, 430, true, "ПОСЛЕДНИЙ РЕЙС"),
    Shot(blue, 365, true, 460, true),
    Shot(night, 365, true, 288, true),
    Shot(night, 365, false, 460, true),
    Shot(night, 830, false, 288, true),
    Shot("#536475", nil, false, 185, false, "РАСПИСАНИЕ СНЯТО"),
    Shot("#536475", nil, false, 185, false),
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
        layers.append("<path d='M223 333 h8 v7 h-8Z' fill='#d9c6a9'/>")
    }
    if [4, 5, 6, 15, 16].contains(number) {
        layers.append("<path d='M238 333 h8 v7 h-8Z' fill='#b58163'/>")
    }
    if !shot.detail.isEmpty {
        layers.append("<rect x='54' y='54' width='436' height='49' rx='5' fill='#151f2c' opacity='.95'/><text x='73' y='85' fill='#f8e6c6' font-family='Verdana' font-size='20'>\(shot.detail)</text>")
    }
    switch number {
    case 3:
        layers.append("""
        <g transform='translate(155 270)'>
          <rect width='80' height='55' fill='#d2c3a9'/>
          <path d='M4 50 L76 50 M55 6 V48' stroke='#8b7b68' stroke-width='3'/>
          <g fill='#573f43'>
            <circle cx='25' cy='18' r='6'/><circle cx='41' cy='18' r='6'/>
            <path d='M17 43 V25 H32 V43 M34 43 V25 H49 V43'/>
          </g>
        </g>
        """)
    case 7...9:
        let released = number == 9
        let finger = released ? "M293 503 Q290 404 345 403 L458 411 Q487 420 476 445 L411 461 L410 503Z"
            : "M293 503 Q298 426 351 411 L539 386 Q563 386 566 407 Q563 420 539 424 L415 454 L407 503Z"
        let charge = number == 7 ? 302 : number == 8 ? 254 : 220
        layers = [
            "<rect width='960' height='540' fill='#222d39'/>",
            "<rect x='185' y='61' width='570' height='176' rx='22' fill='#171f29'/>",
            "<text x='231' y='119' fill='#ffe3b4' font-family='Verdana' font-size='28'>РЕЗЕРВ ДО ДЕПО</text>",
            "<rect x='231' y='157' width='428' height='28' rx='4' fill='#38485b'/>",
            "<rect x='231' y='157' width='\(charge)' height='28' rx='4' fill='#e7b365'/>",
            "<path d='M451 147 V198' stroke='#fff1d2' stroke-width='5'/>",
            "<rect x='630' y='265' width='289' height='275' fill='\(released ? "#354655" : "#b38c58")'/>",
            "<path d='M775 265 V540' stroke='#455263' stroke-width='8'/>",
            "<circle cx='558' cy='404' r='35' fill='#222c36' stroke='#76858b' stroke-width='7'/>",
            "<circle cx='558' cy='404' r='19' fill='\(released ? "#687581" : "#ffcc7b")'/>",
            "<path d='\(finger)' fill='#c1ab9a'/>",
        ]
    case 10:
        layers.append("<rect x='300' y='324' width='8' height='7' fill='#b58163'/>")
    case 12:
        layers = [
            "<rect width='960' height='540' fill='#354556'/>",
            "<rect x='150' y='57' width='648' height='403' rx='24' fill='#15202d'/>",
            "<text x='203' y='125' fill='#f8e6c6' font-family='Verdana' font-size='30'>МЕСТНЫЙ РЕЙС</text>",
            "<path d='M268 246 H657 Q690 246 690 278 Q690 306 657 306 H268' fill='none' stroke='#d6ab72' stroke-width='7'/>",
            "<circle cx='268' cy='246' r='13' fill='#f8e6c6'/><circle cx='268' cy='306' r='13' fill='#f8e6c6'/>",
            "<rect x='526' y='358' width='211' height='53' rx='12' fill='#42665e'/>",
            "<text x='549' y='392' fill='#f1eddb' font-family='Verdana' font-size='22'>ПОДТВЕРЖДЁН</text>",
            "<path d='M785 540 L735 401 Q726 374 707 378 Q690 383 698 408 L725 486 L690 467 L673 490 L701 540Z' fill='#c1ab9a'/>",
        ]
    default:
        break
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
