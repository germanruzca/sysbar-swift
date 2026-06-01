import SwiftUI
import AppKit

struct PopoverContentView: View {
    @ObservedObject var monitor: ProcessMonitor

    var body: some View {
        VStack(spacing: 0) {
            header
            Divider()

            if monitor.processes.isEmpty {
                EmptyStateView()
            } else {
                ScrollView {
                    LazyVStack(spacing: 0) {
                        ForEach(monitor.processes) { process in
                            ProcessRowView(process: process) {
                                ProcessKiller.kill(pid: process.pid)
                                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                                    monitor.refresh()
                                }
                            }
                            Divider()
                                .padding(.horizontal, 16)
                        }
                    }
                }
                .frame(maxHeight: 400)
            }

            Divider()
            FooterView(processes: monitor.processes)
        }
        .frame(width: 360)
    }

    private var header: some View {
        HStack {
            Text("SysBar")
                .font(.system(size: 13, weight: .semibold))
            Spacer()
            Button(action: showSettings) {
                Image(systemName: "gear")
                    .foregroundColor(.secondary)
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
    }

    private func showSettings() {
        (NSApp.delegate as? AppDelegate)?.openSettings()
    }
}
