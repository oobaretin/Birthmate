import SwiftUI

private enum WelcomeTipsReveal {
    static let header = 0
    static let hero = 1
    static let footer = 2
    static let totalSteps = 3
}

struct WelcomeTipsView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @EnvironmentObject private var birthdateStore: BirthdateStore
    var onComplete: () -> Void
    @State private var revealStep = 0
    @State private var revealTask: Task<Void, Never>?

    private var birthdaySubtitle: String? {
        guard let month = birthdateStore.month, let day = birthdateStore.day else { return nil }
        return DateFormatting.birthdate(month: month, day: day)
    }

    var body: some View {
        ZStack {
            BirthmateTheme.onboardingGradient
                .ignoresSafeArea()

            VStack(spacing: 0) {
                ScrollView {
                    VStack(spacing: 28) {
                        header
                            .birthmateStagedStep(WelcomeTipsReveal.header, activeStep: revealStep)

                        hero
                            .birthmateStagedStep(WelcomeTipsReveal.hero, activeStep: revealStep)

                        Text("Change your date anytime in Settings.")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 8)
                            .birthmateStagedStep(WelcomeTipsReveal.footer, activeStep: revealStep, dimPastSteps: false)
                    }
                    .padding(.horizontal, 24)
                    .padding(.top, 8)
                    .padding(.bottom, 16)
                }

                Button(action: onComplete) {
                    Text("Get started")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(BirthmateTheme.accent.gradient)
                        .foregroundStyle(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                }
                .padding(.horizontal, 24)
                .padding(.vertical, 16)
                .background(.ultraThinMaterial)
                .birthmateStagedStep(WelcomeTipsReveal.footer, activeStep: revealStep, dimPastSteps: false)
            }
        }
        .onAppear {
            BirthmateStagedReveal.run(
                totalSteps: WelcomeTipsReveal.totalSteps,
                reduceMotion: reduceMotion,
                step: $revealStep,
                task: $revealTask
            )
        }
        .onDisappear {
            BirthmateStagedReveal.cancel(task: $revealTask)
        }
    }

    private var header: some View {
        VStack(spacing: 14) {
            AppLogoView(size: 96, cornerRadius: 21)

            Text("You're all set")
                .font(.title2.bold())
                .multilineTextAlignment(.center)

            if let birthdaySubtitle {
                Text(birthdaySubtitle)
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(BirthmateTheme.accent)
            }
        }
        .padding(.top, 8)
    }

    private var hero: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(alignment: .firstTextBaseline, spacing: 10) {
                Image(systemName: "sun.max.fill")
                    .font(.title2)
                    .foregroundStyle(BirthmateTheme.accent)
                Text("Start on Today")
                    .font(.title3.bold())
            }

            Text("Each morning you get one featured birthmate and one history moment on your date. Tap **Another** to shuffle.")
                .font(.body)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)

            VStack(alignment: .leading, spacing: 10) {
                Label("Birthmates — full list and favorites", systemImage: "person.2.fill")
                Label("On This Day — browse every moment", systemImage: "clock.fill")
            }
            .font(.subheadline)
            .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

enum WelcomeTipsStore {
    static let seenStorageKey = "birthmate_has_seen_welcome_tips"

    static var shouldShow: Bool {
        !UserDefaults.standard.bool(forKey: seenStorageKey)
    }

    static func markSeen() {
        UserDefaults.standard.set(true, forKey: seenStorageKey)
    }
}

#Preview {
    WelcomeTipsView(onComplete: {})
        .environmentObject(BirthdateStore())
}