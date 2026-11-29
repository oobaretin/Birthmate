import SwiftUI

/// Shared IDs for Today → detail hero morph (iOS 17 `matchedGeometryEffect`).
enum TodayHeroMatchID: Hashable {
    case personPhoto(String)
    case personName(String)
    case eventCard(String)
    case eventYear(String)
}

private struct MatchedHeroModifier<ID: Hashable>: ViewModifier {
    let id: ID
    let namespace: Namespace.ID?
    let isSource: Bool
    let reduceMotion: Bool

    func body(content: Content) -> some View {
        if let namespace, !reduceMotion {
            content.matchedGeometryEffect(id: id, in: namespace, properties: .frame, isSource: isSource)
        } else {
            content
        }
    }
}

extension View {
    func birthmateMatchedHero<ID: Hashable>(
        id: ID,
        in namespace: Namespace.ID?,
        isSource: Bool,
        reduceMotion: Bool
    ) -> some View {
        modifier(MatchedHeroModifier(id: id, namespace: namespace, isSource: isSource, reduceMotion: reduceMotion))
    }
}