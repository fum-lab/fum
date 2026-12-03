// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if compiler(>=6.4) && canImport(AccessoryAccess) && arch(arm64)
// Создано генератором фум-привязки из карточек API.
import Foundation
import Intents

extension КаталогAPI {
    @available(macOS 27.3, *)
    mutating func подключитьКодыIntents() {
        часть0()
    }

    @available(macOS 27.3, *)
    private mutating func часть0() {
        добавить("Intents.INAnswerCallIntentResponseCode.rawValue(INAnswerCallIntentResponseCode)", "Int", "{ $0.rawValue } as @Sendable (INAnswerCallIntentResponseCode) -> Int", { $0.rawValue } as @Sendable (INAnswerCallIntentResponseCode) -> Int)
        добавить("Intents.INBookRestaurantReservationIntentCode.rawValue(INBookRestaurantReservationIntentCode)", "Int", "{ $0.rawValue } as @Sendable (INBookRestaurantReservationIntentCode) -> Int", { $0.rawValue } as @Sendable (INBookRestaurantReservationIntentCode) -> Int)
        добавить("Intents.INCallAudioRoute.rawValue(INCallAudioRoute)", "Int", "{ $0.rawValue } as @Sendable (INCallAudioRoute) -> Int", { $0.rawValue } as @Sendable (INCallAudioRoute) -> Int)
        добавить("Intents.INCallCapability.rawValue(INCallCapability)", "Int", "{ $0.rawValue } as @Sendable (INCallCapability) -> Int", { $0.rawValue } as @Sendable (INCallCapability) -> Int)
        добавить("Intents.INCallCapabilityOptions.rawValue(INCallCapabilityOptions)", "UInt", "{ $0.rawValue } as @Sendable (INCallCapabilityOptions) -> UInt", { $0.rawValue } as @Sendable (INCallCapabilityOptions) -> UInt)
        добавить("Intents.INCallDestinationType.rawValue(INCallDestinationType)", "Int", "{ $0.rawValue } as @Sendable (INCallDestinationType) -> Int", { $0.rawValue } as @Sendable (INCallDestinationType) -> Int)
        добавить("Intents.INCallRecordType.rawValue(INCallRecordType)", "Int", "{ $0.rawValue } as @Sendable (INCallRecordType) -> Int", { $0.rawValue } as @Sendable (INCallRecordType) -> Int)
        добавить("Intents.INCallRecordTypeOptions.rawValue(INCallRecordTypeOptions)", "UInt", "{ $0.rawValue } as @Sendable (INCallRecordTypeOptions) -> UInt", { $0.rawValue } as @Sendable (INCallRecordTypeOptions) -> UInt)
        добавить("Intents.INEditMessageIntentResponseCode.rawValue(INEditMessageIntentResponseCode)", "Int", "{ $0.rawValue } as @Sendable (INEditMessageIntentResponseCode) -> Int", { $0.rawValue } as @Sendable (INEditMessageIntentResponseCode) -> Int)
        добавить("Intents.INFocusStatusAuthorizationStatus.rawValue(INFocusStatusAuthorizationStatus)", "Int", "{ $0.rawValue } as @Sendable (INFocusStatusAuthorizationStatus) -> Int", { $0.rawValue } as @Sendable (INFocusStatusAuthorizationStatus) -> Int)
        добавить("Intents.INGetAvailableRestaurantReservationBookingDefaultsIntentResponseCode.rawValue(INGetAvailableRestaurantReservationBookingDefaultsIntentResponseCode)", "Int", "{ $0.rawValue } as @Sendable (INGetAvailableRestaurantReservationBookingDefaultsIntentResponseCode) -> Int", { $0.rawValue } as @Sendable (INGetAvailableRestaurantReservationBookingDefaultsIntentResponseCode) -> Int)
        добавить("Intents.INGetAvailableRestaurantReservationBookingsIntentCode.rawValue(INGetAvailableRestaurantReservationBookingsIntentCode)", "Int", "{ $0.rawValue } as @Sendable (INGetAvailableRestaurantReservationBookingsIntentCode) -> Int", { $0.rawValue } as @Sendable (INGetAvailableRestaurantReservationBookingsIntentCode) -> Int)
        добавить("Intents.INGetReservationDetailsIntentResponseCode.rawValue(INGetReservationDetailsIntentResponseCode)", "Int", "{ $0.rawValue } as @Sendable (INGetReservationDetailsIntentResponseCode) -> Int", { $0.rawValue } as @Sendable (INGetReservationDetailsIntentResponseCode) -> Int)
        добавить("Intents.INGetRestaurantGuestIntentResponseCode.rawValue(INGetRestaurantGuestIntentResponseCode)", "Int", "{ $0.rawValue } as @Sendable (INGetRestaurantGuestIntentResponseCode) -> Int", { $0.rawValue } as @Sendable (INGetRestaurantGuestIntentResponseCode) -> Int)
        добавить("Intents.INGetUserCurrentRestaurantReservationBookingsIntentResponseCode.rawValue(INGetUserCurrentRestaurantReservationBookingsIntentResponseCode)", "Int", "{ $0.rawValue } as @Sendable (INGetUserCurrentRestaurantReservationBookingsIntentResponseCode) -> Int", { $0.rawValue } as @Sendable (INGetUserCurrentRestaurantReservationBookingsIntentResponseCode) -> Int)
        добавить("Intents.INHangUpCallIntentResponseCode.rawValue(INHangUpCallIntentResponseCode)", "Int", "{ $0.rawValue } as @Sendable (INHangUpCallIntentResponseCode) -> Int", { $0.rawValue } as @Sendable (INHangUpCallIntentResponseCode) -> Int)
        добавить("Intents.INIntentError.Code.rawValue(INIntentError.Code)", "Int", "{ $0.rawValue } as @Sendable (INIntentError.Code) -> Int", { $0.rawValue } as @Sendable (INIntentError.Code) -> Int)
        добавить("Intents.INIntentHandlingStatus.rawValue(INIntentHandlingStatus)", "Int", "{ $0.rawValue } as @Sendable (INIntentHandlingStatus) -> Int", { $0.rawValue } as @Sendable (INIntentHandlingStatus) -> Int)
        добавить("Intents.INInteractionDirection.rawValue(INInteractionDirection)", "Int", "{ $0.rawValue } as @Sendable (INInteractionDirection) -> Int", { $0.rawValue } as @Sendable (INInteractionDirection) -> Int)
        добавить("Intents.INMessageReactionType.rawValue(INMessageReactionType)", "Int", "{ $0.rawValue } as @Sendable (INMessageReactionType) -> Int", { $0.rawValue } as @Sendable (INMessageReactionType) -> Int)
        добавить("Intents.INOutgoingMessageType.rawValue(INOutgoingMessageType)", "Int", "{ $0.rawValue } as @Sendable (INOutgoingMessageType) -> Int", { $0.rawValue } as @Sendable (INOutgoingMessageType) -> Int)
        добавить("Intents.INPaymentMethodType.rawValue(INPaymentMethodType)", "Int", "{ $0.rawValue } as @Sendable (INPaymentMethodType) -> Int", { $0.rawValue } as @Sendable (INPaymentMethodType) -> Int)
        добавить("Intents.INPersonHandleLabel.rawValue(INPersonHandleLabel)", "String", "{ $0.rawValue } as @Sendable (INPersonHandleLabel) -> String", { $0.rawValue } as @Sendable (INPersonHandleLabel) -> String)
        добавить("Intents.INPersonHandleType.rawValue(INPersonHandleType)", "Int", "{ $0.rawValue } as @Sendable (INPersonHandleType) -> Int", { $0.rawValue } as @Sendable (INPersonHandleType) -> Int)
        добавить("Intents.INPersonRelationship.rawValue(INPersonRelationship)", "String", "{ $0.rawValue } as @Sendable (INPersonRelationship) -> String", { $0.rawValue } as @Sendable (INPersonRelationship) -> String)
        добавить("Intents.INPersonSuggestionType.rawValue(INPersonSuggestionType)", "Int", "{ $0.rawValue } as @Sendable (INPersonSuggestionType) -> Int", { $0.rawValue } as @Sendable (INPersonSuggestionType) -> Int)
        добавить("Intents.INRecurrenceFrequency.rawValue(INRecurrenceFrequency)", "Int", "{ $0.rawValue } as @Sendable (INRecurrenceFrequency) -> Int", { $0.rawValue } as @Sendable (INRecurrenceFrequency) -> Int)
        добавить("Intents.INReservationActionType.rawValue(INReservationActionType)", "Int", "{ $0.rawValue } as @Sendable (INReservationActionType) -> Int", { $0.rawValue } as @Sendable (INReservationActionType) -> Int)
        добавить("Intents.INReservationStatus.rawValue(INReservationStatus)", "Int", "{ $0.rawValue } as @Sendable (INReservationStatus) -> Int", { $0.rawValue } as @Sendable (INReservationStatus) -> Int)
        добавить("Intents.INRestaurantReservationUserBookingStatus.rawValue(INRestaurantReservationUserBookingStatus)", "UInt", "{ $0.rawValue } as @Sendable (INRestaurantReservationUserBookingStatus) -> UInt", { $0.rawValue } as @Sendable (INRestaurantReservationUserBookingStatus) -> UInt)
        добавить("Intents.INSendMessageIntentResponseCode.rawValue(INSendMessageIntentResponseCode)", "Int", "{ $0.rawValue } as @Sendable (INSendMessageIntentResponseCode) -> Int", { $0.rawValue } as @Sendable (INSendMessageIntentResponseCode) -> Int)
        добавить("Intents.INSendMessageRecipientUnsupportedReason.rawValue(INSendMessageRecipientUnsupportedReason)", "Int", "{ $0.rawValue } as @Sendable (INSendMessageRecipientUnsupportedReason) -> Int", { $0.rawValue } as @Sendable (INSendMessageRecipientUnsupportedReason) -> Int)
        добавить("Intents.INShareFocusStatusIntentResponseCode.rawValue(INShareFocusStatusIntentResponseCode)", "Int", "{ $0.rawValue } as @Sendable (INShareFocusStatusIntentResponseCode) -> Int", { $0.rawValue } as @Sendable (INShareFocusStatusIntentResponseCode) -> Int)
        добавить("Intents.INStartCallCallRecordToCallBackUnsupportedReason.rawValue(INStartCallCallRecordToCallBackUnsupportedReason)", "Int", "{ $0.rawValue } as @Sendable (INStartCallCallRecordToCallBackUnsupportedReason) -> Int", { $0.rawValue } as @Sendable (INStartCallCallRecordToCallBackUnsupportedReason) -> Int)
        добавить("Intents.INSticker.StickerType.rawValue(INSticker.StickerType)", "Int", "{ $0.rawValue } as @Sendable (INSticker.StickerType) -> Int", { $0.rawValue } as @Sendable (INSticker.StickerType) -> Int)
        добавить("Intents.INTicketedEventCategory.rawValue(INTicketedEventCategory)", "Int", "{ $0.rawValue } as @Sendable (INTicketedEventCategory) -> Int", { $0.rawValue } as @Sendable (INTicketedEventCategory) -> Int)
        добавить("Intents.INUnsendMessagesIntentResponseCode.rawValue(INUnsendMessagesIntentResponseCode)", "Int", "{ $0.rawValue } as @Sendable (INUnsendMessagesIntentResponseCode) -> Int", { $0.rawValue } as @Sendable (INUnsendMessagesIntentResponseCode) -> Int)
        добавить("Intents.INWorkoutNameIdentifier.rawValue(INWorkoutNameIdentifier)", "String", "{ $0.rawValue } as @Sendable (INWorkoutNameIdentifier) -> String", { $0.rawValue } as @Sendable (INWorkoutNameIdentifier) -> String)
    }
}
#endif
