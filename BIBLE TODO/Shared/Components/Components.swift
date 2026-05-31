import SwiftUI

/// Dawn radial gradient background used by Journey, Settings, and other non-Home screens.
struct AppBackgroundView: View {
    var body: some View {
        GeometryReader { geo in
            RadialGradient(
                colors: [AppDesignTokens.bgCenter, AppDesignTokens.bgMid, AppDesignTokens.bgEdge],
                center: UnitPoint(x: 0.5, y: -0.1),
                startRadius: 0,
                endRadius: geo.size.height * 0.9
            )
        }
        .ignoresSafeArea()
    }
}

struct HomeWallpaperBackgroundView: View {
    let wallpaper: HomeWallpaper

    var body: some View {
        GeometryReader { geo in
            Group {
                if let assetName = wallpaper.imageAssetName {
                    Image(assetName)
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                        .overlay(Color.black.opacity(0.18))
                } else if let gradient = wallpaper.homeLinearGradient {
                    gradient
                } else {
                    wallpaper.solidBackgroundColor
                }
            }
            .frame(width: geo.size.width, height: geo.size.height)
            .clipped()
        }
        .ignoresSafeArea()
    }
}

/// Circular press-and-hold control for the Home task card.
struct HomePressHoldCircleView: View {
    let progress: Double
    let isCompleted: Bool
    let isInteractive: Bool
    let primaryText: Color
    let secondaryText: Color
    let accent: Color
    let accentSoft: Color

    let onPress: () -> Void
    let onRelease: () -> Void

    private let diameter: CGFloat = 88
    private let ringWidth: CGFloat = 3.5

    private var inProgress: Bool {
        isInteractive && !isCompleted && progress > 0 && progress < 1
    }

    var body: some View {
        let gesture = DragGesture(minimumDistance: 0)
            .onChanged { _ in
                guard isInteractive, !isCompleted else { return }
                onPress()
            }
            .onEnded { _ in
                guard isInteractive, !isCompleted else { return }
                onRelease()
            }

        VStack(spacing: 10) {
            ZStack {
                if isCompleted {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [AppDesignTokens.accent, AppDesignTokens.accentDeep],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: diameter, height: diameter)
                        .overlay(
                            Circle()
                                .strokeBorder(
                                    LinearGradient(
                                        colors: [Color.white.opacity(0.45), Color.white.opacity(0.1)],
                                        startPoint: .top,
                                        endPoint: .bottom
                                    ),
                                    lineWidth: 1
                                )
                        )
                        .shadow(color: AppDesignTokens.accentDeep.opacity(0.35), radius: 12, x: 0, y: 4)

                    Image(systemName: "checkmark")
                        .font(.system(size: 30, weight: .bold))
                        .foregroundStyle(.white)
                        .shadow(color: .black.opacity(0.15), radius: 2, x: 0, y: 1)
                } else if inProgress {
                    glassDisc
                        .shadow(color: accent.opacity(0.2), radius: 10, x: 0, y: 2)

                    Circle()
                        .trim(from: 0, to: progress)
                        .stroke(accent, style: StrokeStyle(lineWidth: ringWidth, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                        .frame(width: diameter - ringWidth, height: diameter - ringWidth)

                    Image(systemName: "hand.tap.fill")
                        .font(.system(size: 26, weight: .medium))
                        .foregroundStyle(primaryText.opacity(0.80))
                } else {
                    glassDisc

                    Image(systemName: "hand.tap.fill")
                        .font(.system(size: 26, weight: .medium))
                        .foregroundStyle(primaryText.opacity(0.65))
                }
            }
            .contentShape(Circle())
            .gesture(gesture)
            .animation(.spring(response: 0.35, dampingFraction: 0.72), value: isCompleted)

            Text(isCompleted ? "Completed" : "Press & hold")
                .font(.caption2.weight(.semibold))
                .foregroundStyle(isCompleted ? primaryText : secondaryText)
                .multilineTextAlignment(.center)
                .frame(width: diameter + 8)
                .fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(isCompleted ? "Completed" : "Press and hold to complete today's task")
    }

    private var glassDisc: some View {
        Circle()
            .fill(accentSoft.opacity(0.18))
            .frame(width: diameter, height: diameter)
            .background(
                Circle()
                    .fill(.ultraThinMaterial)
                    .frame(width: diameter, height: diameter)
            )
            .overlay(
                Circle()
                    .strokeBorder(
                        LinearGradient(
                            colors: [Color.white.opacity(0.45), Color.white.opacity(0.08)],
                            startPoint: .top,
                            endPoint: .bottom
                        ),
                        lineWidth: 1
                    )
            )
            .shadow(color: Color.black.opacity(0.08), radius: 6, x: 0, y: 3)
    }
}

/// Project Ray card — white with soft elevation, 26pt radius.
struct CardContainer<Content: View>: View {
    @ViewBuilder let content: Content

    var body: some View {
        content
            .padding(20)
            .background(AppDesignTokens.cardBg)
            .clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 26, style: .continuous)
                    .stroke(AppDesignTokens.cardBorder, lineWidth: 1)
            )
            .shadow(color: AppDesignTokens.cardShadow1, radius: 2, x: 0, y: 1)
            .shadow(color: AppDesignTokens.cardShadow2, radius: 18, x: 0, y: 14)
    }
}

struct TopBar: View {
    let title: String
    let subtitle: String?
    var showsBackButton = false
    var onHomeBackgroundTap: (() -> Void)? = nil
    var onShareTap: (() -> Void)? = nil

    var body: some View {
        HStack(alignment: .top) {
            if showsBackButton {
                Image(systemName: "chevron.left")
                    .font(.headline.weight(.semibold))
                    .foregroundStyle(AppDesignTokens.ink)
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(AppDesignTokens.display(size: 28))
                    .foregroundStyle(AppDesignTokens.ink)

                if let subtitle {
                    Text(subtitle)
                        .font(.footnote)
                        .foregroundStyle(AppDesignTokens.sub)
                }
            }

            Spacer()

            HStack(spacing: 14) {
                if let onHomeBackgroundTap {
                    Button(action: onHomeBackgroundTap) {
                        Image(systemName: "photo.on.rectangle.angled")
                            .font(.headline)
                            .foregroundStyle(AppDesignTokens.ink)
                            .frame(width: 44, height: 44)
                            .buttonLabelHitRect()
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Home background")
                }

                if let onShareTap {
                    Button(action: onShareTap) {
                        Image(systemName: "square.and.arrow.up")
                            .font(.headline)
                            .foregroundStyle(AppDesignTokens.ink)
                            .frame(width: 44, height: 44)
                            .buttonLabelHitRect()
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Share")
                }
            }
        }
        .padding(.horizontal, 4)
        .accessibilityElement(children: .combine)
    }
}

struct HoldToCompleteButton: View {
    let progress: Double
    let isCompleted: Bool
    let onPress: () -> Void
    let onRelease: () -> Void

    var body: some View {
        let gesture = DragGesture(minimumDistance: 0)
            .onChanged { _ in onPress() }
            .onEnded { _ in onRelease() }

        ZStack {
            Circle()
                .stroke(AppDesignTokens.hairline, lineWidth: 2)
                .frame(width: 94, height: 94)

            Circle()
                .trim(from: 0, to: progress)
                .stroke(AppDesignTokens.accent, style: StrokeStyle(lineWidth: 5, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .frame(width: 94, height: 94)
                .animation(.linear(duration: 0.08), value: progress)

            Circle()
                .fill(AppDesignTokens.cardBg)
                .frame(width: 78, height: 78)
                .overlay {
                    Text(isCompleted ? "Done" : "Hold")
                        .font(.callout.weight(.medium))
                        .foregroundStyle(AppDesignTokens.sub)
                }
                .scaleEffect(isCompleted ? 1.04 : 1)
                .animation(.spring(response: 0.35, dampingFraction: 0.75), value: isCompleted)
        }
        .contentShape(Circle())
        .gesture(gesture)
        .accessibilityLabel(isCompleted ? "Completed" : "Hold to complete")
    }
}

struct HoldToCompleteBar: View {
    let progress: Double
    let secondaryText: Color
    let trackFill: Color
    let fillColor: Color
    let isCompleted: Bool
    let onPress: () -> Void
    let onRelease: () -> Void

    var body: some View {
        let gesture = DragGesture(minimumDistance: 0)
            .onChanged { _ in onPress() }
            .onEnded { _ in onRelease() }

        VStack(alignment: .leading, spacing: 6) {
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 6, style: .continuous)
                        .fill(trackFill)
                        .frame(height: 11)
                        .overlay(
                            RoundedRectangle(cornerRadius: 6, style: .continuous)
                                .stroke(secondaryText.opacity(0.35), lineWidth: 1)
                        )

                    RoundedRectangle(cornerRadius: 6, style: .continuous)
                        .fill(fillColor)
                        .frame(width: max(6, CGFloat(progress) * geo.size.width), height: 11)
                        .animation(.linear(duration: 0.08), value: progress)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
            }
            .frame(height: 11)

            Text(isCompleted ? "Completed for today" : "Press and hold to complete")
                .font(.caption)
                .foregroundStyle(secondaryText)
                .frame(maxWidth: .infinity)
        }
        .contentShape(Rectangle())
        .gesture(gesture)
        .accessibilityLabel(isCompleted ? "Completed" : "Hold to complete")
    }
}

struct WeekProgressView: View {
    let records: [DailyRecord?]

    private let labels = ["S", "M", "T", "W", "T", "F", "S"]

    var body: some View {
        HStack(spacing: 10) {
            ForEach(Array(records.enumerated()), id: \.offset) { index, record in
                VStack(spacing: 8) {
                    ZStack {
                        Circle()
                            .fill((record?.completed == true ? AppDesignTokens.accent.opacity(0.9) : AppDesignTokens.cardBg))
                            .frame(width: 36, height: 36)
                            .overlay(
                                Circle()
                                    .stroke(record?.completed == true ? AppDesignTokens.accent.opacity(0.4) : AppDesignTokens.hairline, lineWidth: 1)
                            )

                        if record?.completed == true {
                            Image(systemName: "checkmark")
                                .font(.footnote.weight(.bold))
                                .foregroundStyle(.white)
                        }
                    }

                    Text(labels[index])
                        .font(.caption)
                        .foregroundStyle(AppDesignTokens.sub)
                }
            }
        }
        .frame(maxWidth: .infinity)
    }
}

struct AchievementBadgeView: View {
    let achievement: Achievement
    let unlocked: Bool
    var isLockScreenSelected: Bool = false

    private var subtitle: String {
        switch achievement.type {
        case .taskStreak:
            "\(achievement.actionsRequired)d"
        case .verseShare:
            "\(achievement.actionsRequired)x"
        case .firstShare:
            "1st"
        }
    }

    var body: some View {
        VStack(spacing: 10) {
            badgeIcon
            badgeLabel
        }
        .frame(maxWidth: .infinity, alignment: .top)
    }

    private var lockScreenSelectionActive: Bool {
        unlocked && isLockScreenSelected
    }

    private var badgeIcon: some View {
        RoundedRectangle(cornerRadius: 18, style: .continuous)
            .fill(AppDesignTokens.accent.opacity(0.15))
            .frame(height: 68)
            .overlay {
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(AppDesignTokens.accent.opacity(0.45), lineWidth: 1)
            }
            .overlay {
                Image(systemName: achievement.symbolName)
                    .font(.system(size: 28))
                    .foregroundStyle(AppDesignTokens.accent)
                    .scaleEffect(unlocked ? 1.05 : 1.0)
                    .shadow(
                        color: unlocked ? achievement.rarity.glowColor : .clear,
                        radius: unlocked ? 10 : 0
                    )
            }
            .overlay(alignment: .topTrailing) {
                if lockScreenSelectionActive {
                    ZStack {
                        Circle()
                            .fill(AppDesignTokens.accentDeep)
                            .frame(width: 26, height: 26)
                            .shadow(color: AppDesignTokens.shadow.opacity(0.35), radius: 2, y: 1)
                        Image(systemName: "checkmark")
                            .font(.system(size: 13, weight: .heavy))
                            .foregroundStyle(.white)
                    }
                    .offset(x: 6, y: -6)
                    .accessibilityLabel("Selected for Lock Screen widget")
                }
            }
            .overlay(alignment: .bottomTrailing) {
                if !unlocked {
                    Image(systemName: "lock.fill")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundStyle(AppDesignTokens.sub.opacity(0.7))
                        .padding(3)
                        .background(
                            Circle()
                                .fill(AppDesignTokens.cardBg)
                                .shadow(color: AppDesignTokens.shadow, radius: 2, y: 1)
                        )
                        .offset(x: -4, y: -4)
                }
            }
    }

    private var badgeLabel: some View {
        VStack(spacing: 2) {
            Text(achievement.name)
                .font(.subheadline.weight(.medium))
                .foregroundStyle(AppDesignTokens.ink)
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .frame(maxWidth: .infinity, minHeight: 36, alignment: .top)
            Text(subtitle)
                .font(.caption)
                .foregroundStyle(AppDesignTokens.sub)
        }
        .frame(maxWidth: .infinity, alignment: .top)
    }
}

struct BadgeDetailSheet: View {
    let achievement: Achievement
    let unlocked: Bool
    var isLockScreenSelected: Bool = false
    var onSelectForLockScreen: () -> Void = {}
    var onClearLockScreenSelection: () -> Void = {}
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack {
            AppDesignTokens.bgCenter
                .ignoresSafeArea()

            VStack(spacing: 0) {
                badgeDetailHeader

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 0) {
                        ZStack {
                            Circle()
                                .fill(AppDesignTokens.accent.opacity(0.15))
                                .frame(width: 120, height: 120)
                                .overlay {
                                    Circle()
                                        .stroke(AppDesignTokens.accent.opacity(0.4), lineWidth: 2)
                                }
                                .shadow(
                                    color: unlocked ? achievement.rarity.glowColor : .clear,
                                    radius: unlocked ? 16 : 0
                                )

                            Image(systemName: achievement.symbolName)
                                .font(.system(size: 48))
                                .foregroundStyle(AppDesignTokens.accent)

                            if unlocked && isLockScreenSelected {
                                Image(systemName: "checkmark.circle.fill")
                                    .font(.system(size: 28))
                                    .symbolRenderingMode(.palette)
                                    .foregroundStyle(.white, AppDesignTokens.accentDeep)
                                    .offset(x: 44, y: -44)
                                    .accessibilityHidden(true)
                            }

                            if !unlocked {
                                Image(systemName: "lock.fill")
                                    .font(.system(size: 18, weight: .semibold))
                                    .foregroundStyle(AppDesignTokens.sub.opacity(0.7))
                                    .padding(5)
                                    .background(
                                        Circle()
                                            .fill(AppDesignTokens.cardBg)
                                            .shadow(color: AppDesignTokens.shadow, radius: 2, y: 1)
                                    )
                                    .offset(x: 38, y: 38)
                            }
                        }

                        Text(achievement.name)
                            .font(AppDesignTokens.display(size: 24))
                            .foregroundStyle(AppDesignTokens.ink)
                            .padding(.top, 20)

                        Text(achievement.badgeDescription)
                            .font(.body)
                            .foregroundStyle(AppDesignTokens.sub)
                            .multilineTextAlignment(.center)
                            .padding(.top, 6)
                            .padding(.horizontal, 32)

                        Divider()
                            .overlay(AppDesignTokens.hairline)
                            .padding(.vertical, 24)
                            .padding(.horizontal, 40)

                        VStack(spacing: 14) {
                            badgeInfoRow(label: "Type", value: badgeTypeLabel)
                            badgeInfoRow(label: "Rarity", value: achievement.rarity.rawValue.capitalized)
                            badgeInfoRow(label: "Requirement", value: requirementLabel)
                            badgeInfoRow(label: "Status", value: unlocked ? "Earned" : "Locked")
                        }
                        .padding(.horizontal, 32)

                        if unlocked {
                            lockScreenWidgetSection
                                .padding(.horizontal, 28)
                                .padding(.top, 24)
                        }

                        if unlocked {
                            HStack(spacing: 6) {
                                Image(systemName: "checkmark.seal.fill")
                                    .foregroundStyle(AppDesignTokens.accent)
                                Text("You earned this badge!")
                                    .font(.subheadline.weight(.medium))
                                    .foregroundStyle(AppDesignTokens.accent)
                            }
                            .padding(.top, 24)
                        } else {
                            Text("Keep going to unlock this badge")
                                .font(.subheadline)
                                .foregroundStyle(AppDesignTokens.sub)
                                .padding(.top, 24)
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.top, 16)
                    .padding(.bottom, 28)
                }
                .scrollContentBackground(.hidden)
            }
        }
        .compositingGroup()
    }

    private var badgeDetailHeader: some View {
        HStack(alignment: .center) {
            Button {
                dismiss()
            } label: {
                Text("Close")
                    .font(.body.weight(.semibold))
                    .foregroundStyle(AppDesignTokens.accent)
                    .fixedSize(horizontal: true, vertical: false)
                    .padding(.vertical, 8)
                    .padding(.horizontal, 4)
                    .buttonLabelHitRect()
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Close")
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 14)
        .background(AppDesignTokens.bgCenter)
        .overlay(alignment: .bottom) {
            Rectangle()
                .fill(AppDesignTokens.hairline)
                .frame(height: 1)
        }
    }

    @ViewBuilder
    private var lockScreenWidgetSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Lock Screen widget")
                .font(.caption.weight(.semibold))
                .foregroundStyle(AppDesignTokens.sub)
                .textCase(.uppercase)
                .tracking(0.8)

            if isLockScreenSelected {
                Label("Using on Lock Screen", systemImage: "checkmark.circle.fill")
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(AppDesignTokens.accent)

                Text("This badge appears when you add the Bible Life Lock Screen widget.")
                    .font(.caption)
                    .foregroundStyle(AppDesignTokens.sub)
                    .fixedSize(horizontal: false, vertical: true)

                Button {
                    onClearLockScreenSelection()
                    dismiss()
                } label: {
                    Label("Remove from Lock Screen widget", systemImage: "iphone.circle")
                        .font(.subheadline.weight(.semibold))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .buttonLabelHitRoundRect(cornerRadius: 12)
                }
                .buttonStyle(.bordered)
                .tint(AppDesignTokens.sub)
            } else {
                Button {
                    onSelectForLockScreen()
                    dismiss()
                } label: {
                    Label("Use for Lock Screen widget", systemImage: "iphone.circle")
                        .font(.subheadline.weight(.semibold))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .buttonLabelHitRoundRect(cornerRadius: 12)
                }
                .buttonStyle(.borderedProminent)
                .tint(AppDesignTokens.accentDeep)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var badgeTypeLabel: String {
        switch achievement.type {
        case .taskStreak: "Daily Streak"
        case .verseShare: "Verse Sharing"
        case .firstShare: "First Share"
        }
    }

    private var requirementLabel: String {
        switch achievement.type {
        case .taskStreak:
            "\(achievement.actionsRequired) day streak"
        case .verseShare:
            "Share \(achievement.actionsRequired) verses"
        case .firstShare:
            "Share a verse for the first time"
        }
    }

    private func badgeInfoRow(label: String, value: String) -> some View {
        HStack {
            Text(label)
                .font(.subheadline)
                .foregroundStyle(AppDesignTokens.sub)
            Spacer()
            Text(value)
                .font(.subheadline.weight(.medium))
                .foregroundStyle(AppDesignTokens.ink)
        }
    }
}

// MARK: - Badge Unlocked Celebration

struct BadgeUnlockedSheet: View {
    let achievement: Achievement
    let onContinue: () -> Void

    @State private var iconScale: CGFloat = 0.3
    @State private var iconOpacity: Double = 0
    @State private var glowRadius: CGFloat = 0
    @State private var textOpacity: Double = 0
    @State private var buttonOpacity: Double = 0
    @State private var confettiParticles: [ConfettiParticle] = []
    @State private var confettiActive = false

    var body: some View {
        ZStack {
            AppDesignTokens.bgCenter.ignoresSafeArea()

            ForEach(confettiParticles) { particle in
                ConfettiPieceView(particle: particle, active: confettiActive)
            }

            VStack(spacing: 0) {
                Spacer()

                ZStack {
                    Circle()
                        .fill(AppDesignTokens.accent.opacity(0.12))
                        .frame(width: 160, height: 160)
                        .shadow(
                            color: achievement.rarity.glowColor.opacity(0.6),
                            radius: glowRadius
                        )

                    Circle()
                        .stroke(AppDesignTokens.accent.opacity(0.35), lineWidth: 2)
                        .frame(width: 160, height: 160)

                    Image(systemName: achievement.symbolName)
                        .font(.system(size: 64, weight: .medium))
                        .foregroundStyle(AppDesignTokens.accent)
                        .shadow(
                            color: achievement.rarity.glowColor,
                            radius: glowRadius * 0.6
                        )
                }
                .scaleEffect(iconScale)
                .opacity(iconOpacity)

                VStack(spacing: 8) {
                    Text("Badge Unlocked!")
                        .font(.caption.weight(.bold))
                        .textCase(.uppercase)
                        .tracking(2)
                        .foregroundStyle(AppDesignTokens.accent)

                    Text(achievement.name)
                        .font(AppDesignTokens.display(size: 28))
                        .foregroundStyle(AppDesignTokens.ink)

                    Text(achievement.badgeDescription)
                        .font(.title3)
                        .foregroundStyle(AppDesignTokens.sub)
                        .multilineTextAlignment(.center)

                    Text(achievement.rarity.rawValue.uppercased())
                        .font(.caption2.weight(.bold))
                        .tracking(1.4)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 4)
                        .background(
                            Capsule()
                                .fill(achievement.rarity.glowColor.opacity(0.2))
                                .overlay(
                                    Capsule()
                                        .stroke(achievement.rarity.glowColor.opacity(0.5), lineWidth: 1)
                                )
                        )
                        .foregroundStyle(AppDesignTokens.ink)
                        .padding(.top, 4)
                }
                .padding(.top, 28)
                .padding(.horizontal, 32)
                .opacity(textOpacity)

                Spacer()

                Button(action: onContinue) {
                    Text("Continue")
                        .font(.title3.weight(.semibold))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 58)
                        .background(
                            LinearGradient(
                                colors: [AppDesignTokens.accent, AppDesignTokens.accentDeep],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                        .buttonLabelHitRoundRect(cornerRadius: 18)
                        .shadow(color: AppDesignTokens.accentDeep.opacity(0.34), radius: 18, x: 0, y: 10)
                }
                .buttonStyle(.plain)
                .padding(.horizontal, 24)
                .padding(.bottom, 36)
                .opacity(buttonOpacity)
            }
        }
        .task {
            confettiParticles = (0..<40).map { _ in ConfettiParticle() }

            withAnimation(.spring(response: 0.6, dampingFraction: 0.65)) {
                iconScale = 1.0
                iconOpacity = 1.0
            }

            try? await Task.sleep(for: .milliseconds(200))
            confettiActive = true

            withAnimation(.easeInOut(duration: 1.2).repeatForever(autoreverses: true)) {
                glowRadius = 24
            }

            try? await Task.sleep(for: .milliseconds(300))
            withAnimation(.easeOut(duration: 0.5)) {
                textOpacity = 1.0
            }

            try? await Task.sleep(for: .milliseconds(300))
            withAnimation(.easeOut(duration: 0.4)) {
                buttonOpacity = 1.0
            }
        }
    }
}

private struct ConfettiParticle: Identifiable {
    let id = UUID()
    let color: Color
    let startXFraction: CGFloat
    let driftX: CGFloat
    let size: CGFloat
    let rotation: Double
    let shape: ConfettiShape
    let duration: Double
    let delay: Double

    enum ConfettiShape: CaseIterable {
        case circle, rectangle, triangle
    }

    init() {
        let colors: [Color] = [
            .yellow, .orange, .green, .blue, .purple, .pink, .red, .mint, .teal
        ]
        color = colors.randomElement() ?? .yellow
        startXFraction = CGFloat.random(in: -0.05...1.05)
        driftX = CGFloat.random(in: -60...60)
        size = CGFloat.random(in: 6...12)
        rotation = Double.random(in: 0...360)
        shape = ConfettiShape.allCases.randomElement() ?? .circle
        duration = Double.random(in: 2.0...3.5)
        delay = Double.random(in: 0...0.5)
    }
}

private struct ConfettiPieceView: View {
    let particle: ConfettiParticle
    let active: Bool

    var body: some View {
        GeometryReader { geo in
            let startX = geo.size.width * particle.startXFraction
            confettiContent
                .rotationEffect(.degrees(active ? particle.rotation + 360 : particle.rotation))
                .position(
                    x: active ? startX + particle.driftX : startX,
                    y: active ? geo.size.height + 40 : -20
                )
                .opacity(active ? 0 : 1)
                .animation(
                    .easeIn(duration: particle.duration).delay(particle.delay),
                    value: active
                )
        }
    }

    @ViewBuilder
    private var confettiContent: some View {
        switch particle.shape {
        case .circle:
            Circle()
                .fill(particle.color)
                .frame(width: particle.size, height: particle.size)
        case .rectangle:
            RoundedRectangle(cornerRadius: 2)
                .fill(particle.color)
                .frame(width: particle.size, height: particle.size * 1.6)
        case .triangle:
            ConfettiTriangle()
                .fill(particle.color)
                .frame(width: particle.size, height: particle.size)
        }
    }
}

private struct ConfettiTriangle: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}

struct WidgetPreviewCard: View {
    let verseReference: String
    let taskTitle: String

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("BIBLE LIFE")
                .font(.caption2.weight(.semibold))
                .foregroundStyle(AppDesignTokens.sub)

            Text("Daily Verse")
                .font(.headline)
                .foregroundStyle(AppDesignTokens.ink)

            Text(verseReference)
                .font(.subheadline)
                .foregroundStyle(AppDesignTokens.sub)

            Divider()
                .overlay(AppDesignTokens.hairline)

            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Today's Action")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(AppDesignTokens.sub)
                    Text(taskTitle)
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(AppDesignTokens.ink)
                }

                Spacer()

                Image(systemName: "sparkles.rectangle.stack.fill")
                    .font(.title3)
                    .foregroundStyle(AppDesignTokens.accent)
            }
        }
        .padding(16)
        .background(AppDesignTokens.cardBg.opacity(0.92))
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(AppDesignTokens.hairline, lineWidth: 1)
        )
    }
}

struct EmptyStateView: View {
    let title: String
    let subtitle: String

    var body: some View {
        CardContainer {
            VStack(spacing: 12) {
                Image(systemName: "book.closed")
                    .font(.largeTitle)
                    .foregroundStyle(AppDesignTokens.accent)
                Text(title)
                    .font(.headline)
                    .foregroundStyle(AppDesignTokens.ink)
                Text(subtitle)
                    .font(.subheadline)
                    .foregroundStyle(AppDesignTokens.sub)
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity)
        }
    }
}
