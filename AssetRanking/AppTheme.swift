import SwiftUI

/// 화면 바탕과 글자는 시스템 회색만 쓰고, 색은 단추(자두색)와 아파트의 불 켜진 창(호박색)에만 둔다.
enum AppTheme {
    static let accent = Color(light: 0x5B2A7A, dark: 0xC9A2E4)
    static let onAccent = Color(light: 0xFFFFFF, dark: 0x1E1028)

    static let page = Color(light: 0xF7F7F8, dark: 0x141415)
    static let card = Color(light: 0xFFFFFF, dark: 0x1C1C1E)
    static let hairline = Color.primary.opacity(0.08)

    static let wave = Color(hex: 0x5B2A7A)

    // 아파트: 밝은 화면에서도 늘 밤 풍경
    static let night = Color(hex: 0x241530)
    static let windowOff = Color(hex: 0x47345A)
    static let windowBelow = Color(hex: 0x7A6690)
    static let windowLit = Color(hex: 0xFFC46B)
    static let nightText = Color(hex: 0xEDE6F2)
    static let nightMuted = Color(hex: 0xB3A3C1)

    static let radius: CGFloat = 16
    static let controlRadius: CGFloat = 12
}

extension Color {
    init(hex: UInt32) {
        self.init(.sRGB, red: Double(hex >> 16 & 0xFF) / 255, green: Double(hex >> 8 & 0xFF) / 255, blue: Double(hex & 0xFF) / 255)
    }

    init(light: UInt32, dark: UInt32) {
        self.init(uiColor: UIColor { UIColor(Color(hex: $0.userInterfaceStyle == .dark ? dark : light)) })
    }
}

struct PrimaryButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.body.weight(.semibold))
            .foregroundStyle(AppTheme.onAccent)
            .frame(maxWidth: .infinity, minHeight: 52)
            .background(AppTheme.accent, in: RoundedRectangle(cornerRadius: AppTheme.controlRadius))
            .opacity(isEnabled ? (configuration.isPressed ? 0.8 : 1) : 0.4)
    }
}

extension View {
    func cardStyle() -> some View {
        padding(20)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(AppTheme.card, in: RoundedRectangle(cornerRadius: AppTheme.radius))
            .overlay(RoundedRectangle(cornerRadius: AppTheme.radius).strokeBorder(AppTheme.hairline))
    }
}
