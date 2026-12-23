import SwiftUI

/// Sign-in screen for returning users, with an option to start onboarding for new account creation.
struct WelcomeAuthView: View {
    @EnvironmentObject private var appState: AppState

    var body: some View {
        ZStack {
            AppBackgroundView()

            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    Text("Bible Life")
                        .font(AppDesignTokens.display(size: 32))
                        .foregroundStyle(AppDesignTokens.ink)

                    Text("Sign in with your username and password to continue your journey.")
                        .font(.subheadline)
                        .foregroundStyle(AppDesignTokens.sub)

                    EmailPasswordAuthForm(appState: appState, onSuccess: nil, signInOnly: true)

                    createAccountSection
                }
                .padding(24)
                .padding(.vertical, 32)
            }
        }
    }

    private var createAccountSection: some View {
        VStack(spacing: 12) {
            HStack {
                Rectangle()
                    .fill(AppDesignTokens.hairline)
                    .frame(height: 1)
                Text("New here?")
                    .font(.footnote.weight(.medium))
                    .foregroundStyle(AppDesignTokens.sub)
                Rectangle()
                    .fill(AppDesignTokens.hairline)
                    .frame(height: 1)
            }

            Button {
                appState.redirectToOnboarding()
            } label: {
                Text("Create Account")
                    .font(.headline)
                    .foregroundStyle(AppDesignTokens.ink)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(AppDesignTokens.cardBg)
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .stroke(AppDesignTokens.hairline, lineWidth: 1.2)
                    )
                    .buttonLabelHitRoundRect(cornerRadius: 16)
            }
            .buttonStyle(.plain)
        }
    }
}
