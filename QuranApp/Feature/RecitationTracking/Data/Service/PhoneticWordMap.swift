//
//  PhoneticWordMap.swift
//  QuranApp
//
//  Created by Ali Zaghloul on 07/12/2026.
//

import Foundation

enum PhoneticWordMap {

    // MARK: - Display Tokens

    static func displayTokens(of text: String) -> [String] {
        text.replacingOccurrences(of: "\u{FEFF}", with: "")
            .split(whereSeparator: \.isWhitespace)
            .map(String.init)
    }

    static func isLetterBearing<Token: StringProtocol>(_ token: Token) -> Bool {
        token.unicodeScalars.contains(where: isLetter)
    }

    static func basmalaPrefixCount(surah: Int, ayah: Int, tokens: [String], basmalaTokens: [String]) -> Int {
        guard surah != 1, surah != 9, ayah == 1, !basmalaTokens.isEmpty, tokens.count > basmalaTokens.count else { return 0 }
        let prefixSkeletons = tokens.prefix(basmalaTokens.count).map(letterSkeleton)
        return prefixSkeletons == basmalaTokens.map(letterSkeleton) ? basmalaTokens.count : 0
    }

    static func trackedWordIndexes(tokens: [String], skippingPrefix prefixCount: Int) -> [Int] {
        tokens.indices.filter { $0 >= prefixCount && isLetterBearing(tokens[$0]) }
    }

    // MARK: - Reference Units

    static func stopGroupUnits(_ referenceWords: [PhoneticReferenceWord]) -> [[Int]] {
        var groups: [[Int]] = []
        var pendingUnits: [Int]?
        for word in referenceWords {
            let units = (pendingUnits ?? []) + word.units
            if word.stoppableAfter {
                groups.append(units)
                pendingUnits = nil
            } else {
                pendingUnits = units
            }
        }
        if let pendingUnits {
            groups.append(pendingUnits)
        }
        return groups
    }

    static func unitsPerWord(referenceWords: [PhoneticReferenceWord], wordCount: Int) -> [[Int]] {
        guard wordCount > 0 else { return [] }
        let stopGroups = stopGroupUnits(referenceWords)
        if stopGroups.count == wordCount { return stopGroups }
        if referenceWords.count == wordCount { return referenceWords.map(\.units) }
        return (0..<wordCount).map { wordIndex in
            let lowerBound = wordIndex * stopGroups.count / wordCount
            let upperBound = (wordIndex + 1) * stopGroups.count / wordCount
            return stopGroups[lowerBound..<upperBound].flatMap { $0 }
        }
    }

    static func targets(ayah: Int, trackedWordIndexes: [Int], referenceWords: [PhoneticReferenceWord]) -> [RecitationWordTarget] {
        let units = unitsPerWord(referenceWords: referenceWords, wordCount: trackedWordIndexes.count)
        return zip(trackedWordIndexes, units).map { wordIndex, wordUnits in
            RecitationWordTarget(ayah: ayah, wordIndex: wordIndex, units: wordUnits)
        }
    }

    // MARK: - Private

    private static func isLetter(_ scalar: Unicode.Scalar) -> Bool {
        switch scalar.properties.generalCategory {
        case .uppercaseLetter, .lowercaseLetter, .titlecaseLetter, .modifierLetter, .otherLetter:
            return true
        default:
            return false
        }
    }

    private static func letterSkeleton(_ token: String) -> String {
        var skeleton = String.UnicodeScalarView()
        skeleton.append(contentsOf: token.unicodeScalars.filter(isLetter))
        return String(skeleton)
    }
}
