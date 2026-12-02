// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import ObjectiveC

extension КаталогAPI {
    mutating func модуль560() {
        часть0()
        часть48()
    }

    private mutating func часть0() {
        добавить("ObjectiveC.NSIntegerMax() get", "Int", "{ ObjectiveC.NSIntegerMax } as @Sendable () -> Int", { ObjectiveC.NSIntegerMax } as @Sendable () -> Int)
        добавить("ObjectiveC.NSObject.!=(NSObject,NSObject)", "Bool", "{ $0 != $1 } as @MainActor @Sendable (NSObject, NSObject) -> Bool", { $0 != $1 } as @MainActor @Sendable (NSObject, NSObject) -> Bool, главныйАктор: true)
        добавить("ObjectiveC.NSObject.==(NSObject,NSObject)", "Bool", "{ $0 == $1 } as @MainActor @Sendable (NSObject, NSObject) -> Bool", { $0 == $1 } as @MainActor @Sendable (NSObject, NSObject) -> Bool, главныйАктор: true)
        добавить("ObjectiveC.NSObject.conforms(to:Protocol)", "Bool", "{ NSObject.conforms(to: $0) } as @MainActor @Sendable (Protocol) -> Bool", { NSObject.conforms(to: $0) } as @MainActor @Sendable (Protocol) -> Bool, главныйАктор: true)
        добавить("ObjectiveC.NSObject.debugDescription()", "String", "{ NSObject.debugDescription() } as @Sendable () -> String", { NSObject.debugDescription() } as @Sendable () -> String)
        добавить("ObjectiveC.NSObject.description()", "String", "{ NSObject.description() } as @Sendable () -> String", { NSObject.description() } as @Sendable () -> String)
        добавить("ObjectiveC.NSObject.hash()", "Int", "{ NSObject.hash() } as @Sendable () -> Int", { NSObject.hash() } as @Sendable () -> Int)
        добавить("ObjectiveC.NSObject.hashValue(NSObject)", "Int", "{ $0.hashValue } as @MainActor @Sendable (NSObject) -> Int", { $0.hashValue } as @MainActor @Sendable (NSObject) -> Int, главныйАктор: true)
        добавить("ObjectiveC.NSObject.init()", "NSObject", "{ NSObject() } as @MainActor @Sendable () -> NSObject", { NSObject() } as @MainActor @Sendable () -> NSObject, главныйАктор: true)
        добавить("ObjectiveC.NSObject.initialize()", "Void", "{ NSObject.initialize() } as @Sendable () -> Void", { NSObject.initialize() } as @Sendable () -> Void)
        добавить("ObjectiveC.NSObject.load()", "Void", "{ NSObject.load() } as @Sendable () -> Void", { NSObject.load() } as @Sendable () -> Void)
        добавить("ObjectiveC.NS_ENFORCE_NSOBJECT_DESIGNATED_INITIALIZER() get", "Int32", "{ ObjectiveC.NS_ENFORCE_NSOBJECT_DESIGNATED_INITIALIZER } as @Sendable () -> Int32", { ObjectiveC.NS_ENFORCE_NSOBJECT_DESIGNATED_INITIALIZER } as @Sendable () -> Int32)
        добавить("ObjectiveC.NXHashTablePrototype.style(NXHashTablePrototype)", "Int32", "{ $0.style } as @Sendable (NXHashTablePrototype) -> Int32", { $0.style } as @Sendable (NXHashTablePrototype) -> Int32)
        добавить("ObjectiveC.OBJC_ADDLOADIMAGEFUNC_DEFINED() get", "Int32", "{ ObjectiveC.OBJC_ADDLOADIMAGEFUNC_DEFINED } as @Sendable () -> Int32", { ObjectiveC.OBJC_ADDLOADIMAGEFUNC_DEFINED } as @Sendable () -> Int32)
        добавить("ObjectiveC.OBJC_API_VERSION() get", "Int32", "{ ObjectiveC.OBJC_API_VERSION } as @Sendable () -> Int32", { ObjectiveC.OBJC_API_VERSION } as @Sendable () -> Int32)
        добавить("ObjectiveC.OBJC_BOOL_IS_BOOL() get", "Int32", "{ ObjectiveC.OBJC_BOOL_IS_BOOL } as @Sendable () -> Int32", { ObjectiveC.OBJC_BOOL_IS_BOOL } as @Sendable () -> Int32)
        добавить("ObjectiveC.OBJC_CLEAR_RESIDENT_STACK() get", "Int", "{ ObjectiveC.OBJC_CLEAR_RESIDENT_STACK } as @Sendable () -> Int", { ObjectiveC.OBJC_CLEAR_RESIDENT_STACK } as @Sendable () -> Int)
        добавить("ObjectiveC.OBJC_COLLECT_IF_NEEDED() get", "Int", "{ ObjectiveC.OBJC_COLLECT_IF_NEEDED } as @Sendable () -> Int", { ObjectiveC.OBJC_COLLECT_IF_NEEDED } as @Sendable () -> Int)
        добавить("ObjectiveC.OBJC_EXHAUSTIVE_COLLECTION() get", "Int", "{ ObjectiveC.OBJC_EXHAUSTIVE_COLLECTION } as @Sendable () -> Int", { ObjectiveC.OBJC_EXHAUSTIVE_COLLECTION } as @Sendable () -> Int)
        добавить("ObjectiveC.OBJC_FULL_COLLECTION() get", "Int", "{ ObjectiveC.OBJC_FULL_COLLECTION } as @Sendable () -> Int", { ObjectiveC.OBJC_FULL_COLLECTION } as @Sendable () -> Int)
        добавить("ObjectiveC.OBJC_GENERATIONAL_COLLECTION() get", "Int", "{ ObjectiveC.OBJC_GENERATIONAL_COLLECTION } as @Sendable () -> Int", { ObjectiveC.OBJC_GENERATIONAL_COLLECTION } as @Sendable () -> Int)
        добавить("ObjectiveC.OBJC_GETCLASSHOOK_DEFINED() get", "Int32", "{ ObjectiveC.OBJC_GETCLASSHOOK_DEFINED } as @Sendable () -> Int32", { ObjectiveC.OBJC_GETCLASSHOOK_DEFINED } as @Sendable () -> Int32)
        добавить("ObjectiveC.OBJC_NO_GC() get", "Int32", "{ ObjectiveC.OBJC_NO_GC } as @Sendable () -> Int32", { ObjectiveC.OBJC_NO_GC } as @Sendable () -> Int32)
        добавить("ObjectiveC.OBJC_OLD_DISPATCH_PROTOTYPES() get", "Int32", "{ ObjectiveC.OBJC_OLD_DISPATCH_PROTOTYPES } as @Sendable () -> Int32", { ObjectiveC.OBJC_OLD_DISPATCH_PROTOTYPES } as @Sendable () -> Int32)
        добавить("ObjectiveC.OBJC_RATIO_COLLECTION() get", "Int", "{ ObjectiveC.OBJC_RATIO_COLLECTION } as @Sendable () -> Int", { ObjectiveC.OBJC_RATIO_COLLECTION } as @Sendable () -> Int)
        добавить("ObjectiveC.OBJC_REALIZECLASSFROMSWIFT_DEFINED() get", "Int32", "{ ObjectiveC.OBJC_REALIZECLASSFROMSWIFT_DEFINED } as @Sendable () -> Int32", { ObjectiveC.OBJC_REALIZECLASSFROMSWIFT_DEFINED } as @Sendable () -> Int32)
        добавить("ObjectiveC.OBJC_SETHOOK_LAZYCLASSNAMER_DEFINED() get", "Int32", "{ ObjectiveC.OBJC_SETHOOK_LAZYCLASSNAMER_DEFINED } as @Sendable () -> Int32", { ObjectiveC.OBJC_SETHOOK_LAZYCLASSNAMER_DEFINED } as @Sendable () -> Int32)
        добавить("ObjectiveC.OBJC_SYNC_NOT_OWNING_THREAD_ERROR() get", "Int", "{ ObjectiveC.OBJC_SYNC_NOT_OWNING_THREAD_ERROR } as @Sendable () -> Int", { ObjectiveC.OBJC_SYNC_NOT_OWNING_THREAD_ERROR } as @Sendable () -> Int)
        добавить("ObjectiveC.OBJC_SYNC_SUCCESS() get", "Int", "{ ObjectiveC.OBJC_SYNC_SUCCESS } as @Sendable () -> Int", { ObjectiveC.OBJC_SYNC_SUCCESS } as @Sendable () -> Int)
        добавить("ObjectiveC.OBJC_WAIT_UNTIL_DONE() get", "Int", "{ ObjectiveC.OBJC_WAIT_UNTIL_DONE } as @Sendable () -> Int", { ObjectiveC.OBJC_WAIT_UNTIL_DONE } as @Sendable () -> Int)
        добавить("ObjectiveC.ObjCBool.boolValue(ObjCBool)", "Bool", "{ $0.boolValue } as @Sendable (ObjCBool) -> Bool", { $0.boolValue } as @Sendable (ObjCBool) -> Bool)
        добавить("ObjectiveC.ObjCBool.description(ObjCBool)", "String", "{ $0.description } as @Sendable (ObjCBool) -> String", { $0.description } as @Sendable (ObjCBool) -> String)
        добавить("ObjectiveC.ObjCBool.init(Bool)", "ObjCBool", "{ ObjCBool($0) } as @Sendable (Bool) -> ObjCBool", { ObjCBool($0) } as @Sendable (Bool) -> ObjCBool)
        добавить("ObjectiveC.ObjCBool.init(booleanLiteral:Bool)", "ObjCBool", "{ ObjCBool(booleanLiteral: $0) } as @Sendable (Bool) -> ObjCBool", { ObjCBool(booleanLiteral: $0) } as @Sendable (Bool) -> ObjCBool)
        добавить("ObjectiveC.ObjCClassList.makeIterator(ObjCClassList)", "ObjCClassList.Iterator", "{ $0.makeIterator() } as @MainActor @Sendable (ObjCClassList) -> ObjCClassList.Iterator", { $0.makeIterator() } as @MainActor @Sendable (ObjCClassList) -> ObjCClassList.Iterator, главныйАктор: true)
        добавить("ObjectiveC.ObjCClassList.underestimatedCount(ObjCClassList)", "Int", "{ $0.underestimatedCount } as @MainActor @Sendable (ObjCClassList) -> Int", { $0.underestimatedCount } as @MainActor @Sendable (ObjCClassList) -> Int, главныйАктор: true)
        добавить("ObjectiveC.ObjCEnumerationImage.dynamicClasses()", "ObjCEnumerationImage", "{ ObjCEnumerationImage.dynamicClasses } as @MainActor @Sendable () -> ObjCEnumerationImage", { ObjCEnumerationImage.dynamicClasses } as @MainActor @Sendable () -> ObjCEnumerationImage, главныйАктор: true)
        добавить("ObjectiveC.Selector.!=(Selector,Selector)", "Bool", "{ $0 != $1 } as @Sendable (Selector, Selector) -> Bool", { $0 != $1 } as @Sendable (Selector, Selector) -> Bool)
        добавить("ObjectiveC.Selector.==(Selector,Selector)", "Bool", "{ $0 == $1 } as @Sendable (Selector, Selector) -> Bool", { $0 == $1 } as @Sendable (Selector, Selector) -> Bool)
        добавить("ObjectiveC.Selector.description(Selector)", "String", "{ $0.description } as @Sendable (Selector) -> String", { $0.description } as @Sendable (Selector) -> String)
        добавить("ObjectiveC.Selector.hashValue(Selector)", "Int", "{ $0.hashValue } as @Sendable (Selector) -> Int", { $0.hashValue } as @Sendable (Selector) -> Int)
        добавить("ObjectiveC.Selector.init(String)", "Selector", "{ Selector($0) } as @Sendable (String) -> Selector", { Selector($0) } as @Sendable (String) -> Selector)
        добавить("ObjectiveC.Selector.init(stringLiteral:String)", "Selector", "{ Selector(stringLiteral: $0) } as @Sendable (String) -> Selector", { Selector(stringLiteral: $0) } as @Sendable (String) -> Selector)
        добавить("ObjectiveC.objc_AssociationPolicy.!=(objc_AssociationPolicy,objc_AssociationPolicy)", "Bool", "{ $0 != $1 } as @Sendable (objc_AssociationPolicy, objc_AssociationPolicy) -> Bool", { $0 != $1 } as @Sendable (objc_AssociationPolicy, objc_AssociationPolicy) -> Bool)
        добавить("ObjectiveC.objc_AssociationPolicy.OBJC_ASSOCIATION_ASSIGN()", "objc_AssociationPolicy", "{ objc_AssociationPolicy.OBJC_ASSOCIATION_ASSIGN } as @Sendable () -> objc_AssociationPolicy", { objc_AssociationPolicy.OBJC_ASSOCIATION_ASSIGN } as @Sendable () -> objc_AssociationPolicy)
        добавить("ObjectiveC.objc_AssociationPolicy.OBJC_ASSOCIATION_COPY()", "objc_AssociationPolicy", "{ objc_AssociationPolicy.OBJC_ASSOCIATION_COPY } as @Sendable () -> objc_AssociationPolicy", { objc_AssociationPolicy.OBJC_ASSOCIATION_COPY } as @Sendable () -> objc_AssociationPolicy)
        добавить("ObjectiveC.objc_AssociationPolicy.OBJC_ASSOCIATION_COPY_NONATOMIC()", "objc_AssociationPolicy", "{ objc_AssociationPolicy.OBJC_ASSOCIATION_COPY_NONATOMIC } as @Sendable () -> objc_AssociationPolicy", { objc_AssociationPolicy.OBJC_ASSOCIATION_COPY_NONATOMIC } as @Sendable () -> objc_AssociationPolicy)
        добавить("ObjectiveC.objc_AssociationPolicy.OBJC_ASSOCIATION_RETAIN()", "objc_AssociationPolicy", "{ objc_AssociationPolicy.OBJC_ASSOCIATION_RETAIN } as @Sendable () -> objc_AssociationPolicy", { objc_AssociationPolicy.OBJC_ASSOCIATION_RETAIN } as @Sendable () -> objc_AssociationPolicy)
    }

    private mutating func часть48() {
        добавить("ObjectiveC.objc_AssociationPolicy.OBJC_ASSOCIATION_RETAIN_NONATOMIC()", "objc_AssociationPolicy", "{ objc_AssociationPolicy.OBJC_ASSOCIATION_RETAIN_NONATOMIC } as @Sendable () -> objc_AssociationPolicy", { objc_AssociationPolicy.OBJC_ASSOCIATION_RETAIN_NONATOMIC } as @Sendable () -> objc_AssociationPolicy)
        добавить("ObjectiveC.objc_AssociationPolicy.hashValue(objc_AssociationPolicy)", "Int", "{ $0.hashValue } as @Sendable (objc_AssociationPolicy) -> Int", { $0.hashValue } as @Sendable (objc_AssociationPolicy) -> Int)
        добавить("ObjectiveC.objc_AssociationPolicy.init(rawValue:UInt)", "objc_AssociationPolicy?", "{ objc_AssociationPolicy(rawValue: $0) } as @Sendable (UInt) -> objc_AssociationPolicy?", { objc_AssociationPolicy(rawValue: $0) } as @Sendable (UInt) -> objc_AssociationPolicy?)
        добавить("ObjectiveC.objc_end_catch()", "Void", "ObjectiveC.objc_end_catch as @Sendable () -> Void", ObjectiveC.objc_end_catch as @Sendable () -> Void)
        добавить("ObjectiveC.objc_method_description.init()", "objc_method_description", "{ objc_method_description() } as @MainActor @Sendable () -> objc_method_description", { objc_method_description() } as @MainActor @Sendable () -> objc_method_description, главныйАктор: true)
        добавить("ObjectiveC.objc_method_description.name(objc_method_description)", "Selector?", "{ $0.name } as @MainActor @Sendable (objc_method_description) -> Selector?", { $0.name } as @MainActor @Sendable (objc_method_description) -> Selector?, главныйАктор: true)
        добавить("ObjectiveC.objc_registerProtocol(Protocol)", "Void", "ObjectiveC.objc_registerProtocol as @MainActor @Sendable (Protocol) -> Void", ObjectiveC.objc_registerProtocol as @MainActor @Sendable (Protocol) -> Void, главныйАктор: true)
        добавить("ObjectiveC.objc_removeExceptionHandler(UInt)", "Void", "ObjectiveC.objc_removeExceptionHandler as @Sendable (UInt) -> Void", ObjectiveC.objc_removeExceptionHandler as @Sendable (UInt) -> Void)
        добавить("ObjectiveC.protocol_addProtocol(Protocol,Protocol)", "Void", "ObjectiveC.protocol_addProtocol as @MainActor @Sendable (Protocol, Protocol) -> Void", ObjectiveC.protocol_addProtocol as @MainActor @Sendable (Protocol, Protocol) -> Void, главныйАктор: true)
        добавить("ObjectiveC.protocol_conformsToProtocol(Protocol?,Protocol?)", "Bool", "ObjectiveC.protocol_conformsToProtocol as @MainActor @Sendable (Protocol?, Protocol?) -> Bool", ObjectiveC.protocol_conformsToProtocol as @MainActor @Sendable (Protocol?, Protocol?) -> Bool, главныйАктор: true)
        добавить("ObjectiveC.protocol_getMethodDescription(Protocol,Selector,Bool,Bool)", "objc_method_description", "ObjectiveC.protocol_getMethodDescription as @MainActor @Sendable (Protocol, Selector, Bool, Bool) -> objc_method_description", ObjectiveC.protocol_getMethodDescription as @MainActor @Sendable (Protocol, Selector, Bool, Bool) -> objc_method_description, главныйАктор: true)
        добавить("ObjectiveC.protocol_isEqual(Protocol?,Protocol?)", "Bool", "ObjectiveC.protocol_isEqual as @MainActor @Sendable (Protocol?, Protocol?) -> Bool", ObjectiveC.protocol_isEqual as @MainActor @Sendable (Protocol?, Protocol?) -> Bool, главныйАктор: true)
        добавить("ObjectiveC.sel_isEqual(Selector,Selector)", "Bool", "ObjectiveC.sel_isEqual as @Sendable (Selector, Selector) -> Bool", ObjectiveC.sel_isEqual as @Sendable (Selector, Selector) -> Bool)
        добавить("ObjectiveC.sel_isMapped(Selector)", "Bool", "ObjectiveC.sel_isMapped as @Sendable (Selector) -> Bool", ObjectiveC.sel_isMapped as @Sendable (Selector) -> Bool)
    }
}
