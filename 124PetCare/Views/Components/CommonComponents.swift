import SwiftUI

struct PetAvatar: View {
    let pet: Pet
    let isSelected: Bool

    var body: some View {
        VStack {
            ZStack {
                Circle()
                    .fill(isSelected ? Color.petActive.opacity(0.1) : Color.white)
                    .frame(width: 60, height: 60)
                    .overlay(Circle().stroke(isSelected ? Color.petActive : Color.clear, lineWidth: 2))
                Text(pet.type.emoji).font(.title)
            }
            Text(pet.name).font(.caption).foregroundColor(isSelected ? .petActive : .petHistory)
        }
    }
}

struct StatCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    let backgroundColor: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: icon).foregroundColor(color)
                Text(title).foregroundColor(.gray).font(.caption)
            }
            Text(value).foregroundColor(.petHistory).font(.title2).bold()
        }
        .padding()
        .frame(width: 140, alignment: .leading)
        .background(backgroundColor)
        .petCardStyle(cornerRadius: 12)
    }
}

struct ActivityRow: View {
    let icon: String
    let title: String
    let subtitle: String
    let color: Color

    var body: some View {
        HStack {
            Image(systemName: icon).foregroundColor(color).frame(width: 30)
            VStack(alignment: .leading) {
                Text(title).font(.subheadline).foregroundColor(.petHistory)
                Text(subtitle).font(.caption).foregroundColor(.gray)
            }
            Spacer()
        }
        .padding(.vertical, 4)
    }
}

struct ReminderCard: View {
    let reminder: Reminder

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Image(systemName: reminder.type.icon).foregroundColor(.petActive).font(.title2)
            Text(reminder.title).font(.headline).foregroundColor(.petHistory).lineLimit(1)
            Text(formattedDate(reminder.date)).font(.caption).foregroundColor(.gray)
            if reminder.isCompleted {
                Image(systemName: "checkmark.circle.fill").foregroundColor(.petActive).font(.caption)
            }
        }
        .padding()
        .frame(width: 160, height: 120)
        .petCardStyle(cornerRadius: 12)
    }
}

struct QuickActionButton: View {
    let title: String
    let icon: String
    let color: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack {
                Image(systemName: icon).font(.title2)
                Text(title).font(.caption2)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 8)
            .background(
                LinearGradient(
                    colors: [color.opacity(0.22), color.opacity(0.1)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .foregroundColor(color)
            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .stroke(color.opacity(0.22), lineWidth: 1)
            )
            .shadow(color: color.opacity(0.16), radius: 8, x: 0, y: 4)
        }
    }
}

struct InfoBox: View {
    let title: String
    let value: String
    let icon: String
    let color: Color

    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon).foregroundColor(color).font(.title2)
            Text(value).font(.caption).foregroundColor(.petHistory).multilineTextAlignment(.center)
            Text(title).font(.caption2).foregroundColor(.gray)
        }
        .padding()
        .frame(maxWidth: .infinity)
        .petCardStyle(cornerRadius: 12)
    }
}

struct StatItem: View {
    let title: String
    let value: String
    let color: Color

    var body: some View {
        VStack {
            Text(value).font(.title2).bold().foregroundColor(color)
            Text(title).font(.caption).foregroundColor(.gray)
        }
        .frame(maxWidth: .infinity)
    }
}

struct HistoryRow: View {
    let icon: String
    let title: String
    let subtitle: String
    let detail: String?
    let color: Color

    var body: some View {
        HStack {
            ZStack {
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [color.opacity(0.2), color.opacity(0.08)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 38, height: 38)
                Image(systemName: icon)
                    .foregroundColor(color)
                    .font(.system(size: 15, weight: .semibold))
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(title).font(.subheadline).foregroundColor(.petHistory)
                Text(subtitle).font(.caption).foregroundColor(.gray).lineLimit(1)
            }
            Spacer()
            if let detail {
                Text(detail)
                    .font(.caption.weight(.semibold))
                    .foregroundColor(color)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(color.opacity(0.12))
                    .clipShape(Capsule())
            }

            Image(systemName: "chevron.right")
                .font(.caption2.weight(.bold))
                .foregroundColor(.gray.opacity(0.7))
        }
        .padding()
        .petCardStyle(cornerRadius: 10)
        .padding(.horizontal)
    }
}
