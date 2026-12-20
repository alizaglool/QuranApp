//
//  HomeNextPrayerCard.swift
//  QuranApp
//
//  Created by Ali Zaghloul on 14/10/2026.
//

import SwiftUI
import Combine
import Core

struct HomeNextPrayerCard: View {

    @ObservedObject var viewModel: HomeViewModel

    var body: some View {
        Button {
            viewModel.onPrayerTimesTapped()
        } label: {
            chipsRow
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.big)
                .background(
                    RoundedRectangle(cornerRadius: .cornerXxl)
                        .fill(Color.surfaceContainerLow)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: .cornerXxl)
                        .stroke(ColorStyle.cardBorder.color, lineWidth: 1)
                )
                .contentShape(RoundedRectangle(cornerRadius: .cornerXxl))
        }
        .buttonStyle(.plain)
        .padding(.horizontal, .big)
    }
}

// MARK: - Rows

private extension HomeNextPrayerCard {

    var chipsRow: some View {
        HStack(spacing: 6) {
            if viewModel.prayerTimesLoaded {
                ForEach(viewModel.prayerTimes) { prayer in
                    PrayerTimeChip(prayer: prayer,
                                   accessibilityLabel: viewModel.prayerToggleAccessibilityLabel(for: prayer),
                                   onToggle: { viewModel.togglePrayed(prayer) })
                }
            } else {
                ForEach(0..<5, id: \.self) { _ in
                    PrayerTimeChipSkeleton()
                }
            }
        }
        .animation(.easeInOut(duration: 0.3), value: viewModel.prayerTimesLoaded)
    }
}
