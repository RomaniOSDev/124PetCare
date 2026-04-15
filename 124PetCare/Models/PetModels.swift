import Foundation

enum PetType: String, CaseIterable, Codable {
    case dog = "Dog"
    case cat = "Cat"
    case bird = "Bird"
    case fish = "Fish"
    case hamster = "Hamster"
    case rabbit = "Rabbit"
    case reptile = "Reptile"
    case other = "Other"

    var icon: String {
        switch self {
        case .dog: return "dog.fill"
        case .cat: return "cat.fill"
        case .bird: return "bird.fill"
        case .fish: return "fish.fill"
        case .hamster, .rabbit: return "hare.fill"
        case .reptile: return "tortoise.fill"
        case .other: return "pawprint.fill"
        }
    }

    var emoji: String {
        switch self {
        case .dog: return "🐕"
        case .cat: return "🐈"
        case .bird: return "🐦"
        case .fish: return "🐟"
        case .hamster: return "🐹"
        case .rabbit: return "🐰"
        case .reptile: return "🦎"
        case .other: return "🐾"
        }
    }
}

enum FeedingType: String, CaseIterable, Codable {
    case dry = "Dry food"
    case wet = "Wet food"
    case natural = "Natural food"
    case treat = "Treat"
    case water = "Water"

    var icon: String {
        switch self {
        case .dry: return "cube.fill"
        case .wet: return "takeoutbag.and.cup.and.straw.fill"
        case .natural: return "leaf.fill"
        case .treat: return "star.fill"
        case .water: return "drop.fill"
        }
    }
}

enum HealthEventType: String, CaseIterable, Codable {
    case vetVisit = "Vet visit"
    case vaccination = "Vaccination"
    case medication = "Medication"
    case checkup = "Checkup"
    case surgery = "Surgery"
    case grooming = "Grooming"
    case other = "Other"

    var icon: String {
        switch self {
        case .vetVisit: return "stethoscope"
        case .vaccination: return "syringe.fill"
        case .medication: return "pill.fill"
        case .checkup: return "heart.fill"
        case .surgery: return "bandage.fill"
        case .grooming: return "scissors"
        case .other: return "folder.fill"
        }
    }
}

enum ReminderType: String, CaseIterable, Codable {
    case feeding = "Feeding"
    case walk = "Walk"
    case medication = "Medication"
    case vetVisit = "Vet visit"
    case vaccination = "Vaccination"
    case grooming = "Grooming"
    case custom = "Other"

    var icon: String {
        switch self {
        case .feeding: return "fork.knife"
        case .walk: return "figure.walk"
        case .medication: return "pill.fill"
        case .vetVisit: return "stethoscope"
        case .vaccination: return "syringe.fill"
        case .grooming: return "scissors"
        case .custom: return "bell.fill"
        }
    }
}

struct Pet: Identifiable, Codable {
    let id: UUID
    var name: String
    var type: PetType
    var breed: String?
    var birthDate: Date?
    var weight: Double?
    var color: String?
    var microchipNumber: String?
    var photoName: String?
    var notes: String?
    var isFavorite: Bool
    let createdAt: Date

    var age: Int? {
        guard let birthDate else { return nil }
        return Calendar.current.dateComponents([.year], from: birthDate, to: Date()).year
    }

    var formattedAge: String {
        guard let age else { return "Unknown age" }
        return "\(age) years"
    }
}

struct FeedingRecord: Identifiable, Codable {
    let id: UUID
    let petId: UUID
    let petName: String
    let date: Date
    var type: FeedingType
    var amount: String?
    var notes: String?
}

struct WalkRecord: Identifiable, Codable {
    let id: UUID
    let petId: UUID
    let petName: String
    let date: Date
    var duration: Int
    var distance: Double?
    var weather: String?
    var notes: String?
}

struct HealthEvent: Identifiable, Codable {
    let id: UUID
    let petId: UUID
    let petName: String
    let date: Date
    var type: HealthEventType
    var vetName: String?
    var clinic: String?
    var cost: Double?
    var diagnosis: String?
    var prescription: String?
    var nextVisitDate: Date?
    var notes: String?
}

struct Reminder: Identifiable, Codable {
    var id: UUID
    let petId: UUID
    let petName: String
    var title: String
    var type: ReminderType
    var date: Date
    var isCompleted: Bool
    var repeatInterval: Int?
    var notes: String?
}

struct WeightRecord: Identifiable, Codable {
    let id: UUID
    let petId: UUID
    let petName: String
    let date: Date
    var weight: Double
    var notes: String?
}

struct PetStat {
    var totalFeedings: Int
    var totalWalks: Int
    var totalWalkMinutes: Int
    var vetVisits: Int
    var upcomingReminders: Int
    var averageWeight: Double
}
