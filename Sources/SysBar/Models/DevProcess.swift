import Foundation

struct DevProcess: Identifiable, Equatable {
    let id: Int
    let pid: Int
    let ppid: Int
    let name: String
    let command: String
    let cpu: Double
    let memoryMB: Int
    let uptime: String
    let uptimeSeconds: Int
    let port: Int?
    let tty: String
    let childCount: Int

    var formattedMemory: String { "\(memoryMB)MB" }
    var formattedCPU: String { String(format: "%.1f%%", cpu) }
    var portLabel: String? { port.map { ":\($0)" } }
}
