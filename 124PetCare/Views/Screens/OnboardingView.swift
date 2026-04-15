import SwiftUI

struct OnboardingView: View {
    @Binding var hasSeenOnboarding: Bool
    @State private var currentPage = 0

    private let pages: [OnboardingPage] = [
        OnboardingPage(
            title: "Track daily care",
            subtitle: "Log feedings, walks, and health events in a few taps.",
            icon: "heart.text.square.fill"
        ),
        OnboardingPage(
            title: "Never miss reminders",
            subtitle: "Create reminders for medications, vet visits, and routines.",
            icon: "bell.badge.fill"
        ),
        OnboardingPage(
            title: "Build pet history",
            subtitle: "Keep clear records and see progress over time.",
            icon: "clock.arrow.circlepath"
        )
    ]

    var body: some View {
        VStack(spacing: 0) {
            topBar

            TabView(selection: $currentPage) {
                ForEach(Array(pages.enumerated()), id: \.offset) { index, page in
                    pageView(page)
                        .tag(index)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .always))

            bottomBar
                .padding(.horizontal)
                .padding(.bottom, 24)
        }
        .petScreenBackground()
    }

    private var topBar: some View {
        HStack {
            Spacer()
            Button("Skip") {
                hasSeenOnboarding = true
            }
            .foregroundColor(.petHistory)
            .font(.subheadline.weight(.semibold))
        }
        .padding()
    }

    private func pageView(_ page: OnboardingPage) -> some View {
        VStack(spacing: 24) {
            Spacer()
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [Color.petActive.opacity(0.25), Color.petHistory.opacity(0.2)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 180, height: 180)

                Image(systemName: page.icon)
                    .font(.system(size: 72))
                    .foregroundColor(.petHistory)
            }
            .shadow(color: Color.petHistory.opacity(0.18), radius: 18, x: 0, y: 8)

            VStack(spacing: 10) {
                Text(page.title)
                    .font(.title2.bold())
                    .foregroundColor(.petHistory)
                    .multilineTextAlignment(.center)

                Text(page.subtitle)
                    .font(.subheadline)
                    .foregroundColor(.gray)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 20)
            }
            Spacer()
        }
        .padding(.bottom, 20)
    }

    private var bottomBar: some View {
        Button(action: nextAction) {
            Text(currentPage == pages.count - 1 ? "Get Started" : "Next")
                .font(.headline)
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(
                    LinearGradient(
                        colors: [Color.petActive, Color.petHistory],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                .shadow(color: Color.petHistory.opacity(0.2), radius: 10, x: 0, y: 5)
        }
    }

    private func nextAction() {
        if currentPage < pages.count - 1 {
            withAnimation(.easeInOut) {
                currentPage += 1
            }
        } else {
            hasSeenOnboarding = true
        }
    }
}

private struct OnboardingPage {
    let title: String
    let subtitle: String
    let icon: String
}
