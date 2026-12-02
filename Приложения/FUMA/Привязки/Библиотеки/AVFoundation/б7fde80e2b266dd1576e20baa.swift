// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import AVFoundation
import CoreMedia
import Foundation

extension КаталогAPI {
    mutating func б7fde80e2b266dd1576e20baa() {
        часть0()
    }

    private mutating func часть0() {
        добавить("AVFoundation.AVDisplayCriteria.init(refreshRate:Float,formatDescription:CoreMedia.CMFormatDescription)", "AVDisplayCriteria", "{ AVDisplayCriteria(refreshRate: $0, formatDescription: $1) } as @Sendable (Float, CoreMedia.CMFormatDescription) -> AVDisplayCriteria", { AVDisplayCriteria(refreshRate: $0, formatDescription: $1) } as @Sendable (Float, CoreMedia.CMFormatDescription) -> AVDisplayCriteria, зависимости: ["CoreMedia"])
    }
}
