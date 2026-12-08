import SwiftUI

enum Theme {
    static let bg      = Color(red: 0.031, green: 0.047, blue: 0.086)
    static let bg2     = Color(red: 0.047, green: 0.086, blue: 0.168)
    static let card    = Color(red: 0.066, green: 0.109, blue: 0.196)
    static let stroke  = Color(red: 0.149, green: 0.247, blue: 0.443)
    static let accent  = Color(red: 0.176, green: 0.486, blue: 1.0)
    static let cyan    = Color(red: 0.196, green: 0.847, blue: 1.0)
    static let danger  = Color(red: 1.0, green: 0.263, blue: 0.352)
    static let ok      = Color(red: 0.251, green: 0.949, blue: 0.553)
    static let textDim = Color.white.opacity(0.55)
}

struct CardBackground: ViewModifier {
    func body(content: Content) -> some View {
        content
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(Theme.card.opacity(0.92))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(Theme.stroke.opacity(0.55), lineWidth: 1)
            )
    }
}

extension View {
    func card() -> some View { modifier(CardBackground()) }

    func placeholder<Content: View>(
        when shouldShow: Bool,
        alignment: Alignment = .leading,
        @ViewBuilder placeholder: () -> Content
    ) -> some View {
        ZStack(alignment: alignment) {
            placeholder().opacity(shouldShow ? 1 : 0)
            self
        }
    }
}
