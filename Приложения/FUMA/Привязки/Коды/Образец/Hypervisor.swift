// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Foundation
import Hypervisor

@MainActor func примерHypervisor(_ значения: inout [String: String]) {
    значения["Hypervisor.hv_cache_type_t.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in hv_cache_type_t(rawValue: n).rawValue }
    значения["Hypervisor.hv_exit_reason_t.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in hv_exit_reason_t(rawValue: n).rawValue }
    значения["Hypervisor.hv_feature_reg_t.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in hv_feature_reg_t(rawValue: n).rawValue }
    значения["Hypervisor.hv_gic_distributor_reg_t.init(rawValue:UInt16)"] = подобрать { (n: UInt16) -> UInt16? in hv_gic_distributor_reg_t(rawValue: n).rawValue }
    значения["Hypervisor.hv_gic_icc_reg_t.init(rawValue:UInt16)"] = подобрать { (n: UInt16) -> UInt16? in hv_gic_icc_reg_t(rawValue: n).rawValue }
    значения["Hypervisor.hv_gic_ich_reg_t.init(rawValue:UInt16)"] = подобрать { (n: UInt16) -> UInt16? in hv_gic_ich_reg_t(rawValue: n).rawValue }
    значения["Hypervisor.hv_gic_icv_reg_t.init(rawValue:UInt16)"] = подобрать { (n: UInt16) -> UInt16? in hv_gic_icv_reg_t(rawValue: n).rawValue }
    значения["Hypervisor.hv_gic_intid_t.init(rawValue:UInt16)"] = подобрать { (n: UInt16) -> UInt16? in hv_gic_intid_t(rawValue: n).rawValue }
    значения["Hypervisor.hv_gic_msi_reg_t.init(rawValue:UInt16)"] = подобрать { (n: UInt16) -> UInt16? in hv_gic_msi_reg_t(rawValue: n).rawValue }
    значения["Hypervisor.hv_gic_redistributor_reg_t.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in hv_gic_redistributor_reg_t(rawValue: n).rawValue }
    значения["Hypervisor.hv_interrupt_type_t.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in hv_interrupt_type_t(rawValue: n).rawValue }
    значения["Hypervisor.hv_ipa_granule_t.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in hv_ipa_granule_t(rawValue: n).rawValue }
    значения["Hypervisor.hv_reg_t.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in hv_reg_t(rawValue: n).rawValue }
    значения["Hypervisor.hv_simd_fp_reg_t.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in hv_simd_fp_reg_t(rawValue: n).rawValue }
    значения["Hypervisor.hv_sme_p_reg_t.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in hv_sme_p_reg_t(rawValue: n).rawValue }
    значения["Hypervisor.hv_sme_z_reg_t.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in hv_sme_z_reg_t(rawValue: n).rawValue }
    значения["Hypervisor.hv_sys_reg_t.init(rawValue:UInt16)"] = подобрать { (n: UInt16) -> UInt16? in hv_sys_reg_t(rawValue: n).rawValue }
    значения["Hypervisor.hv_tlbi_op_t.init(rawValue:UInt16)"] = подобрать { (n: UInt16) -> UInt16? in hv_tlbi_op_t(rawValue: n).rawValue }
}
