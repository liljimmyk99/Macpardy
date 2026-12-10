//
//  GameStateFinalTimerTests.swift
//  MacpardyTests
//
//  The Final Macpardy timer (#119): Final phases use their own length from
//  Settings, every other phase the question timer's.
//

import XCTest
@testable import Macpardy

@MainActor
final class GameStateFinalTimerTests: XCTestCase {

    private var defaults: UserDefaults!
    private let suiteName = "GameStateFinalTimerTests"

    /// States made by a test, so their run-loop timers are stopped afterwards.
    private var states: [GameState] = []

    override func setUp() {
        super.setUp()
        defaults = UserDefaults(suiteName: suiteName)
        defaults.removePersistentDomain(forName: suiteName)
    }

    override func tearDown() {
        for state in states {
            state.cancelResponse()
            state.timer.stop()
        }
        states = []
        defaults.removePersistentDomain(forName: suiteName)
        super.tearDown()
    }

    private func makeState(phase: GamePhase = .board) -> GameState {
        let state = GameState(
            rounds: [MacpardyBoard.sample],
            teams: [Team(name: "Red", score: 1000), Team(name: "Blue", score: 500)],
            phase: phase
        )
        state.settings = defaults
        states.append(state)
        return state
    }

    private func firstNormalQuestion() throws -> (Question, String) {
        try XCTUnwrap(
            MacpardyBoard.sample.categories.lazy
                .compactMap { category in
                    category.questions.first { !$0.isDailyDouble }.map { ($0, category.title) }
                }
                .first
        )
    }

    func testIsFinalCoversOnlyTheFinalPhases() {
        let final: Set<GamePhase> = [.finalMacpardyCategory, .finalMacpardyQuestion, .finalMacpardyAnswer]
        for phase in GamePhase.allCases {
            XCTAssertEqual(phase.isFinal, final.contains(phase), "\(phase)")
        }
    }

    func testEnteringFinalUsesTheDefaultFinalLength() {
        let state = makeState()
        state.showFinalMacpardy()
        XCTAssertEqual(state.timer.remainingTime, 30)
        state.revealFinalMacpardyQuestion()
        XCTAssertEqual(state.timer.remainingTime, 30)
    }

    func testCustomFinalLengthIsHonoured() {
        defaults.set(45, forKey: AppSettings.Key.finalTimerSeconds)
        let state = makeState()
        state.showFinalMacpardy()
        XCTAssertEqual(state.timer.remainingTime, 45)
        state.revealFinalMacpardyQuestion()
        XCTAssertEqual(state.timer.remainingTime, 45)
    }

    func testResetUsesFinalLengthInFinalAndQuestionLengthElsewhere() throws {
        defaults.set(20, forKey: AppSettings.Key.questionTimerSeconds)
        defaults.set(45, forKey: AppSettings.Key.finalTimerSeconds)
        let state = makeState()

        let (question, category) = try firstNormalQuestion()
        state.selectQuestion(question, categoryTitle: category)
        XCTAssertEqual(state.timer.remainingTime, 20)
        state.timer.addSeconds(5)
        state.resetTimer()
        XCTAssertEqual(state.timer.remainingTime, 20)

        state.showFinalMacpardy()
        state.revealFinalMacpardyQuestion()
        state.timer.addSeconds(-10)
        state.resetTimer()
        XCTAssertEqual(state.timer.remainingTime, 45)

        state.revealAnswer()
        state.resetTimer()
        XCTAssertEqual(state.timer.remainingTime, 45)
    }

    func testDailyDoubleUsesTheQuestionLength() throws {
        defaults.set(20, forKey: AppSettings.Key.questionTimerSeconds)
        defaults.set(45, forKey: AppSettings.Key.finalTimerSeconds)
        let state = makeState()
        let question = Question(value: 400, clue: "Clue", response: "Response", isDailyDouble: true)
        state.selectQuestion(question, categoryTitle: "Category")
        XCTAssertEqual(state.phase, .dailyDouble)
        let teamID = try XCTUnwrap(state.game.teams.first?.id)
        state.submitDailyDoubleWager(teamID: teamID, wager: 500)
        XCTAssertEqual(state.timer.remainingTime, 20)
    }

    func testRestoringAFinalGameUsesTheFinalLength() {
        defaults.set(20, forKey: AppSettings.Key.questionTimerSeconds)
        defaults.set(40, forKey: AppSettings.Key.finalTimerSeconds)
        let saved = makeState()
        saved.showFinalMacpardy()
        saved.revealFinalMacpardyQuestion()
        let snapshot = GameSnapshot(from: saved)

        let resumed = makeState(phase: .setup)
        resumed.restore(from: snapshot)
        XCTAssertEqual(resumed.phase, .finalMacpardyQuestion)
        XCTAssertEqual(resumed.timer.remainingTime, 40)
    }
}
