import SwiftUI

public struct PomodoroMenuBarView: View {
    @ObservedObject var manager = PomodoroManager.shared
    @EnvironmentObject var appState: AppState
    
    public init() {}
    
    public var body: some View {
        VStack(spacing: 16) {
            // Header
            HStack {
                Text("Pomodoro")
                    .font(.headline)
                    .foregroundColor(.primary)
                Spacer()
                Text(manager.currentSubtitle)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .padding(.horizontal)
            
            // Zen Ring
            ZStack {
                // Background track
                Circle()
                    .stroke(Color.primary.opacity(0.1), lineWidth: 8)
                
                // Progress
                Circle()
                    .trim(from: 0, to: CGFloat(manager.progress))
                    .stroke(
                        AngularGradient(
                            gradient: Gradient(colors: [Color.orange, Color.red, Color.orange]),
                            center: .center
                        ),
                        style: StrokeStyle(lineWidth: 8, lineCap: .round)
                    )
                    .rotationEffect(.degrees(-90))
                    .animation(.linear(duration: 1.0), value: manager.progress)
                
                // Time
                VStack(spacing: 4) {
                    Text(manager.timeRemainingString)
                        .font(.system(size: 32, weight: .bold, design: .rounded))
                        .monospacedDigit()
                    
                    Text("\(manager.currentSession) / \(manager.totalSessions)")
                        .font(.caption2)
                        .fontWeight(.bold)
                        .foregroundColor(.secondary)
                }
            }
            .frame(width: 140, height: 140)
            .padding(.vertical, 8)
            
            // Controls
            HStack(spacing: 24) {
                Button(action: {
                    manager.reset()
                }) {
                    Image(systemName: "arrow.counterclockwise")
                        .font(.title2)
                        .foregroundColor(.secondary)
                }
                .buttonStyle(.plain)
                
                Button(action: {
                    manager.toggle()
                }) {
                    ZStack {
                        Circle()
                            .fill(manager.isRunning ? Color.orange.opacity(0.2) : Color.orange)
                            .frame(width: 44, height: 44)
                        Image(systemName: manager.isRunning ? "pause.fill" : "play.fill")
                            .font(.title2)
                            .foregroundColor(manager.isRunning ? .orange : .white)
                    }
                }
                .buttonStyle(.plain)
                
                Menu {
                    Button("25m Focus") { manager.setTimer(minutes: 25, phase: .work) }
                    Button("5m Break") { manager.setTimer(minutes: 5, phase: .shortBreak) }
                    Button("15m Long Break") { manager.setTimer(minutes: 15, phase: .longBreak) }
                } label: {
                    Image(systemName: "timer")
                        .font(.title2)
                        .foregroundColor(.secondary)
                }
                .menuStyle(.borderlessButton)
                .fixedSize()
            }
            
            Divider()
        }
        .padding(.vertical)
        .frame(width: 260)
    }
}
