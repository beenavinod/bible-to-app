import SwiftUI

struct JourneyView: View {
    @EnvironmentObject private var appState: AppState
    @EnvironmentObject private var subscription: SubscriptionManager
    @ObservedObject private var viewModel: JourneyViewModel
    @State private var sharePayload: ShareDrawerPayload?
    @State private var selectedBadge: Achievement?

    init(viewModel: JourneyViewModel) {
        _viewModel = ObservedObject(wrappedValue: viewModel)
    }

    var body: some View {
        ZStack {
            AppBackgroundView()

            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    TopBar(
                        title: "Your Journey",
                        subtitle: nil,
                        onShareTap: {
                            if subscription.isPremium {
                                sharePayload = .streak(viewModel.summary, week: viewModel.weeklyRecords)
                                appState.awardFirstShareBadgeIfNeeded()
                            } else {
                                subscription.presentPaywall()
                            }
                        }
                    )

                    streakCard
                    calendarCard
                    achievementsCard
                }
                .padding(.horizontal, 20)
                .padding(.top, 12)
                .padding(.bottom, 110)
            }
            .safeAreaPadding(.top, 12)
        }
        .task {
            await viewModel.loadIfNeeded()
        }
        .sheet(item: $sharePayload) { payload in
            ShareDrawerSheet(payload: payload)
                .presentationDetents([.height(520), .large])
                .presentationDragIndicator(.visible)
                .presentationBackground(AppDesignTokens.bgCenter)
                .presentationBackgroundInteraction(.disabled)
        }
        .sheet(item: $selectedBadge) { badge in
            BadgeDetailSheet(
                achievement: badge,
                unlocked: viewModel.isBadgeEarned(badge),
                isLockScreenSelected: viewModel.lockScreenWidgetBadgeId == badge.id,
                onSelectForLockScreen: { viewModel.setLockScreenWidgetBadgeId(badge.id) },
                onClearLockScreenSelection: { viewModel.setLockScreenWidgetBadgeId(nil) }
            )
                .presentationDetents([.height(640), .large])
                .presentationDragIndicator(.visible)
                .presentationBackground(AppDesignTokens.bgCenter)
                .presentationBackgroundInteraction(.disabled)
        }
    }

    private var streakCard: some View {
        CardContainer {
            VStack(alignment: .leading, spacing: 20) {
                HStack {
                    statItem(title: "Current Streak", value: "\(viewModel.summary.currentStreak)", icon: "flame.fill")
                    Spacer()
                    statText(title: "Longest", value: "\(viewModel.summary.longestStreak)")
                }

                statText(title: "Total Days Completed", value: "\(viewModel.summary.totalCompletedDays)", centered: true)

                Divider()
                    .overlay(AppDesignTokens.hairline)

                VStack(alignment: .leading, spacing: 16) {
                    Text("THIS WEEK")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(AppDesignTokens.sub)
                        .tracking(1.7)

                    WeekProgressView(records: viewModel.weeklyRecords)

                    Button {
                        viewModel.toggleCalendarExpanded()
                    } label: {
                        Text(viewModel.isCalendarExpanded ? "Hide Calendar" : "View Full Calendar")
                            .font(.subheadline)
                            .foregroundStyle(AppDesignTokens.accentDeep)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 10)
                            .buttonLabelHitRect()
                    }
                    .buttonStyle(.plain)
                }
            }
            .contentShape(Rectangle())
            .onTapGesture {
                guard !subscription.isPremium else { return }
                subscription.presentPaywall()
            }
        }
    }

    private var calendarCard: some View {
        Group {
            if viewModel.isCalendarExpanded {
                CardContainer {
                    CalendarSectionView(
                        month: viewModel.displayedMonth,
                        records: viewModel.completedRecords,
                        onPrevious: { viewModel.shiftMonth(by: -1) },
                        onNext: { viewModel.shiftMonth(by: 1) }
                    )
                }
                .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
    }

    private var achievementsCard: some View {
        CardContainer {
            VStack(alignment: .leading, spacing: 16) {
                Text("ACHIEVEMENTS")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(AppDesignTokens.sub)
                    .tracking(1.7)

                Text("Earn badges by building streaks and sharing. Tap one to choose which unlocked badge appears on the Lock Screen widget.")
                    .font(.subheadline)
                    .foregroundStyle(AppDesignTokens.sub)

                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 14, alignment: .top), count: 4), spacing: 18) {
                    ForEach(sortedAchievements.prefix(4)) { achievement in
                        Button {
                            if !viewModel.isBadgeEarned(achievement), !subscription.isPremium {
                                subscription.presentPaywall()
                            } else {
                                selectedBadge = achievement
                            }
                        } label: {
                            AchievementBadgeView(
                                achievement: achievement,
                                unlocked: viewModel.isBadgeEarned(achievement),
                                isLockScreenSelected: viewModel.lockScreenWidgetBadgeId == achievement.id
                            )
                            .buttonLabelHitRect()
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }

    private var sortedAchievements: [Achievement] {
        let earned = viewModel.achievements.filter { viewModel.isBadgeEarned($0) }
            .sorted { $0.weight < $1.weight }
        let locked = viewModel.achievements.filter { !viewModel.isBadgeEarned($0) }
            .sorted { $0.weight < $1.weight }
        return earned + locked
    }

    private func statItem(title: String, value: String, icon: String) -> some View {
        HStack(spacing: 12) {
            Circle()
                .fill(
                    LinearGradient(
                        colors: [AppDesignTokens.accent, AppDesignTokens.accentDeep],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: 42, height: 42)
                .overlay {
                    Image(systemName: icon)
                        .foregroundStyle(.white)
                }
                .shadow(color: AppDesignTokens.accentDeep.opacity(0.3), radius: 8, x: 0, y: 4)

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.subheadline)
                    .foregroundStyle(AppDesignTokens.sub)
                Text(value)
                    .font(AppDesignTokens.display(size: 34))
                    .foregroundStyle(AppDesignTokens.ink)
            }
        }
    }

    private func statText(title: String, value: String, centered: Bool = false) -> some View {
        VStack(spacing: 4) {
            Text(title)
                .font(.subheadline)
                .foregroundStyle(AppDesignTokens.sub)
            Text(value)
                .font(AppDesignTokens.display(size: 26))
                .foregroundStyle(AppDesignTokens.ink)
        }
        .frame(maxWidth: .infinity, alignment: centered ? .center : .trailing)
    }
}
