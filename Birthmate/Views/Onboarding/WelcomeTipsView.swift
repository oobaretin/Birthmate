import SwiftUI

private enum WelcomeTipsReveal {
    static let header = 0
    static let todayTip = 1
    static let birthmatesTip = 2
    static let historyTip = 3
    static let footer = 4
    static let totalSteps = 5
}

struct WelcomeTipsView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @EnvironmentObject private var birthdateStore: BirthdateStore
    var onComplete: () -> Void
    @State private var revealStep = 0
    @State private var revealTask: Task<Void, Never>?

    private var birthdaySubtitle: String? {
        guard let month = birthdateStore.month, let day = birthdateStore.day else { return nil }
        return "Your day is \(DateFormatting.birthdate(month: month, day: day))"
    }

    var body: some View {
        ZStack {
            BirthmateTheme.onboardingGradient
                .ignoresSafeArea()

            VStack(spacing: 0) {
                ScrollView {
                    VStack(spacing: 24) {
                        header
                            .birthmateStagedStep(WelcomeTipsReveal.header, activeStep: revealStep)

                        VStack(spacing: 12) {
                            tipCard(
                                icon: "sparkles",
                                title: "Today",
                                message: "Your daily birthmate and history highlight — tap Another to shuffle."
                            )
                            .birthmateStagedStep(WelcomeTipsReveal.todayTip, activeStep: revealStep)

                            tipCard(
                                icon: "person.2.fill",
                                title: "Birthmates",
                                message: "Everyone born on your day. Favorite anyone you want to keep."
                            )
                            .birthmateStagedStep(WelcomeTipsReveal.birthmatesTip, activeStep: revealStep)

                            tipCard(
                                icon: "clock.fill",
                                title: "On This Day",
                                message: "Events, highlights, and notable moments from history on your date."
                            )
                            .birthmateStagedStep(WelcomeTipsReveal.historyTip, activeStep: revealStep)
                        }

                        Text("Birthday Circle preview lives on Today. Change your date anytime in Settings.")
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

            Text("Welcome to Birthmate")
                .font(.title2.bold())
                .multilineTextAlignment(.center)

            if let birthdaySubtitle {
                Text(birthdaySubtitle)
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(BirthmateTheme.accent)
            }

            Text("Three places to explore your birthday.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(.top, 8)
    }

    private func tipCard(icon: String, title: String, message: String) -> some View {
        HStack(alignment: .top, spacing: 14) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(BirthmateTheme.accent)
                .birthmateSymbolReplace()
                .frame(width: 36, height: 36)
                .background(BirthmateTheme.accent.opacity(0.12))
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.subheadline.weight(.semibold))
                Text(message)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Spacer(minLength: 0)
        }
        .padding(14)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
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
