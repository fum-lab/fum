// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import Foundation
import PDFKit
@MainActor func часть11472(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "PDFKit.PDFAccessPermissions.allowsCommenting()", { PDFAccessPermissions.allowsCommenting } as @Sendable () -> PDFAccessPermissions)
    } else {
        try обработать("PDFKit.PDFAccessPermissions.allowsCommenting()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "PDFKit.PDFAccessPermissions.rawValue(PDFAccessPermissions)", { $0.rawValue } as @Sendable (PDFAccessPermissions) -> UInt)
    } else {
        try обработать("PDFKit.PDFAccessPermissions.rawValue(PDFAccessPermissions)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть11475(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "PDFKit.PDFAccessPermissions.init(rawValue:UInt)", { PDFAccessPermissions(rawValue: $0) } as @Sendable (UInt) -> PDFAccessPermissions?)
    } else {
        try обработать("PDFKit.PDFAccessPermissions.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "PDFKit.PDFAccessPermissions.rawValue(PDFAccessPermissions)", { $0.rawValue } as @Sendable (PDFAccessPermissions) -> UInt)
    } else {
        try обработать("PDFKit.PDFAccessPermissions.rawValue(PDFAccessPermissions)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть11478(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "PDFKit.PDFActionNamedName.find()", { PDFActionNamedName.find } as @Sendable () -> PDFActionNamedName)
    } else {
        try обработать("PDFKit.PDFActionNamedName.find()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "PDFKit.PDFActionNamedName.rawValue(PDFActionNamedName)", { $0.rawValue } as @Sendable (PDFActionNamedName) -> Int)
    } else {
        try обработать("PDFKit.PDFActionNamedName.rawValue(PDFActionNamedName)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть11481(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "PDFKit.PDFActionNamedName.init(rawValue:Int)", { PDFActionNamedName(rawValue: $0) } as @Sendable (Int) -> PDFActionNamedName?)
    } else {
        try обработать("PDFKit.PDFActionNamedName.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "PDFKit.PDFActionNamedName.rawValue(PDFActionNamedName)", { $0.rawValue } as @Sendable (PDFActionNamedName) -> Int)
    } else {
        try обработать("PDFKit.PDFActionNamedName.rawValue(PDFActionNamedName)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть11484(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "PDFKit.PDFAreaOfInterest.annotationArea()", { PDFAreaOfInterest.annotationArea } as @Sendable () -> PDFAreaOfInterest)
    } else {
        try обработать("PDFKit.PDFAreaOfInterest.annotationArea()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "PDFKit.PDFAreaOfInterest.rawValue(PDFAreaOfInterest)", { $0.rawValue } as @Sendable (PDFAreaOfInterest) -> Int)
    } else {
        try обработать("PDFKit.PDFAreaOfInterest.rawValue(PDFAreaOfInterest)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть11487(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "PDFKit.PDFAreaOfInterest.init(rawValue:Int)", { PDFAreaOfInterest(rawValue: $0) } as @Sendable (Int) -> PDFAreaOfInterest)
    } else {
        try обработать("PDFKit.PDFAreaOfInterest.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "PDFKit.PDFAreaOfInterest.rawValue(PDFAreaOfInterest)", { $0.rawValue } as @Sendable (PDFAreaOfInterest) -> Int)
    } else {
        try обработать("PDFKit.PDFAreaOfInterest.rawValue(PDFAreaOfInterest)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть11490(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "PDFKit.PDFBorderStyle.beveled()", { PDFBorderStyle.beveled } as @Sendable () -> PDFBorderStyle)
    } else {
        try обработать("PDFKit.PDFBorderStyle.beveled()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "PDFKit.PDFBorderStyle.rawValue(PDFBorderStyle)", { $0.rawValue } as @Sendable (PDFBorderStyle) -> Int)
    } else {
        try обработать("PDFKit.PDFBorderStyle.rawValue(PDFBorderStyle)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть11493(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "PDFKit.PDFBorderStyle.init(rawValue:Int)", { PDFBorderStyle(rawValue: $0) } as @Sendable (Int) -> PDFBorderStyle?)
    } else {
        try обработать("PDFKit.PDFBorderStyle.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "PDFKit.PDFBorderStyle.rawValue(PDFBorderStyle)", { $0.rawValue } as @Sendable (PDFBorderStyle) -> Int)
    } else {
        try обработать("PDFKit.PDFBorderStyle.rawValue(PDFBorderStyle)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть11496(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "PDFKit.PDFDisplayBox.artBox()", { PDFDisplayBox.artBox } as @Sendable () -> PDFDisplayBox)
    } else {
        try обработать("PDFKit.PDFDisplayBox.artBox()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "PDFKit.PDFDisplayBox.rawValue(PDFDisplayBox)", { $0.rawValue } as @Sendable (PDFDisplayBox) -> Int)
    } else {
        try обработать("PDFKit.PDFDisplayBox.rawValue(PDFDisplayBox)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть11499(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "PDFKit.PDFDisplayBox.init(rawValue:Int)", { PDFDisplayBox(rawValue: $0) } as @Sendable (Int) -> PDFDisplayBox?)
    } else {
        try обработать("PDFKit.PDFDisplayBox.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "PDFKit.PDFDisplayBox.rawValue(PDFDisplayBox)", { $0.rawValue } as @Sendable (PDFDisplayBox) -> Int)
    } else {
        try обработать("PDFKit.PDFDisplayBox.rawValue(PDFDisplayBox)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть11502(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "PDFKit.PDFDisplayDirection.horizontal()", { PDFDisplayDirection.horizontal } as @Sendable () -> PDFDisplayDirection)
    } else {
        try обработать("PDFKit.PDFDisplayDirection.horizontal()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "PDFKit.PDFDisplayDirection.rawValue(PDFDisplayDirection)", { $0.rawValue } as @Sendable (PDFDisplayDirection) -> Int)
    } else {
        try обработать("PDFKit.PDFDisplayDirection.rawValue(PDFDisplayDirection)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть11505(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "PDFKit.PDFDisplayDirection.init(rawValue:Int)", { PDFDisplayDirection(rawValue: $0) } as @Sendable (Int) -> PDFDisplayDirection?)
    } else {
        try обработать("PDFKit.PDFDisplayDirection.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "PDFKit.PDFDisplayDirection.rawValue(PDFDisplayDirection)", { $0.rawValue } as @Sendable (PDFDisplayDirection) -> Int)
    } else {
        try обработать("PDFKit.PDFDisplayDirection.rawValue(PDFDisplayDirection)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть11508(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "PDFKit.PDFDisplayMode.singlePage()", { PDFDisplayMode.singlePage } as @Sendable () -> PDFDisplayMode)
    } else {
        try обработать("PDFKit.PDFDisplayMode.singlePage()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "PDFKit.PDFDisplayMode.rawValue(PDFDisplayMode)", { $0.rawValue } as @Sendable (PDFDisplayMode) -> Int)
    } else {
        try обработать("PDFKit.PDFDisplayMode.rawValue(PDFDisplayMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть11511(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "PDFKit.PDFDisplayMode.init(rawValue:Int)", { PDFDisplayMode(rawValue: $0) } as @Sendable (Int) -> PDFDisplayMode?)
    } else {
        try обработать("PDFKit.PDFDisplayMode.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "PDFKit.PDFDisplayMode.rawValue(PDFDisplayMode)", { $0.rawValue } as @Sendable (PDFDisplayMode) -> Int)
    } else {
        try обработать("PDFKit.PDFDisplayMode.rawValue(PDFDisplayMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть11514(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "PDFKit.PDFDocumentPermissions.none()", { PDFDocumentPermissions.none } as @Sendable () -> PDFDocumentPermissions)
    } else {
        try обработать("PDFKit.PDFDocumentPermissions.none()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "PDFKit.PDFDocumentPermissions.rawValue(PDFDocumentPermissions)", { $0.rawValue } as @Sendable (PDFDocumentPermissions) -> Int)
    } else {
        try обработать("PDFKit.PDFDocumentPermissions.rawValue(PDFDocumentPermissions)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть11517(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "PDFKit.PDFDocumentPermissions.init(rawValue:Int)", { PDFDocumentPermissions(rawValue: $0) } as @Sendable (Int) -> PDFDocumentPermissions?)
    } else {
        try обработать("PDFKit.PDFDocumentPermissions.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "PDFKit.PDFDocumentPermissions.rawValue(PDFDocumentPermissions)", { $0.rawValue } as @Sendable (PDFDocumentPermissions) -> Int)
    } else {
        try обработать("PDFKit.PDFDocumentPermissions.rawValue(PDFDocumentPermissions)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть11520(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "PDFKit.PDFInterpolationQuality.high()", { PDFInterpolationQuality.high } as @Sendable () -> PDFInterpolationQuality)
    } else {
        try обработать("PDFKit.PDFInterpolationQuality.high()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "PDFKit.PDFInterpolationQuality.rawValue(PDFInterpolationQuality)", { $0.rawValue } as @Sendable (PDFInterpolationQuality) -> Int)
    } else {
        try обработать("PDFKit.PDFInterpolationQuality.rawValue(PDFInterpolationQuality)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть11523(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "PDFKit.PDFInterpolationQuality.init(rawValue:Int)", { PDFInterpolationQuality(rawValue: $0) } as @Sendable (Int) -> PDFInterpolationQuality?)
    } else {
        try обработать("PDFKit.PDFInterpolationQuality.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "PDFKit.PDFInterpolationQuality.rawValue(PDFInterpolationQuality)", { $0.rawValue } as @Sendable (PDFInterpolationQuality) -> Int)
    } else {
        try обработать("PDFKit.PDFInterpolationQuality.rawValue(PDFInterpolationQuality)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть11526(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "PDFKit.PDFLineStyle.circle()", { PDFLineStyle.circle } as @Sendable () -> PDFLineStyle)
    } else {
        try обработать("PDFKit.PDFLineStyle.circle()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "PDFKit.PDFLineStyle.rawValue(PDFLineStyle)", { $0.rawValue } as @Sendable (PDFLineStyle) -> Int)
    } else {
        try обработать("PDFKit.PDFLineStyle.rawValue(PDFLineStyle)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть11529(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "PDFKit.PDFLineStyle.init(rawValue:Int)", { PDFLineStyle(rawValue: $0) } as @Sendable (Int) -> PDFLineStyle?)
    } else {
        try обработать("PDFKit.PDFLineStyle.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "PDFKit.PDFLineStyle.rawValue(PDFLineStyle)", { $0.rawValue } as @Sendable (PDFLineStyle) -> Int)
    } else {
        try обработать("PDFKit.PDFLineStyle.rawValue(PDFLineStyle)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть11532(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "PDFKit.PDFMarkupType.highlight()", { PDFMarkupType.highlight } as @Sendable () -> PDFMarkupType)
    } else {
        try обработать("PDFKit.PDFMarkupType.highlight()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "PDFKit.PDFMarkupType.rawValue(PDFMarkupType)", { $0.rawValue } as @Sendable (PDFMarkupType) -> Int)
    } else {
        try обработать("PDFKit.PDFMarkupType.rawValue(PDFMarkupType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть11535(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "PDFKit.PDFMarkupType.init(rawValue:Int)", { PDFMarkupType(rawValue: $0) } as @Sendable (Int) -> PDFMarkupType?)
    } else {
        try обработать("PDFKit.PDFMarkupType.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "PDFKit.PDFMarkupType.rawValue(PDFMarkupType)", { $0.rawValue } as @Sendable (PDFMarkupType) -> Int)
    } else {
        try обработать("PDFKit.PDFMarkupType.rawValue(PDFMarkupType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть11538(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "PDFKit.PDFPrintScalingMode.pageScaleDownToFit()", { PDFPrintScalingMode.pageScaleDownToFit } as @Sendable () -> PDFPrintScalingMode)
    } else {
        try обработать("PDFKit.PDFPrintScalingMode.pageScaleDownToFit()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "PDFKit.PDFPrintScalingMode.rawValue(PDFPrintScalingMode)", { $0.rawValue } as @Sendable (PDFPrintScalingMode) -> Int)
    } else {
        try обработать("PDFKit.PDFPrintScalingMode.rawValue(PDFPrintScalingMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть11541(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "PDFKit.PDFPrintScalingMode.init(rawValue:Int)", { PDFPrintScalingMode(rawValue: $0) } as @Sendable (Int) -> PDFPrintScalingMode?)
    } else {
        try обработать("PDFKit.PDFPrintScalingMode.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "PDFKit.PDFPrintScalingMode.rawValue(PDFPrintScalingMode)", { $0.rawValue } as @Sendable (PDFPrintScalingMode) -> Int)
    } else {
        try обработать("PDFKit.PDFPrintScalingMode.rawValue(PDFPrintScalingMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть11544(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "PDFKit.PDFSelectionGranularity.character()", { PDFSelectionGranularity.character } as @Sendable () -> PDFSelectionGranularity)
    } else {
        try обработать("PDFKit.PDFSelectionGranularity.character()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "PDFKit.PDFSelectionGranularity.rawValue(PDFSelectionGranularity)", { $0.rawValue } as @Sendable (PDFSelectionGranularity) -> UInt)
    } else {
        try обработать("PDFKit.PDFSelectionGranularity.rawValue(PDFSelectionGranularity)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть11547(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "PDFKit.PDFSelectionGranularity.init(rawValue:UInt)", { PDFSelectionGranularity(rawValue: $0) } as @Sendable (UInt) -> PDFSelectionGranularity?)
    } else {
        try обработать("PDFKit.PDFSelectionGranularity.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "PDFKit.PDFSelectionGranularity.rawValue(PDFSelectionGranularity)", { $0.rawValue } as @Sendable (PDFSelectionGranularity) -> UInt)
    } else {
        try обработать("PDFKit.PDFSelectionGranularity.rawValue(PDFSelectionGranularity)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть11550(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "PDFKit.PDFTextAnnotationIconType.comment()", { PDFTextAnnotationIconType.comment } as @Sendable () -> PDFTextAnnotationIconType)
    } else {
        try обработать("PDFKit.PDFTextAnnotationIconType.comment()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "PDFKit.PDFTextAnnotationIconType.rawValue(PDFTextAnnotationIconType)", { $0.rawValue } as @Sendable (PDFTextAnnotationIconType) -> Int)
    } else {
        try обработать("PDFKit.PDFTextAnnotationIconType.rawValue(PDFTextAnnotationIconType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть11553(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "PDFKit.PDFTextAnnotationIconType.init(rawValue:Int)", { PDFTextAnnotationIconType(rawValue: $0) } as @Sendable (Int) -> PDFTextAnnotationIconType?)
    } else {
        try обработать("PDFKit.PDFTextAnnotationIconType.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "PDFKit.PDFTextAnnotationIconType.rawValue(PDFTextAnnotationIconType)", { $0.rawValue } as @Sendable (PDFTextAnnotationIconType) -> Int)
    } else {
        try обработать("PDFKit.PDFTextAnnotationIconType.rawValue(PDFTextAnnotationIconType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть11556(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "PDFKit.PDFWidgetCellState.mixedState()", { PDFWidgetCellState.mixedState } as @Sendable () -> PDFWidgetCellState)
    } else {
        try обработать("PDFKit.PDFWidgetCellState.mixedState()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "PDFKit.PDFWidgetCellState.rawValue(PDFWidgetCellState)", { $0.rawValue } as @Sendable (PDFWidgetCellState) -> Int)
    } else {
        try обработать("PDFKit.PDFWidgetCellState.rawValue(PDFWidgetCellState)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть11559(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "PDFKit.PDFWidgetCellState.init(rawValue:Int)", { PDFWidgetCellState(rawValue: $0) } as @Sendable (Int) -> PDFWidgetCellState?)
    } else {
        try обработать("PDFKit.PDFWidgetCellState.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "PDFKit.PDFWidgetCellState.rawValue(PDFWidgetCellState)", { $0.rawValue } as @Sendable (PDFWidgetCellState) -> Int)
    } else {
        try обработать("PDFKit.PDFWidgetCellState.rawValue(PDFWidgetCellState)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть11562(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "PDFKit.PDFWidgetControlType.checkBoxControl()", { PDFWidgetControlType.checkBoxControl } as @Sendable () -> PDFWidgetControlType)
    } else {
        try обработать("PDFKit.PDFWidgetControlType.checkBoxControl()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "PDFKit.PDFWidgetControlType.rawValue(PDFWidgetControlType)", { $0.rawValue } as @Sendable (PDFWidgetControlType) -> Int)
    } else {
        try обработать("PDFKit.PDFWidgetControlType.rawValue(PDFWidgetControlType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть11565(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "PDFKit.PDFWidgetControlType.init(rawValue:Int)", { PDFWidgetControlType(rawValue: $0) } as @Sendable (Int) -> PDFWidgetControlType?)
    } else {
        try обработать("PDFKit.PDFWidgetControlType.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "PDFKit.PDFWidgetControlType.rawValue(PDFWidgetControlType)", { $0.rawValue } as @Sendable (PDFWidgetControlType) -> Int)
    } else {
        try обработать("PDFKit.PDFWidgetControlType.rawValue(PDFWidgetControlType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
