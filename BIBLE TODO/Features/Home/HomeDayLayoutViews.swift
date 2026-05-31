import SwiftUI

// MARK: - Shared home day layout (Home + Journey day detail + share export)

struct HomeDayVerseSection: View {
    let record: DailyRecord
    let fg: HomeForegroundStyle
    /// >1 for large export renders (e.g. share image).
    var fontScale: CGFloat = 1

    var body: some View {
        let verseSize = 29 * fontScale
        let refSize = 15 * fontScale

        VStack(spacing: 14 * fontScale) {
            Image(systemName: "quote.opening")
                .font(.system(size: 22 * fontScale, weight: .medium))
                .foregroundStyle(AppDesignTokens.accentDeep)
                .shadow(color: fg.legibilityShadow, radius: 0, x: 0, y: 1)

            Text("\"\(record.verse.text)\"")
                .font(AppDesignTokens.display(size: verseSize))
                .multilineTextAlignment(.center)
                .foregroundStyle(fg.primary)
                .lineSpacing(4 * fontScale)
                .tracking(-0.44)
                .minimumScaleFactor(0.85)
                .frame(maxWidth: .infinity)
                .shadow(color: fg.legibilityShadow, radius: 0, x: 0, y: 1)
                .shadow(color: fg.legibilityShadow.opacity(0.5), radius: 5 * fontScale, x: 0, y: 0)

            Text("— \(record.verse.reference)")
                .font(.system(size: refSize, weight: .medium))
                .foregroundStyle(AppDesignTokens.accentDeep)
                .tracking(0.6)
                .shadow(color: fg.legibilityShadow, radius: 0, x: 0, y: 1)
                .shadow(color: fg.legibilityShadow.opacity(0.45), radius: 4 * fontScale, x: 0, y: 0)
        }
    }
}

private struct HomeDayTaskTitleBody: View {
    let record: DailyRecord
    let fg: HomeForegroundStyle
    let isViewingToday: Bool
    var fontScale: CGFloat = 1

    var body: some View {
        VStack(alignment: .leading, spacing: 8 * fontScale) {
            Text(record.verse.taskTitle)
                .font(AppDesignTokens.display(size: 21 * fontScale))
                .foregroundStyle(fg.taskCardPrimary)
                .tracking(-0.21)
                .fixedSize(horizontal: false, vertical: true)

            Text(record.verse.taskDescription)
                .font(.system(size: 14 * fontScale, weight: .regular))
                .foregroundStyle(fg.taskCardSecondary)
                .lineSpacing(3 * fontScale)
                .fixedSize(horizontal: false, vertical: true)

            if !record.verse.taskQuote.isEmpty {
                Text(record.verse.taskQuote)
                    .font(.system(size: 12 * fontScale, weight: .regular, design: .default))
                    .italic()
                    .foregroundStyle(fg.taskCardTertiary)
                    .fixedSize(horizontal: false, vertical: true)
            }

            if !isViewingToday && !record.completed {
                Text("Past day — view only")
                    .font(.system(size: 12 * fontScale, weight: .regular, design: .default))
                    .foregroundStyle(fg.taskCardSecondary)
                    .padding(.top, 2 * fontScale)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

// MARK: - Liquid glass card chrome

/// Shared glass card background used by both the interactive and text-only task cards.
/// Layers a translucent material with a specular top-edge highlight and a soft outer glow,
/// emulating Apple's "liquid glass" aesthetic.
private struct LiquidGlassCardBackground: View {
    let fg: HomeForegroundStyle
    let corner: CGFloat

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: corner, style: .continuous)
                .fill(.ultraThinMaterial)

            RoundedRectangle(cornerRadius: corner, style: .continuous)
                .fill(fg.taskCardFill.opacity(0.42))

            LiquidGlassHighlight(corner: corner)
        }
        .clipShape(RoundedRectangle(cornerRadius: corner, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: corner, style: .continuous)
                .strokeBorder(
                    LinearGradient(
                        colors: [
                            Color.white.opacity(0.65),
                            Color.white.opacity(0.18),
                            Color.white.opacity(0.08),
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    ),
                    lineWidth: 1
                )
        )
        .shadow(color: fg.taskCardShadow.opacity(0.55), radius: 16, x: 0, y: 8)
        .shadow(color: Color.white.opacity(0.12), radius: 1, x: 0, y: -1)
    }
}

/// Inner specular sheen across the top third of the card.
private struct LiquidGlassHighlight: View {
    let corner: CGFloat

    var body: some View {
        VStack(spacing: 0) {
            LinearGradient(
                colors: [
                    Color.white.opacity(0.32),
                    Color.white.opacity(0.08),
                    Color.clear,
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .frame(maxHeight: 48)

            Spacer(minLength: 0)
        }
    }
}

struct HomeDayTaskCard<Trailing: View>: View {
    let record: DailyRecord
    let fg: HomeForegroundStyle
    let isViewingToday: Bool
    var fontScale: CGFloat = 1
    @ViewBuilder var trailing: () -> Trailing

    var body: some View {
        let padH = 22 * fontScale
        let padV = 22 * fontScale
        let corner: CGFloat = 26 * fontScale

        HStack(alignment: .center, spacing: 18 * fontScale) {
            HomeDayTaskTitleBody(record: record, fg: fg, isViewingToday: isViewingToday, fontScale: fontScale)
            trailing()
        }
        .padding(.horizontal, padH)
        .padding(.vertical, padV)
        .background(LiquidGlassCardBackground(fg: fg, corner: corner))
    }
}

/// Same glass task card as home, text only (for share image — no hold ring).
struct HomeDayTaskCardTextOnly: View {
    let record: DailyRecord
    let fg: HomeForegroundStyle
    var fontScale: CGFloat = 1
    var isViewingToday: Bool = true

    var body: some View {
        let padH = 22 * fontScale
        let padV = 22 * fontScale
        let corner: CGFloat = 26 * fontScale

        HomeDayTaskTitleBody(record: record, fg: fg, isViewingToday: isViewingToday, fontScale: fontScale)
            .padding(.horizontal, padH)
            .padding(.vertical, padV)
            .background(LiquidGlassCardBackground(fg: fg, corner: corner))
    }
}
