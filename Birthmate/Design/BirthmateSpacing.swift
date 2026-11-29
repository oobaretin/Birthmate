import CoreGraphics

/// 4pt base spacing scale — reuse instead of magic numbers.
enum BirthmateSpacing {
    static let xxs: CGFloat = 4
    static let xs: CGFloat = 8
    static let sm: CGFloat = 12
    static let md: CGFloat = 16
    static let lg: CGFloat = 20
    static let xl: CGFloat = 24
    static let xxl: CGFloat = 32

    /// Screen edge inset (Today scroll, onboarding).
    static let screen: CGFloat = 20

    /// In-card padding (hero text, explore rows).
    static let card: CGFloat = 16

    /// Apple HIG minimum hit target.
    static let minTouchTarget: CGFloat = 44
}