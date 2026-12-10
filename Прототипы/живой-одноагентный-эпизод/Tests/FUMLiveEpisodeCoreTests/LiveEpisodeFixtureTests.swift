import XCTest

@testable import FUMLiveEpisodeCore

final class LiveEpisodeFixtureTests: XCTestCase {
  func testTwoVariantFixturePreservesProvenanceAndClosedTransition() throws {
    let result = try LiveEpisodeFixture.run()
    let state = result.state
    let checkpoint = try XCTUnwrap(state.model.commonCheckpoint)
    let selection = try XCTUnwrap(state.model.selection)

    XCTAssertEqual(state.model.variants.count, 2)
    XCTAssertEqual(
      Set(state.model.variants.map(\.proposal.parentCheckpointID)),
      Set([checkpoint.checkpointID])
    )
    XCTAssertEqual(Set(state.model.variants.map(\.proposal.variantID)), ["variant-a", "variant-b"])

    for variant in state.model.variants {
      XCTAssertNotNil(variant.responseEventID, variant.proposal.variantID)
      XCTAssertNotNil(variant.response, variant.proposal.variantID)
      XCTAssertNotNil(variant.intentEventID, variant.proposal.variantID)
      XCTAssertNotNil(variant.intent, variant.proposal.variantID)
      XCTAssertEqual(variant.verificationEventIDs.count, 1, variant.proposal.variantID)
      XCTAssertEqual(variant.verifications.map(\.status), [.passed], variant.proposal.variantID)
      XCTAssertTrue(
        variant.verifications.allSatisfy { !$0.evidence.evidenceSHA256.isEmpty },
        variant.proposal.variantID
      )
    }

    let selectedVariant = try XCTUnwrap(
      state.model.variants.first(where: {
        $0.proposal.variantID == selection.selectedVariantID
      })
    )
    XCTAssertEqual(selection.status, .selectedInModel)
    XCTAssertEqual(selection.consideredVariantIDs, ["variant-a", "variant-b"])
    XCTAssertEqual(selection.sourceResponseID, selectedVariant.response?.responseID)
    XCTAssertEqual(selection.sourceIntentID, selectedVariant.intent?.intent.intentID)
    XCTAssertEqual(
      Set(selection.basisVerificationIDs),
      Set(["verification-variant-a", "verification-variant-b"])
    )

    let transition = try XCTUnwrap(state.transition)
    XCTAssertEqual(transition.phase, .awaitingConfirmation)
    XCTAssertNil(transition.confirmation)
    XCTAssertNil(transition.authorization)
    XCTAssertNil(transition.preflight)
    XCTAssertNil(transition.execution)
    XCTAssertNil(transition.observation)
    XCTAssertNil(transition.verification)

    XCTAssertEqual(state.latestBudgetCheckpoint?.checkpoint.reason, .insufficientBudget)
    XCTAssertFalse(
      result.events.contains(where: { event in
        guard case .modelRequestRecorded(let request) = event.payload else { return false }
        return request.proposal.requestID == "request-variant-c"
      })
    )
  }

  func testComparisonRequiresSameInputAndPreservesRecordedCosts() throws {
    let fixture = try LiveEpisodeFixture.run()
    XCTAssertThrowsError(try fixture.state.compareRecordedVariants("variant-a", "variant-b"))
    let input = try XCTUnwrap(fixture.state.model.variants.first?.proposal)
    let events = fixture.events.prefix { event in
      if case .budgetCheckpointCreated = event.payload { return false }
      return true
    }.map { event -> LiveEpisodeEvent in
      let payload: LiveEpisodeEventPayload
      switch event.payload {
      case .modelRequestRecorded(let request) where request.proposal.variantID == "variant-b":
        let second = request.proposal
        payload = .modelRequestRecorded(.init(proposal: .init(
          requestID: second.requestID, variantID: second.variantID,
          parentCheckpointID: second.parentCheckpointID, inputObjectID: input.inputObjectID,
          inputSHA256: input.inputSHA256, disclosureClass: second.disclosureClass,
          purpose: second.purpose, reservation: second.reservation
        )))
      case .modelResponseRecorded(let response) where response.variantID == "variant-b":
        payload = .modelResponseRecorded(.init(
          responseID: response.responseID, requestID: response.requestID, variantID: response.variantID,
          providerIdentity: response.providerIdentity, status: response.status, output: response.output,
          outputSHA256: response.outputSHA256,
          charged: .init(calls: 1, inputTokens: 4, outputTokens: 5, wallClockMilliseconds: 200,
                         computeUnits: 120, moneyMicrounits: 0)
        ))
      default:
        return event
      }
      return .init(episodeID: event.episodeID, eventID: event.eventID, sequence: event.sequence, payload: payload)
    }
    let state = try LiveEpisodeReducer.replay(passport: fixture.passport, events: events)
    let comparison = try state.compareRecordedVariants("variant-a", "variant-b")
    XCTAssertEqual(comparison.inputSHA256, input.inputSHA256)
    XCTAssertEqual(comparison.moneyUnit, LiveMoneyUnit.none)
    XCTAssertEqual(comparison.first.charged.wallClockMilliseconds, 100)
    XCTAssertEqual(comparison.second.charged.wallClockMilliseconds, 200)
    XCTAssertEqual(comparison.second.charged.outputTokens, 5)
    XCTAssertFalse(comparison.sameResponse)
    XCTAssertEqual(state.events, events)
    XCTAssertNil(state.transition?.execution)
  }

  func testArchivedComparisonPreservesDifferentExecutors() throws {
    let first = try LiveEpisodeFixture.run()
    let provider = LiveProviderIdentity(providerID: "fum.fixture.model-only.v1",
      interfaceID: "fum.fixture.in-memory.v1", modelID: "fixture-model-other",
      runtimeID: "FUMLiveEpisodeFixture/2")
    let second = try LiveEpisodeFixture.run(provider: provider, episodeID: "episode-other-executor")
    let report = try first.state.compareRecordedVariants("variant-a", "variant-a", in: second.state)
    XCTAssertEqual(report.first.episodeID, first.passport.episodeID)
    XCTAssertEqual(report.second.episodeID, second.passport.episodeID)
    XCTAssertEqual(report.first.providerIdentity, first.passport.modelPolicy.providerIdentity)
    XCTAssertEqual(report.second.providerIdentity, provider)
    XCTAssertTrue(report.sameResponse)
    XCTAssertThrowsError(try first.state.compareRecordedVariants("variant-a", "variant-b", in: second.state))
  }

  func testFixtureReplaysAndRepeatsItsLastEventIdempotently() throws {
    let result = try LiveEpisodeFixture.run()

    let replayed = try LiveEpisodeReducer.replay(
      passport: result.passport,
      events: result.events
    )
    XCTAssertEqual(replayed, result.state)

    let last = try XCTUnwrap(result.events.last)
    let repeated = try LiveEpisodeReducer.applying(last, to: result.state)
    XCTAssertEqual(repeated, result.state)
  }

  func testLateConfirmationAdvancesOnlyTransitionAfterTerminalModelDecision() throws {
    let result = try LiveEpisodeFixture.run()
    let terminal = result.state
    let coordinates = try XCTUnwrap(terminal.transition?.declaration.coordinates)
    let confirmation = LiveEpisodeEvent(
      episodeID: terminal.passport.episodeID,
      eventID: "event-late-transition-confirmation",
      sequence: terminal.nextSequence,
      payload: .transitionUserConfirmed(
        LiveTransitionUserConfirmed(
          coordinates: coordinates,
          evidence: LiveEvidenceObject(
            evidenceID: "evidence-late-transition-confirmation",
            evidenceSHA256: "sha256:" + String(repeating: "c", count: 64)
          )
        )
      )
    )

    let confirmed = try LiveEpisodeReducer.applying(confirmation, to: terminal)

    XCTAssertTrue(confirmed.isTerminal)
    XCTAssertEqual(confirmed.transition?.phase, .transitionUserConfirmed)
    XCTAssertEqual(confirmed.model, terminal.model)
    XCTAssertEqual(confirmed.continuation, terminal.continuation)
    XCTAssertEqual(confirmed.latestBudgetCheckpoint, terminal.latestBudgetCheckpoint)
    XCTAssertEqual(confirmed.events, terminal.events + [confirmation])

    let proposal = try XCTUnwrap(terminal.latestBudgetCheckpoint?.checkpoint.proposal)
    let forbiddenModelEvent = LiveEpisodeEvent(
      episodeID: terminal.passport.episodeID,
      eventID: "event-model-after-terminal-decision",
      sequence: confirmed.nextSequence,
      payload: .modelRequestRecorded(LiveModelRequestRecorded(proposal: proposal))
    )
    XCTAssertThrowsError(
      try LiveEpisodeReducer.applying(forbiddenModelEvent, to: confirmed)
    ) { error in
      XCTAssertEqual(error as? LiveEpisodeError, .terminalEpisode)
    }
  }
}
