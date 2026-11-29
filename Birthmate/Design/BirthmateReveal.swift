import SwiftUI

/// Staggered onboarding focus — reveal steps sequentially, dim earlier blocks (UX principle 6).
struct StagedStepModifier: ViewModifier {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let stepIndex: Int
    let activeStep: Int
    var dimPastSteps: Bool = true

    private var isRevealed: Bool {
        reduceMotion || activeStep >= stepIndex
    }

    private var opacity: Double {
        if reduceMotion { return 1 }
        guard isRevealed else { return 0 }
        guard dimPastSteps, activeStep > stepIndex else { return 1 }
        return 0.52
    }

    func body(content: Content) -> some View {
        content
            .opacity(opacity)
            .offset(y: isRevealed ? 0 : 14)
            .allowsHitTesting(isRevealed)
            .animation(BirthmateMotion.spring(BirthmateMotion.standardSpring, reduceMotion: reduceMotion), value: activeStep)
    }
}

extension View {
    func birthmateStagedStep(_ stepIndex: Int, activeStep: Int, dimPastSteps: Bool = true) -> some View {
        modifier(StagedStepModifier(stepIndex: stepIndex, activeStep: activeStep, dimPastSteps: dimPastSteps))
    }
}

enum BirthmateStagedReveal {
    static let stepDelayNanoseconds: UInt64 = 155_000_000

    static func run(
        totalSteps: Int,
        reduceMotion: Bool,
        step: Binding<Int>,
        task: Binding<Task<Void, Never>?>
    ) {
        task.wrappedValue?.cancel()
        if reduceMotion {
            step.wrappedValue = totalSteps - 1
            return
        }
        step.wrappedValue = 0
        task.wrappedValue = Task {
            for index in 1 ..< totalSteps {
                try? await Task.sleep(nanoseconds: stepDelayNanoseconds)
                guard !Task.isCancelled else { return }
                await MainActor.run {
                    withAnimation(BirthmateMotion.standardSpring) {
                        step.wrappedValue = index
                    }
                }
            }
        }
    }

    static func cancel(task: Binding<Task<Void, Never>?>) {
        task.wrappedValue?.cancel()
        task.wrappedValue = nil
    }
}