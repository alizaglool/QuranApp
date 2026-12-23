//
//  PrayerWidgetBackground.swift
//  WirdWidget
//
//  Created by Ali Zaghloul on 17/11/2026.
//

import SwiftUI
import WidgetKit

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
