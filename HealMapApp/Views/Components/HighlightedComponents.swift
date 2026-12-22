import SwiftUI

public extension Color {
    static let healTeal = Color(red: 0.0, green: 0.50, blue: 0.50)
    static let healDeepTeal = Color(red: 0.0, green: 0.35, blue: 0.38)
    static let healIndigo = Color(red: 0.24, green: 0.32, blue: 0.71)
    static let healEmerald = Color(red: 0.09, green: 0.58, blue: 0.38)
    static let healSurface = Color(.secondarySystemGroupedBackground)
}

public struct StatusBadge: View {
    public let text: String
    public let color: Color

    public init(text: String, color: Color) {
        self.text = text
        self.color = color
    }

    public var body: some View {
        Text(text.uppercased())
            .font(.caption2.weight(.bold))
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(color.opacity(0.14))
            .foregroundStyle(color)
            .clipShape(Capsule())
    }
}

public func colorForSeverity(_ severity: String) -> Color {
    switch severity.lowercased() {
    case "danger", "urgent", "high", "cancelled":
        return .red
    case "warning", "attention", "medium", "pending":
        return .orange
    case "safe", "normal", "low", "confirmed", "completed":
        return .healEmerald
    default:
        return .healTeal
    }
}

public struct HighlightedPillarCard: View {
    public let badge: String
    public let title: String
    public let subtitle: String
    public let metricValue: String
    public let metricLabel: String
    public let iconName: String
    public let gradientColors: [Color]
    public let action: () -> Void

    public init(
        badge: String,
        title: String,
        subtitle: String,
        metricValue: String,
        metricLabel: String,
        iconName: String,
        gradientColors: [Color],
        action: @escaping () -> Void
    ) {
        self.badge = badge
        self.title = title
        self.subtitle = subtitle
        self.metricValue = metricValue
        self.metricLabel = metricLabel
        self.iconName = iconName
        self.gradientColors = gradientColors
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text(badge)
                        .font(.caption2.weight(.heavy))
                        .padding(.horizontal, 9)
                        .padding(.vertical, 4)
                        .background(Color.white.opacity(0.22))
                        .clipShape(Capsule())

                    Spacer()

                    Image(systemName: iconName)
                        .font(.title2.weight(.semibold))
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.headline.weight(.bold))
                    Text(subtitle)
                        .font(.caption)
                        .opacity(0.9)
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)
                }

                HStack(alignment: .firstTextBaseline) {
                    Text(metricValue)
                        .font(.title.weight(.heavy))
                    Text(metricLabel)
                        .font(.caption.weight(.medium))
                        .opacity(0.9)
                    Spacer()
                    Image(systemName: "arrow.right.circle.fill")
                        .font(.title3)
                }
            }
            .foregroundStyle(.white)
            .padding(16)
            .background(
                LinearGradient(colors: gradientColors, startPoint: .topLeading, endPoint: .bottomTrailing)
            )
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            .shadow(color: gradientColors.first?.opacity(0.28) ?? .clear, radius: 10, x: 0, y: 6)
        }
        .buttonStyle(.plain)
    }
}

public struct MetricPill: View {
    public let icon: String
    public let title: String
    public let value: String
    public let tint: Color

    public init(icon: String, title: String, value: String, tint: Color = .healTeal) {
        self.icon = icon
        self.title = title
        self.value = value
        self.tint = tint
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.caption)
                    .foregroundStyle(tint)
                Text(title)
                    .font(.caption2.weight(.medium))
                    .foregroundStyle(.secondary)
            }
            Text(value)
                .font(.headline.weight(.bold))
                .foregroundStyle(.primary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }
}
