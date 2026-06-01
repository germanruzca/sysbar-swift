import SwiftUI

struct ProcessRowView: View {
    let process: DevProcess
    let onKill: () -> Void
    @State private var isHovering = false

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 6) {
                Circle()
                    .fill(Color.green)
                    .frame(width: 8, height: 8)

                Text(process.name)
                    .font(.system(size: 12, weight: .medium))
                    .lineLimit(1)

                if process.childCount > 1 {
                    Text("(\(process.childCount))")
                        .font(.system(size: 10))
                        .foregroundColor(.secondary)
                }

                if let portLabel = process.portLabel {
                    Text(portLabel)
                        .font(.system(size: 10, design: .monospaced))
                        .foregroundColor(.secondary)
                }

                Spacer()

                Text("↑ \(process.uptime)")
                    .font(.system(size: 11))
                    .foregroundColor(.secondary)
            }

            HStack(spacing: 10) {
                Text("CPU \(process.formattedCPU)")
                    .font(.system(size: 11))
                    .foregroundColor(.secondary)

                Text("RAM \(process.formattedMemory)")
                    .font(.system(size: 11))
                    .foregroundColor(.secondary)

                Spacer()

                Button(action: onKill) {
                    HStack(spacing: 3) {
                        Image(systemName: "xmark")
                            .font(.system(size: 9))
                        Text("Kill")
                            .font(.system(size: 11))
                    }
                    .foregroundColor(isHovering ? .red : .secondary)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .background(isHovering ? Color.primary.opacity(0.04) : Color.clear)
        .onHover { isHovering = $0 }
    }
}
