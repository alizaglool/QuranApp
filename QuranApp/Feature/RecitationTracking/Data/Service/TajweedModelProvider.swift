//
//  TajweedModelProvider.swift
//  QuranApp
//
//  Created by Ali Zaghloul on 07/12/2026.
//

import Foundation
import TajweedFormer

actor TajweedModelProvider {

    static let shared = TajweedModelProvider()

    // MARK: - State

    private var client: TajweedClient?
    private var model: TajweedModel?
    private var preparation: Task<TajweedModel, Error>?
    private var release: Task<Void, Never>?
    private var preparationGeneration = 0

    private init() {}

    // MARK: - Client

    func sharedClient(key: String) throws -> TajweedClient {
        if let client { return client }
        let createdClient = try TajweedClient(key: key)
        client = createdClient
        return createdClient
    }

    // MARK: - Model

    func preparedModel(key: String, onProgress: @escaping @Sendable (Double?) -> Void) async throws -> TajweedModel {
        await release?.value
        if let model { return model }
        if let preparation { return try await preparation.value }
        let client = try sharedClient(key: key)
        let task = Task<TajweedModel, Error> {
            try await client.prefetch { done, total in
                onProgress(total > 0 ? Double(done) / Double(total) : nil)
            }
            let openedModel = try await client.model()
            if let reference = openedModel.reference, !reference.isDownloaded {
                try await reference.fetch()
            }
            return openedModel
        }
        preparationGeneration += 1
        let generation = preparationGeneration
        preparation = task
        do {
            let openedModel = try await task.value
            if generation == preparationGeneration {
                model = openedModel
                preparation = nil
            }
            return openedModel
        } catch {
            if generation == preparationGeneration {
                preparation = nil
            }
            throw error
        }
    }

    func targets(for ayahs: [RecitationAyahDisplay], surah: Int, model: TajweedModel) throws -> [RecitationWordTarget] {
        guard let reference = model.reference else { return [] }
        var targets: [RecitationWordTarget] = []
        for ayah in ayahs {
            let referenceWords = try reference.words(surah: surah, ayah: ayah.ayah).map {
                PhoneticReferenceWord(units: $0.units, stoppableAfter: $0.stoppableAfter)
            }
            targets += PhoneticWordMap.targets(
                ayah: ayah.ayah,
                trackedWordIndexes: ayah.trackedWordIndexes,
                referenceWords: referenceWords
            )
        }
        return targets
    }

    func releaseModel(after audioRelease: Task<Void, Never>?) async {
        preparationGeneration += 1
        preparation?.cancel()
        preparation = nil
        let releasedModel = model
        model = nil
        let previousRelease = release
        let closing = Task<Void, Never> {
            await previousRelease?.value
            await audioRelease?.value
            await releasedModel?.close()
        }
        release = closing
        await closing.value
    }
}
