import SwiftUI

enum BirthmateAccessibility {
    static func shuffleHint(sectionName: String) -> String {
        "Shows a different \(sectionName.lowercased()) for your birth date."
    }
}

extension View {
    /// Ensures at least 44×44 pt hit target (Fitts's Law).
    func birthmateMinTouchTarget(alignment: Alignment = .center) -> some View {
        frame(
            minWidth: BirthmateSpacing.minTouchTarget,
            minHeight: BirthmateSpacing.minTouchTarget,
            alignment: alignment
        )
        .contentShape(Rectangle())
    }
}