// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
import FUMSDK_A_C
import FUMSDK_C_D
import FUMSDK_D_G
import FUMSDK_G_M
import FUMSDK_M_S
import FUMSDK_S_T
import FUMSDK_T_z
@available(macOS 27.3, *)
extension КаталогAPI {
    mutating func подключитьОбщиеМодули() {
        var поставщик = ПоставщикSDK(приёмник: self)
        поставщик.подключитьA_C()
        поставщик.подключитьC_D()
        поставщик.подключитьD_G()
        поставщик.подключитьG_M()
        поставщик.подключитьM_S()
        поставщик.подключитьS_T()
        поставщик.подключитьT_z()
        self = поставщик.приёмник
    }
}
#endif
