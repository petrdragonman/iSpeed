import SwiftUI

struct TrackingView: View {
    let tracker: SessionTracker
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.08, green: 0.10, blue: 0.20),
                    Color(red: 0.05, green: 0.12, blue: 0.28)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: 24) {
                HStack {
                    Picker("Type", selection: Binding(
                        get: { tracker.sessionType },
                        set: { tracker.sessionType = $0 }
                    )) {
                        ForEach(SessionType.allCases, id: \.self) { type in
                            Text(type.rawValue).tag(type)
                        }
                    }
                    .pickerStyle(.segmented)
                    .disabled(tracker.state != .idle)
                    .opacity(tracker.state == .idle ? 1 : 0.5)

                    Spacer()

                    Text(tracker.state == .running ? "LIVE" : tracker.state == .paused ? "PAUSED" : "")
                        .font(.caption)
                        .fontWeight(.bold)
                        .foregroundStyle(tracker.state == .running ? .green : .yellow)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background((tracker.state == .running ? Color.green : Color.yellow).opacity(0.15))
                        .clipShape(Capsule())
                }
                .padding(.horizontal)

                Spacer()

                timerSection

                Spacer()

                if tracker.state != .idle {
                    statsGrid
                }

                Spacer()

                controlsSection
                    .padding(.bottom, 32)
            }
            .padding(.top, 16)
        }
        .preferredColorScheme(.dark)
        .onAppear {
            tracker.locationManager.checkAuthorization()
        }
    }

    private var timerSection: some View {
        VStack(spacing: 8) {
            if tracker.state == .running {
                Circle()
                    .fill(.green.opacity(0.15))
                    .frame(width: 240, height: 240)
                    .overlay {
                        Circle()
                            .stroke(.green.opacity(0.3), lineWidth: 2)
                            .frame(width: 260, height: 260)
                    }
                    .overlay {
                        timerText
                    }
                    .animation(.easeInOut(duration: 1).repeatForever(autoreverses: true), value: tracker.elapsedTime)
            } else {
                Circle()
                    .fill(.white.opacity(0.05))
                    .frame(width: 240, height: 240)
                    .overlay {
                        timerText
                    }
            }
        }
    }

    private var timerText: some View {
        Text(formatTime(tracker.elapsedTime))
            .font(.system(size: 64, weight: .bold, design: .monospaced))
            .foregroundStyle(.white)
    }

    private var statsGrid: some View {
        LazyVGrid(columns: [
            GridItem(.flexible(), spacing: 12),
            GridItem(.flexible(), spacing: 12)
        ], spacing: 12) {
            liveStat(value: String(format: "%.1f km/h", tracker.currentSpeedKmh), label: "Speed", icon: "speedometer")
            liveStat(value: String(format: "%.2f km", tracker.distanceKm), label: "Distance", icon: "ruler")
            liveStat(value: tracker.currentPacePer500m, label: "Pace /500m", icon: "timer")
            liveStat(value: String(format: "%.1f km/h", tracker.averageSpeedKmh), label: "Avg Speed", icon: "chart.line.uptrend.xyaxis")
        }
        .padding(.horizontal)
    }

    private func liveStat(value: String, label: String, icon: String) -> some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .font(.caption)
                .foregroundStyle(.white.opacity(0.4))
            Text(value)
                .font(.title3)
                .fontWeight(.semibold)
                .fontDesign(.monospaced)
                .foregroundStyle(.white)
            Text(label)
                .font(.caption2)
                .foregroundStyle(.white.opacity(0.5))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .background(.white.opacity(0.06))
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }

    private var controlsSection: some View {
        HStack(spacing: 20) {
            switch tracker.state {
            case .idle:
                Button {
                    tracker.start()
                    UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                } label: {
                    Label("Start", systemImage: "play.fill")
                        .font(.title3)
                        .fontWeight(.semibold)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 18)
                        .background(.green)
                        .foregroundStyle(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                }

            case .running:
                Button {
                    tracker.pause()
                    UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                } label: {
                    Label("Pause", systemImage: "pause.fill")
                        .font(.title3)
                        .fontWeight(.semibold)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 18)
                        .background(.yellow)
                        .foregroundStyle(.black)
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                }

                Button {
                    tracker.stop()
                    UIImpactFeedbackGenerator(style: .heavy).impactOccurred()
                    dismiss()
                } label: {
                    Label("Stop", systemImage: "stop.fill")
                        .font(.title3)
                        .fontWeight(.semibold)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 18)
                        .background(.red)
                        .foregroundStyle(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                }

            case .paused:
                Button {
                    tracker.resume()
                    UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                } label: {
                    Label("Resume", systemImage: "play.fill")
                        .font(.title3)
                        .fontWeight(.semibold)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 18)
                        .background(.green)
                        .foregroundStyle(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                }

                Button {
                    tracker.stop()
                    UIImpactFeedbackGenerator(style: .heavy).impactOccurred()
                    dismiss()
                } label: {
                    Label("Stop", systemImage: "stop.fill")
                        .font(.title3)
                        .fontWeight(.semibold)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 18)
                        .background(.red)
                        .foregroundStyle(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                }

            case .finished:
                EmptyView()
            }
        }
        .padding(.horizontal)
    }

    private func formatTime(_ time: TimeInterval) -> String {
        let hours = Int(time) / 3600
        let minutes = (Int(time) % 3600) / 60
        let seconds = Int(time) % 60
        if hours > 0 {
            return String(format: "%d:%02d:%02d", hours, minutes, seconds)
        }
        return String(format: "%02d:%02d", minutes, seconds)
    }
}
