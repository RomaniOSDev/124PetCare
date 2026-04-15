import SwiftUI

struct DashboardView: View {
    @ObservedObject var viewModel: PetCareViewModel

    @State private var selectedPet: Pet?
    @State private var selectedReminder: Reminder?
    @State private var showAddPetSheet = false
    @State private var showAddFeedingSheet = false
    @State private var showAddWalkSheet = false
    @State private var showAddHealthSheet = false
    @State private var showAddReminderSheet = false
    @State private var showAddWeightSheet = false
    @State private var showPetDetail = false

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text("Welcome back")
                        .font(.title2)
                        .foregroundColor(.petHistory)
                        .padding(.horizontal)

                    petSelector
                    statCards
                    upcomingSection
                    activitySection
                    actionsSection
                }
                .padding(.vertical)
            }
            .background(Color.petBackground.ignoresSafeArea())
            .navigationBarTitleDisplayMode(.inline)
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
        .sheet(isPresented: $showAddReminderSheet) {
            if let selectedPet { AddReminderView(viewModel: viewModel, pet: selectedPet) }
        }
        .sheet(isPresented: $showAddWeightSheet) {
            if let selectedPet { AddWeightView(viewModel: viewModel, pet: selectedPet) }
        }
        .sheet(isPresented: $showPetDetail) {
            if let selectedPet { PetDetailView(viewModel: viewModel, pet: selectedPet) }
        }
    }

    private var petSelector: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                ForEach(viewModel.pets) { pet in
                    PetAvatar(pet: pet, isSelected: selectedPet?.id == pet.id)
                        .onTapGesture { selectedPet = pet }
                        .onLongPressGesture { selectedPet = pet; showPetDetail = true }
                }
                Button(action: { showAddPetSheet = true }) {
                    VStack {
                        ZStack {
                            Circle().fill(Color.petActive.opacity(0.1)).frame(width: 60, height: 60)
                            Image(systemName: "plus").font(.title2).foregroundColor(.petActive)
                        }
                        Text("Add").font(.caption).foregroundColor(.gray)
                    }
                }
            }
            .padding(.horizontal)
        }
    }

    private var statCards: some View {
        Group {
            if let pet = selectedPet {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack {
                        StatCard(title: "Feedings", value: "\(viewModel.feedingCount(for: pet.id))", icon: "fork.knife", color: .petActive, backgroundColor: .white)
                        StatCard(title: "Walks", value: "\(viewModel.walkCount(for: pet.id))", icon: "figure.walk", color: .petActive, backgroundColor: .white)
                        StatCard(title: "Visits", value: "\(viewModel.vetVisitCount(for: pet.id))", icon: "stethoscope", color: .petActive, backgroundColor: .white)
                        StatCard(
                            title: "Weight",
                            value: viewModel.lastWeight(for: pet.id).map { String(format: "%.1f kg", $0) } ?? "—",
                            icon: "scalemass.fill",
                            color: .petActive,
                            backgroundColor: .white
                        )
                    }
                    .padding(.horizontal)
                }
            }
        }
    }

    private var upcomingSection: some View {
        Group {
            if let pet = selectedPet {
                VStack(alignment: .leading) {
                    Text("Upcoming reminders")
                        .font(.headline)
                        .foregroundColor(.petHistory)
                        .padding(.horizontal)

                    if viewModel.upcomingReminders(for: pet.id).isEmpty {
                        Text("No active reminders")
                            .font(.caption)
                            .foregroundColor(.gray)
                            .padding()
                            .frame(maxWidth: .infinity)
                            .background(Color.white)
                            .cornerRadius(12)
                            .padding(.horizontal)
                    } else {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack {
                                ForEach(viewModel.upcomingReminders(for: pet.id)) { reminder in
                                    ReminderCard(reminder: reminder)
                                        .onTapGesture { selectedReminder = reminder }
                                        .contextMenu {
                                            Button("Mark as done", systemImage: "checkmark.circle") {
                                                viewModel.completeReminder(reminder)
                                            }
                                            Button("Delete", systemImage: "trash", role: .destructive) {
                                                viewModel.deleteReminder(reminder)
                                            }
                                        }
                                }
                            }
                            .padding(.horizontal)
                        }
                    }
                }
            }
        }
    }

    private var activitySection: some View {
        Group {
            if let pet = selectedPet {
                VStack(alignment: .leading) {
                    Text("Recent activity").font(.headline).foregroundColor(.petHistory).padding(.horizontal)
                    if viewModel.recentFeedings(for: pet.id).isEmpty &&
                        viewModel.recentWalks(for: pet.id).isEmpty &&
                        viewModel.recentHealthEvents(for: pet.id).isEmpty {
                        Text("No activity yet")
                            .font(.caption)
                            .foregroundColor(.gray)
                            .padding()
                            .frame(maxWidth: .infinity)
                            .background(Color.white)
                            .cornerRadius(12)
                            .padding(.horizontal)
                    } else {
                        LazyVStack(spacing: 8) {
                            ForEach(viewModel.recentFeedings(for: pet.id)) { feeding in
                                ActivityRow(icon: feeding.type.icon, title: feeding.type.rawValue, subtitle: formattedDateTime(feeding.date), color: .petActive)
                            }
                            ForEach(viewModel.recentWalks(for: pet.id)) { walk in
                                ActivityRow(icon: "figure.walk", title: "Walk \(walk.duration) min", subtitle: formattedDateTime(walk.date), color: .petActive)
                            }
                            ForEach(viewModel.recentHealthEvents(for: pet.id)) { event in
                                ActivityRow(icon: event.type.icon, title: event.type.rawValue, subtitle: formattedDateTime(event.date), color: .petHistory)
                            }
                        }
                        .padding(.horizontal)
                    }
                }
            }
        }
    }

    private var actionsSection: some View {
        Group {
            if selectedPet != nil {
                HStack(spacing: 12) {
                    QuickActionButton(title: "Feeding", icon: "fork.knife", color: .petActive) { showAddFeedingSheet = true }
                    QuickActionButton(title: "Walk", icon: "figure.walk", color: .petActive) { showAddWalkSheet = true }
                    QuickActionButton(title: "Health", icon: "stethoscope", color: .petHistory) { showAddHealthSheet = true }
                    QuickActionButton(title: "Remind", icon: "bell.fill", color: .petActive) { showAddReminderSheet = true }
                    QuickActionButton(title: "Weight", icon: "scalemass.fill", color: .petActive) { showAddWeightSheet = true }
                }
                .padding(.horizontal)
            }
        }
    }
}
