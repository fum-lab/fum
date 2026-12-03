// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import GeoToolbox

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б6baf388ca95143c7907e4ac0_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("GeoToolbox.PlaceDescriptor.!=(PlaceDescriptor,PlaceDescriptor)", "Bool", "{ $0 != $1 } as @Sendable (PlaceDescriptor, PlaceDescriptor) -> Bool", { $0 != $1 } as @Sendable (PlaceDescriptor, PlaceDescriptor) -> Bool)
        добавить("GeoToolbox.PlaceDescriptor.==(PlaceDescriptor,PlaceDescriptor)", "Bool", "{ $0 == $1 } as @Sendable (PlaceDescriptor, PlaceDescriptor) -> Bool", { $0 == $1 } as @Sendable (PlaceDescriptor, PlaceDescriptor) -> Bool)
        добавить("GeoToolbox.PlaceDescriptor.PlaceRepresentation.!=(PlaceDescriptor.PlaceRepresentation,PlaceDescriptor.PlaceRepresentation)", "Bool", "{ $0 != $1 } as @Sendable (PlaceDescriptor.PlaceRepresentation, PlaceDescriptor.PlaceRepresentation) -> Bool", { $0 != $1 } as @Sendable (PlaceDescriptor.PlaceRepresentation, PlaceDescriptor.PlaceRepresentation) -> Bool)
        добавить("GeoToolbox.PlaceDescriptor.PlaceRepresentation.==(PlaceDescriptor.PlaceRepresentation,PlaceDescriptor.PlaceRepresentation)", "Bool", "{ $0 == $1 } as @Sendable (PlaceDescriptor.PlaceRepresentation, PlaceDescriptor.PlaceRepresentation) -> Bool", { $0 == $1 } as @Sendable (PlaceDescriptor.PlaceRepresentation, PlaceDescriptor.PlaceRepresentation) -> Bool)
        добавить("GeoToolbox.PlaceDescriptor.PlaceRepresentation.address(String)", "PlaceDescriptor.PlaceRepresentation", "{ PlaceDescriptor.PlaceRepresentation.address($0) } as @Sendable (String) -> PlaceDescriptor.PlaceRepresentation", { PlaceDescriptor.PlaceRepresentation.address($0) } as @Sendable (String) -> PlaceDescriptor.PlaceRepresentation)
        добавить("GeoToolbox.PlaceDescriptor.SupportingPlaceRepresentation.!=(PlaceDescriptor.SupportingPlaceRepresentation,PlaceDescriptor.SupportingPlaceRepresentation)", "Bool", "{ $0 != $1 } as @Sendable (PlaceDescriptor.SupportingPlaceRepresentation, PlaceDescriptor.SupportingPlaceRepresentation) -> Bool", { $0 != $1 } as @Sendable (PlaceDescriptor.SupportingPlaceRepresentation, PlaceDescriptor.SupportingPlaceRepresentation) -> Bool)
        добавить("GeoToolbox.PlaceDescriptor.SupportingPlaceRepresentation.==(PlaceDescriptor.SupportingPlaceRepresentation,PlaceDescriptor.SupportingPlaceRepresentation)", "Bool", "{ $0 == $1 } as @Sendable (PlaceDescriptor.SupportingPlaceRepresentation, PlaceDescriptor.SupportingPlaceRepresentation) -> Bool", { $0 == $1 } as @Sendable (PlaceDescriptor.SupportingPlaceRepresentation, PlaceDescriptor.SupportingPlaceRepresentation) -> Bool)
        добавить("GeoToolbox.PlaceDescriptor.SupportingPlaceRepresentation.serviceIdentifiers([String : String])", "PlaceDescriptor.SupportingPlaceRepresentation", "{ PlaceDescriptor.SupportingPlaceRepresentation.serviceIdentifiers($0) } as @Sendable ([String : String]) -> PlaceDescriptor.SupportingPlaceRepresentation", { PlaceDescriptor.SupportingPlaceRepresentation.serviceIdentifiers($0) } as @Sendable ([String : String]) -> PlaceDescriptor.SupportingPlaceRepresentation)
        добавить("GeoToolbox.PlaceDescriptor.address(PlaceDescriptor)", "String?", "{ $0.address } as @Sendable (PlaceDescriptor) -> String?", { $0.address } as @Sendable (PlaceDescriptor) -> String?)
        добавить("GeoToolbox.PlaceDescriptor.commonName(PlaceDescriptor)", "String?", "{ $0.commonName } as @Sendable (PlaceDescriptor) -> String?", { $0.commonName } as @Sendable (PlaceDescriptor) -> String?)
        добавить("GeoToolbox.PlaceDescriptor.description(PlaceDescriptor)", "String", "{ $0.description } as @Sendable (PlaceDescriptor) -> String", { $0.description } as @Sendable (PlaceDescriptor) -> String)
        добавить("GeoToolbox.PlaceDescriptor.init(representations:[PlaceDescriptor.PlaceRepresentation],commonName:String?,supportingRepresentations:[PlaceDescriptor.SupportingPlaceRepresentation])", "PlaceDescriptor", "{ PlaceDescriptor(representations: $0, commonName: $1, supportingRepresentations: $2) } as @Sendable ([PlaceDescriptor.PlaceRepresentation], String?, [PlaceDescriptor.SupportingPlaceRepresentation]) -> PlaceDescriptor", { PlaceDescriptor(representations: $0, commonName: $1, supportingRepresentations: $2) } as @Sendable ([PlaceDescriptor.PlaceRepresentation], String?, [PlaceDescriptor.SupportingPlaceRepresentation]) -> PlaceDescriptor)
        добавить("GeoToolbox.PlaceDescriptor.representations(PlaceDescriptor)", "[PlaceDescriptor.PlaceRepresentation]", "{ $0.representations } as @Sendable (PlaceDescriptor) -> [PlaceDescriptor.PlaceRepresentation]", { $0.representations } as @Sendable (PlaceDescriptor) -> [PlaceDescriptor.PlaceRepresentation])
        добавить("GeoToolbox.PlaceDescriptor.serviceIdentifier(PlaceDescriptor,String)", "String?", "{ $0.serviceIdentifier(for: $1) } as @Sendable (PlaceDescriptor, String) -> String?", { $0.serviceIdentifier(for: $1) } as @Sendable (PlaceDescriptor, String) -> String?)
        добавить("GeoToolbox.PlaceDescriptor.supportingRepresentations(PlaceDescriptor)", "[PlaceDescriptor.SupportingPlaceRepresentation]", "{ $0.supportingRepresentations } as @Sendable (PlaceDescriptor) -> [PlaceDescriptor.SupportingPlaceRepresentation]", { $0.supportingRepresentations } as @Sendable (PlaceDescriptor) -> [PlaceDescriptor.SupportingPlaceRepresentation])
    }
}
#endif
