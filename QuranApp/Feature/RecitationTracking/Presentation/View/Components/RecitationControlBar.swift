//
//  RecitationControlBar.swift
//  QuranApp
//
//  Created by Ali Zaghloul on 07/12/2026.
//

import SwiftUI
import Core

struct RecitationControlBar: View {

    let phase: RecitationTrackingPhase
    let headlineText: String?
    let statusText: String
    let actionTitle: String?
    let micAccessibilityLabel: String
    let onToggleListening: () -> Void
    let onAction: () -> Void

    private var isTracking: Bool {
        phase == .listening || phase == .paused
    }

    var body: some View {
        VStack(spacing: 12) {
            if let headlineText {
                Text(headlineText)
                    .font(.headline)
                    .customForeground(.onSurface)
                    .multilineTextAlignment(.center)
            }
            statusRow
            control
            if let actionTitle {
                Button(actionTitle, action: onAction)
                    .buttonStyle(.borderedProminent)
                    .tint(ColorStyle.primary.color)
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
        .frame(maxWidth: .infinity)
        .background(.ultraThinMaterial)
        .overlay(alignment: .top) {
            Divider()
        }
        .animation(.easeInOut(duration: 0.25), value: phase)
        .sensoryFeedback(.impact(weight: .medium), trigger: isTracking)
    }

    private var statusRow: some View {
        HStack(spacing: 8) {
            if isTracking {
                Image(systemName: "waveform")
                    .symbolEffect(.variableColor.iterative, isActive: phase == .listening)
                    .foregroundColor(ColorStyle.primary.color)
                    .accessibilityHidden(true)
            }
            Text(statusText)
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
    }

    @ViewBuilder
    private var control: some View {
        switch phase {
        case .ready, .listening, .paused:
            Button(action: onToggleListening) {
                Image(systemName: isTracking ? "stop.fill" : "mic.fill")
                    .font(.system(size: 24, weight: .semibold))
                    .foregroundColor(ColorStyle.onPrimary.color)
                    .contentTransition(.symbolEffect(.replace))
                    .frame(width: 64, height: 64)
                    .background(Circle().fill(ColorStyle.primary.color))
            }
            .buttonStyle(.plain)
            .accessibilityLabel(micAccessibilityLabel)
        case .preparing:
            ProgressView()
                .frame(width: 64, height: 64)
                .background(Circle().fill(ColorStyle.primary.color.opacity(0.12)))
        case .downloading(let progress):
            ProgressView(value: progress)
                .tint(ColorStyle.primary.color)
                .frame(maxWidth: 240)
        default:
            EmptyView()
        }
    }
}
