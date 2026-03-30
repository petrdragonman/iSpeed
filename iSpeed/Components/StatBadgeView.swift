import SwiftUI

struct StatBadgeView: View {
    let title: String
    let value: String
    let icon: String
    var color: Color = .accentColor

    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(color)
                .frame(width: 48, height: 48)
                .background(color.opacity(0.1))
                .clipShape(RoundedRectangle(cornerRadius: 12))

            Text(value)
                .font(.title3)
                .fontWeight(.bold)

            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(.background)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.05), radius: 8, y: 4)
    }
}

#Preview {
    HStack(spacing: 12) {
        StatBadgeView(title: "Total km", value: "24.6", icon: "figure.run")
        StatBadgeView(title: "Sessions", value: "8", icon: "chart.bar.fill", color: .green)
        StatBadgeView(title: "Avg Pace", value: "49.8", icon: "speedometer", color: .orange)
    }
    .padding()
    .background(Color(.systemGroupedBackground))
}
