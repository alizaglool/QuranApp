//
//  RecitationPositionTrackerTests.swift
//  QuranAppTests
//
//  Created by Ali Zaghloul on 07/12/2026.
//

import XCTest
@testable import QuranApp

final class RecitationPositionTrackerTests: XCTestCase {

    // MARK: - Forward Tracking

    func testFollowsRecitationWordByWord() {
        let targets = makeTargets(wordCount: 10)
        var tracker = RecitationPositionTracker(targets: targets)
        feed(words: 0...0, of: targets, into: &tracker)
        XCTAssertFalse(tracker.isLocked)
        feed(words: 1...6, of: targets, into: &tracker)
        XCTAssertTrue(tracker.isLocked)
        XCTAssertEqual(tracker.currentTargetIndex, 6)
        XCTAssertEqual(tracker.currentPosition, RecitationPosition(ayah: 2, wordIndex: 1))
    }

    func testIgnoresSpeechThatIsNotInTheText() {
        let targets = makeTargets(wordCount: 10)
        var tracker = RecitationPositionTracker(targets: targets)
        [200, 201, 202, 203, 204].forEach { tracker.feed($0) }
        feed(words: 0...3, of: targets, into: &tracker)
        XCTAssertEqual(tracker.currentTargetIndex, 3)
    }

    func testStartsFromTheChosenWordOnly() {
        let targets = makeTargets(wordCount: 10)
        var tracker = RecitationPositionTracker(targets: targets, startTargetIndex: 5)
        feed(words: 0...3, of: targets, into: &tracker)
        XCTAssertFalse(tracker.isLocked)
        XCTAssertEqual(tracker.currentTargetIndex, 5)
        feed(words: 5...7, of: targets, into: &tracker)
        XCTAssertEqual(tracker.currentTargetIndex, 7)
    }

    func testToleratesSubstitutionInsertionAndDeletion() {
        let targets = makeTargets(wordCount: 10)
        var tracker = RecitationPositionTracker(targets: targets)
        feed(words: 0...2, of: targets, into: &tracker)
        [10, 99, 12].forEach { tracker.feed($0) }
        [13, 98, 14, 15].forEach { tracker.feed($0) }
        [16, 18].forEach { tracker.feed($0) }
        feed(words: 6...6, of: targets, into: &tracker)
        XCTAssertEqual(tracker.currentTargetIndex, 6)
    }

    // MARK: - Repeats and Jumps

    func testRepeatedWordHoldsThePosition() {
        let targets = makeTargets(wordCount: 10)
        var tracker = RecitationPositionTracker(targets: targets)
        feed(words: 0...4, of: targets, into: &tracker)
        feed(words: 4...4, of: targets, into: &tracker)
        XCTAssertEqual(tracker.currentTargetIndex, 4)
        feed(words: 5...5, of: targets, into: &tracker)
        XCTAssertEqual(tracker.currentTargetIndex, 5)
    }

    func testIdenticalPassagesPreferTheNearestOneAhead() {
        let distinct = makeTargets(wordCount: 10)
        let targets = distinct.enumerated().map { index, target in
            index >= 8 ? RecitationWordTarget(ayah: target.ayah, wordIndex: target.wordIndex, units: distinct[index - 5].units) : target
        }
        var tracker = RecitationPositionTracker(targets: targets)
        feed(words: 3...4, of: targets, into: &tracker)
        XCTAssertEqual(tracker.currentTargetIndex, 4)
    }

    func testRestartFromAnEarlierWordIsFollowed() {
        let targets = makeTargets(wordCount: 10)
        var tracker = RecitationPositionTracker(targets: targets)
        feed(words: 0...9, of: targets, into: &tracker)
        XCTAssertEqual(tracker.currentTargetIndex, 9)
        feed(words: 2...7, of: targets, into: &tracker)
        XCTAssertEqual(tracker.currentTargetIndex, 7)
    }

    func testSkipAheadIsFollowed() {
        let targets = makeTargets(wordCount: 40)
        var tracker = RecitationPositionTracker(targets: targets)
        feed(words: 0...5, of: targets, into: &tracker)
        feed(words: 20...27, of: targets, into: &tracker)
        XCTAssertEqual(tracker.currentTargetIndex, 27)
    }

    func testNoiseDoesNotMoveThePosition() {
        let targets = makeTargets(wordCount: 10)
        var tracker = RecitationPositionTracker(targets: targets)
        feed(words: 0...5, of: targets, into: &tracker)
        (200...230).forEach { tracker.feed($0) }
        XCTAssertEqual(tracker.currentTargetIndex, 5)
        stride(from: 30, through: 3, by: -3).forEach { tracker.feed($0) }
        XCTAssertEqual(tracker.currentTargetIndex, 5)
    }

    // MARK: - Manual Control

    func testMoveRestartsTrackingFromTheChosenWord() {
        let targets = makeTargets(wordCount: 10)
        var tracker = RecitationPositionTracker(targets: targets)
        feed(words: 0...5, of: targets, into: &tracker)
        tracker.move(toTargetIndex: 8)
        XCTAssertFalse(tracker.isLocked)
        XCTAssertEqual(tracker.currentTargetIndex, 8)
        feed(words: 2...4, of: targets, into: &tracker)
        XCTAssertEqual(tracker.currentTargetIndex, 8)
        feed(words: 8...9, of: targets, into: &tracker)
        XCTAssertEqual(tracker.currentTargetIndex, 9)
    }

    func testMoveIgnoresIndexesOutOfRange() {
        let targets = makeTargets(wordCount: 10)
        var tracker = RecitationPositionTracker(targets: targets, startTargetIndex: 3)
        tracker.move(toTargetIndex: 10)
        tracker.move(toTargetIndex: -1)
        XCTAssertEqual(tracker.currentTargetIndex, 3)
    }

    func testClearContextKeepsPositionAndLock() {
        let targets = makeTargets(wordCount: 10)
        var tracker = RecitationPositionTracker(targets: targets)
        feed(words: 0...5, of: targets, into: &tracker)
        tracker.clearContext()
        XCTAssertTrue(tracker.isLocked)
        XCTAssertEqual(tracker.currentTargetIndex, 5)
        feed(words: 6...7, of: targets, into: &tracker)
        XCTAssertEqual(tracker.currentTargetIndex, 7)
    }

    // MARK: - Edge Cases

    func testTargetsWithoutUnitsAreSteppedOver() {
        let targets = [
            RecitationWordTarget(ayah: 1, wordIndex: 0, units: [1, 2, 3]),
            RecitationWordTarget(ayah: 1, wordIndex: 1, units: []),
            RecitationWordTarget(ayah: 1, wordIndex: 2, units: [4, 5, 6]),
            RecitationWordTarget(ayah: 1, wordIndex: 3, units: [7, 8, 9])
        ]
        var tracker = RecitationPositionTracker(targets: targets, startTargetIndex: 1)
        (4...9).forEach { tracker.feed($0) }
        XCTAssertEqual(tracker.currentTargetIndex, 3)
    }

    func testEmptyTargetsHaveNoPosition() {
        var tracker = RecitationPositionTracker(targets: [])
        tracker.feed(1)
        tracker.move(toTargetIndex: 0)
        XCTAssertNil(tracker.currentPosition)
        XCTAssertFalse(tracker.isLocked)
    }

    // MARK: - Helpers

    private func makeTargets(wordCount: Int, unitsPerWord: Int = 3, wordsPerAyah: Int = 5) -> [RecitationWordTarget] {
        (0..<wordCount).map { index in
            RecitationWordTarget(
                ayah: 1 + index / wordsPerAyah,
                wordIndex: index % wordsPerAyah,
                units: (0..<unitsPerWord).map { 1 + index * unitsPerWord + $0 }
            )
        }
    }

    private func feed(words: ClosedRange<Int>, of targets: [RecitationWordTarget], into tracker: inout RecitationPositionTracker) {
        for wordIndex in words {
            targets[wordIndex].units.forEach { tracker.feed($0) }
        }
    }
}
