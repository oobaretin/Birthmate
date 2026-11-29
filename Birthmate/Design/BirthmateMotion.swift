import SwiftUI

/// Shared motion tokens — always pair with `Reduce Motion` via `BirthmateMotion.spring(_:reduceMotion:)`.
enum BirthmateMotion {
    enum Duration {
        static let instant: TimeInterval = 0.15
        static let quick: TimeInterval = 0.28
        static let standard: TimeInterval = 0.38
        static let slow: TimeInterval = 0.55
    }

    /// Under ~400ms perceived response (Doherty) for UI feedback.
    static let quickSpring = Animation.spring(response: 0.32, dampingFraction: 0.84)
    static let standardSpring = Animation.spring(response: 0.42, dampingFraction: 0.86)
    static let rubberBandSpring = Animation.spring(response: 0.48, dampingFraction: 0.62)
    static let snappySpring = Animation.spring(response: 0.26, dampingFraction: 0.92)

    static func spring(_ preferred: Animation, reduceMotion: Bool) -> Animation {
        reduceMotion
            ? .easeInOut(duration: Duration.instant)
            : preferred
    }

    /// `nil` skips implicit animation when Reduce Motion is on.
    static func animation(_ preferred: Animation?, reduceMotion: Bool) -> Animation? {
        guard let preferred else { return nil }
        return reduceMotion ? .easeInOut(duration: Duration.instant) : preferred
    }
}

private struct BirthmateAnimatedValueModifier<V: Equatable>: ViewModifier {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let animation: Animation
    let value: V

    func body(content: Content) -> some View {
        content.animation(BirthmateMotion.spring(animation, reduceMotion: reduceMotion), value: value)
    }
}

extension View {
    /// Applies a design-system spring, respecting Reduce Motion.
    func birthmateAnimation<V: Equatable>(_ animation: Animation = BirthmateMotion.standardSpring, value: V) -> some View {
        modifier(BirthmateAnimatedValueModifier(animation: animation, value: value))
    }
}