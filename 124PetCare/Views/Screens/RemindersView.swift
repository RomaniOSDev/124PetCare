import SwiftUI

struct RemindersView: View {
    private enum ReminderFilter: String, CaseIterable {
        case all = "All"
        case upcoming = "Upcoming"
        case completed = "Completed"
    }

    private enum ReminderSort: String, CaseIterable {
        case nearest = "Nearest first"
        case farthest = "Farthest first"
    }

    @ObservedObject var viewModel: PetCareViewModel
    @State private var selectedPetForAdd: Pet?
    @State private var editingReminder: Reminder?
    @State private var filter: ReminderFilter = .all
    @State private var sort: ReminderSort = .nearest
    @State private var showNoPetsAlert = false

    var body: some View {
        NavigationView {
            ScrollView {
                LazyVStack(spacing: 12) {
                    Picker("Filter", selection: $filter) {
                        ForEach(ReminderFilter.allCases, id: \.self) { item in
                            Text(item.rawValue).tag(item)
                        }
                    }
                    .pickerStyle(.segmented)
                    .tint(.petActive)
                    .padding(8)
                    .petCardStyle(cornerRadius: 12)

                    Picker("Sort", selection: $sort) {
                        ForEach(ReminderSort.allCases, id: \.self) { item in
                            Text(item.rawValue).tag(item)
                        }
                    }
                    .pickerStyle(.segmented)
                    .tint(.petActive)
                    .padding(8)
                    .petCardStyle(cornerRadius: 12)

                    if filteredReminders.isEmpty {
                        Text("No reminders yet")
                            .font(.caption)
                            .foregroundColor(.gray)
                            .frame(maxWidth: .infinity, alignment: .center)
                            .padding()
                            .petCardStyle(cornerRadius: 12)
                    } else {
                        ForEach(filteredReminders) { reminder in
                            reminderCard(reminder)
                        }
                    }

                    Button("Add reminder") {
                        if let firstPet = viewModel.pets.first {
                            selectedPetForAdd = firstPet
                        } else {
                            showNoPetsAlert = true
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(
                        LinearGradient(
                            colors: [Color.petActive, Color.petHistory],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .foregroundColor(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    .shadow(color: Color.petHistory.opacity(0.22), radius: 10, x: 0, y: 6)
                }
                .padding()
            }
            .petScreenBackground()
            .navigationTitle("Reminders")
        }
        .sheet(item: $selectedPetForAdd) { pet in
            AddReminderView(viewModel: viewModel, pet: pet)
        }
        .sheet(item: $editingReminder) { reminder in
            EditReminderView(viewModel: viewModel, reminder: reminder)
        }
        .alert("No pets yet", isPresented: $showNoPetsAlert) {
            Button("OK", role: .cancel) { }
        } message: {
            Text("Add a pet first to create reminders.")
        }
    }

    private var filteredReminders: [Reminder] {
        let base: [Reminder]
        switch filter {
        case .all:
            base = viewModel.reminders
        case .upcoming:
            base = viewModel.reminders.filter { !$0.isCompleted && $0.date >= Date() }
        case .completed:
            base = viewModel.reminders.filter(\.isCompleted)
        }

        return base.sorted {
            switch sort {
            case .nearest: return $0.date < $1.date
            case .farthest: return $0.date > $1.date
            }
        }
    }

    private func reminderCard(_ reminder: Reminder) -> some View {
        HStack {
            Image(systemName: reminder.type.icon)
                .foregroundColor(reminder.isCompleted ? .gray : .petActive)
                .font(.title2)
                .frame(width: 40)

            VStack(alignment: .leading) {
                Text(reminder.title)
                    .font(.headline)
                    .foregroundColor(reminder.isCompleted ? .gray : .petHistory)
                    .strikethrough(reminder.isCompleted)
                Text("\(reminder.petName) • \(formattedDateTime(reminder.date))")
                    .font(.caption)
                    .foregroundColor(.gray)
                if let repeatInterval = reminder.repeatInterval {
                    Text("Repeats every \(repeatInterval) days")
                        .font(.caption2)
                        .foregroundColor(.petActive)
                }
            }

            Spacer()

            if reminder.isCompleted {
                Image(systemName: "checkmark.circle.fill").foregroundColor(.petActive)
            }
        }
        .padding()
        .petCardStyle(cornerRadius: 12)
        .onTapGesture {
            editingReminder = reminder
        }
        .swipeActions {
            Button(role: .destructive) {
                viewModel.deleteReminder(reminder)
            } label: {
                Label("Delete", systemImage: "trash")
            }

            Button {
                viewModel.completeReminder(reminder)
            } label: {
                Label("Done", systemImage: "checkmark")
            }
            .tint(.petActive)
        }
    }
}
