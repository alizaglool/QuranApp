//
//  RecitationPositionTracker.swift
//  QuranApp
//
//  Created by Ali Zaghloul on 07/12/2026.
//

import Foundation

struct RecitationPositionTracker {

    // MARK: - Tuning

    private static let contextLength = 24
    private static let matchReward = 2
    private static let mismatchCost = 1
    private static let gapCost = 1
    private static let outOfBandPenalty = 8
    private static let unlockedMinimumScore = 12
    private static let lockedMinimumScore = 8
    private static let lookBehindUnits = 200
    private static let lookAheadUnits = 400
    private static let unlockedLookAheadUnits = 600
    private static let bandBehindUnits = 24
    private static let bandAheadUnits = 80

    // MARK: - State

    let targets: [RecitationWordTarget]
    private let referenceUnits: [Int]
    private let unitTargetIndexes: [Int]
    private let targetUnitOffsets: [Int]
    private(set) var currentTargetIndex: Int
    private(set) var isLocked = false
    private var currentUnitIndex: Int
    private var anchorUnitIndex: Int
    private var recentTokenIDs: [Int] = []

    var currentPosition: RecitationPosition? {
        guard targets.indices.contains(currentTargetIndex) else { return nil }
        let target = targets[currentTargetIndex]
        return RecitationPosition(ayah: target.ayah, wordIndex: target.wordIndex)
    }

    // MARK: - Init

    init(targets: [RecitationWordTarget], startTargetIndex: Int = 0) {
        self.targets = targets
        var referenceUnits: [Int] = []
        var unitTargetIndexes: [Int] = []
        var targetUnitOffsets: [Int] = []
        for (targetIndex, target) in targets.enumerated() {
            targetUnitOffsets.append(referenceUnits.count)
            referenceUnits.append(contentsOf: target.units)
            unitTargetIndexes.append(contentsOf: repeatElement(targetIndex, count: target.units.count))
        }
        self.referenceUnits = referenceUnits
        self.unitTargetIndexes = unitTargetIndexes
        self.targetUnitOffsets = targetUnitOffsets
        let startIndex = targets.isEmpty ? 0 : min(max(0, startTargetIndex), targets.count - 1)
        let anchor = targets.isEmpty ? 0 : targetUnitOffsets[startIndex]
        currentTargetIndex = startIndex
        anchorUnitIndex = anchor
        currentUnitIndex = anchor
    }

    // MARK: - Tracking

    mutating func feed(_ tokenID: Int) {
        recentTokenIDs.append(tokenID)
        if recentTokenIDs.count > Self.contextLength {
            recentTokenIDs.removeFirst(recentTokenIDs.count - Self.contextLength)
        }
        let window = searchWindow
        guard !window.isEmpty else { return }
        let scores = lastRowScores(in: window)
        let origin = isLocked ? currentUnitIndex : anchorUnitIndex
        let band = preferredBand
        var bestUnit: Int?
        var bestScore = Int.min
        var bestDistance = Int.max
        for column in 1...window.count where scores[column] > 0 {
            let unit = window.lowerBound + column - 1
            let score = band.contains(unit) ? scores[column] : scores[column] - Self.outOfBandPenalty
            let offset = unit - origin
            let distance = offset >= 0 ? offset : -offset * 2
            if score > bestScore || (score == bestScore && distance < bestDistance) {
                bestUnit = unit
                bestScore = score
                bestDistance = distance
            }
        }
        let minimumScore = isLocked ? Self.lockedMinimumScore : Self.unlockedMinimumScore
        guard let bestUnit, bestScore >= minimumScore else { return }
        currentUnitIndex = bestUnit
        currentTargetIndex = unitTargetIndexes[bestUnit]
        isLocked = true
    }

    mutating func move(toTargetIndex targetIndex: Int) {
        guard targets.indices.contains(targetIndex) else { return }
        currentTargetIndex = targetIndex
        anchorUnitIndex = targetUnitOffsets[targetIndex]
        currentUnitIndex = anchorUnitIndex
        recentTokenIDs.removeAll()
        isLocked = false
    }

    mutating func clearContext() {
        recentTokenIDs.removeAll()
    }

    // MARK: - Alignment

    private var searchWindow: Range<Int> {
        let unitCount = referenceUnits.count
        if isLocked {
            let lowerBound = max(0, currentUnitIndex - Self.lookBehindUnits)
            let upperBound = min(unitCount, currentUnitIndex + Self.lookAheadUnits)
            return lowerBound..<max(lowerBound, upperBound)
        }
        let lowerBound = min(anchorUnitIndex, unitCount)
        return lowerBound..<min(unitCount, lowerBound + Self.unlockedLookAheadUnits)
    }

    private var preferredBand: ClosedRange<Int> {
        if isLocked {
            return (currentUnitIndex - Self.bandBehindUnits)...(currentUnitIndex + Self.bandAheadUnits)
        }
        return anchorUnitIndex...(anchorUnitIndex + Self.bandAheadUnits)
    }

    private func lastRowScores(in window: Range<Int>) -> [Int] {
        let width = window.count
        var previousRow = [Int](repeating: 0, count: width + 1)
        var currentRow = [Int](repeating: 0, count: width + 1)
        for tokenID in recentTokenIDs {
            currentRow[0] = 0
            for column in 1...width {
                let unit = referenceUnits[window.lowerBound + column - 1]
                let diagonal = previousRow[column - 1] + (unit == tokenID ? Self.matchReward : -Self.mismatchCost)
                currentRow[column] = max(0, diagonal, previousRow[column] - Self.gapCost, currentRow[column - 1] - Self.gapCost)
            }
            swap(&previousRow, &currentRow)
        }
        return previousRow
    }
}
