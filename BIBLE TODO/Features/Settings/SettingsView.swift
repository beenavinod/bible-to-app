import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var appState: AppState
    @EnvironmentObject private var subscription: SubscriptionManager
    @StateObject private var viewModel: SettingsViewModel
    @State private var widgetSetupGuide: WidgetInfo?

    init(appState: AppState) {
        _viewModel = StateObject(wrappedValue: SettingsViewModel(appState: appState))
    }

    var body: some View {
        ZStack {
            AppBackgroundView()

            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    Text("Customize Bible Life")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(AppDesignTokens.sub)
                        .tracking(1.7)
                        .textCase(.uppercase)
                        .frame(maxWidth: .infinity, alignment: .leading)

                    if !subscription.isPremium {
                        goPremiumCard
                    }

                    widgetCard
                    accountCard

                    #if DEBUG
                    debugPaywallCard
                    #endif
                }
                .padding(.horizontal, 20)
                .padding(.top, 12)
                .padding(.bottom, 28)
            }
            .safeAreaPadding(.top, 12)
        }
        .navigationTitle("Settings")
        .navigationBarTitleDisplayMode(.inline)
        .fullScreenCover(item: $widgetSetupGuide) { widget in
            WidgetSetupGuideView(widget: widget) {
                widgetSetupGuide = nil
            }
        }
    }

    private var goPremiumCard: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .center, spacing: 13) {
                Image(systemName: "sparkles")
                    .font(.system(size: 24, weight: .medium))
                    .foregroundStyle(.white)

                VStack(alignment: .leading, spacing: 2) {
                    Text("Go deeper with Premium")
                        .font(AppDesignTokens.display(size: 17))
                        .foregroundStyle(.white)
                    Text("Unlock the full journey")
                        .font(.system(size: 12.5))
                        .foregroundStyle(Color.white.opacity(0.92))
                }

                Spacer(minLength: 0)

                Image(systemName: "chevron.right")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(.white)
            }
            .padding(18)
            .background(
                LinearGradient(
                    colors: [AppDesignTokens.motifStart, AppDesignTokens.motifMid, AppDesignTokens.motifEnd],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            .shadow(color: AppDesignTokens.accentDeep.opacity(0.3), radius: 12, x: 0, y: 6)
        }
        .onTapGesture {
            subscription.presentPaywall()
        }
    }

    private var widgetCard: some View {
        CardContainer {
            VStack(alignment: .leading, spacing: 14) {
                Text("Widgets")
                    .font(AppDesignTokens.display(size: 20))
                    .foregroundStyle(AppDesignTokens.ink)

                ForEach(viewModel.widgets) { widget in
                    widgetRow(widget)

                    if widget.id != viewModel.widgets.last?.id {
                        Divider()
                            .overlay(AppDesignTokens.hairline)
                    }
                }
            }
        }
    }

    private func widgetRow(_ widget: WidgetInfo) -> some View {
        let isLocked = widget.isPremiumOnly && !subscription.isPremium

        return HStack(spacing: 12) {
            Button {
                if isLocked {
                    subscription.presentPaywall()
                } else {
                    widgetSetupGuide = widget
                }
            } label: {
                RoundedRectangle(cornerRadius: 11, style: .continuous)
                    .fill(AppDesignTokens.accentSoft)
                    .frame(width: 36, height: 36)
                    .overlay {
                        Image(systemName: widget.symbolName)
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(AppDesignTokens.accentDeep)
                    }
                    .buttonLabelHitRoundRect(cornerRadius: 11)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(isLocked ? "\(widget.name), premium" : "How to add \(widget.name)")

            if isLocked {
                Button {
                    subscription.presentPaywall()
                } label: {
                    HStack(spacing: 12) {
                        VStack(alignment: .leading, spacing: 3) {
                            Text(widget.name)
                                .font(.system(size: 16))
                                .foregroundStyle(AppDesignTokens.ink)
                            Text(widget.description)
                                .font(.caption)
                                .foregroundStyle(AppDesignTokens.sub)
                        }

                        Spacer(minLength: 0)

                        HStack(spacing: 4) {
                            Image(systemName: "lock.fill")
                                .font(.system(size: 11, weight: .semibold))
                            Text("Premium")
                                .font(.caption.weight(.semibold))
                        }
                        .foregroundStyle(AppDesignTokens.accentDeep)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(
                            Capsule()
                                .fill(AppDesignTokens.accentSoft)
                        )
                    }
                    .padding(.vertical, 4)
                    .buttonLabelHitRect()
                }
                .buttonStyle(.plain)
            } else {
                VStack(alignment: .leading, spacing: 3) {
                    Text(widget.name)
                        .font(.system(size: 16))
                        .foregroundStyle(AppDesignTokens.ink)
                    Text(widget.description)
                        .font(.caption)
                        .foregroundStyle(AppDesignTokens.sub)
                }
                Spacer(minLength: 0)
            }
        }
    }

    #if DEBUG
    private var debugPaywallCard: some View {
        CardContainer {
            VStack(alignment: .leading, spacing: 12) {
                Text("Debug")
                    .font(AppDesignTokens.display(size: 20))
                    .foregroundStyle(AppDesignTokens.ink)
                Text("Run the app with ⌘R (not SwiftUI previews), then tap below to present the premium sheet. Uses RevenueCat when API keys are set.")
                    .font(.caption)
                    .foregroundStyle(AppDesignTokens.sub)
                Button {
                    subscription.presentPaywall()
                } label: {
                    Text("Open premium paywall")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(AppDesignTokens.accentDeep)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .strokeBorder(AppDesignTokens.hairline, lineWidth: 1.2)
                        )
                        .buttonLabelHitRoundRect(cornerRadius: 12)
                }
                .buttonStyle(.plain)
            }
        }
    }
    #endif

    private var accountCard: some View {
        CardContainer {
            VStack(alignment: .leading, spacing: 14) {
                Text("Account")
                    .font(AppDesignTokens.display(size: 20))
                    .foregroundStyle(AppDesignTokens.ink)

                if appState.isSupabaseSessionActive {
                    Button {
                        Task { await viewModel.signOut() }
                    } label: {
                        Label("Sign out", systemImage: "rectangle.portrait.and.arrow.right")
                            .foregroundStyle(AppDesignTokens.ink)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.vertical, 12)
                            .buttonLabelHitRect()
                    }
                    .buttonStyle(.plain)
                } else if appState.isSupabaseConfigured {
                    Text("Sign in from the welcome screen to sync your progress.")
                        .font(.subheadline)
                        .foregroundStyle(AppDesignTokens.sub)
                } else {
                    Text("Configure Config/Secrets.xcconfig with your Supabase URL and anon key, then rebuild.")
                        .font(.subheadline)
                        .foregroundStyle(AppDesignTokens.sub)
                }
            }
        }
    }

}
