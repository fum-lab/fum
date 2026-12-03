// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
import СоставSDK
@available(macOS 27.3, *)
extension КаталогAPI {
    mutating func подключитьОбщиеМодули(пропустить: Set<String>) {
        подключитьSDK(&self, пропустить: пропустить)
    }
}
#endif
