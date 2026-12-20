//
//  RecitationTrackingViewModel.swift
//  QuranApp
//
//  Created by Ali Zaghloul on 07/12/2026.
//

import SwiftUI
import Core
import TajweedFormer

@MainActor
final class RecitationTrackingViewModel: ObservableObject {

    // MARK: - Published State

    @Published private(set) var phase: RecitationTrackingPhase
    @Published private(set) var position: RecitationPosition?
    @Published private(set) var client: TajweedClient?

    // MARK: - Content

    let surahNumber: Int
    let surahTitle: String
    let ayahs: [RecitationAyahDisplay]
    let startAyah: Int

    // MARK: - Dependencies

    private static let downloadConsentKey = "recitationTracking.modelDownloadAccepted"
    private static let replayLimit = 48
    private let quranLabKey = AppConfig.quranLabKey
    private let localizationManager = LocalizationManager.shared
    private let audioFocus = RecitationAudioFocus()

    // MARK: - Take State

    private var model: TajweedModel?
    private var wordBar: Int?
    private var tracker = RecitationPositionTracker(targets: [])
    private var session: TajweedSession?
    private var preparationTask: Task<Void, Never>?
    private var takeTask: Task<Void, Never>?
    private var chunkTask: Task<Void, Never>?
    private var eventTask: Task<Void, Never>?
    private var audioRelease: Task<Void, Never>?
    private var processedTokenIDs: [Int] = []
    private var recitedAyahRange: ClosedRange<Int>?
    private var idleTimerWasDisabled: Bool?

    // MARK: - Init

    init(surahNumber: Int, startAyah: Int) {
        let isArabic = LocalizationManager.shared.currentLanguage == .Arabic
        let surahInfo = QuranDatabase.shared.getAllSurahs().first { $0.id == surahNumber }
        let ayahs = RecitationTrackingViewModel.makeAyahs(surah: surahNumber)
        self.surahNumber = surahNumber
        self.surahTitle = surahInfo.map { isArabic ? $0.arabicTitle : $0.englishTitle } ?? ""
        self.ayahs = ayahs
        self.startAyah = min(max(1, startAyah), max(1, ayahs.count))
        self.phase = AppConfig.quranLabKey.isEmpty ? .notConfigured : .preparing
    }

    private static func makeAyahs(surah: Int) -> [RecitationAyahDisplay] {
        let textService = QuranTextService.shared
        let basmalaTokens = PhoneticWordMap.displayTokens(of: textService.text(surah: 1, verse: 1) ?? "")
        var ayahs: [RecitationAyahDisplay] = []
        var verse = 1
        while verse <= 286, let text = textService.text(surah: surah, verse: verse) {
            let words = PhoneticWordMap.displayTokens(of: text)
            let prefixCount = PhoneticWordMap.basmalaPrefixCount(surah: surah, ayah: verse, tokens: words, basmalaTokens: basmalaTokens)
            ayahs.append(RecitationAyahDisplay(
                ayah: verse,
                words: words,
                trackedWordIndexes: PhoneticWordMap.trackedWordIndexes(tokens: words, skippingPrefix: prefixCount),
                basmalaPrefixCount: prefixCount
            ))
            verse += 1
        }
        return ayahs
    }

    // MARK: - Display

    var isTracking: Bool {
        phase == .listening || phase == .paused
    }

    var canSelectAyah: Bool {
        model != nil
    }

    func wordStates(for ayah: RecitationAyahDisplay) -> [RecitationWordState] {
        let currentPosition = position
        let tracking = isTracking
        return ayah.words.indices.map { wordIndex in
            guard wordIndex >= ayah.basmalaPrefixCount, let currentPosition else { return .plain }
            let wordPosition = RecitationPosition(ayah: ayah.ayah, wordIndex: wordIndex)
            if wordPosition == currentPosition { return .current }
            if wordPosition < currentPosition { return .recited }
            return tracking ? .upcoming : .plain
        }
    }

    // MARK: - Strings

    var screenTitle: String {
        AppLocalizedKeys.recitationTrackingTitle.value
    }

    var closeTitle: String {
        AppLocalizedKeys.close.value
    }

    var sharingSettingsTitle: String {
        AppLocalizedKeys.recitationTrackingSharingSettings.value
    }

    var verseSelectionHint: String {
        AppLocalizedKeys.recitationTrackingVerseHint.value
    }

    var micAccessibilityLabel: String {
        isTracking ? AppLocalizedKeys.recitationTrackingStop.value : AppLocalizedKeys.recitationTrackingStart.value
    }

    var headlineText: String? {
        phase == .needsDownloadConsent ? AppLocalizedKeys.recitationTrackingDownloadTitle.value : nil
    }

    var actionTitle: String? {
        switch phase {
        case .needsDownloadConsent:
            return AppLocalizedKeys.recitationTrackingDownloadAction.value
        case .micDenied:
            return AppLocalizedKeys.locationOpenSettings.value
        case .needsConnection, .failed:
            return AppLocalizedKeys.retryAction.value
        default:
            return nil
        }
    }

    var statusText: String {
        switch phase {
        case .notConfigured, .unavailable:
            return AppLocalizedKeys.recitationTrackingUnavailableMessage.value
        case .needsDownloadConsent:
            return AppLocalizedKeys.recitationTrackingDownloadMessage.value
        case .downloading(let progress):
            return String(format: AppLocalizedKeys.recitationTrackingDownloading.value, percentText(progress))
                .trimmingCharacters(in: .whitespaces)
        case .preparing:
            return AppLocalizedKeys.recitationTrackingPreparing.value
        case .ready:
            return String(format: AppLocalizedKeys.recitationTrackingIdleHint.value, localizedNumber(position?.ayah ?? startAyah))
        case .listening:
            return AppLocalizedKeys.recitationTrackingListening.value
        case .paused:
            return AppLocalizedKeys.recitationTrackingPaused.value
        case .micDenied:
            return AppLocalizedKeys.recitationTrackingMicDeniedMessage.value
        case .needsConnection:
            return AppLocalizedKeys.recitationTrackingNeedsConnectionMessage.value
        case .failed:
            return AppLocalizedKeys.recitationTrackingFailedMessage.value
        }
    }

    private var isArabic: Bool {
        localizationManager.currentLanguage == .Arabic
    }

    private func localizedNumber(_ value: Int) -> String {
        isArabic ? value.arabicNumerals : "\(value)"
    }

    private func percentText(_ progress: Double?) -> String {
        guard let progress else { return "" }
        let percent = Int((min(max(progress, 0), 1) * 100).rounded(.down))
        return isArabic ? "\(percent.arabicNumerals)٪" : "\(percent)%"
    }

    // MARK: - Lifecycle

    func onAppear() {
        guard model == nil, preparationTask == nil else { return }
        guard !quranLabKey.isEmpty else {
            phase = .notConfigured
            return
        }
        if UserDefaults.standard.bool(forKey: Self.downloadConsentKey) {
            prepare()
        } else {
            phase = .needsDownloadConsent
        }
    }

    func onDisappear() {
        let takeIsStarting = takeTask != nil && session == nil
        preparationTask?.cancel()
        preparationTask = nil
        takeTask?.cancel()
        takeTask = nil
        chunkTask?.cancel()
        chunkTask = nil
        eventTask?.cancel()
        eventTask = nil
        idleTimerWasDisabled = nil
        if let session {
            self.session = nil
            let audioFocus = audioFocus
            audioRelease = Task {
                await session.cancel()
                audioFocus.endTake()
            }
        } else if !takeIsStarting {
            audioFocus.endTake()
        }
        processedTokenIDs = []
        recitedAyahRange = nil
        model = nil
        let pendingRelease = audioRelease
        Task {
            await TajweedModelProvider.shared.releaseModel(after: pendingRelease)
        }
    }

    // MARK: - Actions

    func performAction() {
        switch phase {
        case .needsDownloadConsent:
            UserDefaults.standard.set(true, forKey: Self.downloadConsentKey)
            prepare()
        case .micDenied:
            openSettings()
        case .needsConnection, .failed:
            retry()
        default:
            break
        }
    }

    func toggleListening() {
        switch phase {
        case .ready:
            startListening()
        case .listening, .paused:
            stopListening()
        default:
            break
        }
    }

    func selectAyah(_ ayah: Int) {
        guard model != nil, let targetIndex = tracker.targets.firstIndex(where: { $0.ayah == ayah }) else { return }
        tracker.move(toTargetIndex: targetIndex)
        position = tracker.currentPosition
    }

    private func retry() {
        if model == nil {
            prepare()
        } else {
            phase = .ready
        }
    }

    private func openSettings() {
        if let url = URL(string: UIApplication.openSettingsURLString) {
            UIApplication.shared.open(url)
        }
        phase = model == nil ? .failed : .ready
    }

    // MARK: - Preparation

    private func prepare() {
        preparationTask?.cancel()
        phase = .preparing
        let key = quranLabKey
        let ayahs = ayahs
        let surah = surahNumber
        let onProgress: @Sendable (Double?) -> Void = { [weak self] progress in
            Task { @MainActor [weak self] in
                self?.showDownloadProgress(progress)
            }
        }
        preparationTask = Task { [weak self] in
            do {
                let provider = TajweedModelProvider.shared
                let client = try await provider.sharedClient(key: key)
                self?.client = client
                let model = try await provider.preparedModel(key: key, onProgress: onProgress)
                let targets = try await provider.targets(for: ayahs, surah: surah, model: model)
                guard let self, !Task.isCancelled else { return }
                self.finishPreparation(model: model, targets: targets)
            } catch {
                guard let self, !Task.isCancelled else { return }
                self.preparationTask = nil
                self.apply(error)
            }
        }
    }

    private func finishPreparation(model: TajweedModel, targets: [RecitationWordTarget]) {
        preparationTask = nil
        guard !targets.isEmpty else {
            phase = .unavailable
            return
        }
        self.model = model
        wordBar = model.tokens.wordBar
        tracker = RecitationPositionTracker(targets: targets, startTargetIndex: targets.firstIndex { $0.ayah >= startAyah } ?? 0)
        position = tracker.currentPosition
        phase = .ready
    }

    private func showDownloadProgress(_ progress: Double?) {
        guard preparationTask != nil, let progress else { return }
        switch phase {
        case .preparing, .downloading:
            break
        default:
            return
        }
        let newPhase: RecitationTrackingPhase
        if progress >= 1 {
            newPhase = .preparing
        } else {
            newPhase = .downloading(progress: (min(max(progress, 0), 1) * 100).rounded(.down) / 100)
        }
        if newPhase != phase {
            phase = newPhase
        }
    }

    // MARK: - Take

    private func startListening() {
        guard let model, takeTask == nil, session == nil else { return }
        phase = .preparing
        let audioFocus = audioFocus
        let pendingRelease = audioRelease
        takeTask = Task { [weak self] in
            await pendingRelease?.value
            guard !Task.isCancelled else { return }
            audioFocus.beginTake()
            do {
                let takeSession = try await model.listen()
                guard let self, !Task.isCancelled else {
                    await takeSession.cancel()
                    audioFocus.endTake()
                    return
                }
                self.takeTask = nil
                self.begin(takeSession)
            } catch {
                audioFocus.endTake()
                guard let self, !Task.isCancelled else { return }
                self.takeTask = nil
                self.allowScreenSleep()
                self.apply(error)
            }
        }
    }

    private func begin(_ takeSession: TajweedSession) {
        session = takeSession
        processedTokenIDs = []
        recitedAyahRange = nil
        tracker.clearContext()
        keepScreenAwake()
        phase = .listening
        chunkTask = Task { [weak self] in
            for await chunk in takeSession.chunks {
                self?.consume(chunk.decoded, from: takeSession)
            }
        }
        eventTask = Task { [weak self] in
            for await event in takeSession.events {
                self?.handle(event, from: takeSession)
            }
        }
    }

    private func consume(_ decoded: TajweedDecoded, from takeSession: TajweedSession) {
        guard session === takeSession else { return }
        let settledCount = decoded.isFinal ? decoded.tokens.count : min(decoded.settled, decoded.tokens.count)
        let tokenIDs = decoded.tokens.prefix(settledCount).map(\.id).filter { $0 != wordBar }
        let pendingTokenIDs = decoded.tokens.dropFirst(settledCount).map(\.id).filter { $0 != wordBar }
        let commonCount = zip(processedTokenIDs, tokenIDs).prefix { $0.0 == $0.1 }.count
        let diverged = commonCount < processedTokenIDs.count
        if diverged {
            tracker.clearContext()
        }
        let replayStart = min(tokenIDs.count, max(diverged ? 0 : commonCount, tokenIDs.count - Self.replayLimit))
        for tokenID in tokenIDs[replayStart...] {
            tracker.feed(tokenID)
        }
        processedTokenIDs = tokenIDs
        if tracker.isLocked, let settledPosition = tracker.currentPosition {
            recitedAyahRange = recitedAyahRange.map {
                min($0.lowerBound, settledPosition.ayah)...max($0.upperBound, settledPosition.ayah)
            } ?? settledPosition.ayah...settledPosition.ayah
        }
        var provisionalTracker = tracker
        pendingTokenIDs.forEach { provisionalTracker.feed($0) }
        guard provisionalTracker.isLocked, let newPosition = provisionalTracker.currentPosition else { return }
        if newPosition != position {
            position = newPosition
        }
    }

    private func handle(_ event: TajweedEvent, from takeSession: TajweedSession) {
        guard session === takeSession else { return }
        switch event {
        case .interrupted(.interruption):
            if phase == .listening {
                phase = .paused
            }
        case .resumed:
            if phase == .paused {
                phase = .listening
            }
        case .ended(.limit):
            completeTake(takeSession, restart: true)
        case .ended(.error(let error)):
            discardTake(takeSession)
            apply(error)
        case .ended:
            completeTake(takeSession, restart: false)
        case .interrupted(.routeChange), .speechStarted, .speechEnded, .backendChanged:
            break
        }
    }

    private func stopListening() {
        guard let session else { return }
        completeTake(session, restart: false)
    }

    private func completeTake(_ takeSession: TajweedSession, restart: Bool) {
        guard takeTask == nil else { return }
        phase = .preparing
        let pendingChunks = chunkTask
        takeTask = Task { [weak self] in
            _ = try? await takeSession.finish()
            await pendingChunks?.value
            guard let self, self.session === takeSession else { return }
            self.takeTask = nil
            self.endSession()
            if restart {
                self.startListening()
            } else {
                self.audioFocus.endTake()
                self.allowScreenSleep()
                self.phase = .ready
            }
        }
    }

    private func endSession() {
        eventTask?.cancel()
        eventTask = nil
        chunkTask = nil
        if let recitedAyahRange, let session {
            try? session.reportRecited(surah: surahNumber, ayahFrom: recitedAyahRange.lowerBound, ayahTo: recitedAyahRange.upperBound)
        }
        session = nil
        processedTokenIDs = []
        recitedAyahRange = nil
    }

    private func discardTake(_ takeSession: TajweedSession) {
        takeTask?.cancel()
        takeTask = nil
        chunkTask?.cancel()
        chunkTask = nil
        eventTask?.cancel()
        eventTask = nil
        session = nil
        processedTokenIDs = []
        recitedAyahRange = nil
        allowScreenSleep()
        let audioFocus = audioFocus
        audioRelease = Task {
            await takeSession.cancel()
            audioFocus.endTake()
        }
    }

    // MARK: - Errors

    private func apply(_ error: Error) {
        let code = (error as? TajweedError)?.code ?? ""
        if error is CancellationError || code == "cancelled" {
            phase = model == nil ? .failed : .ready
            return
        }
        switch code {
        case "microphone_denied":
            phase = .micDenied
        case "needs_connection", "network_not_permitted", "download_failed":
            phase = .needsConnection
        case "invalid_key", "server_rejected", "model_unavailable", "sdk_too_old", "runtime_unsupported",
             "model_incompatible", "signature_invalid", "checksum_mismatch", "model_invalid":
            phase = .unavailable
        case "model_missing":
            model = nil
            phase = .failed
        default:
            phase = .failed
        }
    }

    // MARK: - Screen

    private func keepScreenAwake() {
        if idleTimerWasDisabled == nil {
            idleTimerWasDisabled = UIApplication.shared.isIdleTimerDisabled
        }
        UIApplication.shared.isIdleTimerDisabled = true
    }

    private func allowScreenSleep() {
        guard let idleTimerWasDisabled else { return }
        UIApplication.shared.isIdleTimerDisabled = idleTimerWasDisabled
        self.idleTimerWasDisabled = nil
    }
}
