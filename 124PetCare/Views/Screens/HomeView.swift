import SwiftUI

struct HomeView: View {
    @ObservedObject var viewModel: PetCareViewModel

    @State private var selectedPet: Pet?
    @State private var showAddPetSheet = false
    @State private var showAddFeedingSheet = false
    @State private var showAddWalkSheet = false
    @State private var showAddHealthSheet = false
    @State private var selectedPetForReminder: Pet?
    @State private var showAddWeightSheet = false
    @State private var showPetDetail = false

    var body: some View {
        NavigationView {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 18) {
                    headerCard
                    petSelector
                    quickActionsGrid
                    statsSection
                    remindersSection
                    activitySection
                }
                .padding(.horizontal)
                .padding(.vertical, 12)
            }
            .petScreenBackground()
            .navigationBarHidden(true)
        }
        .onAppear {
            if selectedPet == nil {
                selectedPet = viewModel.pets.first
            }
        }
        .onChange(of: viewModel.pets.map(\.id)) { _ in
            let pets = viewModel.pets
            if let selectedPet, !pets.contains(where: { $0.id == selectedPet.id }) {
                self.selectedPet = pets.first
            } else if self.selectedPet == nil {
                self.selectedPet = pets.first
            }
        }
        .sheet(isPresented: $showAddPetSheet) { AddPetView(viewModel: viewModel) }
        .sheet(isPresented: $showAddFeedingSheet) {
            if let selectedPet { AddFeedingView(viewModel: viewModel, pet: selectedPet) }
        }
        .sheet(isPresented: $showAddWalkSheet) {
            if let selectedPet { AddWalkView(viewModel: viewModel, pet: selectedPet) }
        }
        .sheet(isPresented: $showAddHealthSheet) {
            if let selectedPet { AddHealthView(viewModel: viewModel, pet: selectedPet) }
        }
        .sheet(item: $selectedPetForReminder) { pet in
            AddReminderView(viewModel: viewModel, pet: pet)
        }
        .sheet(isPresented: $showAddWeightSheet) {
            if let selectedPet { AddWeightView(viewModel: viewModel, pet: selectedPet) }
        }
        .sheet(isPresented: $showPetDetail) {
            if let selectedPet { PetDetailView(viewModel: viewModel, pet: selectedPet) }
        }
    }

    private var headerCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(greetingText)
                .font(.caption)
                .foregroundColor(.white.opacity(0.9))
            Text(selectedPet?.name ?? "Your pets")
                .font(.title)
                .bold()
                .foregroundColor(.white)
            Text(selectedPet == nil ? "Create your first pet profile to start tracking care." : "Track feedings, walks, health events, and reminders in one place.")
                .font(.subheadline)
                .foregroundColor(.white.opacity(0.9))
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            LinearGradient(
                colors: [Color.petActive, Color.petHistory],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .cornerRadius(16)
        .shadow(color: Color.petHistory.opacity(0.22), radius: 16, x: 0, y: 8)
    }

    private var petSelector: some View {
        VStack(alignment: .leading, spacing: 10) {
            sectionTitle("Pet profiles")
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(viewModel.pets) { pet in
                        PetAvatar(pet: pet, isSelected: selectedPet?.id == pet.id)
                            .onTapGesture { selectedPet = pet }
                            .onLongPressGesture {
                                selectedPet = pet
                                showPetDetail = true
                            }
                    }
                    Button(action: { showAddPetSheet = true }) {
                        VStack {
                            ZStack {
                                Circle()
                                    .fill(Color.petActive.opacity(0.1))
                                    .frame(width: 60, height: 60)
                                Image(systemName: "plus")
                                    .font(.title2)
                                    .foregroundColor(.petActive)
                            }
                            Text("Add")
                                .font(.caption)
                                .foregroundColor(.gray)
                        }
                    }
                }
                .padding(.vertical, 2)
            }
            .padding(10)
            .petCardStyle()
        }
    }

    private var quickActionsGrid: some View {
        VStack(alignment: .leading, spacing: 10) {
            sectionTitle("Quick actions")
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                QuickActionButton(title: "Feeding", icon: "fork.knife", color: .petActive) { showAddFeedingSheet = true }
                QuickActionButton(title: "Walk", icon: "figure.walk", color: .petActive) { showAddWalkSheet = true }
                QuickActionButton(title: "Health", icon: "stethoscope", color: .petHistory) { showAddHealthSheet = true }
                QuickActionButton(title: "Remind", icon: "bell.fill", color: .petActive) {
                    selectedPetForReminder = selectedPet
                }
                QuickActionButton(title: "Weight", icon: "scalemass.fill", color: .petActive) { showAddWeightSheet = true }
                QuickActionButton(title: "Profile", icon: "pawprint.fill", color: .petHistory) { showPetDetail = true }
            }
            .disabled(selectedPet == nil)
            .opacity(selectedPet == nil ? 0.5 : 1.0)
            .padding(10)
            .petCardStyle()
        }
    }

    private var statsSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            sectionTitle("Today overview")
            if let pet = selectedPet {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 10) {
                        StatCard(title: "Feedings", value: "\(viewModel.feedingCount(for: pet.id))", icon: "fork.knife", color: .petActive, backgroundColor: .white)
                        StatCard(title: "Walks", value: "\(viewModel.walkCount(for: pet.id))", icon: "figure.walk", color: .petActive, backgroundColor: .white)
                        StatCard(title: "Visits", value: "\(viewModel.vetVisitCount(for: pet.id))", icon: "stethoscope", color: .petHistory, backgroundColor: .white)
                        StatCard(
                            title: "Weight",
                            value: viewModel.lastWeight(for: pet.id).map { String(format: "%.1f kg", $0) } ?? "—",
                            icon: "scalemass.fill",
                            color: .petActive,
                            backgroundColor: .white
                        )
                    }
                    .padding(.vertical, 2)
                }
            } else {
                emptyCard("Choose or add a pet to see stats.")
            }
        }
    }

    private var remindersSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            sectionTitle("Upcoming reminders")
            if let pet = selectedPet {
                let upcoming = Array(viewModel.upcomingReminders(for: pet.id).prefix(6))
                if upcoming.isEmpty {
                    emptyCard("No active reminders")
                } else {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 10) {
                            ForEach(upcoming) { reminder in
                                ReminderCard(reminder: reminder)
                                    .contextMenu {
                                        Button("Mark as done", systemImage: "checkmark.circle") {
                                            viewModel.completeReminder(reminder)
                                        }
                                        Button("Delete", role: .destructive) {
                                            viewModel.deleteReminder(reminder)
                                        }
                                    }
                            }
                        }
                        .padding(.vertical, 2)
                    }
                }
            } else {
                emptyCard("No pet selected")
            }
        }
    }

    private var activitySection: some View {
        VStack(alignment: .leading, spacing: 10) {
            sectionTitle("Recent activity")
            if let pet = selectedPet {
                let feedings = viewModel.recentFeedings(for: pet.id)
                let walks = viewModel.recentWalks(for: pet.id)
                let events = viewModel.recentHealthEvents(for: pet.id)

                if feedings.isEmpty && walks.isEmpty && events.isEmpty {
                    emptyCard("No activity yet")
                } else {
                    VStack(spacing: 8) {
                        ForEach(feedings) { feeding in
                            ActivityRow(icon: feeding.type.icon, title: feeding.type.rawValue, subtitle: formattedDateTime(feeding.date), color: .petActive)
                        }
                        ForEach(walks) { walk in
                            ActivityRow(icon: "figure.walk", title: "Walk \(walk.duration) min", subtitle: formattedDateTime(walk.date), color: .petActive)
                        }
                        ForEach(events) { event in
                            ActivityRow(icon: event.type.icon, title: event.type.rawValue, subtitle: formattedDateTime(event.date), color: .petHistory)
                        }
                    }
                    .padding()
                    .petCardStyle(cornerRadius: 12)
                }
            } else {
                emptyCard("No pet selected")
            }
        }
    }

    private func sectionTitle(_ text: String) -> some View {
        Text(text)
            .font(.headline)
            .foregroundColor(.petHistory)
    }

    private func emptyCard(_ text: String) -> some View {
        Text(text)
            .font(.caption)
            .foregroundColor(.gray)
            .padding()
            .frame(maxWidth: .infinity, alignment: .leading)
            .petCardStyle(cornerRadius: 12)
    }

    private var greetingText: String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 6..<12: return "Good morning"
        case 12..<18: return "Good afternoon"
        case 18..<23: return "Good evening"
        default: return "Welcome"
        }
    }
}
