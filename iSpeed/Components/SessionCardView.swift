import SwiftUI

struct SessionCardView: View {
    let session: TrainingSession

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Label(session.displayLocation, systemImage: "mappin.and.ellipse")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                Spacer()
                Text(session.shortDate)
                    .font(.caption)
                    .foregroundStyle(.tertiary)
            }

            HStack(spacing: 20) {
                statItem(title: "Distance", value: session.formattedDistance, icon: "ruler")
                statItem(title: "Duration", value: session.formattedDuration, icon: "clock")
                statItem(title: "Pace", value: "\(session.formattedPace)/500m", icon: "speedometer")
            }

            HStack(spacing: 16) {
                Label(session.formattedAverageSpeed, systemImage: "speedometer")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                if session.maxSpeed > 0 {
                    Label("Max \(session.formattedMaxSpeed)", systemImage: "bolt.fill")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Text(session.sessionType.rawValue)
                    .font(.caption)
                    .fontWeight(.semibold)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(sessionTypeColor.opacity(0.15))
                    .foregroundStyle(sessionTypeColor)
                    .clipShape(Capsule())
            }
        }
        .padding()
        .background(.background)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.05), radius: 8, y: 4)
    }

    private var sessionTypeColor: Color {
        switch session.sessionType {
        case .race: return .red
        case .training: return .blue
        case .interval: return .orange
        case .endurance: return .green
        }
    }

    private func statItem(title: String, value: String, icon: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Label(title, systemImage: icon)
                .font(.caption2)
                .foregroundStyle(.tertiary)
            Text(value)
                .font(.headline)
                .fontWeight(.semibold)
        }
    }
}
