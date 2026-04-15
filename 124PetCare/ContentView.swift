//
//  ContentView.swift
//  124PetCare
//
//  Created by Роман Главацкий on 08.04.2026.
//

import SwiftUI
import UserNotifications

struct ContentView: View {
    @StateObject private var viewModel = PetCareViewModel()
    @State private var selectedTab = 0
    @AppStorage("petcare_has_seen_onboarding") private var hasSeenOnboarding = false

    var body: some View {
        Group {
            if hasSeenOnboarding {
                mainTabView
            } else {
                OnboardingView(hasSeenOnboarding: $hasSeenOnboarding)
            }
        }
        .onAppear {
            viewModel.loadFromUserDefaults()
            UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound]) { _, _ in }
        }
    }

    private var mainTabView: some View {
        TabView(selection: $selectedTab) {
            HomeView(viewModel: viewModel)
                .tabItem { Label("Home", systemImage: "house.fill") }
                .tag(0)

            HistoryView(viewModel: viewModel)
                .tabItem { Label("History", systemImage: "clock.arrow.circlepath") }
                .tag(1)

            RemindersView(viewModel: viewModel)
                .tabItem { Label("Reminders", systemImage: "bell.fill") }
                .tag(2)

            SettingsView()
                .tabItem { Label("Settings", systemImage: "gearshape.fill") }
                .tag(3)
        }
        .tint(.petActive)
    }
}

#Preview {
    ContentView()
}
