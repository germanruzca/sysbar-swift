import SwiftUI

struct EmptyStateView: View {
    var body: some View {
        VStack(spacing: 6) {
            Text("No dev processes detected")
                .font(.system(size: 12))
                .foregroundColor(.secondary)
            Text("Start a dev server or CLI tool")
                .font(.system(size: 11))
                .foregroundColor(.secondary.opacity(0.6))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 40)
    }
}
