//
//  ReciterSurahsViewModel.swift
//  QuranApp
//
//  Created by Ali Zaghloul on 12/10/2026
//

import Foundation
import Core
import Combine

final class ReciterSurahsViewModel: MainViewModel {

    @Published var surahs: [SurahInfo] = []
    @Published var searchText: String = ""
    @Published var showDownloadedOnly: Bool = false
    @Published private var downloadTick: Int = 0

    let reciter: ReciterInfo
    let sectionTitle: String = AppLocalizedKeys.surahs.value

    private weak var coordinator: RecitationsCoordinating?
    let audio = AudioEngine.library
    private var downloadsCancellable: AnyCancellable?
    private var activeDownloadsCancellable: AnyCancellable?

    init(coordinator: RecitationsCoordinating, reciter: ReciterInfo) {
        self.coordinator = coordinator
        self.reciter = reciter
        downloadsCancellable = DownloadManager.shared.$completeSurahs
            .dropFirst()
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in self?.downloadTick += 1 }
        activeDownloadsCancellable = DownloadManager.shared.$activeDownloads
            .dropFirst()
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in self?.downloadTick += 1 }
    }

    // MARK: - Lifecycle

    func onAppear() {
        DownloadManager.shared.prepare(reciterSlug: reciter.id)
        guard surahs.isEmpty else { return }
        surahs = QuranDatabase.shared.getAllSurahs()
    }

    // MARK: - Computed

    var downloadedSurahNumbers: Set<Int> {
        _ = downloadTick
        return DownloadManager.shared.completeSurahs[reciter.id] ?? []
    }

    var downloadedCount: Int { downloadedSurahNumbers.count }

    var filteredSurahs: [SurahInfo] {
        var result = surahs
        if showDownloadedOnly {
            let downloaded = downloadedSurahNumbers
            result = result.filter { downloaded.contains($0.id) }
        }
        if !searchText.isEmpty {
            let query = searchText.lowercased()
            result = result.filter {
                $0.englishTitle.lowercased().contains(query) ||
                $0.arabicTitle.contains(searchText) ||
                "\($0.id)" == searchText
            }
        }
        return result
    }

    var recitationStyle: String {
        let name = reciter.englishName.lowercased()
        let id = reciter.id.lowercased()
        if name.contains("mujawwad") || id.contains("mujawwad") { return "Hafs from Asim · Mujawwad" }
        if name.contains("warsh") || id.contains("warsh") { return "Warsh from Nafi · Murattal" }
        if name.contains("qaloon") || id.contains("qaloon") { return "Qaloon from Nafi · Murattal" }
        if name.contains("durri") || id.contains("durri") { return "Al-Durri from Abu Amr · Murattal" }
        return "Hafs from Asim · Murattal"
    }

    var surahCountText: String {
        "\(surahs.count) surahs"
    }

    var isDownloadingAll: Bool {
        DownloadManager.shared.activeDownloads[reciter.id] != nil
    }

    // MARK: - Actions

    func onSurahTapped(_ surah: SurahInfo) {
        let isSameReciter = audio.currentReciter.id == reciter.id

        if isSameReciter, audio.currentSurahNumber == surah.id, audio.hasActiveVerse {
            audio.isPlaying ? audio.pause() : audio.resume()
            return
        }

        if !isSameReciter { audio.switchReciter(reciter) }
        audio.playWholeSurah(surahNumber: surah.id)
    }

    func onDownloadAllTapped() {
        DownloadManager.shared.downloadAllSurahs(for: reciter)
    }

    func downloadSurah(_ surah: SurahInfo) {
        DownloadManager.shared.downloadSurah(for: reciter, surahNumber: surah.id)
    }

    func cancelDownload() {
        DownloadManager.shared.cancelDownload(for: reciter.id)
    }

    func deleteDownload(_ surah: SurahInfo) {
        DownloadManager.shared.deleteSurah(for: reciter, surahNumber: surah.id)
    }

    func playNext(_ surah: SurahInfo) {
        if !audio.hasActiveVerse { onSurahTapped(surah); return }
        audio.playWholeSurah(surahNumber: surah.id)
    }

    func onBackTapped() {
        coordinator?.coordinateBack()
    }

    // MARK: - Labels

    var reciterName: String { reciter.arabicName }
    var reciterSubtitle: String { reciter.englishName }

    func versesText(for surah: SurahInfo) -> String {
        String(format: AppLocalizedKeys.versesCount.value, "\(surah.versesCount)")
    }

    func originText(for surah: SurahInfo) -> String {
        surah.isMeccan ? AppLocalizedKeys.meccan.value : AppLocalizedKeys.medinan.value
    }

    func isActive(_ surah: SurahInfo) -> Bool {
        audio.currentReciter.id == reciter.id
            && audio.currentSurahNumber == surah.id
            && audio.hasActiveVerse
    }

    func isDownloaded(_ surah: SurahInfo) -> Bool {
        downloadedSurahNumbers.contains(surah.id)
    }

    func isDownloading(_ surah: SurahInfo) -> Bool {
        DownloadManager.shared.isSurahDownloading(reciterSlug: reciter.id, surahNumber: surah.id)
    }
}
