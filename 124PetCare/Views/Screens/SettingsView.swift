import SwiftUI
import StoreKit

struct SettingsView: View {
    var body: some View {
        NavigationView {
            VStack(spacing: 14) {
                settingsRow(
                    title: "Rate Us",
                    icon: "star.fill",
                    iconColor: .petActive,
                    action: rateApp
                )

                settingsRow(
                    title: "Privacy Policy",
                    icon: "hand.raised.fill",
                    iconColor: .petHistory,
                    action: openPrivacyPolicy
                )

                settingsRow(
                    title: "Terms of Use",
                    icon: "doc.text.fill",
                    iconColor: .petHistory,
                    action: openTerms
                )

                Spacer()
            }
            .padding()
            .petScreenBackground()
            .navigationTitle("Settings")
        }
    }

    private func settingsRow(title: String, icon: String, iconColor: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .foregroundColor(.white)
                    .frame(width: 34, height: 34)
                    .background(iconColor)
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))

                Text(title)
                    .font(.headline)
                    .foregroundColor(.petHistory)

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.caption.weight(.bold))
                    .foregroundColor(.gray)
            }
            .padding()
            .petCardStyle()
        }
    }

    private func openPrivacyPolicy() {
        if let url = URL(string: AppLink.privacyPolicy.rawValue) {
            UIApplication.shared.open(url)
        }
    }

    private func openTerms() {
        if let url = URL(string: AppLink.termsOfUse.rawValue) {
            UIApplication.shared.open(url)
        }
    }

    private func rateApp() {
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene {
            SKStoreReviewController.requestReview(in: windowScene)
        }
    }
}
