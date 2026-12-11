#if os(visionOS)
import RealityKit
import simd

@MainActor
struct МаркерПозы {
    let сущность = ModelEntity(mesh: .generateSphere(radius: 0.02))

    init() {
        сущность.isEnabled = false
    }

    func применить(_ элементы: [Float]?) {
        guard let элементы, элементы.count == 16 else {
            сущность.isEnabled = false
            return
        }
        сущность.setTransformMatrix(simd_float4x4(columns: (
            SIMD4(элементы[0...3]), SIMD4(элементы[4...7]),
            SIMD4(элементы[8...11]), SIMD4(элементы[12...15]))), relativeTo: nil)
        сущность.isEnabled = true
    }
}
#endif
