set -eu
s=Приложения/FUMA/Привязки/arm64-apple-ios27.3-simulator-UIKit
b=Приложения/FUMA/Симуляторы
awk '/^        модуль0\(\)$/{next}
 /if тип == CFDictionary.self/{print "        #if !os(Linux)"; n++; block=1}
 block && /guard let декодируемый/{print "        #endif"; block=0}
 {print}
 END {if(n!=2 || block) exit 1}' "$s/ПривязкиAPI.swift" >"$b/ПривязкиAPI.swift"
cp "$s/модуль-1.swift" "$b/Минимум.swift"
