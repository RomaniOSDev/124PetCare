import SwiftUI

struct HistoryView: View {
    private enum SortOrder: String, CaseIterable {
        case newest = "Newest first"
        case oldest = "Oldest first"
    }

    @ObservedObject var viewModel: PetCareViewModel
    @State private var selectedPetId: UUID?
    @State private var sortOrder: SortOrder = .newest
    @State private var editingFeeding: FeedingRecord?
    @State private var editingWalk: WalkRecord?
    @State private var editingHealth: HealthEvent?
    @State private var editingWeight: WeightRecord?

    var body: some View {
        NavigationView {
            VStack(spacing: 12) {
                if !viewModel.pets.isEmpty {
                    Picker("Pet", selection: $selectedPetId) {
                        ForEach(viewModel.pets) { pet in
                            Text(pet.name).tag(pet.id as UUID?)
                        }
                    }
                    .pickerStyle(.segmented)
                    .padding(.horizontal)
                    .tint(.petActive)
                    .padding(8)
                    .petCardStyle(cornerRadius: 12)
                    .padding(.horizontal)

                    Picker("Order", selection: $sortOrder) {
                        ForEach(SortOrder.allCases, id: \.self) { order in
                            Text(order.rawValue).tag(order)
                        }
                    }
                    .pickerStyle(.segmented)
                    .padding(.horizontal)
                    .tint(.petActive)
                    .padding(8)
                    .petCardStyle(cornerRadius: 12)
                    .padding(.horizontal)
                }

                if let petId = selectedPetId {
                    ScrollView {
                        let feedings = sortedByDate(viewModel.feedings(for: petId), date: \.date)
                        let walks = sortedByDate(viewModel.walks(for: petId), date: \.date)
                        let healthEvents = sortedByDate(viewModel.healthEvents(for: petId), date: \.date)
                        let weights = sortedByDate(viewModel.weightHistory(for: petId), date: \.date)

                        if !feedings.isEmpty {
                            section(title: "Feedings", color: .petActive) {
                                ForEach(feedings) { feeding in
                                    HistoryRow(
                                        icon: feeding.type.icon,
                                        title: feeding.type.rawValue,
                                        subtitle: formattedDateTime(feeding.date),
                                        detail: feeding.amount,
                                        color: .petActive
                                    )
                                    .onTapGesture {
                                        editingFeeding = feeding
                                    }
                                    .contextMenu {
                                        Button("Delete", role: .destructive) {
                                            viewModel.deleteFeeding(feeding)
                                        }
                                    }
                                }
                            }
                        }

                        if !walks.isEmpty {
                            section(title: "Walks", color: .petActive) {
                                ForEach(walks) { walk in
                                    HistoryRow(
                                        icon: "figure.walk",
                                        title: "\(walk.duration) min",
                                        subtitle: formattedDateTime(walk.date),
                                        detail: walk.distance.map { String(format: "%.1f km", $0) },
                                        color: .petActive
                                    )
                                    .onTapGesture {
                                        editingWalk = walk
                                    }
                                    .contextMenu {
                                        Button("Delete", role: .destructive) {
                                            viewModel.deleteWalk(walk)
                                        }
                                    }
                                }
                            }
                        }

                        if !healthEvents.isEmpty {
                            section(title: "Health", color: .petHistory) {
                                ForEach(healthEvents) { event in
                                    HistoryRow(
                                        icon: event.type.icon,
                                        title: event.type.rawValue,
                                        subtitle: formattedDateTime(event.date),
                                        detail: event.vetName,
                                        color: .petHistory
                                    )
                                    .onTapGesture {
                                        editingHealth = event
                                    }
                                    .contextMenu {
                                        Button("Delete", role: .destructive) {
                                            viewModel.deleteHealthEvent(event)
                                        }
                                    }
                                }
                            }
                        }

                        if !weights.isEmpty {
                            section(title: "Weight", color: .petActive) {
                                ForEach(weights) { weight in
                                    HistoryRow(
                                        icon: "scalemass.fill",
                                        title: String(format: "%.1f kg", weight.weight),
                                        subtitle: formattedShortDate(weight.date),
                                        detail: nil,
                                        color: .petActive
                                    )
                                    .onTapGesture {
                                        editingWeight = weight
                                    }
                                    .contextMenu {
                                        Button("Delete", role: .destructive) {
                                            viewModel.deleteWeightRecord(weight)
                                        }
                                    }
                                }
                            }
                        }
                    }
                } else {
                    Text("Add your first pet on Home").foregroundColor(.gray)
                }
            }
            .petScreenBackground()
            .navigationTitle("History")
        }
        .onAppear { selectedPetId = selectedPetId ?? viewModel.pets.first?.id }
        .sheet(item: $editingFeeding) { feeding in
            EditFeedingView(viewModel: viewModel, feeding: feeding)
        }
        .sheet(item: $editingWalk) { walk in
            EditWalkView(viewModel: viewModel, walk: walk)
        }
        .sheet(item: $editingHealth) { event in
            EditHealthView(viewModel: viewModel, event: event)
        }
        .sheet(item: $editingWeight) { record in
            EditWeightView(viewModel: viewModel, record: record)
        }
    }

    private func section<Content: View>(title: String, color: Color, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading) {
            Text(title).font(.headline).foregroundColor(color).padding(.horizontal)
            content()
        }
        .padding(.vertical, 8)
    }

    private func sortedByDate<T>(_ items: [T], date: KeyPath<T, Date>) -> [T] {
        items.sorted { lhs, rhs in
            switch sortOrder {
            case .newest: return lhs[keyPath: date] > rhs[keyPath: date]
            case .oldest: return lhs[keyPath: date] < rhs[keyPath: date]
            }
        }
    }
}
