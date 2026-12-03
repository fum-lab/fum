// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import Foundation
import Hypervisor
@MainActor func часть8745(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Hypervisor.hv_cache_type_t.init(rawValue:UInt32)", { hv_cache_type_t(rawValue: $0) } as @Sendable (UInt32) -> hv_cache_type_t)
    } else {
        try обработать("Hypervisor.hv_cache_type_t.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Hypervisor.hv_cache_type_t.rawValue(hv_cache_type_t)", { $0.rawValue } as @Sendable (hv_cache_type_t) -> UInt32)
    } else {
        try обработать("Hypervisor.hv_cache_type_t.rawValue(hv_cache_type_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть8748(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Hypervisor.hv_exit_reason_t.init(rawValue:UInt32)", { hv_exit_reason_t(rawValue: $0) } as @Sendable (UInt32) -> hv_exit_reason_t)
    } else {
        try обработать("Hypervisor.hv_exit_reason_t.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Hypervisor.hv_exit_reason_t.rawValue(hv_exit_reason_t)", { $0.rawValue } as @Sendable (hv_exit_reason_t) -> UInt32)
    } else {
        try обработать("Hypervisor.hv_exit_reason_t.rawValue(hv_exit_reason_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть8751(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Hypervisor.hv_feature_reg_t.init(rawValue:UInt32)", { hv_feature_reg_t(rawValue: $0) } as @Sendable (UInt32) -> hv_feature_reg_t)
    } else {
        try обработать("Hypervisor.hv_feature_reg_t.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Hypervisor.hv_feature_reg_t.rawValue(hv_feature_reg_t)", { $0.rawValue } as @Sendable (hv_feature_reg_t) -> UInt32)
    } else {
        try обработать("Hypervisor.hv_feature_reg_t.rawValue(hv_feature_reg_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть8754(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Hypervisor.hv_gic_distributor_reg_t.init(rawValue:UInt16)", { hv_gic_distributor_reg_t(rawValue: $0) } as @Sendable (UInt16) -> hv_gic_distributor_reg_t)
    } else {
        try обработать("Hypervisor.hv_gic_distributor_reg_t.init(rawValue:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Hypervisor.hv_gic_distributor_reg_t.rawValue(hv_gic_distributor_reg_t)", { $0.rawValue } as @Sendable (hv_gic_distributor_reg_t) -> UInt16)
    } else {
        try обработать("Hypervisor.hv_gic_distributor_reg_t.rawValue(hv_gic_distributor_reg_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть8757(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Hypervisor.hv_gic_icc_reg_t.init(rawValue:UInt16)", { hv_gic_icc_reg_t(rawValue: $0) } as @Sendable (UInt16) -> hv_gic_icc_reg_t)
    } else {
        try обработать("Hypervisor.hv_gic_icc_reg_t.init(rawValue:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Hypervisor.hv_gic_icc_reg_t.rawValue(hv_gic_icc_reg_t)", { $0.rawValue } as @Sendable (hv_gic_icc_reg_t) -> UInt16)
    } else {
        try обработать("Hypervisor.hv_gic_icc_reg_t.rawValue(hv_gic_icc_reg_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть8760(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Hypervisor.hv_gic_ich_reg_t.init(rawValue:UInt16)", { hv_gic_ich_reg_t(rawValue: $0) } as @Sendable (UInt16) -> hv_gic_ich_reg_t)
    } else {
        try обработать("Hypervisor.hv_gic_ich_reg_t.init(rawValue:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Hypervisor.hv_gic_ich_reg_t.rawValue(hv_gic_ich_reg_t)", { $0.rawValue } as @Sendable (hv_gic_ich_reg_t) -> UInt16)
    } else {
        try обработать("Hypervisor.hv_gic_ich_reg_t.rawValue(hv_gic_ich_reg_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть8763(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Hypervisor.hv_gic_icv_reg_t.init(rawValue:UInt16)", { hv_gic_icv_reg_t(rawValue: $0) } as @Sendable (UInt16) -> hv_gic_icv_reg_t)
    } else {
        try обработать("Hypervisor.hv_gic_icv_reg_t.init(rawValue:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Hypervisor.hv_gic_icv_reg_t.rawValue(hv_gic_icv_reg_t)", { $0.rawValue } as @Sendable (hv_gic_icv_reg_t) -> UInt16)
    } else {
        try обработать("Hypervisor.hv_gic_icv_reg_t.rawValue(hv_gic_icv_reg_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть8766(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Hypervisor.hv_gic_intid_t.init(rawValue:UInt16)", { hv_gic_intid_t(rawValue: $0) } as @Sendable (UInt16) -> hv_gic_intid_t)
    } else {
        try обработать("Hypervisor.hv_gic_intid_t.init(rawValue:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Hypervisor.hv_gic_intid_t.rawValue(hv_gic_intid_t)", { $0.rawValue } as @Sendable (hv_gic_intid_t) -> UInt16)
    } else {
        try обработать("Hypervisor.hv_gic_intid_t.rawValue(hv_gic_intid_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть8769(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Hypervisor.hv_gic_msi_reg_t.init(rawValue:UInt16)", { hv_gic_msi_reg_t(rawValue: $0) } as @Sendable (UInt16) -> hv_gic_msi_reg_t)
    } else {
        try обработать("Hypervisor.hv_gic_msi_reg_t.init(rawValue:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Hypervisor.hv_gic_msi_reg_t.rawValue(hv_gic_msi_reg_t)", { $0.rawValue } as @Sendable (hv_gic_msi_reg_t) -> UInt16)
    } else {
        try обработать("Hypervisor.hv_gic_msi_reg_t.rawValue(hv_gic_msi_reg_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть8772(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Hypervisor.hv_gic_redistributor_reg_t.init(rawValue:UInt32)", { hv_gic_redistributor_reg_t(rawValue: $0) } as @Sendable (UInt32) -> hv_gic_redistributor_reg_t)
    } else {
        try обработать("Hypervisor.hv_gic_redistributor_reg_t.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Hypervisor.hv_gic_redistributor_reg_t.rawValue(hv_gic_redistributor_reg_t)", { $0.rawValue } as @Sendable (hv_gic_redistributor_reg_t) -> UInt32)
    } else {
        try обработать("Hypervisor.hv_gic_redistributor_reg_t.rawValue(hv_gic_redistributor_reg_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть8775(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Hypervisor.hv_interrupt_type_t.init(rawValue:UInt32)", { hv_interrupt_type_t(rawValue: $0) } as @Sendable (UInt32) -> hv_interrupt_type_t)
    } else {
        try обработать("Hypervisor.hv_interrupt_type_t.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Hypervisor.hv_interrupt_type_t.rawValue(hv_interrupt_type_t)", { $0.rawValue } as @Sendable (hv_interrupt_type_t) -> UInt32)
    } else {
        try обработать("Hypervisor.hv_interrupt_type_t.rawValue(hv_interrupt_type_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть8778(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Hypervisor.hv_ipa_granule_t.init(rawValue:UInt32)", { hv_ipa_granule_t(rawValue: $0) } as @Sendable (UInt32) -> hv_ipa_granule_t)
    } else {
        try обработать("Hypervisor.hv_ipa_granule_t.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Hypervisor.hv_ipa_granule_t.rawValue(hv_ipa_granule_t)", { $0.rawValue } as @Sendable (hv_ipa_granule_t) -> UInt32)
    } else {
        try обработать("Hypervisor.hv_ipa_granule_t.rawValue(hv_ipa_granule_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть8781(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Hypervisor.hv_reg_t.init(rawValue:UInt32)", { hv_reg_t(rawValue: $0) } as @Sendable (UInt32) -> hv_reg_t)
    } else {
        try обработать("Hypervisor.hv_reg_t.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Hypervisor.hv_reg_t.rawValue(hv_reg_t)", { $0.rawValue } as @Sendable (hv_reg_t) -> UInt32)
    } else {
        try обработать("Hypervisor.hv_reg_t.rawValue(hv_reg_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть8784(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Hypervisor.hv_simd_fp_reg_t.init(rawValue:UInt32)", { hv_simd_fp_reg_t(rawValue: $0) } as @Sendable (UInt32) -> hv_simd_fp_reg_t)
    } else {
        try обработать("Hypervisor.hv_simd_fp_reg_t.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Hypervisor.hv_simd_fp_reg_t.rawValue(hv_simd_fp_reg_t)", { $0.rawValue } as @Sendable (hv_simd_fp_reg_t) -> UInt32)
    } else {
        try обработать("Hypervisor.hv_simd_fp_reg_t.rawValue(hv_simd_fp_reg_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть8787(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Hypervisor.hv_sme_p_reg_t.init(rawValue:UInt32)", { hv_sme_p_reg_t(rawValue: $0) } as @Sendable (UInt32) -> hv_sme_p_reg_t)
    } else {
        try обработать("Hypervisor.hv_sme_p_reg_t.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Hypervisor.hv_sme_p_reg_t.rawValue(hv_sme_p_reg_t)", { $0.rawValue } as @Sendable (hv_sme_p_reg_t) -> UInt32)
    } else {
        try обработать("Hypervisor.hv_sme_p_reg_t.rawValue(hv_sme_p_reg_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть8790(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Hypervisor.hv_sme_z_reg_t.init(rawValue:UInt32)", { hv_sme_z_reg_t(rawValue: $0) } as @Sendable (UInt32) -> hv_sme_z_reg_t)
    } else {
        try обработать("Hypervisor.hv_sme_z_reg_t.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Hypervisor.hv_sme_z_reg_t.rawValue(hv_sme_z_reg_t)", { $0.rawValue } as @Sendable (hv_sme_z_reg_t) -> UInt32)
    } else {
        try обработать("Hypervisor.hv_sme_z_reg_t.rawValue(hv_sme_z_reg_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть8793(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Hypervisor.hv_sys_reg_t.init(rawValue:UInt16)", { hv_sys_reg_t(rawValue: $0) } as @Sendable (UInt16) -> hv_sys_reg_t)
    } else {
        try обработать("Hypervisor.hv_sys_reg_t.init(rawValue:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Hypervisor.hv_sys_reg_t.rawValue(hv_sys_reg_t)", { $0.rawValue } as @Sendable (hv_sys_reg_t) -> UInt16)
    } else {
        try обработать("Hypervisor.hv_sys_reg_t.rawValue(hv_sys_reg_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть8796(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Hypervisor.hv_tlbi_op_t.init(rawValue:UInt16)", { hv_tlbi_op_t(rawValue: $0) } as @Sendable (UInt16) -> hv_tlbi_op_t)
    } else {
        try обработать("Hypervisor.hv_tlbi_op_t.init(rawValue:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Hypervisor.hv_tlbi_op_t.rawValue(hv_tlbi_op_t)", { $0.rawValue } as @Sendable (hv_tlbi_op_t) -> UInt16)
    } else {
        try обработать("Hypervisor.hv_tlbi_op_t.rawValue(hv_tlbi_op_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
