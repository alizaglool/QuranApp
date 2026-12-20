//
//  HadithImageRenderer.swift
//  QuranApp
//
//  Created by Ali Zaghloul on 20/12/2026.
//

import SwiftUI
import Core

enum HadithImageRenderer {

    static var shareFailureMessage: String {
        AppLocalizedKeys.hadithShareFailed.value
    }

    static var shareFailureDismissTitle: String {
        AppLocalizedKeys.done.value
    }

    @MainActor
    static func image(arabicText: String, reference: String) -> UIImage? {
        let content = HadithImageCardContent(
            arabicText: arabicText,
            reference: reference,
            brandName: AppLocalizedKeys.appName.value
        )

        let renderer = ImageRenderer(content: HadithImageCard(content: content)
            .environment(\.colorScheme, .light))

        renderer.scale = HadithImageCard.renderScale
        renderer.isOpaque = true

        return renderer.uiImage
    }
}
