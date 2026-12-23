//
//  PrayerWidgetBackground.swift
//  WirdWidget
//
//  Created by Ali Zaghloul on 17/11/2026.
//

import SwiftUI
import WidgetKit

// MARK: - Pill progress fill (live via timerInterval ProgressView)

struct PillFillProgressStyle: ProgressViewStyle {

    func makeBody(configuration: Configuration) -> some View {
        let fraction = CGFloat(configuration.fractionCompleted ?? 0)
        GeometryReader { geo in
            HStack(spacing: 0) {
                Color.white.opacity(0.1)
                    .frame(width: geo.size.width * fraction)
                Spacer(minLength: 0)
            }
        }
    }
}

extension View {

    @ViewBuilder
    func prayerWidgetContainerBackground(_ family: WidgetFamily) -> some View {
        switch family {
        case .accessoryCircular:
            containerBackground(for: .widget) { AccessoryWidgetBackground() }
        case .accessoryRectangular, .accessoryInline:
            containerBackground(for: .widget) { Color.clear }
        default:
            containerBackground(for: .widget) {
                ZStack {
                    Rectangle().fill(.fill.tertiary)
                    RadialGradient(colors: [PrayerWidgetPalette.accent.opacity(0.22), .clear],
                                   center: .topLeading,
                                   startRadius: 0,
                                   endRadius: 170)
                }
            }
        }
    }
}
