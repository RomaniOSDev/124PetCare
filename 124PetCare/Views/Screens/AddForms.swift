import SwiftUI

struct AddPetView: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var viewModel: PetCareViewModel

    @State private var name = ""
    @State private var type: PetType = .dog
    @State private var breed = ""
    @State private var birthDate = Date()
    @State private var weightText = ""
    @State private var color = ""
    @State private var microchipNumber = ""
    @State private var notes = ""
    @State private var isFavorite = false

    var body: some View {
        NavigationView {
            Form {
                Section {
                    TextField("Name", text: $name)
                    Picker("Type", selection: $type) {
                        ForEach(PetType.allCases, id: \.self) { type in
                            Text("\(type.emoji) \(type.rawValue)").tag(type)
                        }
                    }
                    TextField("Breed", text: $breed)
                }
                Section("Info") {
                    DatePicker("Birth date", selection: $birthDate, displayedComponents: .date)
                    TextField("Weight (kg)", text: $weightText).keyboardType(.decimalPad)
                    TextField("Color", text: $color)
                    TextField("Microchip number", text: $microchipNumber)
                }
                Section("Notes") {
                    TextEditor(text: $notes).frame(height: 80)
                }
                Section {
                    Toggle("Favorite", isOn: $isFavorite).tint(.petActive)
                }
            }
            .scrollContentBackground(.hidden)
            .background(Color.petBackground)
            .navigationTitle("New pet")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }.foregroundColor(.petActive)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        let pet = Pet(
                            id: UUID(),
                            name: name.trimmingCharacters(in: .whitespacesAndNewlines),
                            type: type,
                            breed: breed.isEmpty ? nil : breed,
                            birthDate: birthDate,
                            weight: Double(weightText.replacingOccurrences(of: ",", with: ".")),
                            color: color.isEmpty ? nil : color,
                            microchipNumber: microchipNumber.isEmpty ? nil : microchipNumber,
                            photoName: nil,
                            notes: notes.isEmpty ? nil : notes,
                            isFavorite: isFavorite,
                            createdAt: Date()
                        )
                        viewModel.addPet(pet)
                        dismiss()
                    }
                    .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    .foregroundColor(.petActive)
                }
            }
        }
    }
}

struct EditPetView: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var viewModel: PetCareViewModel
    let pet: Pet

    @State private var name: String
    @State private var type: PetType
    @State private var breed: String
    @State private var birthDate: Date
    @State private var weightText: String
    @State private var color: String
    @State private var microchipNumber: String
    @State private var notes: String
    @State private var isFavorite: Bool

    init(viewModel: PetCareViewModel, pet: Pet) {
        self.viewModel = viewModel
        self.pet = pet
        _name = State(initialValue: pet.name)
        _type = State(initialValue: pet.type)
        _breed = State(initialValue: pet.breed ?? "")
        _birthDate = State(initialValue: pet.birthDate ?? Date())
        _weightText = State(initialValue: pet.weight.map { String($0) } ?? "")
        _color = State(initialValue: pet.color ?? "")
        _microchipNumber = State(initialValue: pet.microchipNumber ?? "")
        _notes = State(initialValue: pet.notes ?? "")
        _isFavorite = State(initialValue: pet.isFavorite)
    }

    var body: some View {
        NavigationView {
            Form {
                Section {
                    TextField("Name", text: $name)
                    Picker("Type", selection: $type) {
                        ForEach(PetType.allCases, id: \.self) { type in
                            Text("\(type.emoji) \(type.rawValue)").tag(type)
                        }
                    }
                    TextField("Breed", text: $breed)
                }

                Section("Info") {
                    DatePicker("Birth date", selection: $birthDate, displayedComponents: .date)
                    TextField("Weight (kg)", text: $weightText).keyboardType(.decimalPad)
                    TextField("Color", text: $color)
                    TextField("Microchip number", text: $microchipNumber)
                }

                Section("Notes") {
                    TextEditor(text: $notes).frame(height: 80)
                }

                Section {
                    Toggle("Favorite", isOn: $isFavorite).tint(.petActive)
                }
            }
            .scrollContentBackground(.hidden)
            .background(Color.petBackground)
            .navigationTitle("Edit pet")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }.foregroundColor(.petActive)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        let updated = Pet(
                            id: pet.id,
                            name: name.trimmingCharacters(in: .whitespacesAndNewlines),
                            type: type,
                            breed: breed.isEmpty ? nil : breed,
                            birthDate: birthDate,
                            weight: Double(weightText.replacingOccurrences(of: ",", with: ".")),
                            color: color.isEmpty ? nil : color,
                            microchipNumber: microchipNumber.isEmpty ? nil : microchipNumber,
                            photoName: pet.photoName,
                            notes: notes.isEmpty ? nil : notes,
                            isFavorite: isFavorite,
                            createdAt: pet.createdAt
                        )
                        viewModel.updatePet(updated)
                        dismiss()
                    }
                    .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    .foregroundColor(.petActive)
                }
            }
        }
    }
}

struct AddFeedingView: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var viewModel: PetCareViewModel
    let pet: Pet
    @State private var type: FeedingType = .dry
    @State private var amount = ""
    @State private var date = Date()

    var body: some View {
        NavigationView {
            Form {
                Picker("Type", selection: $type) {
                    ForEach(FeedingType.allCases, id: \.self) { Text($0.rawValue).tag($0) }
                }
                TextField("Amount", text: $amount)
                DatePicker("Date", selection: $date)
            }
            .navigationTitle("Add feeding")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        viewModel.addFeeding(
                            FeedingRecord(
                                id: UUID(),
                                petId: pet.id,
                                petName: pet.name,
                                date: date,
                                type: type,
                                amount: amount.isEmpty ? nil : amount,
                                notes: nil
                            )
                        )
                        dismiss()
                    }
                }
            }
        }
    }
}

struct AddWalkView: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var viewModel: PetCareViewModel
    let pet: Pet
    @State private var duration = 20
    @State private var distanceText = ""
    @State private var date = Date()

    var body: some View {
        NavigationView {
            Form {
                Stepper("Duration: \(duration) min", value: $duration, in: 5...300, step: 5)
                TextField("Distance (km)", text: $distanceText).keyboardType(.decimalPad)
                DatePicker("Date", selection: $date)
            }
            .navigationTitle("Add walk")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        viewModel.addWalk(
                            WalkRecord(
                                id: UUID(),
                                petId: pet.id,
                                petName: pet.name,
                                date: date,
                                duration: duration,
                                distance: Double(distanceText.replacingOccurrences(of: ",", with: ".")),
                                weather: nil,
                                notes: nil
                            )
                        )
                        dismiss()
                    }
                }
            }
        }
    }
}

struct AddHealthView: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var viewModel: PetCareViewModel
    let pet: Pet
    @State private var type: HealthEventType = .vetVisit
    @State private var vetName = ""
    @State private var date = Date()
    @State private var nextVisitDate = Date().addingTimeInterval(86400 * 30)
    @State private var hasNextVisit = false

    var body: some View {
        NavigationView {
            Form {
                Picker("Type", selection: $type) {
                    ForEach(HealthEventType.allCases, id: \.self) { Text($0.rawValue).tag($0) }
                }
                TextField("Vet name", text: $vetName)
                DatePicker("Date", selection: $date)
                Toggle("Set follow-up reminder", isOn: $hasNextVisit)
                if hasNextVisit {
                    DatePicker("Follow-up date", selection: $nextVisitDate)
                }
            }
            .navigationTitle("Add health event")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        viewModel.addHealthEvent(
                            HealthEvent(
                                id: UUID(),
                                petId: pet.id,
                                petName: pet.name,
                                date: date,
                                type: type,
                                vetName: vetName.isEmpty ? nil : vetName,
                                clinic: nil,
                                cost: nil,
                                diagnosis: nil,
                                prescription: nil,
                                nextVisitDate: hasNextVisit ? nextVisitDate : nil,
                                notes: nil
                            )
                        )
                        dismiss()
                    }
                }
            }
        }
    }
}

struct AddReminderView: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var viewModel: PetCareViewModel
    let pet: Pet
    @State private var title = ""
    @State private var type: ReminderType = .custom
    @State private var date = Date().addingTimeInterval(3600)
    @State private var repeatDays = ""

    var body: some View {
        NavigationView {
            Form {
                TextField("Title", text: $title)
                Picker("Type", selection: $type) {
                    ForEach(ReminderType.allCases, id: \.self) { Text($0.rawValue).tag($0) }
                }
                DatePicker("Date", selection: $date)
                TextField("Repeat every N days", text: $repeatDays).keyboardType(.numberPad)
            }
            .navigationTitle("Add reminder")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        viewModel.addReminder(
                            Reminder(
                                id: UUID(),
                                petId: pet.id,
                                petName: pet.name,
                                title: title.isEmpty ? type.rawValue : title,
                                type: type,
                                date: date,
                                isCompleted: false,
                                repeatInterval: Int(repeatDays),
                                notes: nil
                            )
                        )
                        dismiss()
                    }
                }
            }
        }
    }
}

struct EditReminderView: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var viewModel: PetCareViewModel
    let reminder: Reminder

    @State private var title: String
    @State private var type: ReminderType
    @State private var date: Date
    @State private var repeatDays: String
    @State private var notes: String

    init(viewModel: PetCareViewModel, reminder: Reminder) {
        self.viewModel = viewModel
        self.reminder = reminder
        _title = State(initialValue: reminder.title)
        _type = State(initialValue: reminder.type)
        _date = State(initialValue: reminder.date)
        _repeatDays = State(initialValue: reminder.repeatInterval.map(String.init) ?? "")
        _notes = State(initialValue: reminder.notes ?? "")
    }

    var body: some View {
        NavigationView {
            Form {
                TextField("Title", text: $title)
                Picker("Type", selection: $type) {
                    ForEach(ReminderType.allCases, id: \.self) { Text($0.rawValue).tag($0) }
                }
                DatePicker("Date", selection: $date)
                TextField("Repeat every N days", text: $repeatDays).keyboardType(.numberPad)
                TextField("Notes", text: $notes)
            }
            .navigationTitle("Edit reminder")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        var updated = reminder
                        updated.title = title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? type.rawValue : title
                        updated.type = type
                        updated.date = date
                        updated.repeatInterval = Int(repeatDays)
                        updated.notes = notes.isEmpty ? nil : notes
                        viewModel.updateReminder(updated)
                        dismiss()
                    }
                }
            }
        }
    }
}

struct AddWeightView: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var viewModel: PetCareViewModel
    let pet: Pet
    @State private var weightText = ""
    @State private var date = Date()
    @State private var notes = ""

    var body: some View {
        NavigationView {
            Form {
                TextField("Weight (kg)", text: $weightText)
                    .keyboardType(.decimalPad)
                DatePicker("Date", selection: $date)
                TextField("Notes", text: $notes)
            }
            .navigationTitle("Add weight")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        guard let weight = Double(weightText.replacingOccurrences(of: ",", with: ".")) else { return }
                        viewModel.addWeightRecord(
                            WeightRecord(
                                id: UUID(),
                                petId: pet.id,
                                petName: pet.name,
                                date: date,
                                weight: weight,
                                notes: notes.isEmpty ? nil : notes
                            )
                        )
                        dismiss()
                    }
                    .disabled(Double(weightText.replacingOccurrences(of: ",", with: ".")) == nil)
                }
            }
        }
    }
}

struct EditFeedingView: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var viewModel: PetCareViewModel
    let feeding: FeedingRecord

    @State private var type: FeedingType
    @State private var amount: String
    @State private var date: Date
    @State private var notes: String

    init(viewModel: PetCareViewModel, feeding: FeedingRecord) {
        self.viewModel = viewModel
        self.feeding = feeding
        _type = State(initialValue: feeding.type)
        _amount = State(initialValue: feeding.amount ?? "")
        _date = State(initialValue: feeding.date)
        _notes = State(initialValue: feeding.notes ?? "")
    }

    var body: some View {
        NavigationView {
            Form {
                Picker("Type", selection: $type) {
                    ForEach(FeedingType.allCases, id: \.self) { Text($0.rawValue).tag($0) }
                }
                TextField("Amount", text: $amount)
                DatePicker("Date", selection: $date)
                TextField("Notes", text: $notes)
            }
            .navigationTitle("Edit feeding")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        let updated = FeedingRecord(
                            id: feeding.id,
                            petId: feeding.petId,
                            petName: feeding.petName,
                            date: date,
                            type: type,
                            amount: amount.isEmpty ? nil : amount,
                            notes: notes.isEmpty ? nil : notes
                        )
                        viewModel.updateFeeding(updated)
                        dismiss()
                    }
                }
            }
        }
    }
}

struct EditWalkView: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var viewModel: PetCareViewModel
    let walk: WalkRecord

    @State private var duration: Int
    @State private var distanceText: String
    @State private var date: Date
    @State private var weather: String
    @State private var notes: String

    init(viewModel: PetCareViewModel, walk: WalkRecord) {
        self.viewModel = viewModel
        self.walk = walk
        _duration = State(initialValue: walk.duration)
        _distanceText = State(initialValue: walk.distance.map { String($0) } ?? "")
        _date = State(initialValue: walk.date)
        _weather = State(initialValue: walk.weather ?? "")
        _notes = State(initialValue: walk.notes ?? "")
    }

    var body: some View {
        NavigationView {
            Form {
                Stepper("Duration: \(duration) min", value: $duration, in: 5...300, step: 5)
                TextField("Distance (km)", text: $distanceText).keyboardType(.decimalPad)
                DatePicker("Date", selection: $date)
                TextField("Weather", text: $weather)
                TextField("Notes", text: $notes)
            }
            .navigationTitle("Edit walk")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        let updated = WalkRecord(
                            id: walk.id,
                            petId: walk.petId,
                            petName: walk.petName,
                            date: date,
                            duration: duration,
                            distance: Double(distanceText.replacingOccurrences(of: ",", with: ".")),
                            weather: weather.isEmpty ? nil : weather,
                            notes: notes.isEmpty ? nil : notes
                        )
                        viewModel.updateWalk(updated)
                        dismiss()
                    }
                }
            }
        }
    }
}

struct EditHealthView: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var viewModel: PetCareViewModel
    let event: HealthEvent

    @State private var type: HealthEventType
    @State private var vetName: String
    @State private var date: Date
    @State private var notes: String

    init(viewModel: PetCareViewModel, event: HealthEvent) {
        self.viewModel = viewModel
        self.event = event
        _type = State(initialValue: event.type)
        _vetName = State(initialValue: event.vetName ?? "")
        _date = State(initialValue: event.date)
        _notes = State(initialValue: event.notes ?? "")
    }

    var body: some View {
        NavigationView {
            Form {
                Picker("Type", selection: $type) {
                    ForEach(HealthEventType.allCases, id: \.self) { Text($0.rawValue).tag($0) }
                }
                TextField("Vet name", text: $vetName)
                DatePicker("Date", selection: $date)
                TextField("Notes", text: $notes)
            }
            .navigationTitle("Edit health event")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        let updated = HealthEvent(
                            id: event.id,
                            petId: event.petId,
                            petName: event.petName,
                            date: date,
                            type: type,
                            vetName: vetName.isEmpty ? nil : vetName,
                            clinic: event.clinic,
                            cost: event.cost,
                            diagnosis: event.diagnosis,
                            prescription: event.prescription,
                            nextVisitDate: event.nextVisitDate,
                            notes: notes.isEmpty ? nil : notes
                        )
                        viewModel.updateHealthEvent(updated)
                        dismiss()
                    }
                }
            }
        }
    }
}

struct EditWeightView: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var viewModel: PetCareViewModel
    let record: WeightRecord

    @State private var weightText: String
    @State private var date: Date
    @State private var notes: String

    init(viewModel: PetCareViewModel, record: WeightRecord) {
        self.viewModel = viewModel
        self.record = record
        _weightText = State(initialValue: String(record.weight))
        _date = State(initialValue: record.date)
        _notes = State(initialValue: record.notes ?? "")
    }

    var body: some View {
        NavigationView {
            Form {
                TextField("Weight (kg)", text: $weightText).keyboardType(.decimalPad)
                DatePicker("Date", selection: $date)
                TextField("Notes", text: $notes)
            }
            .navigationTitle("Edit weight")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        guard let parsed = Double(weightText.replacingOccurrences(of: ",", with: ".")) else { return }
                        let updated = WeightRecord(
                            id: record.id,
                            petId: record.petId,
                            petName: record.petName,
                            date: date,
                            weight: parsed,
                            notes: notes.isEmpty ? nil : notes
                        )
                        viewModel.updateWeightRecord(updated)
                        dismiss()
                    }
                    .disabled(Double(weightText.replacingOccurrences(of: ",", with: ".")) == nil)
                }
            }
        }
    }
}
