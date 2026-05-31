import SwiftUI

// MARK: - Project Ray Design Tokens (Onboarding)

/// Design tokens from the Project Ray warm-cream design system.
/// Uses the "dawn" time-of-day palette (terracotta-apricot accent) as the fixed onboarding theme.
enum OnboardingTokens {
    // MARK: Text Colors
    static let ink = Color(red: 0.102, green: 0.094, blue: 0.075)           // #1A1813
    static let inkSoft = Color(red: 0.227, green: 0.208, blue: 0.169)       // #3A352B
    static let sub = Color(red: 0.541, green: 0.514, blue: 0.467)           // #8A8377
    static let subFaint = Color(red: 0.706, green: 0.682, blue: 0.635)      // #B4AEA2

    // MARK: Surface Colors
    static let cardBg = Color(red: 0.988, green: 0.984, blue: 0.969)        // #FCFBF7
    static let cardBorder = Color(red: 0.102, green: 0.094, blue: 0.075).opacity(0.05)
    static let trackBg = Color(red: 0.102, green: 0.094, blue: 0.075).opacity(0.07)

    // MARK: Dawn Accent (Terracotta-Apricot — sunrise hope)
    static let accent = Color(red: 0.835, green: 0.541, blue: 0.388)        // #D58A63
    static let accentDeep = Color(red: 0.761, green: 0.451, blue: 0.298)    // #C2734C
    static let accentSoft = Color(red: 0.957, green: 0.878, blue: 0.824)    // #F4E0D2
    static let accentRing = Color(red: 0.835, green: 0.541, blue: 0.388).opacity(0.18)

    // MARK: Motif Gradient (for orb/decorative elements)
    static let motifStart = Color(red: 0.965, green: 0.851, blue: 0.722)    // #F6D9B8
    static let motifMid = Color(red: 0.914, green: 0.659, blue: 0.494)      // #E9A87E
    static let motifEnd = Color(red: 0.851, green: 0.557, blue: 0.627)      // #D98EA0

    // MARK: Background Gradient (dawn)
    static let bgCenter = Color(red: 0.984, green: 0.922, blue: 0.878)      // #FBEBE0
    static let bgMid = Color(red: 0.973, green: 0.929, blue: 0.890)         // #F8EDE3
    static let bgEdge = Color(red: 0.957, green: 0.933, blue: 0.886)        // #F4EEE2

    // MARK: Fonts
    // PostScript names from the bundled .ttf files:
    //   Newsreader-Regular, Newsreader-Italic, Newsreader-Medium, Newsreader-MediumItalic
    static let serifFamily = "Newsreader"

    /// Medium-weight serif for headlines / display text.
    static func display(size: CGFloat) -> Font {
        .custom("Newsreader-Medium", size: size)
    }

    /// Medium-italic serif for display emphasis.
    static func displayItalic(size: CGFloat) -> Font {
        .custom("Newsreader-MediumItalic", size: size)
    }

    /// Regular-italic serif for quotes, taglines, footers.
    static func serifItalic(size: CGFloat) -> Font {
        .custom("Newsreader-Italic", size: size)
    }

    /// Regular-weight serif for body/verse text.
    static func serifRegular(size: CGFloat) -> Font {
        .custom("Newsreader-Regular", size: size)
    }

    // MARK: Shadows
    static let cardShadow1 = Color(red: 0.102, green: 0.094, blue: 0.075).opacity(0.03)
    static let cardShadow2 = Color(red: 0.102, green: 0.094, blue: 0.075).opacity(0.28)
}

struct OnboardingFlowView: View {
    @EnvironmentObject private var appState: AppState
    @EnvironmentObject private var subscription: SubscriptionManager

    @State private var currentStep = 0
    @State private var draftName = ""
    @State private var selections: [String: String] = [:]
    @State private var multiSelections: [String: Set<String>] = [:]
    @State private var showBadgeUnlocked = false
    @State private var onboardingPaywallSelection: PremiumProductID = .annual
    /// Avoids scheduling `completeOnboarding` twice if `isPremium` and `currentStep` updates overlap.
    @State private var didScheduleOnboardingCompletionFromPaywall = false

    /// Flow matches onboarding spec: loader → personalization → Pain–Gap–Truth → … → first task → save → paywall.
    private let totalSteps = 31

    var body: some View {
        ZStack {
            OnboardingBackdrop()

            VStack(spacing: 0) {
                progressHeader

                ZStack {
                    screenView(for: currentStep)
                        .id(currentStep)
                        .transition(
                            .asymmetric(
                                insertion: .move(edge: .trailing).combined(with: .opacity),
                                removal: .move(edge: .leading).combined(with: .opacity)
                            )
                        )
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .animation(.spring(response: 0.48, dampingFraction: 0.88), value: currentStep)
        .fullScreenCover(isPresented: $showBadgeUnlocked) {
            BadgeUnlockedSheet(
                achievement: firstStepBadge,
                palette: appState.palette,
                onContinue: {
                    showBadgeUnlocked = false
                    withAnimation(.spring(response: 0.45, dampingFraction: 0.88)) {
                        currentStep += 1
                    }
                }
            )
            .interactiveDismissDisabled()
        }
        .onChange(of: currentStep) { oldStep, newStep in
            guard newStep == 30 else { return }
            if oldStep != newStep {
                didScheduleOnboardingCompletionFromPaywall = false
            }
            advanceOnboardingFromPaywallIfNeeded()
        }
        .onChange(of: subscription.isPremium) { _, isPremium in
            if currentStep == 30, !isPremium {
                didScheduleOnboardingCompletionFromPaywall = false
            }
            guard isPremium else { return }
            advanceOnboardingFromPaywallIfNeeded()
        }
    }

    private var firstStepBadge: Achievement {
        BadgeIcons.fallbackCatalog.first(where: { $0.slug == "task_streak_1" })
            ?? Achievement(
                id: -1,
                slug: "task_streak_1",
                name: "First Step",
                badgeDescription: "The journey begins",
                type: .taskStreak,
                actionsRequired: 1,
                weight: 1,
                isActive: true
            )
    }

    private var progressHeader: some View {
        VStack(spacing: 14) {
            HStack(alignment: .firstTextBaseline) {
                Text("Live the Word")
                    .font(OnboardingTokens.serifRegular(size: 21))
                    .tracking(-0.2)
                    .foregroundStyle(OnboardingTokens.ink)

                Spacer()

                HStack(spacing: 0) {
                    Text("\(currentStep + 1)")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(OnboardingTokens.sub)
                    Text("/\(totalSteps)")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(OnboardingTokens.sub.opacity(0.55))
                }
                .tracking(0.3)
            }

            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(OnboardingTokens.trackBg)

                    Capsule()
                        .fill(
                            LinearGradient(
                                colors: [OnboardingTokens.accent, OnboardingTokens.accentDeep],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(width: max(geometry.size.width * progressValue, geometry.size.height))
                        .animation(.easeOut(duration: 0.5), value: progressValue)
                }
            }
            .frame(height: 5)
        }
        .padding(.horizontal, 26)
        .padding(.top, 16)
        .padding(.bottom, currentStep == 30 ? 4 : 8)
    }

    private var progressValue: CGFloat {
        CGFloat(currentStep + 1) / CGFloat(totalSteps)
    }

    @ViewBuilder
    private func screenView(for step: Int) -> some View {
        // Steps follow onboarding doc: screen numbers in comments are 1-based from the spec.
        switch step {
        case 0: // 1 — Loader
            splashScreen(stepKey: step)
        case 1: // 2 — Name
            nameScreen(stepKey: step)
        case 2: // 3 — Thanks (Continue only)
            messageScreen(
                stepKey: step,
                eyebrow: "Hey \(displayName).",
                title: nil,
                subtitle: nil,
                card: {
                    OnboardingHeroCard {
                        Text("Thanks for trusting us on your journey towards God!! Let's try to understand your life a little bit better.")
                            .font(.system(size: 16.5, weight: .medium))
                            .multilineTextAlignment(.center)
                            .foregroundStyle(OnboardingTokens.ink)
                            .lineSpacing(4)
                    }
                },
                footer: nil,
                buttonTitle: "Continue"
            )
        case 3: // 4 — Read frequency
            choiceScreen(
                stepKey: step,
                title: "How often do you read the Bible?",
                subtitle: nil,
                introCard: nil,
                options: ["Every day", "A few times a week", "Occasionally", "Rarely"],
                selectionKey: "read_frequency"
            )
        case 4: // 5 — Pain
            messageScreen(
                stepKey: step,
                eyebrow: "\(displayName) — Have you ever felt this?",
                title: nil,
                subtitle: nil,
                card: {
                    VStack(spacing: 20) {
                        OnboardingHeroCard {
                            Text("You've read the Bible\nyou've understood\n\nBut somehow,\nit still feels like something is missing.\n\nLike you could be doing more.\nLiving it more.")
                                .font(.system(size: 16.5, weight: .medium))
                                .multilineTextAlignment(.center)
                                .foregroundStyle(OnboardingTokens.ink)
                                .lineSpacing(4)
                        }

                        OnboardingQuoteCard(
                            quote: "\"Do not merely listen to the word… and so deceive yourselves. Do what it says.\"",
                            reference: "James 1:22",
                            palette: appState.palette
                        )
                    }
                },
                footer: nil,
                buttonTitle: "Yes I Have"
            )
        case 5: // 6 — Core proposition
            messageScreen(
                stepKey: step,
                eyebrow: nil,
                title: "Don't just read the Word. Live it.",
                subtitle: nil,
                card: {
                    OnboardingHeroCard {
                        Text("Live the Word helps you live the Word of God.")
                            .font(OnboardingTokens.serifRegular(size: 24))
                            .multilineTextAlignment(.center)
                            .foregroundStyle(OnboardingTokens.ink)

                        Text("One small action a day based on bible verses…\ncan change who you become.")
                            .font(.system(size: 16.5, weight: .medium))
                            .multilineTextAlignment(.center)
                            .foregroundStyle(OnboardingTokens.sub)

                        Text("Every good deed is a step closer to God.")
                            .font(OnboardingTokens.serifItalic(size: 17))
                            .foregroundStyle(OnboardingTokens.sub)
                    }
                },
                footer: nil,
                buttonTitle: "Start My First Step"
            )
        case 6: // 7 — Act on what you read
            choiceScreen(
                stepKey: step,
                title: "Let's Try to Be Honest here …",
                subtitle: "How often do you actually act on what you read in the Bible?",
                introCard: nil,
                options: ["Almost always", "Sometimes", "Rarely", "I don't"],
                selectionKey: "act_frequency"
            )
        case 7: // 8 — After you read
            choiceScreen(
                stepKey: step,
                title: "After you read…",
                subtitle: "What usually happens?",
                introCard: nil,
                options: [
                    "I think about it and move on",
                    "I feel inspired, but don't act",
                    "I forget it later",
                    "I try to apply it"
                ],
                selectionKey: "after_reading"
            )
        case 8: // 9 — Bible given for
            choiceScreen(
                stepKey: step,
                title: "What do you feel the Bible was given for?",
                subtitle: nil,
                introCard: nil,
                options: ["To read and understand", "To guide how we live", "To find comfort", "Not sure"],
                selectionKey: "bible_purpose"
            )
        case 9: // 10 — Gap
            choiceScreen(
                stepKey: step,
                title: "\(displayName) — Let's Be honest…",
                subtitle: "Do you feel like you could be living it more?",
                introCard: nil,
                options: [
                    "Yes - I want more than this",
                    "I think about it sometimes",
                    "I'm not sure yet"
                ],
                selectionKey: "could_live_more"
            )
        case 10: // 11 — Emotional reframe
            notAloneMessageScreen(stepKey: step)
        case 11: // 12 — Reveal
            messageScreen(
                stepKey: step,
                eyebrow: nil,
                title: nil,
                subtitle: nil,
                card: {
                    OnboardingHeroCard {
                        Text("It wasn't just meant to be read.")
                            .font(OnboardingTokens.display(size: 22))
                            .foregroundStyle(OnboardingTokens.ink)

                        Text("It was meant to be lived—")
                            .font(OnboardingTokens.display(size: 26))
                            .foregroundStyle(OnboardingTokens.ink)

                        Text("every day.\nin your actions,\nin your decisions,\nin your life.")
                            .font(.system(size: 20, weight: .regular))
                            .multilineTextAlignment(.center)
                            .foregroundStyle(OnboardingTokens.sub)
                    }
                },
                footer: nil,
                buttonTitle: "Continue"
            )
        case 12: // 13 — Truth drop
            messageScreen(
                stepKey: step,
                eyebrow: nil,
                title: nil,
                subtitle: nil,
                card: {
                    OnboardingHeroCard {
                        Text("Faith is trainable! If you have the right guidance")
                            .font(OnboardingTokens.serifRegular(size: 24))
                            .multilineTextAlignment(.center)
                            .foregroundStyle(OnboardingTokens.ink)

                        Text("You practice it everyday and it comes naturally to you")
                            .font(.system(size: 16.5, weight: .medium))
                            .multilineTextAlignment(.center)
                            .foregroundStyle(OnboardingTokens.sub)

                        Text("Life changes\nwhen you act,\nnot just understand.")
                            .font(OnboardingTokens.serifRegular(size: 24))
                            .multilineTextAlignment(.center)
                            .foregroundStyle(OnboardingTokens.ink)

                        Text("Faith isn't just something you feel. It's something you live - daily.")
                            .font(OnboardingTokens.serifItalic(size: 17))
                            .multilineTextAlignment(.center)
                            .foregroundStyle(OnboardingTokens.sub)
                    }
                },
                footer: nil,
                buttonTitle: "Train my faith"
            )
        case 13: // 14 — Value expansion
            choiceScreen(
                stepKey: step,
                title: "What do you think would change in your life once you start to live the Bible?",
                subtitle: nil,
                introCard: nil,
                options: ["Better relationships", "Peace", "Self-control", "Purpose", "All of the above"],
                selectionKey: "life_change"
            )
        case 14: // 15 — Problem
            messageScreen(
                stepKey: step,
                eyebrow: nil,
                title: nil,
                subtitle: nil,
                card: {
                    OnboardingHeroCard {
                        Text("But here's the problem…")
                            .font(OnboardingTokens.display(size: 22))
                            .foregroundStyle(OnboardingTokens.ink)

                        Text("Most people don't know\nhow to actually live it.")
                            .font(OnboardingTokens.display(size: 24))
                            .multilineTextAlignment(.center)
                            .foregroundStyle(OnboardingTokens.ink)

                        Text("So it stays as an intention -\nnot action.")
                            .font(.system(size: 16.5, weight: .medium))
                            .multilineTextAlignment(.center)
                            .foregroundStyle(OnboardingTokens.sub)
                    }
                },
                footer: nil,
                buttonTitle: "Continue"
            )
        case 15: // 16 — Friction (multi-select)
            multiSelectScreen(
                stepKey: step,
                title: "What's stopping you from acting daily?",
                subtitle: nil,
                options: [
                    "I don't know what to do",
                    "I'm not consistent",
                    "I forget",
                    "I overthink"
                ],
                selectionKey: "daily_barriers"
            )
        case 16: // 17 — Solution
            messageScreen(
                stepKey: step,
                eyebrow: nil,
                title: "What if every verse\ncame with something simple to do?",
                subtitle: nil,
                card: {
                    OnboardingHeroCard(alignment: .leading) {
                        Text("Simple actions.")
                            .font(OnboardingTokens.serifRegular(size: 24))
                            .foregroundStyle(OnboardingTokens.ink)
                            .frame(maxWidth: .infinity, alignment: .leading)

                        Text("That help you:")
                            .font(.system(size: 16.5, weight: .medium))
                            .foregroundStyle(OnboardingTokens.sub)
                            .frame(maxWidth: .infinity, alignment: .leading)

                        VStack(alignment: .leading, spacing: 10) {
                            Text("• Grow closer to God")
                            Text("• Become a better person")
                            Text("• Live with intention")
                        }
                        .font(.system(size: 16.5, weight: .medium))
                        .foregroundStyle(OnboardingTokens.ink)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                },
                footer: "Something you can apply\nin your day.",
                buttonTitle: "Show me"
            )
        case 17: // 18 — How it works
            messageScreen(
                stepKey: step,
                eyebrow: nil,
                title: "How this works — Live the Word provides —",
                subtitle: nil,
                card: {
                    OnboardingInfoListCard(
                        title: nil,
                        items: [
                            "A short Bible verse to (read/pray)",
                            "Get one simple task from it",
                            "Apply it in your day",
                            "Build your streak"
                        ],
                        palette: appState.palette,
                        symbols: ["book.closed", "sparkles", "target", "flame"]
                    )
                },
                footer: "Just a few minutes.\nBut real change.",
                buttonTitle: "Build my path"
            )
        case 18: // 19 — Denomination
            choiceScreen(
                stepKey: step,
                title: nil,
                subtitle: "Different traditions follow the same Word\nin slightly different ways.\n\nTo guide you better…\ntell us what you align with:",
                introCard: nil,
                options: ["Catholic", "Protestant", "Orthodox", "Others", "Not sure / Prefer not to say"],
                selectionKey: "tradition"
            )
        case 19: // 20 — Response
            messageScreen(
                stepKey: step,
                eyebrow: nil,
                title: nil,
                subtitle: nil,
                card: {
                    OnboardingHeroCard {
                        Text("Got it.")
                            .font(OnboardingTokens.display(size: 26))
                            .foregroundStyle(OnboardingTokens.ink)

                        Text("We'll guide you in a way\nthat feels natural to your journey.")
                            .font(OnboardingTokens.display(size: 22))
                            .multilineTextAlignment(.center)
                            .foregroundStyle(OnboardingTokens.sub)
                    }
                },
                footer: nil,
                buttonTitle: "Continue"
            )
        case 20: // 21 — Identity
            choiceScreen(
                stepKey: step,
                title: "What do you want to grow in?",
                subtitle: nil,
                introCard: nil,
                options: ["Faith", "Discipline", "Kindness", "Purpose", "All of the above"],
                selectionKey: "growth"
            )
        case 21: // 22 — Commitment
            choiceScreen(
                stepKey: step,
                title: nil,
                subtitle: nil,
                introCard: {
                    AnyView(OnboardingHeroCard {
                        Text("This isn't about reading more.")
                            .font(.system(size: 14, weight: .regular))
                            .foregroundStyle(OnboardingTokens.sub)

                        Text("Transform into someone\nwho lives the Word.")
                            .font(OnboardingTokens.display(size: 24))
                            .multilineTextAlignment(.center)
                            .foregroundStyle(OnboardingTokens.ink)

                        Text("Can you show up for 2 minutes daily to live it?")
                            .font(.system(size: 16.5, weight: .medium))
                            .multilineTextAlignment(.center)
                            .foregroundStyle(OnboardingTokens.ink)
                    })
                },
                options: ["Yes - I commit to this", "I'll show up when I can"],
                selectionKey: "commitment"
            )
        case 22: // 23 — Daily reminder
            messageScreen(
                stepKey: step,
                eyebrow: nil,
                title: nil,
                subtitle: nil,
                card: {
                    OnboardingHeroCard {
                        Text("It's not about doing more -")
                            .font(.system(size: 20, weight: .regular))
                            .foregroundStyle(OnboardingTokens.ink)

                        Text("It's about showing up daily.")
                            .font(.system(size: 20, weight: .semibold))
                            .foregroundStyle(OnboardingTokens.ink)

                        Text("A quick daily reminder\nhelps you stay on track.")
                            .font(.system(size: 16.5, weight: .medium))
                            .multilineTextAlignment(.center)
                            .foregroundStyle(OnboardingTokens.sub)
                    }
                },
                footer: nil,
                buttonTitle: "Set my daily reminder",
                buttonIcon: "calendar"
            )
        case 23: // 24 — Reinforcement
            messageScreen(
                stepKey: step,
                eyebrow: nil,
                title: nil,
                subtitle: nil,
                card: {
                    OnboardingHeroCard {
                        Text("Thanks for trusting us on your journey towards God")
                            .font(.system(size: 16.5, weight: .medium))
                            .multilineTextAlignment(.center)
                            .foregroundStyle(OnboardingTokens.sub)

                        Text("You've already taken a step\nmost people don't.\n\nAnd that's where\nreal change begins.")
                            .font(OnboardingTokens.display(size: 22))
                            .multilineTextAlignment(.center)
                            .foregroundStyle(OnboardingTokens.ink)
                            .lineSpacing(4)
                    }
                },
                footer: nil,
                buttonTitle: "Lets go"
            )
        case 24: // 25 — Building loader
            loadingScreen(stepKey: step)
        case 25: // 26 — Congratulations
            messageScreen(
                stepKey: step,
                eyebrow: nil,
                title: "Congratulations! Your journey is ready.",
                subtitle: "Start living the Word. Beginning today.",
                card: {
                    VStack(alignment: .leading, spacing: 18) {
                        Text("This is a simple, structured path\nto grow closer to God -\nBy living it—\none small action at a time.")
                            .font(.system(size: 16.5, weight: .medium))
                            .foregroundStyle(OnboardingTokens.sub)
                            .frame(maxWidth: .infinity, alignment: .leading)

                        OnboardingInfoListCard(
                            title: "What you unlock:",
                            items: [
                                "Daily Bible-based tasks",
                                "Simple, guided actions",
                                "Streak system for consistency",
                                "Real-life transformation"
                            ],
                            palette: appState.palette
                        )
                    }
                },
                footer: nil,
                buttonTitle: "Start My Journey",
                topIcon: "sparkles",
                centerTitle: true
            )
        case 26: // 27 — First step ready
            messageScreen(
                stepKey: step,
                eyebrow: nil,
                title: "Your first step is ready.",
                subtitle: nil,
                card: {
                    OnboardingIconMoment(symbol: "target", palette: appState.palette)
                },
                footer: nil,
                buttonTitle: "Start My First Task",
                centerTitle: true
            )
        case 27: // Day 1 first task (canonical: same DB task all users get as completed after onboarding)
            firstTaskScreen(stepKey: step)
        case 28: // Completion
            celebrationScreen(stepKey: step)
        case 29: // 28 — Save journey
            authScreen(stepKey: step)
        case 30: // 29 — Paywall (placeholder)
            paywallScreen(stepKey: step)
        default:
            EmptyView()
        }
    }

    @ViewBuilder
    private func notAloneMessageScreen(stepKey: Int) -> some View {
        messageScreen(
            stepKey: stepKey,
            eyebrow: nil,
            title: "You are not alone here",
            subtitle: nil,
            card: {
                VStack(spacing: 18) {
                    OnboardingHeroCard {
                        Text("That feeling...\nisn't guilt.\n\nIt's a reminder\nthat you're meant for more.")
                            .font(OnboardingTokens.display(size: 22))
                            .multilineTextAlignment(.center)
                            .foregroundStyle(OnboardingTokens.ink)
                            .lineSpacing(4)
                    }

                    OnboardingQuoteCard(
                        quote: "Even Apostle Paul struggled with doing what's right.",
                        reference: nil,
                        palette: appState.palette
                    )
                }
            },
            footer: nil,
            buttonTitle: "Continue",
            centerTitle: true
        )
    }

    private var displayName: String {
        let trimmed = draftName.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? "Friend" : trimmed
    }

    private func advance() {
        if currentStep >= totalSteps - 1 {
            Task { @MainActor in
                await appState.completeOnboarding(name: displayName)
            }
        } else {
            withAnimation(.spring(response: 0.45, dampingFraction: 0.88)) {
                currentStep += 1
            }
        }
    }

    /// Paywall (step 30) is embedded here, not in `PremiumPaywallView`, so `dismissPaywall()` does not advance the flow. **Skip** calls `advance` directly; subscribe/restore must react to `isPremium`.
    private func advanceOnboardingFromPaywallIfNeeded() {
        guard currentStep == 30, subscription.isPremium else { return }
        guard !didScheduleOnboardingCompletionFromPaywall else { return }
        didScheduleOnboardingCompletionFromPaywall = true
        advance()
    }

    private func select(_ option: String, key: String, completesFlow: Bool = false) {
        selections[key] = option
        Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(260))
            if completesFlow {
                await appState.completeOnboarding(name: displayName)
            } else {
                advance()
            }
        }
    }

    private func choiceScreen(
        stepKey: Int,
        title: String?,
        subtitle: String?,
        introCard: (() -> AnyView)?,
        options: [String],
        selectionKey: String,
        completesFlow: Bool = false
    ) -> some View {
        OnboardingChoiceScreen(
            stepKey: stepKey,
            title: title,
            subtitle: subtitle,
            introCard: introCard,
            options: options,
            selectedOption: selections[selectionKey],
            palette: appState.palette
        ) { option in
            select(option, key: selectionKey, completesFlow: completesFlow)
        }
    }

    private func multiSelectScreen(
        stepKey: Int,
        title: String?,
        subtitle: String?,
        options: [String],
        selectionKey: String
    ) -> some View {
        OnboardingMultiSelectScreen(
            stepKey: stepKey,
            title: title,
            subtitle: subtitle,
            options: options,
            selectedOptions: multiSelections[selectionKey] ?? [],
            palette: appState.palette,
            onToggle: { option in
                var set = multiSelections[selectionKey] ?? []
                if set.contains(option) {
                    set.remove(option)
                } else {
                    set.insert(option)
                }
                multiSelections[selectionKey] = set
            },
            onContinue: advance
        )
    }

    private func firstTaskScreen(stepKey: Int) -> some View {
        OnboardingMessageScreen(
            stepKey: stepKey,
            eyebrow: nil,
            title: FirstOnboardingTask.taskTitle,
            subtitle: nil,
            footer: nil,
            buttonTitle: "Mark as Complete",
            buttonIcon: nil,
            topIcon: nil,
            showsFooterContinue: true,
            titleFont: nil,
            topScrollSpacer: nil,
            centerTitle: false,
            palette: appState.palette,
            card: {
                AnyView(
                    OnboardingTaskPreviewCard(
                        verse: FirstOnboardingTask.verseQuote,
                        reference: FirstOnboardingTask.verseReference,
                        bulletTitle: "Task:",
                        bullets: [FirstOnboardingTask.taskDescription],
                        palette: appState.palette
                    )
                )
            },
            onContinue: {
                showBadgeUnlocked = true
            }
        )
    }

    private func paywallScreen(stepKey: Int) -> some View {
        messageScreen(
            stepKey: stepKey,
            eyebrow: nil,
            title: "Go deeper with Bible Life",
            subtitle: "Subscribe anytime — or continue free and upgrade later in Settings.",
            card: {
                AnyView(
                    PremiumPaywallCore(
                        selectedProductID: $onboardingPaywallSelection,
                        compact: true,
                        showSkipButton: true,
                        onSkip: advance
                    )
                    .environmentObject(subscription)
                    .environmentObject(appState)
                )
            },
            footer: nil,
            buttonTitle: "",
            buttonIcon: nil,
            topIcon: nil,
            showsFooterContinue: false,
            titleFont: OnboardingTokens.display(size: 36),
            topScrollSpacer: 10
        )
    }

    private func messageScreen<Card: View>(
        stepKey: Int,
        eyebrow: String?,
        title: String?,
        subtitle: String?,
        card: @escaping () -> Card,
        footer: String?,
        buttonTitle: String,
        buttonIcon: String? = nil,
        topIcon: String? = nil,
        showsFooterContinue: Bool = true,
        titleFont: Font? = nil,
        topScrollSpacer: CGFloat? = nil,
        centerTitle: Bool = false
    ) -> some View {
        OnboardingMessageScreen(
            stepKey: stepKey,
            eyebrow: eyebrow,
            title: title,
            subtitle: subtitle,
            footer: footer,
            buttonTitle: buttonTitle,
            buttonIcon: buttonIcon,
            topIcon: topIcon,
            showsFooterContinue: showsFooterContinue,
            titleFont: titleFont,
            topScrollSpacer: topScrollSpacer,
            centerTitle: centerTitle,
            palette: appState.palette,
            card: { AnyView(card()) },
            onContinue: advance
        )
    }

    private func nameScreen(stepKey: Int) -> some View {
        OnboardingNameScreen(
            stepKey: stepKey,
            palette: appState.palette,
            name: $draftName,
            onContinue: advance
        )
    }

    private func loadingScreen(stepKey: Int) -> some View {
        OnboardingLoadingScreen(
            stepKey: stepKey,
            palette: appState.palette,
            items: [
                "Understanding your spiritual goals",
                "Aligning your journey with God's Word",
                "Personalising actions for your daily life",
                "Selecting/Analysing your verse-based tasks",
                "Preparing your 30-day growth journey"
            ],
            onFinished: advance
        )
    }

    private func celebrationScreen(stepKey: Int) -> some View {
        OnboardingCelebrationScreen(
            stepKey: stepKey,
            palette: appState.palette,
            onContinue: advance
        )
    }

    private func splashScreen(stepKey: Int) -> some View {
        OnboardingSplashScreen(
            stepKey: stepKey,
            palette: appState.palette,
            onFinished: advance
        )
    }

    private func authScreen(stepKey: Int) -> some View {
        OnboardingAuthScreen(
            stepKey: stepKey,
            palette: appState.palette,
            onContinue: advance
        )
    }
}

private struct OnboardingBackdrop: View {
    var body: some View {
        GeometryReader { geo in
            RadialGradient(
                colors: [
                    OnboardingTokens.bgCenter,
                    OnboardingTokens.bgMid,
                    OnboardingTokens.bgEdge
                ],
                center: UnitPoint(x: 0.5, y: -0.1),
                startRadius: 0,
                endRadius: geo.size.height * 0.8
            )
            .ignoresSafeArea()
        }
        .allowsHitTesting(false)
    }
}

private struct OnboardingChoiceScreen: View {
    let stepKey: Int
    let title: String?
    let subtitle: String?
    let introCard: (() -> AnyView)?
    let options: [String]
    let selectedOption: String?
    let palette: AppThemePalette
    let onSelect: (String) -> Void

    @State private var showHeader = false
    @State private var visibleOptions = 0

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 22) {
                Spacer(minLength: 24)

                if let introCard {
                    introCard()
                        .opacity(showHeader ? 1 : 0)
                        .offset(y: showHeader ? 0 : 22)
                }

                if title != nil || subtitle != nil {
                    VStack(alignment: .leading, spacing: 14) {
                        if let title {
                            Text(title)
                                .font(OnboardingTokens.display(size: 32))
                                .tracking(-0.6)
                                .foregroundStyle(OnboardingTokens.ink)
                        }

                        if let subtitle {
                            Text(subtitle)
                                .font(.system(size: 17, weight: .regular))
                                .foregroundStyle(OnboardingTokens.sub)
                                .lineSpacing(4)
                        }
                    }
                    .opacity(showHeader ? 1 : 0)
                    .offset(y: showHeader ? 0 : 22)
                }

                VStack(spacing: 12) {
                    ForEach(Array(options.enumerated()), id: \.offset) { index, option in
                        OnboardingOptionButton(
                            title: option,
                            isSelected: selectedOption == option,
                            palette: palette,
                            action: { onSelect(option) }
                        )
                        .opacity(visibleOptions > index ? 1 : 0)
                        .offset(y: visibleOptions > index ? 0 : 14)
                    }
                }

                Spacer(minLength: 36)
            }
            .padding(.horizontal, 26)
            .padding(.bottom, 32)
            .frame(maxWidth: .infinity)
        }
        .task(id: stepKey) {
            showHeader = false
            visibleOptions = 0
            withAnimation(.easeOut(duration: 0.42)) {
                showHeader = true
            }
            for index in options.indices {
                try? await Task.sleep(for: .milliseconds(90))
                withAnimation(.spring(response: 0.42, dampingFraction: 0.86)) {
                    visibleOptions = index + 1
                }
            }
        }
    }
}

private struct OnboardingMultiSelectScreen: View {
    let stepKey: Int
    let title: String?
    let subtitle: String?
    let options: [String]
    let selectedOptions: Set<String>
    let palette: AppThemePalette
    let onToggle: (String) -> Void
    let onContinue: () -> Void

    @State private var showHeader = false
    @State private var visibleOptions = 0

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 22) {
                Spacer(minLength: 24)

                if title != nil || subtitle != nil {
                    VStack(alignment: .leading, spacing: 14) {
                        if let title {
                            Text(title)
                                .font(OnboardingTokens.display(size: 32))
                                .tracking(-0.6)
                                .foregroundStyle(OnboardingTokens.ink)
                        }

                        if let subtitle {
                            Text(subtitle)
                                .font(.system(size: 17, weight: .regular))
                                .foregroundStyle(OnboardingTokens.sub)
                                .lineSpacing(4)
                        }
                    }
                    .opacity(showHeader ? 1 : 0)
                    .offset(y: showHeader ? 0 : 22)
                }

                VStack(spacing: 12) {
                    ForEach(Array(options.enumerated()), id: \.offset) { index, option in
                        OnboardingOptionButton(
                            title: option,
                            isSelected: selectedOptions.contains(option),
                            palette: palette,
                            action: { onToggle(option) }
                        )
                        .opacity(visibleOptions > index ? 1 : 0)
                        .offset(y: visibleOptions > index ? 0 : 14)
                    }
                }

                OnboardingPrimaryButton(
                    title: "Continue",
                    systemImage: nil,
                    palette: palette,
                    action: onContinue
                )
                .opacity(showHeader ? 1 : 0)

                Spacer(minLength: 36)
            }
            .padding(.horizontal, 26)
            .padding(.bottom, 32)
            .frame(maxWidth: .infinity)
        }
        .task(id: stepKey) {
            showHeader = false
            visibleOptions = 0
            withAnimation(.easeOut(duration: 0.42)) {
                showHeader = true
            }
            for index in options.indices {
                try? await Task.sleep(for: .milliseconds(90))
                withAnimation(.spring(response: 0.42, dampingFraction: 0.86)) {
                    visibleOptions = index + 1
                }
            }
        }
    }
}

private struct OnboardingMessageScreen: View {
    let stepKey: Int
    let eyebrow: String?
    let title: String?
    let subtitle: String?
    let footer: String?
    let buttonTitle: String
    let buttonIcon: String?
    let topIcon: String?
    /// When `false`, the paywall supplies its own **Skip** control inside the card.
    let showsFooterContinue: Bool
    /// When set (e.g. paywall), overrides the default large serif title.
    let titleFont: Font?
    /// When set, reduces the top inset below the onboarding progress bar.
    let topScrollSpacer: CGFloat?
    /// When `true`, title/subtitle/eyebrow are centered instead of leading-aligned.
    let centerTitle: Bool
    let palette: AppThemePalette
    let card: () -> AnyView
    let onContinue: () -> Void

    @State private var revealCount = 0

    private var resolvedTopSpacer: CGFloat { topScrollSpacer ?? 36 }

    var body: some View {
        VStack(spacing: 0) {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 22) {
                    Spacer(minLength: resolvedTopSpacer)

                    if let topIcon {
                        OnboardingIconMoment(symbol: topIcon, palette: palette)
                            .frame(maxWidth: .infinity)
                            .opacity(revealCount > 0 ? 1 : 0)
                            .scaleEffect(revealCount > 0 ? 1 : 0.82)
                    }

                    VStack(alignment: centerTitle ? .center : .leading, spacing: 10) {
                        if let eyebrow {
                            Text(eyebrow.uppercased())
                                .font(.system(size: 12.5, weight: .medium))
                                .tracking(2.2)
                                .foregroundStyle(OnboardingTokens.accentDeep)
                        }

                        if let title {
                            Text(title)
                                .font(titleFont ?? OnboardingTokens.display(size: 34))
                                .tracking(-0.7)
                                .multilineTextAlignment(centerTitle ? .center : .leading)
                                .foregroundStyle(OnboardingTokens.ink)
                        }

                        if let subtitle {
                            Text(subtitle)
                                .font(.system(size: 16.5, weight: .regular))
                                .multilineTextAlignment(centerTitle ? .center : .leading)
                                .foregroundStyle(OnboardingTokens.sub)
                                .lineSpacing(4)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: centerTitle ? .center : .leading)
                    .opacity(revealCount > 0 ? 1 : 0)
                    .offset(y: revealCount > 0 ? 0 : 20)

                    card()
                        .opacity(revealCount > 1 ? 1 : 0)
                        .offset(y: revealCount > 1 ? 0 : 24)

                    if let footer {
                        Text(footer)
                            .font(OnboardingTokens.serifItalic(size: 18))
                            .multilineTextAlignment(.center)
                            .foregroundStyle(OnboardingTokens.sub)
                            .frame(maxWidth: .infinity)
                            .opacity(revealCount > 2 ? 1 : 0)
                            .offset(y: revealCount > 2 ? 0 : 16)
                    }

                    Spacer(minLength: showsFooterContinue ? 12 : 34)
                }
                .padding(.horizontal, 26)
                .frame(maxWidth: .infinity)
            }

            if showsFooterContinue {
                OnboardingPrimaryButton(
                    title: buttonTitle,
                    systemImage: buttonIcon,
                    palette: palette,
                    action: onContinue
                )
                .padding(.horizontal, 26)
                .padding(.bottom, 40)
                .opacity(revealCount > 2 ? 1 : 0)
                .offset(y: revealCount > 2 ? 0 : 20)
            }
        }
        .task(id: stepKey) {
            revealCount = 0
            try? await Task.sleep(for: .milliseconds(60))
            withAnimation(.easeOut(duration: 0.38)) {
                revealCount = 1
            }
            try? await Task.sleep(for: .milliseconds(130))
            withAnimation(.spring(response: 0.45, dampingFraction: 0.88)) {
                revealCount = 2
            }
            try? await Task.sleep(for: .milliseconds(140))
            withAnimation(.easeOut(duration: 0.32)) {
                revealCount = 3
            }
        }
    }
}

private struct OnboardingNameScreen: View {
    let stepKey: Int
    let palette: AppThemePalette
    @Binding var name: String
    let onContinue: () -> Void

    @FocusState private var isFocused: Bool
    @State private var showContent = false

    var body: some View {
        VStack(spacing: 0) {
            Spacer()

            VStack(alignment: .leading, spacing: 16) {
                Text("Let's make this journey more personal")
                    .font(OnboardingTokens.display(size: 40))
                    .tracking(-0.8)
                    .foregroundStyle(OnboardingTokens.ink)

                Text("What should we call you?")
                    .font(.system(size: 18, weight: .regular))
                    .foregroundStyle(OnboardingTokens.sub)
                    .lineSpacing(4)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .opacity(showContent ? 1 : 0)
            .offset(y: showContent ? 0 : 20)

            VStack(spacing: 16) {
                TextField("", text: $name, prompt: Text("Your name").foregroundStyle(OnboardingTokens.subFaint))
                    .font(.system(size: 19, weight: .regular))
                    .foregroundStyle(OnboardingTokens.ink)
                    .tint(OnboardingTokens.accent)
                    .padding(.horizontal, 20)
                    .frame(height: 64)
                    .background(OnboardingTokens.cardBg)
                    .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .stroke(isFocused ? OnboardingTokens.accent : OnboardingTokens.ink.opacity(0.06), lineWidth: 1.5)
                    )
                    .shadow(color: isFocused ? OnboardingTokens.accentRing : .clear, radius: 0, x: 0, y: 0)
                    .overlay(
                        RoundedRectangle(cornerRadius: 22, style: .continuous)
                            .stroke(isFocused ? OnboardingTokens.accentRing : .clear, lineWidth: 4)
                            .padding(-4)
                    )
                    .focused($isFocused)
                    .autocorrectionDisabled()
            }
            .padding(.top, 30)
            .opacity(showContent ? 1 : 0)
            .offset(y: showContent ? 0 : 28)

            Spacer()

            OnboardingPrimaryButton(
                title: "Continue",
                systemImage: nil,
                palette: palette,
                isDisabled: trimmedName.isEmpty,
                action: onContinue
            )
            .opacity(showContent ? 1 : 0)
            .padding(.bottom, 40)
        }
        .padding(.horizontal, 26)
        .task(id: stepKey) {
            showContent = false
            withAnimation(.easeOut(duration: 0.42)) {
                showContent = true
            }
            try? await Task.sleep(for: .milliseconds(250))
            isFocused = true
        }
    }

    private var trimmedName: String {
        name.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}

private struct OnboardingLoadingScreen: View {
    let stepKey: Int
    let palette: AppThemePalette
    let items: [String]
    let onFinished: () -> Void

    @State private var completedCount = 0
    @State private var showTitle = false

    var body: some View {
        VStack(spacing: 24) {
            Spacer(minLength: 24)

            VStack(spacing: 12) {
                Text("ALMOST THERE")
                    .font(.system(size: 12.5, weight: .medium))
                    .tracking(2.2)
                    .foregroundStyle(OnboardingTokens.accentDeep)

                Text("Building your personal journey…")
                    .font(OnboardingTokens.display(size: 36))
                    .tracking(-0.7)
                    .multilineTextAlignment(.center)
                    .foregroundStyle(OnboardingTokens.ink)
            }
            .opacity(showTitle ? 1 : 0)
            .offset(y: showTitle ? 0 : 20)

            VStack(spacing: 11) {
                ForEach(Array(items.enumerated()), id: \.offset) { index, item in
                    HStack(spacing: 14) {
                        ZStack {
                            if index < completedCount {
                                Circle()
                                    .fill(
                                        LinearGradient(
                                            colors: [OnboardingTokens.accent, OnboardingTokens.accentDeep],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        )
                                    )
                                    .frame(width: 28, height: 28)

                                Image(systemName: "checkmark")
                                    .font(.system(size: 13, weight: .bold))
                                    .foregroundStyle(.white)
                            } else {
                                Circle()
                                    .stroke(OnboardingTokens.accent, style: StrokeStyle(lineWidth: 2, dash: [4, 3]))
                                    .frame(width: 28, height: 28)
                            }
                        }

                        Text(item)
                            .font(.system(size: 15.5, weight: .medium))
                            .foregroundStyle(index < completedCount ? OnboardingTokens.ink : OnboardingTokens.inkSoft)

                        Spacer()
                    }
                    .padding(.horizontal, 18)
                    .padding(.vertical, 15)
                    .background(index < completedCount ? OnboardingTokens.cardBg : Color.white.opacity(0.5))
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .stroke(OnboardingTokens.cardBorder, lineWidth: 1)
                    )
                    .opacity(index < completedCount ? 1 : 0.8)
                }
            }
            .padding(.top, 8)
            .opacity(showTitle ? 1 : 0)

            Spacer(minLength: 30)
        }
        .padding(.horizontal, 26)
        .task(id: stepKey) {
            completedCount = 0
            showTitle = false
            withAnimation(.easeOut(duration: 0.4)) {
                showTitle = true
            }
            for index in items.indices {
                try? await Task.sleep(for: .milliseconds(500))
                withAnimation(.spring(response: 0.4, dampingFraction: 0.86)) {
                    completedCount = index + 1
                }
            }
            try? await Task.sleep(for: .milliseconds(450))
            onFinished()
        }
    }
}

private struct OnboardingCelebrationScreen: View {
    let stepKey: Int
    let palette: AppThemePalette
    let onContinue: () -> Void

    @State private var revealCount = 0

    var body: some View {
        VStack(spacing: 0) {
            Spacer()

            ZStack {
                Circle()
                    .fill(OnboardingTokens.accentSoft)
                    .frame(width: 112, height: 112)
                    .overlay(
                        Circle().stroke(OnboardingTokens.accent, lineWidth: 2)
                    )

                Image(systemName: "checkmark")
                    .font(.system(size: 42, weight: .bold))
                    .foregroundStyle(OnboardingTokens.accentDeep)
            }
            .scaleEffect(revealCount > 0 ? 1 : 0.8)
            .opacity(revealCount > 0 ? 1 : 0)

            VStack(spacing: 8) {
                Text("You didn't just read today.")
                    .font(.system(size: 17, weight: .regular))
                    .foregroundStyle(OnboardingTokens.sub)

                Text("You lived it.")
                    .font(OnboardingTokens.display(size: 38))
                    .tracking(-0.8)
                    .foregroundStyle(OnboardingTokens.ink)
            }
            .padding(.top, 22)
            .opacity(revealCount > 0 ? 1 : 0)

            VStack(spacing: 8) {
                Text("Congratulations!! — Streak Started: Day 1")
                    .font(OnboardingTokens.serifRegular(size: 20))
                    .multilineTextAlignment(.center)
                    .foregroundStyle(OnboardingTokens.ink)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 22)
            .padding(.horizontal, 26)
            .background(OnboardingTokens.cardBg)
            .clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 26, style: .continuous)
                    .stroke(OnboardingTokens.cardBorder, lineWidth: 1)
            )
            .shadow(color: OnboardingTokens.cardShadow1, radius: 1, x: 0, y: 1)
            .shadow(color: OnboardingTokens.cardShadow2, radius: 20, x: 0, y: 9)
            .padding(.top, 22)
            .opacity(revealCount > 1 ? 1 : 0)

            Text("Tomorrow,\nyou'll be one step further.")
                .font(OnboardingTokens.serifItalic(size: 18))
                .multilineTextAlignment(.center)
                .foregroundStyle(OnboardingTokens.sub)
                .padding(.top, 18)
                .opacity(revealCount > 1 ? 1 : 0)

            Spacer()

            OnboardingPrimaryButton(
                title: "Continue",
                systemImage: nil,
                palette: palette,
                action: onContinue
            )
            .padding(.bottom, 40)
            .opacity(revealCount > 2 ? 1 : 0)
        }
        .padding(.horizontal, 26)
        .task(id: stepKey) {
            revealCount = 0
            withAnimation(.spring(response: 0.42, dampingFraction: 0.74)) {
                revealCount = 1
            }
            try? await Task.sleep(for: .milliseconds(220))
            withAnimation(.easeOut(duration: 0.3)) {
                revealCount = 2
            }
            try? await Task.sleep(for: .milliseconds(150))
            withAnimation(.easeOut(duration: 0.3)) {
                revealCount = 3
            }
        }
    }
}

private struct OnboardingSplashScreen: View {
    let stepKey: Int
    let palette: AppThemePalette
    let onFinished: () -> Void

    @State private var showContent = false

    var body: some View {
        VStack(spacing: 0) {
            Spacer()

            VStack(spacing: 0) {
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [OnboardingTokens.motifStart, OnboardingTokens.motifMid, OnboardingTokens.motifEnd],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 168, height: 168)
                        .shadow(color: OnboardingTokens.accentDeep.opacity(0.5), radius: 30, x: 0, y: 12)

                    Circle()
                        .stroke(OnboardingTokens.accentRing, lineWidth: 1)
                        .frame(width: 212, height: 212)

                    Circle()
                        .stroke(OnboardingTokens.accentRing.opacity(0.6), lineWidth: 1)
                        .frame(width: 256, height: 256)
                }
                .scaleEffect(showContent ? 1 : 0.78)
                .opacity(showContent ? 1 : 0)

                VStack(spacing: 14) {
                    Text("WELCOME TO")
                        .font(.system(size: 12.5, weight: .medium))
                        .tracking(2.8)
                        .foregroundStyle(OnboardingTokens.sub)

                    Text("Live\nthe Word")
                        .font(OnboardingTokens.display(size: 46))
                        .tracking(-0.9)
                        .multilineTextAlignment(.center)
                        .foregroundStyle(OnboardingTokens.ink)
                        .lineSpacing(-4)

                    Text("Scripture you don't just read — but live, one small step a day.")
                        .font(OnboardingTokens.serifItalic(size: 19))
                        .multilineTextAlignment(.center)
                        .foregroundStyle(OnboardingTokens.inkSoft)
                        .frame(maxWidth: 260)
                        .lineSpacing(4)
                }
                .padding(.top, 46)
                .opacity(showContent ? 1 : 0)
                .offset(y: showContent ? 0 : 16)
            }

            Spacer()

            VStack(spacing: 6) {
                OnboardingPrimaryButton(
                    title: "Begin",
                    systemImage: "arrow.right",
                    palette: palette,
                    action: onFinished
                )

                Button(action: {}) {
                    Text("I already have an account")
                        .font(.system(size: 15, weight: .medium))
                        .foregroundStyle(OnboardingTokens.accentDeep)
                        .frame(maxWidth: .infinity)
                        .frame(height: 46)
                }
                .buttonStyle(.plain)
            }
            .padding(.bottom, 40)
            .opacity(showContent ? 1 : 0)
        }
        .padding(.horizontal, 26)
        .task(id: stepKey) {
            showContent = false
            withAnimation(.spring(response: 0.55, dampingFraction: 0.82)) {
                showContent = true
            }
        }
    }
}

private struct OnboardingAuthScreen: View {
    @EnvironmentObject private var appState: AppState

    let stepKey: Int
    let palette: AppThemePalette
    let onContinue: () -> Void

    @State private var showContent = false

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 24) {
                Spacer(minLength: 12)

                VStack(spacing: 12) {
                    Text("Save my journey")
                        .font(OnboardingTokens.display(size: 40))
                        .tracking(-0.8)
                        .foregroundStyle(OnboardingTokens.ink)
                        .multilineTextAlignment(.center)

                    if appState.isSupabaseSessionActive {
                        Text("You’re signed in. Your progress will be saved to this account when you finish onboarding.")
                            .font(.system(size: 15.5, weight: .regular))
                            .foregroundStyle(OnboardingTokens.sub)
                            .multilineTextAlignment(.center)
                            .lineSpacing(3)
                    } else {
                        Text("Keep your streak and progress safe across devices.")
                            .font(.system(size: 15.5, weight: .regular))
                            .foregroundStyle(OnboardingTokens.sub)
                            .multilineTextAlignment(.center)
                            .lineSpacing(3)
                            .frame(maxWidth: 300)
                    }
                }
                .opacity(showContent ? 1 : 0)

                if appState.isSupabaseSessionActive {
                    OnboardingPrimaryButton(
                        title: "Continue",
                        systemImage: nil,
                        palette: palette,
                        action: onContinue
                    )
                    .opacity(showContent ? 1 : 0)
                    .padding(.top, 8)
                } else {
                    EmailPasswordAuthForm(appState: appState, palette: palette, onSuccess: onContinue, signUpOnly: true)
                        .opacity(showContent ? 1 : 0)
                }

                Spacer(minLength: 24)
            }
            .padding(.horizontal, 26)
            .padding(.bottom, 32)
        }
        .task(id: stepKey) {
            showContent = false
            withAnimation(.easeOut(duration: 0.42)) {
                showContent = true
            }
        }
    }
}

private struct OnboardingHeroCard<Content: View>: View {
    var alignment: HorizontalAlignment = .center
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: alignment, spacing: 16) {
            content
        }
        .frame(maxWidth: .infinity)
        .padding(26)
        .background(OnboardingTokens.cardBg)
        .clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 26, style: .continuous)
                .stroke(OnboardingTokens.cardBorder, lineWidth: 1)
        )
        .shadow(color: OnboardingTokens.cardShadow1, radius: 1, x: 0, y: 1)
        .shadow(color: OnboardingTokens.cardShadow2, radius: 20, x: 0, y: 9)
    }
}

private struct OnboardingTaskPreviewCard: View {
    let verse: String
    let reference: String
    let bulletTitle: String
    let bullets: [String]
    let palette: AppThemePalette

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            OnboardingQuoteCard(
                quote: verse,
                reference: reference,
                palette: palette
            )

            VStack(alignment: .leading, spacing: 10) {
                Text(bulletTitle.uppercased())
                    .font(.system(size: 12, weight: .medium))
                    .tracking(0.5)
                    .foregroundStyle(OnboardingTokens.sub)

                ForEach(bullets, id: \.self) { bullet in
                    HStack(spacing: 12) {
                        Circle()
                            .fill(OnboardingTokens.accent)
                            .frame(width: 8, height: 8)
                        Text(bullet)
                            .font(.system(size: 16.5, weight: .medium))
                            .foregroundStyle(OnboardingTokens.ink)
                    }
                }
            }
        }
        .padding(26)
        .background(OnboardingTokens.cardBg)
        .clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 26, style: .continuous)
                .stroke(OnboardingTokens.cardBorder, lineWidth: 1)
        )
        .shadow(color: OnboardingTokens.cardShadow1, radius: 1, x: 0, y: 1)
        .shadow(color: OnboardingTokens.cardShadow2, radius: 20, x: 0, y: 9)
    }
}

private struct OnboardingQuoteCard: View {
    let quote: String
    let reference: String?
    let palette: AppThemePalette

    var body: some View {
        VStack(spacing: 12) {
            Text(quote)
                .font(OnboardingTokens.serifItalic(size: 19))
                .multilineTextAlignment(.center)
                .foregroundStyle(OnboardingTokens.inkSoft)
                .lineSpacing(4)

            if let reference {
                Text("— \(reference)")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(OnboardingTokens.accentDeep)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, 22)
        .padding(.vertical, 20)
        .background(Color.white.opacity(0.45))
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(OnboardingTokens.accentRing, lineWidth: 1)
        )
    }
}

private struct OnboardingInfoListCard: View {
    let title: String?
    let items: [String]
    let palette: AppThemePalette
    var symbols: [String] = []

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            if let title {
                Text(title)
                    .font(.system(size: 13, weight: .medium))
                    .tracking(0.5)
                    .foregroundStyle(OnboardingTokens.sub)
            }

            ForEach(Array(items.enumerated()), id: \.offset) { index, item in
                HStack(spacing: 14) {
                    if symbols.indices.contains(index) {
                        OnboardingIconTile(symbol: symbols[index], size: 42, glyphSize: 21)
                    } else {
                        Circle()
                            .fill(OnboardingTokens.accent)
                            .frame(width: 8, height: 8)
                    }

                    Text(item)
                        .font(.system(size: 16.5, weight: .medium))
                        .foregroundStyle(OnboardingTokens.ink)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(22)
        .background(OnboardingTokens.cardBg)
        .clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 26, style: .continuous)
                .stroke(OnboardingTokens.cardBorder, lineWidth: 1)
        )
        .shadow(color: OnboardingTokens.cardShadow1, radius: 1, x: 0, y: 1)
        .shadow(color: OnboardingTokens.cardShadow2, radius: 20, x: 0, y: 9)
    }
}

/// Rounded-square icon tile for feature rows (accentSoft bg + accentDeep icon).
private struct OnboardingIconTile: View {
    let symbol: String
    var size: CGFloat = 44
    var glyphSize: CGFloat = 22
    var useSoftBg: Bool = true

    var body: some View {
        RoundedRectangle(cornerRadius: size * 0.31, style: .continuous)
            .fill(useSoftBg ? OnboardingTokens.accentSoft : Color.clear)
            .overlay(
                Group {
                    if !useSoftBg {
                        LinearGradient(
                            colors: [OnboardingTokens.accent, OnboardingTokens.accentDeep],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                        .clipShape(RoundedRectangle(cornerRadius: size * 0.31, style: .continuous))
                    }
                }
            )
            .frame(width: size, height: size)
            .overlay {
                Image(systemName: symbol)
                    .font(.system(size: glyphSize, weight: .medium))
                    .foregroundStyle(useSoftBg ? OnboardingTokens.accentDeep : .white)
            }
    }
}

private struct OnboardingIconMoment: View {
    let symbol: String
    let palette: AppThemePalette
    var size: CGFloat = 68
    var glyphSize: CGFloat = 34

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: size * 0.31, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [OnboardingTokens.accent, OnboardingTokens.accentDeep],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: size, height: size)
                .overlay {
                    Image(systemName: symbol)
                        .font(.system(size: glyphSize, weight: .medium))
                        .foregroundStyle(.white)
                }
                .shadow(color: OnboardingTokens.accentDeep.opacity(0.4), radius: 15, x: 0, y: 8)
        }
    }
}

private struct OnboardingOptionButton: View {
    let title: String
    let isSelected: Bool
    let palette: AppThemePalette
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack {
                Text(title)
                    .font(.system(size: 17, weight: isSelected ? .medium : .regular))
                    .foregroundStyle(OnboardingTokens.ink)
                Spacer()
                Circle()
                    .fill(isSelected ? OnboardingTokens.accent : Color.clear)
                    .frame(width: 22, height: 22)
                    .overlay(
                        Circle()
                            .stroke(
                                isSelected ? OnboardingTokens.accent : OnboardingTokens.ink.opacity(0.18),
                                lineWidth: 1.5
                            )
                    )
                    .overlay {
                        if isSelected {
                            Image(systemName: "checkmark")
                                .font(.system(size: 11, weight: .bold))
                                .foregroundStyle(.white)
                        }
                    }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 18)
            .background(isSelected ? OnboardingTokens.accentSoft : OnboardingTokens.cardBg)
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(
                        isSelected ? OnboardingTokens.accent : OnboardingTokens.ink.opacity(0.06),
                        lineWidth: 1.5
                    )
            )
            .shadow(
                color: isSelected ? OnboardingTokens.accentDeep.opacity(0.18) : OnboardingTokens.cardShadow1,
                radius: isSelected ? 9 : 1,
                x: 0,
                y: isSelected ? 4 : 1
            )
            .buttonLabelHitRoundRect(cornerRadius: 18)
        }
        .buttonStyle(.plain)
    }
}

private struct OnboardingPrimaryButton: View {
    let title: String
    let systemImage: String?
    let palette: AppThemePalette
    var isDisabled = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 9) {
                if let systemImage {
                    Image(systemName: systemImage)
                        .font(.system(size: 17, weight: .medium))
                }
                Text(title)
                    .font(.system(size: 17, weight: .medium))
            }
            .foregroundStyle(isDisabled ? OnboardingTokens.sub : .white)
            .frame(maxWidth: .infinity)
            .frame(height: 58)
            .background(
                Group {
                    if isDisabled {
                        OnboardingTokens.trackBg
                    } else {
                        LinearGradient(
                            colors: [OnboardingTokens.accent, OnboardingTokens.accentDeep],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    }
                }
            )
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(Color.white.opacity(isDisabled ? 0 : 0.25), lineWidth: 1)
                    .blendMode(.plusLighter)
            )
            .shadow(
                color: isDisabled ? .clear : OnboardingTokens.accentDeep.opacity(0.45),
                radius: 11, x: 0, y: 5
            )
            .buttonLabelHitRoundRect(cornerRadius: 18)
        }
        .disabled(isDisabled)
        .buttonStyle(.plain)
    }
}

#Preview {
    AppStatePreviewRoot { _, _ in
        OnboardingFlowView()
    }
}
