import Foundation
import Combine
import UserNotifications

final class PetCareViewModel: ObservableObject {
    @Published var pets: [Pet] = []
    @Published var feedings: [FeedingRecord] = []
    @Published var walks: [WalkRecord] = []
    @Published var healthEvents: [HealthEvent] = []
    @Published var reminders: [Reminder] = []
    @Published var weights: [WeightRecord] = []
    @Published var selectedPetId: UUID?

    var allReminders: [Reminder] {
        reminders.sorted { $0.date < $1.date }
    }

    func feedingCount(for petId: UUID) -> Int { feedings.filter { $0.petId == petId }.count }
    func walkCount(for petId: UUID) -> Int { walks.filter { $0.petId == petId }.count }
    func vetVisitCount(for petId: UUID) -> Int { healthEvents.filter { $0.petId == petId }.count }

    func lastWeight(for petId: UUID) -> Double? {
        weights.filter { $0.petId == petId }.sorted { $0.date > $1.date }.first?.weight
    }

    func upcomingReminders(for petId: UUID) -> [Reminder] {
        reminders
            .filter { $0.petId == petId && !$0.isCompleted && $0.date > Date() }
            .sorted { $0.date < $1.date }
    }

    func recentFeedings(for petId: UUID) -> [FeedingRecord] {
        Array(feedings.filter { $0.petId == petId }.sorted { $0.date > $1.date }.prefix(5))
    }

    func recentWalks(for petId: UUID) -> [WalkRecord] {
        Array(walks.filter { $0.petId == petId }.sorted { $0.date > $1.date }.prefix(5))
    }

    func recentHealthEvents(for petId: UUID) -> [HealthEvent] {
        Array(healthEvents.filter { $0.petId == petId }.sorted { $0.date > $1.date }.prefix(5))
    }

    func feedings(for petId: UUID) -> [FeedingRecord] { feedings.filter { $0.petId == petId }.sorted { $0.date > $1.date } }
    func walks(for petId: UUID) -> [WalkRecord] { walks.filter { $0.petId == petId }.sorted { $0.date > $1.date } }
    func healthEvents(for petId: UUID) -> [HealthEvent] { healthEvents.filter { $0.petId == petId }.sorted { $0.date > $1.date } }
    func weightHistory(for petId: UUID) -> [WeightRecord] { weights.filter { $0.petId == petId }.sorted { $0.date > $1.date } }

    func addPet(_ pet: Pet) {
        pets.append(pet)
        if selectedPetId == nil { selectedPetId = pet.id }
        saveToUserDefaults()
    }

    func updatePet(_ pet: Pet) {
        guard let index = pets.firstIndex(where: { $0.id == pet.id }) else { return }
        pets[index] = pet
        saveToUserDefaults()
    }

    func deletePet(_ pet: Pet) {
        pets.removeAll { $0.id == pet.id }
        feedings.removeAll { $0.petId == pet.id }
        walks.removeAll { $0.petId == pet.id }
        healthEvents.removeAll { $0.petId == pet.id }
        reminders.removeAll { $0.petId == pet.id }
        weights.removeAll { $0.petId == pet.id }
        if selectedPetId == pet.id { selectedPetId = pets.first?.id }
        saveToUserDefaults()
    }

    func addFeeding(_ feeding: FeedingRecord) { feedings.append(feeding); saveToUserDefaults() }
    func updateFeeding(_ feeding: FeedingRecord) {
        guard let index = feedings.firstIndex(where: { $0.id == feeding.id }) else { return }
        feedings[index] = feeding
        saveToUserDefaults()
    }
    func deleteFeeding(_ feeding: FeedingRecord) {
        feedings.removeAll { $0.id == feeding.id }
        saveToUserDefaults()
    }

    func addWalk(_ walk: WalkRecord) { walks.append(walk); saveToUserDefaults() }
    func updateWalk(_ walk: WalkRecord) {
        guard let index = walks.firstIndex(where: { $0.id == walk.id }) else { return }
        walks[index] = walk
        saveToUserDefaults()
    }
    func deleteWalk(_ walk: WalkRecord) {
        walks.removeAll { $0.id == walk.id }
        saveToUserDefaults()
    }

    func addHealthEvent(_ event: HealthEvent) {
        healthEvents.append(event)
        if let nextDate = event.nextVisitDate {
            let reminder = Reminder(
                id: UUID(),
                petId: event.petId,
                petName: event.petName,
                title: "Follow-up vet visit",
                type: .vetVisit,
                date: nextDate,
                isCompleted: false,
                repeatInterval: nil,
                notes: nil
            )
            reminders.append(reminder)
            scheduleNotification(for: reminder)
        }
        saveToUserDefaults()
    }
    func updateHealthEvent(_ event: HealthEvent) {
        guard let index = healthEvents.firstIndex(where: { $0.id == event.id }) else { return }
        healthEvents[index] = event
        saveToUserDefaults()
    }
    func deleteHealthEvent(_ event: HealthEvent) {
        healthEvents.removeAll { $0.id == event.id }
        saveToUserDefaults()
    }

    func addReminder(_ reminder: Reminder) {
        reminders.append(reminder)
        scheduleNotification(for: reminder)
        saveToUserDefaults()
    }
    func updateReminder(_ reminder: Reminder) {
        guard let index = reminders.firstIndex(where: { $0.id == reminder.id }) else { return }
        cancelNotification(for: reminders[index])
        reminders[index] = reminder
        scheduleNotification(for: reminder)
        saveToUserDefaults()
    }

    func deleteReminder(_ reminder: Reminder) {
        reminders.removeAll { $0.id == reminder.id }
        cancelNotification(for: reminder)
        saveToUserDefaults()
    }

    func completeReminder(_ reminder: Reminder) {
        guard let index = reminders.firstIndex(where: { $0.id == reminder.id }) else { return }
        reminders[index].isCompleted = true
        if let repeatInterval = reminders[index].repeatInterval {
            let nextDate = Calendar.current.date(byAdding: .day, value: repeatInterval, to: reminders[index].date) ?? reminders[index].date
            var repeated = reminders[index]
            repeated.id = UUID()
            repeated.date = nextDate
            repeated.isCompleted = false
            reminders.append(repeated)
            scheduleNotification(for: repeated)
        }
        saveToUserDefaults()
    }

    func addWeightRecord(_ weightRecord: WeightRecord) {
        weights.append(weightRecord)
        if let index = pets.firstIndex(where: { $0.id == weightRecord.petId }) {
            pets[index].weight = weightRecord.weight
        }
        saveToUserDefaults()
    }
    func updateWeightRecord(_ weightRecord: WeightRecord) {
        guard let index = weights.firstIndex(where: { $0.id == weightRecord.id }) else { return }
        weights[index] = weightRecord
        if let petIndex = pets.firstIndex(where: { $0.id == weightRecord.petId }) {
            pets[petIndex].weight = weightRecord.weight
        }
        saveToUserDefaults()
    }
    func deleteWeightRecord(_ weightRecord: WeightRecord) {
        weights.removeAll { $0.id == weightRecord.id }
        saveToUserDefaults()
    }

    private func scheduleNotification(for reminder: Reminder) {
        guard reminder.date > Date() else { return }
        let content = UNMutableNotificationContent()
        content.title = "Reminder"
        content.body = "\(reminder.petName): \(reminder.title)"
        content.sound = .default

        let components = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: reminder.date)
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
        let request = UNNotificationRequest(identifier: reminder.id.uuidString, content: content, trigger: trigger)
        UNUserNotificationCenter.current().add(request)
    }

    private func cancelNotification(for reminder: Reminder) {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [reminder.id.uuidString])
    }

    private let petsKey = "petcare_pets"
    private let feedingsKey = "petcare_feedings"
    private let walksKey = "petcare_walks"
    private let healthKey = "petcare_health"
    private let remindersKey = "petcare_reminders"
    private let weightsKey = "petcare_weights"

    func saveToUserDefaults() {
        if let encoded = try? JSONEncoder().encode(pets) { UserDefaults.standard.set(encoded, forKey: petsKey) }
        if let encoded = try? JSONEncoder().encode(feedings) { UserDefaults.standard.set(encoded, forKey: feedingsKey) }
        if let encoded = try? JSONEncoder().encode(walks) { UserDefaults.standard.set(encoded, forKey: walksKey) }
        if let encoded = try? JSONEncoder().encode(healthEvents) { UserDefaults.standard.set(encoded, forKey: healthKey) }
        if let encoded = try? JSONEncoder().encode(reminders) { UserDefaults.standard.set(encoded, forKey: remindersKey) }
        if let encoded = try? JSONEncoder().encode(weights) { UserDefaults.standard.set(encoded, forKey: weightsKey) }
    }

    func loadFromUserDefaults() {
        if let data = UserDefaults.standard.data(forKey: petsKey),
           let decoded = try? JSONDecoder().decode([Pet].self, from: data) { pets = decoded }
        if let data = UserDefaults.standard.data(forKey: feedingsKey),
           let decoded = try? JSONDecoder().decode([FeedingRecord].self, from: data) { feedings = decoded }
        if let data = UserDefaults.standard.data(forKey: walksKey),
           let decoded = try? JSONDecoder().decode([WalkRecord].self, from: data) { walks = decoded }
        if let data = UserDefaults.standard.data(forKey: healthKey),
           let decoded = try? JSONDecoder().decode([HealthEvent].self, from: data) { healthEvents = decoded }
        if let data = UserDefaults.standard.data(forKey: remindersKey),
           let decoded = try? JSONDecoder().decode([Reminder].self, from: data) { reminders = decoded }
        if let data = UserDefaults.standard.data(forKey: weightsKey),
           let decoded = try? JSONDecoder().decode([WeightRecord].self, from: data) { weights = decoded }
        selectedPetId = pets.first?.id
    }
}
