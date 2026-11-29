import SwiftUI

/// SF Symbol transitions — cross-fade swaps instead of hard cuts (UX principle 3).
enum BirthmateSymbols {
    struct ReplaceTransitionModifier: ViewModifier {
        @Environment(\.accessibilityReduceMotion) private var reduceMotion

        func body(content: Content) -> some View {
            if reduceMotion {
                content
            } else {
                content.contentTransition(.symbolEffect(.replace))
            }
        }
    }

    struct BounceModifier<V: Equatable>: ViewModifier {
        @Environment(\.accessibilityReduceMotion) private var reduceMotion
        let value: V

        func body(content: Content) -> some View {
            if reduceMotion {
                content
            } else {
                content.symbolEffect(.bounce, value: value)
            }
        }
    }

    struct ShuffleCueModifier<V: Equatable>: ViewModifier {
        @Environment(\.accessibilityReduceMotion) private var reduceMotion
        let value: V

        func body(content: Content) -> some View {
            if reduceMotion {
                content
            } else if #available(iOS 18, *) {
                content.symbolEffect(.rotate, value: value)
            } else {
                content.symbolEffect(.bounce, value: value)
            }
        }
    }
}

extension View {
    func birthmateSymbolReplace() -> some View {
        modifier(BirthmateSymbols.ReplaceTransitionModifier())
    }

    func birthmateSymbolBounce<V: Equatable>(value: V) -> some View {
        modifier(BirthmateSymbols.BounceModifier(value: value))
    }

    /// Shuffle / refresh affordance — rotate on iOS 18+, bounce on iOS 17.
    func birthmateSymbolShuffleCue<V: Equatable>(value: V) -> some View {
        modifier(BirthmateSymbols.ShuffleCueModifier(value: value))
    }
}