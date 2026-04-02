import SwiftUI

/// Displays the current tier level as a compact badge.
struct TierBadgeView: View {
    let tier: TierLevel
    var isCompact: Bool = false

    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: tier.icon)
                .font(.system(size: isCompact ? 10 : 12, weight: .semibold))

            if !isCompact {
                Text(tier.displayName)
                    .font(.system(size: 11, weight: .semibold))
            }
        }
        .foregroundStyle(Color.tierColor(for: tier))
        .padding(.horizontal, isCompact ? 6 : 10)
        .padding(.vertical, 4)
        .background(
            Color.tierColor(for: tier).opacity(0.12),
            in: Capsule()
        )
    }
}

/// Tier selection control for switching between tiers.
struct TierSelectorView: View {
    @Binding var selectedTier: TierLevel

    var body: some View {
        HStack(spacing: 2) {
            ForEach(TierLevel.allCases) { tier in
                Button {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                        selectedTier = tier
                    }
                } label: {
                    HStack(spacing: 5) {
                        Image(systemName: tier.icon)
                            .font(.system(size: 11, weight: .medium))
                        Text(tier.displayName)
                            .font(.system(size: 12, weight: .medium))
                    }
                    .foregroundStyle(selectedTier == tier ? .white : .secondary)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 7)
                    .background {
                        if selectedTier == tier {
                            Capsule()
                                .fill(Color.tierColor(for: tier))
                                .shadow(color: Color.tierColor(for: tier).opacity(0.3), radius: 4, y: 2)
                        }
                    }
                }
                .buttonStyle(.plain)
            }
        }
        .padding(3)
        .background(.quaternary.opacity(0.5), in: Capsule())
    }
}

/// Card container used throughout the app.
struct CardView<Content: View>: ViewModifier {
    func body(content: Content) -> some View {
        content
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(.background)
                    .shadow(color: .black.opacity(0.06), radius: 8, y: 2)
            )
    }
}

extension View {
    func card() -> some View {
        modifier(CardView())
    }
}
