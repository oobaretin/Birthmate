import SwiftUI
import UIKit

/// Haptics + brief visual pulse for successful actions (principle 1).
enum BirthmateHaptics {
    static func success() {
        UINotificationFeedbackGenerator().notificationOccurred(.success)
    }

    static func selection() {
        UISelectionFeedbackGenerator().selectionChanged()
    }

    static func lightImpact() {
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
    }
}

private struct SuccessPulseModifier: ViewModifier {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let trigger: AnyHashable

    @State private var isPulsing = false

    func body(content: Content) -> some View {
        content
            .scaleEffect(isPulsing ? 1.025 : 1)
            .overlay {
                RoundedRectangle(cornerRadius: BirthmateTheme.radiusHero, style: .continuous)
                    .strokeBorder(BirthmateTheme.accent.opacity(isPulsing ? 0.35 : 0), lineWidth: 2)
                    .allowsHitTesting(false)
            }
            .onChange(of: trigger) { _, _ in
                BirthmateHaptics.selection()
                guard !reduceMotion else { return }
                withAnimation(BirthmateMotion.quickSpring) {
                    isPulsing = true
                }
                Task {
                    try? await Task.sleep(nanoseconds: 220_000_000)
                    await MainActor.run {
                        withAnimation(BirthmateMotion.quickSpring) {
                            isPulsing = false
                        }
                    }
                }
            }
    }
}

extension View {
    /// Subtle scale + accent stroke when `trigger` changes (e.g. featured shuffle id).
    func birthmateSuccessPulse(trigger: some Hashable) -> some View {
        modifier(SuccessPulseModifier(trigger: AnyHashable(trigger)))
    }
}