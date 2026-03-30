import SwiftUI
import SwiftData

struct DashboardView: View {
    @Query(sort: \TrainingSession.date, order: .reverse) private var sessions: [TrainingSession]
    @State private var tracker = SessionTracker()
    @State private var showTracking = false
    @State private var showSummary = false

    private var totalDistance: String {
        guard !sessions.isEmpty else { return "0.0" }
        let total = sessions.reduce(0) { $0 + $1.distanceMeters }
        return String(format: "%.1f", total / 1000)
    }

    private var totalSessions: String {
        "\(sessions.count)"
    }

    private var averagePace: String {
        guard !sessions.isEmpty else { return "--:--" }
        let avg = sessions.reduce(0) { $0 + $1.averagePaceSeconds } / Double(sessions.count)
        guard avg > 0 else { return "--:--" }
        let minutes = Int(avg) / 60
        let seconds = Int(avg) % 60
        return String(format: "%d:%02d", minutes, seconds)
    }

    private var totalCalories: String {
        let total = sessions.reduce(0) { $0 + $1.caloriesBurned }
        return "\(total)"
    }

    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottomTrailing) {
                ScrollView {
                    VStack(spacing: 20) {
                        LazyVGrid(columns: [
                            GridItem(.flexible()),
                            GridItem(.flexible())
                        ], spacing: 12) {
                            StatBadgeView(title: "Total km", value: totalDistance, icon: "figure.paddling")
                            StatBadgeView(title: "Sessions", value: totalSessions, icon: "chart.bar.fill", color: .green)
                            StatBadgeView(title: "Avg Pace", value: "\(averagePace)/500m", icon: "speedometer", color: .orange)
                            StatBadgeView(title: "Calories", value: totalCalories, icon: "flame.fill", color: .red)
                        }

                        VStack(alignment: .leading, spacing: 12) {
                            Text("Recent Sessions")
                                .font(.title3)
                                .fontWeight(.bold)

                            if sessions.isEmpty {
                                emptyState
                            } else {
                                ForEach(sessions.prefix(3)) { session in
                                    SessionCardView(session: session)
                                }
                            }
                        }
                    }
                    .padding()
                    .padding(.bottom, 80)
                }
                .background(Color(.systemGroupedBackground))
                .navigationTitle("Dashboard")

                Button {
                    tracker = SessionTracker()
                    showTracking = true
                    UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                } label: {
                    Image(systemName: "plus")
                        .font(.title2)
                        .fontWeight(.semibold)
                        .foregroundStyle(.white)
                        .frame(width: 60, height: 60)
                        .background(.red)
                        .clipShape(Circle())
                        .shadow(color: .red.opacity(0.3), radius: 8, y: 4)
                }
                .padding(.trailing, 20)
                .padding(.bottom, 20)
            }
            .fullScreenCover(isPresented: $showTracking) {
                TrackingView(tracker: tracker)
            }
            .sheet(isPresented: $showSummary) {
                SummaryView(tracker: tracker)
            }
            .onChange(of: showTracking) { _, isPresented in
                if !isPresented && tracker.state != .idle {
                    tracker.stop()
                    showSummary = true
                }
            }
            .onChange(of: showSummary) { _, isPresented in
                if !isPresented {
                    tracker = SessionTracker()
                }
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: 12) {
            Image(systemName: "water.waves")
                .font(.system(size: 48))
                .foregroundStyle(.secondary)
            Text("No sessions yet")
                .font(.headline)
            Text("Tap + to start your first session, or load demo data in Settings.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 40)
        .background(.background)
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
}

#Preview {
    DashboardView()
}
