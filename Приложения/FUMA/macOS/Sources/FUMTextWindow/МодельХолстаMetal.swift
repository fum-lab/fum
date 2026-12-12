import Foundation
import Metal
import simd

@MainActor
final class МодельХолстаMetal {
    enum Отказ: Error { case формат, предел, устройство }

    private let очередь: any MTLCommandQueue
    private let конвейер: any MTLRenderPipelineState
    private let глубина: any MTLDepthStencilState

    init() throws {
        guard let устройство = MTLCreateSystemDefaultDevice(), let очередь = устройство.makeCommandQueue()
        else { throw Отказ.устройство }
        let библиотека = try устройство.makeLibrary(source: Self.шейдер, options: nil)
        let описание = MTLRenderPipelineDescriptor()
        описание.vertexFunction = библиотека.makeFunction(name: "mesh_vertex")
        описание.fragmentFunction = библиотека.makeFunction(name: "mesh_fragment")
        описание.colorAttachments[0].pixelFormat = .bgra8Unorm
        описание.depthAttachmentPixelFormat = .depth32Float
        конвейер = try устройство.makeRenderPipelineState(descriptor: описание)
        let описаниеГлубины = MTLDepthStencilDescriptor()
        описаниеГлубины.depthCompareFunction = .less
        описаниеГлубины.isDepthWriteEnabled = true
        guard let глубина = устройство.makeDepthStencilState(descriptor: описаниеГлубины)
        else { throw Отказ.устройство }
        self.глубина = глубина
        self.очередь = очередь
    }

    /// Геометрический профиль OBJ. Ссылки на материалы и внешние файлы отклоняются.
    private static func треугольники(_ данные: Data) throws -> [SIMD4<Float>] {
        guard данные.count <= 16 * 1024 * 1024 else { throw Отказ.предел }
        guard let текст = String(data: данные, encoding: .utf8) else { throw Отказ.формат }
        var вершины: [SIMD3<Double>] = []
        var индексы: [Int] = []
        for строка in текст.split(whereSeparator: \.isNewline) {
            let код = строка.prefix { $0 != "#" }
            let поля = код.split(whereSeparator: \.isWhitespace)
            guard let команда = поля.first else { continue }
            switch команда {
            case "v":
                guard вершины.count < 150_000 else { throw Отказ.предел }
                guard поля.count == 4, let x = Double(поля[1]), let y = Double(поля[2]),
                      let z = Double(поля[3]), [x, y, z].allSatisfy(\.isFinite)
                else { throw Отказ.формат }
                вершины.append(SIMD3(x, y, z))
            case "f":
                guard индексы.count < 450_000 else { throw Отказ.предел }
                guard поля.count == 4 else { throw Отказ.формат }
                for поле in поля.dropFirst() {
                    guard let номер = Int(поле.prefix { $0 != "/" }), номер != 0,
                          номер >= -вершины.count, номер <= вершины.count
                    else { throw Отказ.формат }
                    индексы.append(номер > 0 ? номер - 1 : вершины.count + номер)
                }
            case "vn", "vt", "o", "g", "s", "usemtl":
                continue
            default:
                throw Отказ.формат
            }
        }
        guard !индексы.isEmpty else { throw Отказ.формат }
        let масштаб = индексы.reduce(0.0) { максимум, индекс in
            let вершина = вершины[индекс]
            return max(максимум, abs(вершина.x), abs(вершина.y), abs(вершина.z))
        }
        guard масштаб > 0 else { throw Отказ.формат }
        let нормированные = индексы.map { вершины[$0] / масштаб }
        let минимум = нормированные.reduce(SIMD3(repeating: Double.infinity), simd_min)
        let максимум = нормированные.reduce(SIMD3(repeating: -Double.infinity), simd_max)
        let центр = (минимум + максимум) / 2
        let радиус = нормированные.reduce(0.0) { max($0, simd_length($1 - центр)) }
        guard радиус > 0 else { throw Отказ.формат }
        return нормированные.map { SIMD4(SIMD3<Float>(($0 - центр) / радиус), 1) }
    }

    func кадр(_ данные: Data) throws -> (any MTLTexture, any MTLCommandBuffer) {
        let вершины = try Self.треугольники(данные)
        let устройство = очередь.device
        let цвет = MTLTextureDescriptor.texture2DDescriptor(pixelFormat: .bgra8Unorm,
            width: 640, height: 480, mipmapped: false)
        цвет.usage = .renderTarget
        let z = MTLTextureDescriptor.texture2DDescriptor(pixelFormat: .depth32Float,
            width: цвет.width, height: цвет.height, mipmapped: false)
        z.storageMode = .private
        z.usage = .renderTarget
        guard let текстура = устройство.makeTexture(descriptor: цвет),
              let текстураГлубины = устройство.makeTexture(descriptor: z),
              let буфер = вершины.withUnsafeBytes({ данные in
                  данные.baseAddress.flatMap { устройство.makeBuffer(bytes: $0, length: данные.count) }
              }),
              let команда = очередь.makeCommandBuffer()
        else { throw Отказ.устройство }

        let проход = MTLRenderPassDescriptor()
        проход.colorAttachments[0].texture = текстура
        проход.colorAttachments[0].loadAction = .clear
        проход.colorAttachments[0].storeAction = .store
        проход.colorAttachments[0].clearColor = MTLClearColor(red: 24 / 255, green: 38 / 255, blue: 53 / 255, alpha: 1)
        проход.depthAttachment.texture = текстураГлубины
        проход.depthAttachment.loadAction = .clear
        проход.depthAttachment.storeAction = .dontCare
        проход.depthAttachment.clearDepth = 1
        guard let отрисовка = команда.makeRenderCommandEncoder(descriptor: проход)
        else { throw Отказ.устройство }
        отрисовка.setRenderPipelineState(конвейер)
        отрисовка.setDepthStencilState(глубина)
        отрисовка.setVertexBuffer(буфер, offset: 0, index: 0)
        отрисовка.drawPrimitives(type: .triangle, vertexStart: 0, vertexCount: вершины.count)
        отрисовка.endEncoding()
        return (текстура, команда)
    }

    private static let шейдер = """
    #include <metal_stdlib>
    using namespace metal;

    struct Varyings {
        float4 clip [[position]];
        float3 model;
    };

    vertex Varyings mesh_vertex(const device float4 *vertices [[buffer(0)]], uint index [[vertex_id]]) {
        const float3 p = vertices[index].xyz;
        const float3 yaw = float3(0.8f * p.x + 0.6f * p.z, p.y, -0.6f * p.x + 0.8f * p.z);
        const float3 q = float3(yaw.x, 0.92f * yaw.y - 0.39f * yaw.z, 0.39f * yaw.y + 0.92f * yaw.z);
        const float w = 3.2f + q.z;
        return {float4(1.95f * q.x, 2.6f * q.y, 0.5f * w + 0.25f * q.z, w), q};
    }

    fragment float4 mesh_fragment(Varyings in [[stage_in]]) {
        const float3 n = normalize(cross(dfdx(in.model), dfdy(in.model)));
        const float shade = 0.36f + 0.64f * abs(dot(n, normalize(float3(0.3f, 0.7f, -1.0f))));
        return float4(shade * float3(0.31f, 0.68f, 0.96f), 1.0f);
    }
    """
}
