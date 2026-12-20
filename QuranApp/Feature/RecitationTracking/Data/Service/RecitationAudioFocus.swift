//
//  RecitationAudioFocus.swift
//  QuranApp
//
//  Created by Ali Zaghloul on 07/12/2026.
//

import AVFoundation

@MainActor
final class RecitationAudioFocus {

    private let competingPlayback = AppAdhanAudioFocus()
    private var isHoldingTake = false

    // MARK: - Take Lifecycle

    func beginTake() {
        competingPlayback.pauseCompetingPlayback()
        isHoldingTake = true
    }

    func endTake() {
        guard isHoldingTake else { return }
        isHoldingTake = false
        let session = AVAudioSession.sharedInstance()
        try? session.setCategory(.playback, mode: .default)
        try? session.setActive(false, options: .notifyOthersOnDeactivation)
    }
}
