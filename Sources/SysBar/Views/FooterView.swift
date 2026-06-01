import SwiftUI

struct FooterView: View {
    let processes: [DevProcess]

    var body: some View {
        HStack {
            let totalCPU = processes.map(\.cpu).reduce(0, +)
            let totalRAM = processes.map(\.memoryMB).reduce(0, +)

            Text("\(processes.count) processes · CPU \(String(format: "%.1f", totalCPU))% · RAM \(totalRAM)MB")
                .font(.system(size: 10))
                .foregroundColor(.secondary)

            Spacer()

            Button("Quit") { NSApp.terminate(nil) }
                .buttonStyle(.plain)
                .font(.system(size: 10))
                .foregroundColor(.secondary)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
    }
}
