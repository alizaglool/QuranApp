//
//  PhoneticWordMapTests.swift
//  QuranAppTests
//
//  Created by Ali Zaghloul on 07/12/2026.
//

import XCTest
@testable import QuranApp

final class PhoneticWordMapTests: XCTestCase {

    private let basmala = ["بِسْمِ", "ٱللَّهِ", "ٱلرَّحْمَٰنِ", "ٱلرَّحِيمِ"]

    // MARK: - Display Tokens

    func testDisplayTokensDropByteOrderMarkAndWhitespace() {
        XCTAssertEqual(PhoneticWordMap.displayTokens(of: "\u{FEFF}بِسْمِ  ٱللَّهِ\n"), ["بِسْمِ", "ٱللَّهِ"])
    }

    func testPauseMarksAreNotLetterBearing() {
        for mark in ["\u{06D6}", "\u{06D7}", "\u{06D8}", "\u{06D9}", "\u{06DA}", "\u{06DB}", "\u{06DC}", "\u{06DE}", "\u{06E9}"] {
            XCTAssertFalse(PhoneticWordMap.isLetterBearing(mark), mark)
        }
    }

    func testWordsAndModifierLettersAreLetterBearing() {
        XCTAssertTrue(PhoneticWordMap.isLetterBearing("ٱللَّهِ"))
        XCTAssertTrue(PhoneticWordMap.isLetterBearing("\u{06E5}"))
    }

    func testTrackedWordIndexesSkipBasmalaPrefixAndPauseMarks() {
        let tokens = basmala + ["ذَٰلِكَ", "\u{06DB}", "ٱلْكِتَٰبُ"]
        XCTAssertEqual(PhoneticWordMap.trackedWordIndexes(tokens: tokens, skippingPrefix: 4), [4, 6])
        XCTAssertEqual(PhoneticWordMap.trackedWordIndexes(tokens: tokens, skippingPrefix: 0), [0, 1, 2, 3, 4, 6])
    }

    // MARK: - Basmala Prefix

    func testBasmalaPrefixFoundOnFirstVerse() {
        let tokens = basmala + ["الٓمٓ"]
        XCTAssertEqual(PhoneticWordMap.basmalaPrefixCount(surah: 2, ayah: 1, tokens: tokens, basmalaTokens: basmala), 4)
    }

    func testBasmalaPrefixFoundWhenOnlyDiacriticsDiffer() {
        let tokens = ["بِّسْمِ"] + basmala.dropFirst() + ["وَٱلتِّينِ"]
        XCTAssertEqual(PhoneticWordMap.basmalaPrefixCount(surah: 95, ayah: 1, tokens: tokens, basmalaTokens: basmala), 4)
    }

    func testBasmalaPrefixIgnoredForFatihaTawbahAndLaterVerses() {
        let tokens = basmala + ["بَرَآءَةٌ"]
        XCTAssertEqual(PhoneticWordMap.basmalaPrefixCount(surah: 1, ayah: 1, tokens: basmala, basmalaTokens: basmala), 0)
        XCTAssertEqual(PhoneticWordMap.basmalaPrefixCount(surah: 9, ayah: 1, tokens: tokens, basmalaTokens: basmala), 0)
        XCTAssertEqual(PhoneticWordMap.basmalaPrefixCount(surah: 2, ayah: 2, tokens: tokens, basmalaTokens: basmala), 0)
    }

    func testBundledTextHasBasmalaPrefixOnEverySurahButFatihaAndTawbah() {
        let basmalaTokens = PhoneticWordMap.displayTokens(of: QuranTextService.shared.text(surah: 1, verse: 1) ?? "")
        let surahsWithPrefix = (1...114).filter { surah in
            let tokens = PhoneticWordMap.displayTokens(of: QuranTextService.shared.text(surah: surah, verse: 1) ?? "")
            return PhoneticWordMap.basmalaPrefixCount(surah: surah, ayah: 1, tokens: tokens, basmalaTokens: basmalaTokens) == 4
        }
        XCTAssertEqual(surahsWithPrefix.count, 112)
        XCTAssertFalse(surahsWithPrefix.contains(1))
        XCTAssertFalse(surahsWithPrefix.contains(9))
    }

    // MARK: - Reference Units

    func testStopGroupsJoinMuqattaatLetterNames() {
        let words = [
            PhoneticReferenceWord(units: [1, 2], stoppableAfter: false),
            PhoneticReferenceWord(units: [3, 4], stoppableAfter: false),
            PhoneticReferenceWord(units: [5, 6], stoppableAfter: true),
            PhoneticReferenceWord(units: [7, 8], stoppableAfter: true)
        ]
        XCTAssertEqual(PhoneticWordMap.unitsPerWord(referenceWords: words, wordCount: 2), [[1, 2, 3, 4, 5, 6], [7, 8]])
    }

    func testReferenceWordsMapOneToOneWhenCountsMatch() {
        let words = [
            PhoneticReferenceWord(units: [1], stoppableAfter: false),
            PhoneticReferenceWord(units: [2], stoppableAfter: true),
            PhoneticReferenceWord(units: [3], stoppableAfter: true)
        ]
        XCTAssertEqual(PhoneticWordMap.unitsPerWord(referenceWords: words, wordCount: 3), [[1], [2], [3]])
    }

    func testReferenceWordsSplitProportionallyWhenCountsDiffer() {
        let words = (0..<3).map { PhoneticReferenceWord(units: [$0 * 2 + 1, $0 * 2 + 2], stoppableAfter: true) }
        let spread = PhoneticWordMap.unitsPerWord(referenceWords: words, wordCount: 5)
        XCTAssertEqual(spread.count, 5)
        XCTAssertEqual(spread.flatMap { $0 }, [1, 2, 3, 4, 5, 6])
        XCTAssertEqual(PhoneticWordMap.unitsPerWord(referenceWords: words, wordCount: 2), [[1, 2], [3, 4, 5, 6]])
        XCTAssertEqual(PhoneticWordMap.unitsPerWord(referenceWords: words, wordCount: 0), [])
    }

    func testTargetsCarryTrackedWordIndexes() {
        let words = (0..<3).map { PhoneticReferenceWord(units: [$0 + 1], stoppableAfter: true) }
        let targets = PhoneticWordMap.targets(ayah: 7, trackedWordIndexes: [4, 5, 7], referenceWords: words)
        XCTAssertEqual(targets, [
            RecitationWordTarget(ayah: 7, wordIndex: 4, units: [1]),
            RecitationWordTarget(ayah: 7, wordIndex: 5, units: [2]),
            RecitationWordTarget(ayah: 7, wordIndex: 7, units: [3])
        ])
    }
}
