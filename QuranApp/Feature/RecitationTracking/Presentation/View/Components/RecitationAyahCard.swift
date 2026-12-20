//
//  RecitationAyahCard.swift
//  QuranApp
//
//  Created by Ali Zaghloul on 07/12/2026.
//

import SwiftUI
import Core

struct RecitationAyahCard: View {

    let ayah: RecitationAyahDisplay
    let wordStates: [RecitationWordState]
    let isSelectable: Bool
    let selectionHint: String
    let onSelect: () -> Void

    var body: some View {
        Button(action: onSelect) {
            Text(attributedVerse)
                .font(QuranFont.hafs.font(size: 26))
                .lineSpacing(10)
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity)
                .padding(.horizontal, 16)
                .padding(.vertical, 14)
                .background(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(Color.surfaceContainerLow)
                )
                .environment(\.layoutDirection, .rightToLeft)
        }
        .buttonStyle(.plain)
        .allowsHitTesting(isSelectable)
        .accessibilityHint(isSelectable ? selectionHint : "")
    }

    private var attributedVerse: AttributedString {
        var verse = AttributedString()
        for (wordIndex, word) in ayah.words.enumerated() {
            if wordIndex > 0 {
                verse += AttributedString(wordIndex == ayah.basmalaPrefixCount ? "\n" : " ")
            }
            var attributedWord = AttributedString(word)
            switch wordStates.indices.contains(wordIndex) ? wordStates[wordIndex] : .plain {
            case .plain, .recited:
                attributedWord.foregroundColor = Color.quranText
            case .current:
                attributedWord.foregroundColor = ColorStyle.primary.color
                attributedWord.backgroundColor = ColorStyle.primary.color.opacity(0.15)
            case .upcoming:
                attributedWord.foregroundColor = Color.quranText.opacity(0.35)
            }
            verse += attributedWord
        }
        if let glyph = QuranTextService.verseEndGlyph(for: ayah.ayah) {
            var attributedGlyph = AttributedString(" " + glyph)
            attributedGlyph.foregroundColor = Color.quranText
            verse += attributedGlyph
        }
        return verse
    }
}
