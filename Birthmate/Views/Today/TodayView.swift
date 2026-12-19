import SwiftUI

struct TodayView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @EnvironmentObject var birthdateStore: BirthdateStore
    @EnvironmentObject var notificationManager: NotificationManager
    @Namespace private var todayHeroNamespace
    @Binding var selectedTab: AppTab
    @AppStorage(NotificationPromptStore.seenStorageKey) private var hasSeenNotificationPrompt = false
    @StateObject private var viewModel = TodayViewModel()
    @State private var showNotificationPrompt = false
    @State private var navigationPath = NavigationPath()
    @State private var personShuffleCue = 0
    @State private var eventShuffleCue = 0
    #if DEBUG
    @State private var screenshotPersonDetailPushed = false
    #endif

    private var formattedDate: String {
        guard let month = birthdateStore.month, let day = birthdateStore.day else { return "" }
        return DateFormatting.birthdate(month: month, day: day)
    }

    private var greeting: String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 5..<12: return "Good morning"
        case 12..<17: return "Good afternoon"
        default: return "Good evening"
        }
    }

    var body: some View {
        NavigationStack(path: $navigationPath) {
            Group {
                if viewModel.isLoading && viewModel.featuredPerson == nil && viewModel.featuredEvent == nil {
                    loadingView
                } else if let error = viewModel.errorMessage,
                          viewModel.featuredPerson == nil && viewModel.featuredEvent == nil {
                    FeedErrorView(message: error) { await reload(forceRefresh: true) }
                } else {
                    scrollContent
                }
            }
            .background(Color(.systemGroupedBackground))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text("Today")
                        .font(.headline)
                }
                if viewModel.isRefreshing {
                    ToolbarItem(placement: .topBarTrailing) {
                        ProgressView()
                            .accessibilityLabel("Refreshing")
                    }
                }
            }
            .navigationDestination(for: TodayPersonRoute.self) { route in
                PersonDetailView(
                    item: route.item,
                    dateLabel: formattedDate,
                    heroNamespace: nil,
                    heroReduceMotion: reduceMotion
                )
            }
            .navigationDestination(for: TodayEventRoute.self) { route in
                EventDetailView(
                    item: route.item,
                    dateLabel: formattedDate,
                    isDeath: viewModel.isDeath(route.item),
                    heroNamespace: todayHeroNamespace,
                    heroReduceMotion: reduceMotion
                )
            }
        }
        .task(id: todayRefreshKey) { await reload(forceRefresh: false) }
        .sheet(isPresented: $showNotificationPrompt) {
            if let month = birthdateStore.month, let day = birthdateStore.day {
                DailyReminderPromptView(
                    dateLabel: formattedDate,
                    month: month,
                    day: day
                ) {
                    showNotificationPrompt = false
                    hasSeenNotificationPrompt = true
                }
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
            }
        }
        .onChange(of: viewModel.featuredPerson?.id) { _, _ in
            evaluateNotificationPrompt()
            #if DEBUG
            pushScreenshotPersonDetailIfNeeded()
            #endif
        }
        .onChange(of: viewModel.featuredEvent?.id) { _, _ in evaluateNotificationPrompt() }
    }

    #if DEBUG
    private func pushScreenshotPersonDetailIfNeeded() {
        guard !screenshotPersonDetailPushed,
              ScreenshotLaunchConfig.openFeaturedPersonDetail,
              let person = viewModel.featuredPerson else { return }
        screenshotPersonDetailPushed = true
        navigationPath.append(TodayPersonRoute(item: person))
    }
    #endif

    private func evaluateNotificationPrompt() {
        #if DEBUG
        if ScreenshotLaunchConfig.skipNotificationPrompt { return }
        #endif
        guard AppLaunchStore.launchCount >= 2,
              !hasSeenNotificationPrompt,
              !notificationManager.isEnabled,
              !showNotificationPrompt,
              viewModel.featuredPerson != nil || viewModel.featuredEvent != nil else { return }

        showNotificationPrompt = true
    }

    private var scrollContent: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: BirthmateSpacing.lg) {
                if let month = birthdateStore.month, let day = birthdateStore.day {
                    BirthdayBanner(month: month, day: day)
                }

                headerSection

                if let person = viewModel.featuredPerson {
                    featuredPersonSection(person)
                }

                if let event = viewModel.featuredEvent {
                    featuredEventSection(event)
                }

                statsStorySection
                exploreSection
                exploreHistorySection

                LastUpdatedLabel(date: viewModel.lastUpdated)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.top, 4)
            }
            .padding(BirthmateTheme.screenPadding)
        }
        .refreshable { await reload(forceRefresh: true) }
    }

    private var todayRefreshKey: String {
        guard let month = birthdateStore.month, let day = birthdateStore.day else { return "" }
        let formatter = DateFormatter()
        formatter.calendar = Calendar.current
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy-MM-dd"
        return "\(formatter.string(from: Date()))-\(month)-\(day)"
    }

    private var isBirthdayToday: Bool {
        guard let month = birthdateStore.month, let day = birthdateStore.day else { return false }
        let calendar = Calendar.current
        let now = Date()
        return calendar.component(.month, from: now) == month
            && calendar.component(.day, from: now) == day
    }

    private var headerSubtitle: String {
        if isBirthdayToday {
            return "Today's picks from everyone born on \(formattedDate)."
        }
        return "Daily highlights from your day — pull down or tap Another to shuffle."
    }

    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(greeting)
                .font(.title2.bold())

            Text(headerSubtitle)
                .font(.body)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    @ViewBuilder
    private func featuredPersonSection(_ person: OnThisDayItem) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            featuredSectionHeader(
                title: "Featured Birthmate",
                systemImage: "person.crop.circle.fill",
                actionTitle: "Another",
                shuffleCue: personShuffleCue
            ) {
                shuffleFeaturedPerson()
            }
            Button {
                navigationPath.append(TodayPersonRoute(item: person))
            } label: {
                FeaturedPersonCard(
                    item: person,
                    heroNamespace: nil,
                    heroReduceMotion: reduceMotion
                )
            }
            .buttonStyle(.plain)
            .id(person.id)
            .birthmateSuccessPulse(trigger: viewModel.featuredPerson?.id ?? "")
            .accessibilityLabel("Featured birthmate, \(person.displayName)")
            .accessibilityHint("Opens profile and biography")
        }
    }

    @ViewBuilder
    private func featuredEventSection(_ event: OnThisDayItem) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            featuredSectionHeader(
                title: "On This Day in History",
                systemImage: "clock.fill",
                actionTitle: "Another",
                shuffleCue: eventShuffleCue
            ) {
                shuffleFeaturedEvent()
            }
            Button {
                navigationPath.append(TodayEventRoute(item: event))
            } label: {
                FeaturedEventCard(
                    item: event,
                    isDeath: viewModel.isDeath(event),
                    heroNamespace: todayHeroNamespace,
                    heroReduceMotion: reduceMotion
                )
            }
            .buttonStyle(.plain)
            .id(event.id)
            .birthmateSuccessPulse(trigger: viewModel.featuredEvent?.id ?? "")
            .accessibilityLabel(
                viewModel.isDeath(event)
                    ? "Featured death on this day, \(event.displayText)"
                    : "Featured event, \(event.displayText)"
            )
            .accessibilityHint("Opens full history entry")
        }
    }

    private var statsStorySection: some View {
        Group {
            if viewModel.birthCount > 0 {
                Text("You share **\(formattedDate)** with **\(viewModel.birthCount.formatted())** birthmates and **\(viewModel.eventCount.formatted())** historical moments.")
                    .font(.subheadline)
                    .monospacedDigit()
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }

    private var exploreSection: some View {
        Button {
            selectedTab = .people
        } label: {
            ExploreRow(
                title: "See all birthmates",
                subtitle: "\(viewModel.birthCount.formatted()) people share \(formattedDate)",
                systemImage: "person.2.fill"
            )
        }
        .buttonStyle(.plain)
        .accessibilityLabel("See all birthmates")
        .accessibilityHint("Opens the Birthmates list")
    }

    private var exploreHistorySection: some View {
        Button {
            selectedTab = .history
        } label: {
            ExploreRow(
                title: "Browse history",
                subtitle: "\(viewModel.eventCount.formatted()) moments on \(formattedDate)",
                systemImage: "clock.fill"
            )
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Browse history")
        .accessibilityHint("Opens the On This Day tab")
    }

    private func featuredSectionHeader(
        title: String,
        systemImage: String,
        actionTitle: String,
        shuffleCue: Int,
        action: @escaping () -> Void
    ) -> some View {
        HStack(alignment: .center) {
            Label(title, systemImage: systemImage)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(BirthmateTheme.accent)

            Spacer()

            Button(action: action) {
                HStack(spacing: 4) {
                    Image(systemName: "arrow.triangle.2.circlepath")
                        .font(.caption2.weight(.semibold))
                        .birthmateSymbolShuffleCue(value: shuffleCue)
                    Text(actionTitle)
                }
                .font(.caption.weight(.semibold))
            }
                .buttonStyle(.bordered)
                .tint(BirthmateTheme.accent)
                .controlSize(.small)
                .buttonBorderShape(.capsule)
                .padding(.horizontal, BirthmateSpacing.xs)
                .birthmateMinTouchTarget()
                .accessibilityLabel("\(actionTitle), \(title)")
                .accessibilityHint(BirthmateAccessibility.shuffleHint(sectionName: title))
        }
        .accessibilityElement(children: .contain)
    }

    private var loadingView: some View {
        ScrollView {
            VStack(spacing: 16) {
                VStack(alignment: .leading, spacing: 0) {
                    RoundedRectangle(cornerRadius: BirthmateTheme.radiusHero)
                        .fill(Color(.secondarySystemGroupedBackground))
                        .frame(height: 200)
                    VStack(alignment: .leading, spacing: 8) {
                        RoundedRectangle(cornerRadius: 4)
                            .fill(Color(.secondarySystemGroupedBackground))
                            .frame(height: 18)
                        RoundedRectangle(cornerRadius: 4)
                            .fill(Color(.secondarySystemGroupedBackground))
                            .frame(width: 100, height: 14)
                        RoundedRectangle(cornerRadius: 4)
                            .fill(Color(.secondarySystemGroupedBackground))
                            .frame(height: 40)
                    }
                    .padding(BirthmateTheme.cardPadding)
                }
                .background(BirthmateTheme.heroCardBackground())

                RoundedRectangle(cornerRadius: BirthmateTheme.radiusHero)
                    .fill(Color(.secondarySystemGroupedBackground))
                    .frame(height: 100)
            }
            .padding(BirthmateTheme.screenPadding)
        }
        .redacted(reason: .placeholder)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Loading today's highlights")
    }

    private func shuffleFeaturedPerson() {
        let previousID = viewModel.featuredPerson?.id
        viewModel.showAnotherFeaturedPerson()
        personShuffleCue += 1
        if viewModel.featuredPerson?.id == previousID {
            BirthmateHaptics.success()
        }
    }

    private func shuffleFeaturedEvent() {
        let previousID = viewModel.featuredEvent?.id
        viewModel.showAnotherFeaturedEvent()
        eventShuffleCue += 1
        if viewModel.featuredEvent?.id == previousID {
            BirthmateHaptics.success()
        }
    }

    private func reload(forceRefresh: Bool = false) async {
        guard let month = birthdateStore.month, let day = birthdateStore.day else { return }
        await viewModel.load(month: month, day: day, forceRefresh: forceRefresh)
    }
}

struct FeaturedPersonCard: View {
    let item: OnThisDayItem
    var heroNamespace: Namespace.ID?
    var heroReduceMotion: Bool = false

    private var snippet: String {
        if let extract = item.primaryPage?.extract, !extract.isEmpty {
            return WikiFormatting.plainText(from: extract)
        }
        return WikiFormatting.plainText(from: item.text)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            FeaturedPortraitView(
                urlString: item.primaryPage?.thumbnail?.source,
                wikiTitle: item.primaryPage?.title,
                heroNamespace: heroNamespace,
                heroMatchPhotoID: TodayHeroMatchID.personPhoto(item.id),
                heroIsSource: true,
                heroReduceMotion: heroReduceMotion
            )
            .clipShape(
                UnevenRoundedRectangle(
                    topLeadingRadius: BirthmateTheme.radiusHero,
                    bottomLeadingRadius: 0,
                    bottomTrailingRadius: 0,
                    topTrailingRadius: BirthmateTheme.radiusHero,
                    style: .continuous
                )
            )

            HStack(alignment: .top, spacing: 10) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(item.displayName)
                        .font(.title3.bold())
                        .foregroundStyle(.primary)
                        .lineLimit(3)
                        .minimumScaleFactor(0.85)
                        .fixedSize(horizontal: false, vertical: true)

                    if let year = item.birthYear {
                        Text("Born \(String(year))")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(BirthmateTheme.accent)
                    }

                    if !snippet.isEmpty {
                        Text(snippet)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .lineLimit(2)
                    }
                }

                Spacer(minLength: 0)

                Image(systemName: "chevron.right")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.tertiary)
                    .padding(.top, 4)
            }
            .padding(16)
        }
        .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
        .background(BirthmateTheme.heroCardBackground())
    }
}

struct FeaturedEventCard: View {
    let item: OnThisDayItem
    var isDeath: Bool = false
    var heroNamespace: Namespace.ID?
    var heroReduceMotion: Bool = false

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            VStack(alignment: .leading, spacing: 6) {
                if isDeath {
                    HistoryDeathMarker()
                }
                if let year = item.eventYear {
                    Text(String(year))
                        .font(.title3.bold().monospacedDigit())
                        .foregroundStyle(isDeath ? .secondary : BirthmateTheme.accent)
                        .birthmateMatchedHero(
                            id: TodayHeroMatchID.eventYear(item.id),
                            in: heroNamespace,
                            isSource: true,
                            reduceMotion: heroReduceMotion
                        )
                }
            }
            .frame(width: 56, alignment: .leading)

            VStack(alignment: .leading, spacing: 6) {
                Text(item.displayText)
                    .font(.body.weight(.medium))
                    .foregroundStyle(.primary)
                    .lineLimit(4)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Spacer(minLength: 0)

            Image(systemName: "chevron.right")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.tertiary)
        }
        .padding(16)
        .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
        .background(BirthmateTheme.heroCardBackground())
        .birthmateMatchedHero(
            id: TodayHeroMatchID.eventCard(item.id),
            in: heroNamespace,
            isSource: true,
            reduceMotion: heroReduceMotion
        )
    }
}

struct ExploreRow: View {
    let title: String
    let subtitle: String
    let systemImage: String

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: systemImage)
                .font(.title3)
                .foregroundStyle(BirthmateTheme.accent)
                .frame(width: 36)

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.body.weight(.semibold))
                    .foregroundStyle(.primary)
                Text(subtitle)
                    .font(.caption)
                    .monospacedDigit()
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Image(systemName: "chevron.right")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.tertiary)
        }
        .padding(.vertical, 14)
        .frame(maxWidth: .infinity, minHeight: 48, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: BirthmateTheme.radiusCard, style: .continuous)
                .fill(Color(.secondarySystemGroupedBackground))
        )
    }
}

#Preview {
    TodayView(selectedTab: .constant(.today))
        .environmentObject(BirthdateStore())
        .environmentObject(NotificationManager())
}

struct TodayPersonRoute: Hashable {
    let item: OnThisDayItem
}

struct TodayEventRoute: Hashable {
    let item: OnThisDayItem
}
