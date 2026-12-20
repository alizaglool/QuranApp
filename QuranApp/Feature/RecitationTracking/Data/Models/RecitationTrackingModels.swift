//
//  RecitationTrackingModels.swift
//  QuranApp
//
//  Created by Ali Zaghloul on 07/12/2026.
//

import Foundation

// MARK: - Reference

struct PhoneticReferenceWord: Equatable {
    let units: [Int]
    let stoppableAfter: Bool
}

struct RecitationWordTarget: Equatable {
    let ayah: Int
    let wordIndex: Int
    let units: [Int]
}

// MARK: - Display

struct RecitationAyahDisplay: Identifiable, Equatable {
    let ayah: Int
    let words: [String]
    let trackedWordIndexes: [Int]
    let basmalaPrefixCount: Int

    var id: Int { ayah }
}

struct RecitationPosition: Equatable, Comparable {
    let ayah: Int
    let wordIndex: Int

    static func < (lhs: RecitationPosition, rhs: RecitationPosition) -> Bool {
        (lhs.ayah, lhs.wordIndex) < (rhs.ayah, rhs.wordIndex)
    }
}

enum RecitationWordState: Equatable {
    case plain
    case recited
    case current
    case upcoming
}

// MARK: - Phase

enum RecitationTrackingPhase: Equatable {
    case notConfigured
    case needsDownloadConsent
    case downloading(progress: Double?)
    case preparing
    case ready
    case listening
    case paused
    case micDenied
    case needsConnection
    case unavailable
    case failed
}
