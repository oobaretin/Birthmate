import SwiftUI

enum WikiImageLoader {
    static func load(from urlString: String?, width: Int = 330) async -> UIImage? {
        guard let resolved = WikiImageURL.resolved(urlString, width: width),
              let url = WikiImageURL.url(from: resolved) else { return nil }

        var request = URLRequest(url: url)
        request.setValue("Birthmate/1.0 (iOS app; contact: github.com/oobaretin/Birthmate)", forHTTPHeaderField: "User-Agent")

        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            guard let http = response as? HTTPURLResponse,
                  (200...299).contains(http.statusCode),
                  let image = UIImage(data: data) else { return nil }
            return image
        } catch {
            return nil
        }
    }
}

actor WikiPersonImageService {
    static let shared = WikiPersonImageService()

    private var cache: [String: UIImage] = [:]

    func image(primaryURL: String?, wikiTitle: String?, width: Int = 330) async -> UIImage? {
        let cacheKey = "\(primaryURL ?? "")|\(wikiTitle ?? "")|\(width)"
        if let cached = cache[cacheKey] { return cached }

        if let primaryURL,
           let loaded = await WikiImageLoader.load(from: primaryURL, width: width) {
            cache[cacheKey] = loaded
            return loaded
        }

        if let wikiTitle,
           let thumbURL = await WikipediaSummaryService.shared.fetchThumbnailURL(title: wikiTitle),
           let loaded = await WikiImageLoader.load(from: thumbURL, width: width) {
            cache[cacheKey] = loaded
            return loaded
        }

        return nil
    }

    func fullSizeImage(primaryURL: String?, wikiTitle: String?) async -> UIImage? {
        let cacheKey = "full|\(primaryURL ?? "")|\(wikiTitle ?? "")"
        if let cached = cache[cacheKey] { return cached }

        var candidates: [String] = []
        if let primaryURL {
            candidates.append(primaryURL)
            if let resolved = WikiImageURL.resolved(primaryURL, width: 1200) {
                candidates.append(resolved)
            }
        }
        if let wikiTitle,
           let originalURL = await WikipediaSummaryService.shared.fetchOriginalImageURL(title: wikiTitle) {
            candidates.append(originalURL)
            if let resolved = WikiImageURL.resolved(originalURL, width: 1200) {
                candidates.append(resolved)
            }
        }

        for candidate in candidates {
            if let loaded = await WikiImageLoader.load(from: candidate, width: 1200) {
                cache[cacheKey] = loaded
                return loaded
            }
        }

        return await image(primaryURL: primaryURL, wikiTitle: wikiTitle, width: 800)
    }
}

struct PersonThumbnailView: View {
    let urlString: String?
    var wikiTitle: String?
    var size: CGFloat = 56

    @State private var image: UIImage?

    private var loadKey: String {
        "\(urlString ?? "")|\(wikiTitle ?? "")"
    }

    var body: some View {
        Group {
            if let image {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
                    .frame(width: size, height: size)
                    .clipShape(Circle())
            } else {
                placeholder
            }
        }
        .task(id: loadKey) {
            await loadImage()
        }
    }

    private var placeholder: some View {
        Circle()
            .fill(BirthmateTheme.accent.opacity(0.15))
            .overlay(
                Image(systemName: "person.fill")
                    .foregroundStyle(BirthmateTheme.accent)
            )
            .frame(width: size, height: size)
    }

    private func loadImage() async {
        image = nil
        let loaded = await WikiPersonImageService.shared.image(
            primaryURL: urlString,
            wikiTitle: wikiTitle,
            width: 330
        )
        await MainActor.run { image = loaded }
    }
}

/// Wide hero photo for Today featured cards — full width, height follows aspect ratio (no side gutters).
struct FeaturedPortraitView: View {
    let urlString: String?
    var wikiTitle: String?
    /// Caps very tall portraits; wide landscape shots size naturally from width.
    var maxBandHeight: CGFloat = 340
    var minBandHeight: CGFloat = 120
    var heroNamespace: Namespace.ID?
    var heroMatchPhotoID: TodayHeroMatchID?
    var heroIsSource: Bool = true
    var heroReduceMotion: Bool = false

    private enum LoadState: Equatable {
        case loading
        case loaded
        case unavailable
    }

    @State private var image: UIImage?
    @State private var loadState: LoadState = .loading

    private var loadKey: String {
        "\(urlString ?? "")|\(wikiTitle ?? "")|\(maxBandHeight)"
    }

    var body: some View {
        Group {
            switch loadState {
            case .loading:
                ProgressView()
                    .tint(BirthmateTheme.accent)
                    .frame(maxWidth: .infinity, minHeight: minBandHeight, maxHeight: minBandHeight)
                    .accessibilityLabel("Loading photo")
            case .loaded:
                if let image {
                    Image(uiImage: image)
                        .resizable()
                        .aspectRatio(image.size, contentMode: .fit)
                        .frame(maxWidth: .infinity)
                        .frame(maxHeight: maxBandHeight, alignment: .top)
                        .accessibilityLabel("Photo from Wikipedia")
                }
            case .unavailable:
                VStack(spacing: 8) {
                    Image(systemName: "person.fill")
                        .font(.system(size: 44))
                        .foregroundStyle(BirthmateTheme.accent.opacity(0.45))
                        .accessibilityHidden(true)
                    Text("No photo on Wikipedia")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity, minHeight: minBandHeight, maxHeight: minBandHeight)
                .accessibilityElement(children: .combine)
                .accessibilityLabel("No photo available on Wikipedia")
            }
        }
        .frame(maxWidth: .infinity)
        .background(Color(.secondarySystemGroupedBackground))
        .birthmateMatchedHero(
            id: heroMatchPhotoID ?? TodayHeroMatchID.personPhoto(""),
            in: heroMatchPhotoID == nil ? nil : heroNamespace,
            isSource: heroIsSource,
            reduceMotion: heroReduceMotion
        )
        .task(id: loadKey) {
            await loadImage()
        }
    }

    private func loadImage() async {
        await MainActor.run {
            image = nil
            loadState = .loading
        }
        let loaded = await WikiPersonImageService.shared.image(
            primaryURL: urlString,
            wikiTitle: wikiTitle,
            width: 800
        )
        await MainActor.run {
            image = loaded
            loadState = loaded == nil ? .unavailable : .loaded
        }
    }
}

struct PersonHeroImageView: View {
    let urlString: String?
    var wikiTitle: String?
    var heroNamespace: Namespace.ID?
    var heroMatchPhotoID: TodayHeroMatchID?
    var heroIsSource: Bool = false
    var heroReduceMotion: Bool = false

    @State private var previewImage: UIImage?
    @State private var fullScreenImage: UIImage?
    @State private var showFullScreen = false

    private var loadKey: String {
        "\(urlString ?? "")|\(wikiTitle ?? "")"
    }

    var body: some View {
        Group {
            if let previewImage {
                Button(action: presentFullScreen) {
                    Image(uiImage: previewImage)
                        .resizable()
                        .scaledToFit()
                        .frame(maxWidth: .infinity)
                        .frame(maxHeight: 340)
                        .background(Color(.secondarySystemBackground))
                        .overlay(alignment: .bottomTrailing) {
                            Label("View full photo", systemImage: "arrow.up.left.and.arrow.down.right")
                                .font(.caption.weight(.semibold))
                                .padding(.horizontal, 10)
                                .padding(.vertical, 6)
                                .background(.ultraThinMaterial)
                                .clipShape(Capsule())
                                .padding(10)
                        }
                }
                .buttonStyle(.plain)
                .accessibilityLabel("View full photo")
            } else {
                heroPlaceholder
            }
        }
        .birthmateMatchedHero(
            id: heroMatchPhotoID ?? TodayHeroMatchID.personPhoto(""),
            in: heroMatchPhotoID == nil ? nil : heroNamespace,
            isSource: heroIsSource,
            reduceMotion: heroReduceMotion
        )
        .task(id: loadKey) {
            await loadPreview()
        }
        .fullScreenCover(isPresented: $showFullScreen) {
            FullScreenImageView(image: fullScreenImage ?? previewImage ?? UIImage())
        }
    }

    private var heroPlaceholder: some View {
        Rectangle()
            .fill(BirthmateTheme.accent.opacity(0.12))
            .frame(height: 180)
            .overlay(
                Image(systemName: "person.fill")
                    .font(.system(size: 48))
                    .foregroundStyle(BirthmateTheme.accent.opacity(0.5))
            )
    }

    private func loadPreview() async {
        previewImage = nil
        let loaded = await WikiPersonImageService.shared.image(
            primaryURL: urlString,
            wikiTitle: wikiTitle,
            width: 800
        )
        await MainActor.run { previewImage = loaded }
    }

    private func presentFullScreen() {
        guard let previewImage else { return }
        fullScreenImage = previewImage
        showFullScreen = true

        Task {
            if let loaded = await WikiPersonImageService.shared.fullSizeImage(
                primaryURL: urlString,
                wikiTitle: wikiTitle
            ) {
                await MainActor.run { fullScreenImage = loaded }
            }
        }
    }
}

struct FullScreenImageView: View {
    let image: UIImage
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack(alignment: .topTrailing) {
            Color.black.ignoresSafeArea()

            if image.size.width > 0, image.size.height > 0 {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .padding()
            } else {
                ProgressView()
                    .tint(.white)
            }

            Button {
                dismiss()
            } label: {
                Image(systemName: "xmark.circle.fill")
                    .font(.system(size: 28))
                    .symbolRenderingMode(.palette)
                    .foregroundStyle(.white, .black.opacity(0.35))
                    .padding()
            }
            .accessibilityLabel("Close")
        }
    }
}

struct SkeletonPersonRow: View {
    var body: some View {
        HStack(spacing: 12) {
            Circle()
                .fill(Color(.systemGray5))
                .frame(width: 50, height: 50)
            VStack(alignment: .leading, spacing: 6) {
                RoundedRectangle(cornerRadius: 4)
                    .fill(Color(.systemGray5))
                    .frame(height: 14)
                RoundedRectangle(cornerRadius: 4)
                    .fill(Color(.systemGray6))
                    .frame(width: 120, height: 12)
            }
        }
        .padding(.vertical, 4)
        .redacted(reason: .placeholder)
    }
}

struct SkeletonEventRow: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            RoundedRectangle(cornerRadius: 4)
                .fill(Color(.systemGray5))
                .frame(width: 48, height: 12)
            RoundedRectangle(cornerRadius: 4)
                .fill(Color(.systemGray6))
                .frame(height: 14)
            RoundedRectangle(cornerRadius: 4)
                .fill(Color(.systemGray6))
                .frame(width: 220, height: 14)
        }
        .padding(.vertical, 4)
        .redacted(reason: .placeholder)
    }
}

struct FeedErrorView: View {
    let message: String
    let retry: () async -> Void

    var body: some View {
        ContentUnavailableView {
            Label("Couldn't Load", systemImage: "wifi.slash")
        } description: {
            Text(message)
        } actions: {
            Button("Try Again") {
                Task { await retry() }
            }
            .buttonStyle(.borderedProminent)
            .tint(BirthmateTheme.accent)
            .controlSize(.large)
            .birthmateMinTouchTarget()
            .accessibilityHint("Retries loading content from the network")
        }
    }
}

struct FeedEmptyView: View {
    let title: String
    let systemImage: String
    let message: String

    var body: some View {
        ContentUnavailableView(title, systemImage: systemImage, description: Text(message))
    }
}

struct HistoryDeathMarker: View {
    enum Style {
        case compact
        case badge
    }

    var style: Style = .compact

    var body: some View {
        switch style {
        case .compact:
            Image(systemName: "leaf.fill")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
                .accessibilityLabel("Death on this day")
        case .badge:
            Label("Died on this day", systemImage: "leaf.fill")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
                .background(Color.secondary.opacity(0.12))
                .clipShape(Capsule())
        }
    }
}

struct StatBadge: View {
    let value: Int
    let label: String
    let icon: String

    var body: some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .font(.caption)
                .foregroundStyle(BirthmateTheme.accent)
            Text("\(value)")
                .font(.headline.monospacedDigit())
            Text(label)
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
}
