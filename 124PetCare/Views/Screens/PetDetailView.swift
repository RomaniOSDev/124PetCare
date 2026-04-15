import SwiftUI

struct PetDetailView: View {
    @ObservedObject var viewModel: PetCareViewModel
    let pet: Pet
    @Environment(\.dismiss) private var dismiss
    @State private var showDeleteConfirmation = false
    @State private var showEditSheet = false

    private var currentPet: Pet {
        viewModel.pets.first(where: { $0.id == pet.id }) ?? pet
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                VStack(spacing: 8) {
                    Text(currentPet.type.emoji).font(.system(size: 60))
                    Text(currentPet.name).font(.largeTitle).bold().foregroundColor(.petHistory)
                    Text("\(currentPet.type.rawValue) • \(currentPet.formattedAge)").font(.subheadline).foregroundColor(.gray)
                    if let breed = currentPet.breed {
                        Text(breed).font(.caption).foregroundColor(.petActive)
                    }
                }
                .padding()
                .frame(maxWidth: .infinity)
                .background(
                    LinearGradient(
                        colors: [Color.petActive.opacity(0.22), Color.petHistory.opacity(0.16)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .cornerRadius(16)
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(Color.white.opacity(0.7), lineWidth: 1)
                )
                .shadow(color: Color.petHistory.opacity(0.18), radius: 12, x: 0, y: 6)
                .padding(.horizontal)

                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                    if let weight = currentPet.weight {
                        InfoBox(title: "Weight", value: String(format: "%.1f kg", weight), icon: "scalemass.fill", color: .petActive)
                    }
                    if let birthDate = currentPet.birthDate {
                        InfoBox(title: "Birth date", value: formattedShortDate(birthDate), icon: "gift.fill", color: .petActive)
                    }
                    if let microchip = currentPet.microchipNumber {
                        InfoBox(title: "Chip", value: microchip, icon: "barcode", color: .petActive)
                    }
                    if let color = currentPet.color {
                        InfoBox(title: "Color", value: color, icon: "paintpalette", color: .petActive)
                    }
                }
                .padding(.horizontal)

                VStack(alignment: .leading) {
                    Text("Statistics").font(.headline).foregroundColor(.petHistory).padding(.horizontal)
                    HStack {
                        StatItem(title: "Feedings", value: "\(viewModel.feedingCount(for: currentPet.id))", color: .petActive)
                        StatItem(title: "Walks", value: "\(viewModel.walkCount(for: currentPet.id))", color: .petActive)
                        StatItem(title: "Visits", value: "\(viewModel.vetVisitCount(for: currentPet.id))", color: .petHistory)
                    }
                    .padding()
                    .petCardStyle(cornerRadius: 12)
                    .padding(.horizontal)
                }

                HStack {
                    Button("Edit") {
                        showEditSheet = true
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
                    .cornerRadius(10)
                    .shadow(color: Color.petHistory.opacity(0.2), radius: 10, x: 0, y: 5)

                    Button("Delete") { showDeleteConfirmation = true }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color.petActive, lineWidth: 1))
                        .foregroundColor(.petActive)
                        .background(Color.white.opacity(0.65))
                        .cornerRadius(10)
                }
                .padding()
            }
        }
        .petScreenBackground()
        .alert("Delete pet?", isPresented: $showDeleteConfirmation) {
            Button("Delete", role: .destructive) {
                viewModel.deletePet(currentPet)
                dismiss()
            }
            Button("Cancel", role: .cancel) { }
        } message: {
            Text("This will remove all related history and reminders.")
        }
        .sheet(isPresented: $showEditSheet) {
            EditPetView(viewModel: viewModel, pet: currentPet)
        }
    }
}
