#if os(visionOS)
import ARKit

extension НаблюдениеПозы {
    @MainActor
    static func опросить(_ провайдер: WorldTrackingProvider, сеанс: String,
                          поколениеНачала: UInt64, времяСекунды: Double) -> Self? {
        guard времяСекунды.isFinite, времяСекунды >= 0 else { return nil }
        let якорь = провайдер.queryDeviceAnchor(atTimestamp: времяСекунды)
        let качество: Качество
        if let якорь {
            качество = якорь.isTracked ? .отслеживается : .потеряно
        } else {
            качество = .отсутствует
        }
        return Self(источник: .arkitVisionOS, сеанс: сеанс, поколениеНачала: поколениеНачала,
                    времяСекунды: времяСекунды, качество: качество,
                    преобразование: качество == .отслеживается ? якорь?.originFromAnchorTransform : nil)
    }
}
#endif
