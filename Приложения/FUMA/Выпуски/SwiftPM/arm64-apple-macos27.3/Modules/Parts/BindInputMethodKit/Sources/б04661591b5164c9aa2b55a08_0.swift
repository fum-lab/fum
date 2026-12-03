// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import InputMethodKit

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б04661591b5164c9aa2b55a08_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("InputMethodKit.IMKCandidates.candidateFrame(IMKCandidates)", "Foundation.NSRect", "{ $0.candidateFrame() } as @MainActor @Sendable (IMKCandidates) -> Foundation.NSRect", { $0.candidateFrame() } as @MainActor @Sendable (IMKCandidates) -> Foundation.NSRect, главныйАктор: true)
        добавить("InputMethodKit.IMKCandidates.candidateIdentifier(IMKCandidates,Int)", "Int", "{ $0.candidateIdentifier(atLineNumber: $1) } as @MainActor @Sendable (IMKCandidates, Int) -> Int", { $0.candidateIdentifier(atLineNumber: $1) } as @MainActor @Sendable (IMKCandidates, Int) -> Int, главныйАктор: true)
        добавить("InputMethodKit.IMKCandidates.clearSelection(IMKCandidates)", "Void", "{ $0.clearSelection() } as @MainActor @Sendable (IMKCandidates) -> Void", { $0.clearSelection() } as @MainActor @Sendable (IMKCandidates) -> Void, главныйАктор: true)
        добавить("InputMethodKit.IMKCandidates.detachChild(IMKCandidates,Int)", "Void", "{ $0.detachChild($1) } as @MainActor @Sendable (IMKCandidates, Int) -> Void", { $0.detachChild($1) } as @MainActor @Sendable (IMKCandidates, Int) -> Void, главныйАктор: true)
        добавить("InputMethodKit.IMKCandidates.dismissesAutomatically(IMKCandidates)", "Bool", "{ $0.dismissesAutomatically() } as @MainActor @Sendable (IMKCandidates) -> Bool", { $0.dismissesAutomatically() } as @MainActor @Sendable (IMKCandidates) -> Bool, главныйАктор: true)
        добавить("InputMethodKit.IMKCandidates.hide(IMKCandidates)", "Void", "{ $0.hide() } as @MainActor @Sendable (IMKCandidates) -> Void", { $0.hide() } as @MainActor @Sendable (IMKCandidates) -> Void, главныйАктор: true)
        добавить("InputMethodKit.IMKCandidates.hideChild(IMKCandidates)", "Void", "{ $0.hideChild() } as @MainActor @Sendable (IMKCandidates) -> Void", { $0.hideChild() } as @MainActor @Sendable (IMKCandidates) -> Void, главныйАктор: true)
        добавить("InputMethodKit.IMKCandidates.isVisible(IMKCandidates)", "Bool", "{ $0.isVisible() } as @MainActor @Sendable (IMKCandidates) -> Bool", { $0.isVisible() } as @MainActor @Sendable (IMKCandidates) -> Bool, главныйАктор: true)
        добавить("InputMethodKit.IMKCandidates.lineNumberForCandidate(IMKCandidates,Int)", "Int", "{ $0.lineNumberForCandidate(withIdentifier: $1) } as @MainActor @Sendable (IMKCandidates, Int) -> Int", { $0.lineNumberForCandidate(withIdentifier: $1) } as @MainActor @Sendable (IMKCandidates, Int) -> Int, главныйАктор: true)
        добавить("InputMethodKit.IMKCandidates.panelType(IMKCandidates)", "IMKCandidatePanelType", "{ $0.panelType() } as @MainActor @Sendable (IMKCandidates) -> IMKCandidatePanelType", { $0.panelType() } as @MainActor @Sendable (IMKCandidates) -> IMKCandidatePanelType, главныйАктор: true)
        добавить("InputMethodKit.IMKCandidates.selectCandidate(IMKCandidates,Int)->Void", "Void", "{ $0.selectCandidate($1) } as @MainActor @Sendable (IMKCandidates, Int) -> Void", { $0.selectCandidate($1) } as @MainActor @Sendable (IMKCandidates, Int) -> Void, главныйАктор: true)
        добавить("InputMethodKit.IMKCandidates.selectCandidate(IMKCandidates,withIdentifier:Int)", "Bool", "{ $0.selectCandidate(withIdentifier: $1) } as @MainActor @Sendable (IMKCandidates, Int) -> Bool", { $0.selectCandidate(withIdentifier: $1) } as @MainActor @Sendable (IMKCandidates, Int) -> Bool, главныйАктор: true)
        добавить("InputMethodKit.IMKCandidates.selectedCandidate(IMKCandidates)", "Int", "{ $0.selectedCandidate() } as @MainActor @Sendable (IMKCandidates) -> Int", { $0.selectedCandidate() } as @MainActor @Sendable (IMKCandidates) -> Int, главныйАктор: true)
        добавить("InputMethodKit.IMKCandidates.selectedCandidateString(IMKCandidates)", "Foundation.NSAttributedString?", "{ $0.selectedCandidateString() } as @MainActor @Sendable (IMKCandidates) -> Foundation.NSAttributedString?", { $0.selectedCandidateString() } as @MainActor @Sendable (IMKCandidates) -> Foundation.NSAttributedString?, главныйАктор: true)
        добавить("InputMethodKit.IMKCandidates.setCandidateFrameTopLeft(IMKCandidates,Foundation.NSPoint)", "Void", "{ $0.setCandidateFrameTopLeft($1) } as @MainActor @Sendable (IMKCandidates, Foundation.NSPoint) -> Void", { $0.setCandidateFrameTopLeft($1) } as @MainActor @Sendable (IMKCandidates, Foundation.NSPoint) -> Void, главныйАктор: true)
        добавить("InputMethodKit.IMKCandidates.setDismissesAutomatically(IMKCandidates,Bool)", "Void", "{ $0.setDismissesAutomatically($1) } as @MainActor @Sendable (IMKCandidates, Bool) -> Void", { $0.setDismissesAutomatically($1) } as @MainActor @Sendable (IMKCandidates, Bool) -> Void, главныйАктор: true)
        добавить("InputMethodKit.IMKCandidates.setPanelType(IMKCandidates,IMKCandidatePanelType)", "Void", "{ $0.setPanelType($1) } as @MainActor @Sendable (IMKCandidates, IMKCandidatePanelType) -> Void", { $0.setPanelType($1) } as @MainActor @Sendable (IMKCandidates, IMKCandidatePanelType) -> Void, главныйАктор: true)
        добавить("InputMethodKit.IMKCandidates.show(IMKCandidates)", "Void", "{ $0.show() } as @MainActor @Sendable (IMKCandidates) -> Void", { $0.show() } as @MainActor @Sendable (IMKCandidates) -> Void, главныйАктор: true)
        добавить("InputMethodKit.IMKCandidates.show(IMKCandidates,IMKCandidatesLocationHint)", "Void", "{ $0.show($1) } as @MainActor @Sendable (IMKCandidates, IMKCandidatesLocationHint) -> Void", { $0.show($1) } as @MainActor @Sendable (IMKCandidates, IMKCandidatesLocationHint) -> Void, главныйАктор: true)
        добавить("InputMethodKit.IMKCandidates.showChild(IMKCandidates)", "Void", "{ $0.showChild() } as @MainActor @Sendable (IMKCandidates) -> Void", { $0.showChild() } as @MainActor @Sendable (IMKCandidates) -> Void, главныйАктор: true)
        добавить("InputMethodKit.IMKCandidates.update(IMKCandidates)", "Void", "{ $0.update() } as @MainActor @Sendable (IMKCandidates) -> Void", { $0.update() } as @MainActor @Sendable (IMKCandidates) -> Void, главныйАктор: true)
        добавить("InputMethodKit.IMKCandidatesOpacityAttributeName() get", "String", "{ InputMethodKit.IMKCandidatesOpacityAttributeName } as @Sendable () -> String", { InputMethodKit.IMKCandidatesOpacityAttributeName } as @Sendable () -> String)
        добавить("InputMethodKit.IMKCandidatesSendServerKeyEventFirst() get", "String", "{ InputMethodKit.IMKCandidatesSendServerKeyEventFirst } as @Sendable () -> String", { InputMethodKit.IMKCandidatesSendServerKeyEventFirst } as @Sendable () -> String)
        добавить("InputMethodKit.IMKControllerClass() get", "String", "{ InputMethodKit.IMKControllerClass } as @Sendable () -> String", { InputMethodKit.IMKControllerClass } as @Sendable () -> String)
        добавить("InputMethodKit.IMKDelegateClass() get", "String", "{ InputMethodKit.IMKDelegateClass } as @Sendable () -> String", { InputMethodKit.IMKDelegateClass } as @Sendable () -> String)
        добавить("InputMethodKit.IMKInputController.cancelComposition(IMKInputController)", "Void", "{ $0.cancelComposition() } as @MainActor @Sendable (IMKInputController) -> Void", { $0.cancelComposition() } as @MainActor @Sendable (IMKInputController) -> Void, главныйАктор: true)
        добавить("InputMethodKit.IMKInputController.hidePalettes(IMKInputController)", "Void", "{ $0.hidePalettes() } as @MainActor @Sendable (IMKInputController) -> Void", { $0.hidePalettes() } as @MainActor @Sendable (IMKInputController) -> Void, главныйАктор: true)
        добавить("InputMethodKit.IMKInputController.inputControllerWillClose(IMKInputController)", "Void", "{ $0.inputControllerWillClose() } as @MainActor @Sendable (IMKInputController) -> Void", { $0.inputControllerWillClose() } as @MainActor @Sendable (IMKInputController) -> Void, главныйАктор: true)
        добавить("InputMethodKit.IMKInputController.server(IMKInputController)", "IMKServer?", "{ $0.server() } as @MainActor @Sendable (IMKInputController) -> IMKServer?", { $0.server() } as @MainActor @Sendable (IMKInputController) -> IMKServer?, главныйАктор: true)
        добавить("InputMethodKit.IMKInputController.updateComposition(IMKInputController)", "Void", "{ $0.updateComposition() } as @MainActor @Sendable (IMKInputController) -> Void", { $0.updateComposition() } as @MainActor @Sendable (IMKInputController) -> Void, главныйАктор: true)
        добавить("InputMethodKit.IMKModeDictionary() get", "String", "{ InputMethodKit.IMKModeDictionary } as @Sendable () -> String", { InputMethodKit.IMKModeDictionary } as @Sendable () -> String)
        добавить("InputMethodKit.IMKServer.lastKeyEventWasDeadKey(IMKServer)", "Bool", "{ $0.lastKeyEventWasDeadKey() } as @MainActor @Sendable (IMKServer) -> Bool", { $0.lastKeyEventWasDeadKey() } as @MainActor @Sendable (IMKServer) -> Bool, главныйАктор: true)
        добавить("InputMethodKit.IMKServer.paletteWillTerminate(IMKServer)", "Bool", "{ $0.paletteWillTerminate() } as @MainActor @Sendable (IMKServer) -> Bool", { $0.paletteWillTerminate() } as @MainActor @Sendable (IMKServer) -> Bool, главныйАктор: true)
        добавить("InputMethodKit.kIMKAnnotation() get", "Int", "{ InputMethodKit.kIMKAnnotation } as @Sendable () -> Int", { InputMethodKit.kIMKAnnotation } as @Sendable () -> Int)
        добавить("InputMethodKit.kIMKCommandClientName() get", "String", "{ InputMethodKit.kIMKCommandClientName } as @Sendable () -> String", { InputMethodKit.kIMKCommandClientName } as @Sendable () -> String)
        добавить("InputMethodKit.kIMKCommandMenuItemName() get", "String", "{ InputMethodKit.kIMKCommandMenuItemName } as @Sendable () -> String", { InputMethodKit.kIMKCommandMenuItemName } as @Sendable () -> String)
        добавить("InputMethodKit.kIMKLocateCandidatesAboveHint() get", "Int", "{ InputMethodKit.kIMKLocateCandidatesAboveHint } as @Sendable () -> Int", { InputMethodKit.kIMKLocateCandidatesAboveHint } as @Sendable () -> Int)
        добавить("InputMethodKit.kIMKLocateCandidatesBelowHint() get", "Int", "{ InputMethodKit.kIMKLocateCandidatesBelowHint } as @Sendable () -> Int", { InputMethodKit.kIMKLocateCandidatesBelowHint } as @Sendable () -> Int)
        добавить("InputMethodKit.kIMKLocateCandidatesLeftHint() get", "Int", "{ InputMethodKit.kIMKLocateCandidatesLeftHint } as @Sendable () -> Int", { InputMethodKit.kIMKLocateCandidatesLeftHint } as @Sendable () -> Int)
        добавить("InputMethodKit.kIMKLocateCandidatesRightHint() get", "Int", "{ InputMethodKit.kIMKLocateCandidatesRightHint } as @Sendable () -> Int", { InputMethodKit.kIMKLocateCandidatesRightHint } as @Sendable () -> Int)
        добавить("InputMethodKit.kIMKMain() get", "Int", "{ InputMethodKit.kIMKMain } as @Sendable () -> Int", { InputMethodKit.kIMKMain } as @Sendable () -> Int)
        добавить("InputMethodKit.kIMKScrollingGridCandidatePanel() get", "Int", "{ InputMethodKit.kIMKScrollingGridCandidatePanel } as @Sendable () -> Int", { InputMethodKit.kIMKScrollingGridCandidatePanel } as @Sendable () -> Int)
        добавить("InputMethodKit.kIMKSingleColumnScrollingCandidatePanel() get", "Int", "{ InputMethodKit.kIMKSingleColumnScrollingCandidatePanel } as @Sendable () -> Int", { InputMethodKit.kIMKSingleColumnScrollingCandidatePanel } as @Sendable () -> Int)
        добавить("InputMethodKit.kIMKSingleRowSteppingCandidatePanel() get", "Int", "{ InputMethodKit.kIMKSingleRowSteppingCandidatePanel } as @Sendable () -> Int", { InputMethodKit.kIMKSingleRowSteppingCandidatePanel } as @Sendable () -> Int)
        добавить("InputMethodKit.kIMKSubList() get", "Int", "{ InputMethodKit.kIMKSubList } as @Sendable () -> Int", { InputMethodKit.kIMKSubList } as @Sendable () -> Int)
    }
}
#endif
