import SwiftUI

struct MenuBarView: View {
    @EnvironmentObject var appState: AppState

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            headerSection

            Divider()

            statusSection

            Divider()

            if let detection = appState.currentDetection {
                recentDetectionSection(detection)
                Divider()
            }

            actionsSection
        }
        .padding()
        .frame(width: 280)
    }

    private var headerSection: some View {
        HStack {
            Image(systemName: "heart.fill")
                .font(.title2)
                .foregroundStyle(.pink)

            VStack(alignment: .leading, spacing: 2) {
                Text("Axo")
                    .font(.headline)
                Text("Your gentle companion")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()
        }
    }

    private var statusSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Circle()
                    .fill(appState.isMonitoring ? .green : .orange)
                    .frame(width: 8, height: 8)

                Text(appState.isMonitoring ? "Monitoring" : "Paused")
                    .font(.subheadline)

                Spacer()

                Toggle("", isOn: Binding(
                    get: { appState.isMonitoring },
                    set: { _ in appState.toggleMonitoring() }
                ))
                .toggleStyle(.switch)
                .labelsHidden()
                .disabled(!appState.hasAccessibilityPermission)
            }

            if !appState.hasAccessibilityPermission {
                Button(action: {
                    PermissionManager.shared.openAccessibilitySettings()
                }) {
                    Label("Grant Accessibility Access", systemImage: "lock.shield")
                        .font(.caption)
                }
                .buttonStyle(.bordered)
            }
        }
    }

    private func recentDetectionSection(_ detection: DetectedPhrase) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Recent Detection")
                .font(.caption)
                .foregroundStyle(.secondary)

            VStack(alignment: .leading, spacing: 4) {
                Text("\"\(detection.text)\"")
                    .font(.subheadline)
                    .foregroundStyle(.pink)
                    .italic()

                HStack {
                    Text(detection.category.rawValue)
                        .font(.caption2)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(.pink.opacity(0.2))
                        .clipShape(Capsule())

                    Spacer()

                    Text(detection.detectedAt, style: .relative)
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            }
            .padding(8)
            .background(Color(nsColor: .controlBackgroundColor))
            .clipShape(RoundedRectangle(cornerRadius: 8))

            Button("Reframe this thought") {
                AppDelegate.shared?.showReframeWindow()
            }
            .buttonStyle(.borderedProminent)
            .tint(.pink)
            .controlSize(.small)
        }
    }

    private var actionsSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Button(action: openSettings) {
                Label("Settings...", systemImage: "gear")
            }
            .keyboardShortcut(",", modifiers: .command)

            Divider()

            Button(action: {
                NSApplication.shared.terminate(nil)
            }) {
                Label("Quit Axo", systemImage: "power")
            }
            .keyboardShortcut("q", modifiers: .command)
        }
        .buttonStyle(.plain)
    }

    private func openSettings() {
        // For macOS 14+, use the new API
        if #available(macOS 14.0, *) {
            NSApp.sendAction(Selector(("showSettingsWindow:")), to: nil, from: nil)
        } else {
            // For macOS 13, use the older preferences window selector
            NSApp.sendAction(Selector(("showPreferencesWindow:")), to: nil, from: nil)
        }
        // Bring app to foreground
        NSApp.activate(ignoringOtherApps: true)
    }
}

#Preview {
    MenuBarView()
        .environmentObject(AppState.shared)
}
