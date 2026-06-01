import Foundation
import Combine

private struct RawProcess {
    let pid: Int
    let ppid: Int
    let cpu: Double
    let memoryMB: Int
    let etime: String
    let tty: String
    let command: String
    var port: Int?
}

class ProcessMonitor: ObservableObject {
    @Published var processes: [DevProcess] = []

    private var portCache: [Int: Int] = [:]
    private var lastPortScan: Date = .distantPast
    private let portScanInterval: TimeInterval = 10.0

    func debugFetch() -> [DevProcess] { fetchProcesses() }

    func refresh() {
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            let result = self?.fetchProcesses() ?? []
            DispatchQueue.main.async {
                self?.processes = result
            }
        }
    }

    private func fetchProcesses() -> [DevProcess] {
        let rawProcesses = parsePS()
        let portMap = parseLSOF()
        let terminalOnly = filterTerminalProcesses(rawProcesses)
        let matched = filterByWhitelistOrPort(terminalOnly, portMap: portMap)
        let withPorts = attachPorts(matched, portMap: portMap)
        let grouped = groupByParent(withPorts, allProcesses: rawProcesses)
        return excludeSelf(grouped).sorted { $0.uptimeSeconds > $1.uptimeSeconds }
    }

    // MARK: - Parse ps

    private func parsePS() -> [RawProcess] {
        let output = runShell("ps -eo pid,ppid,%cpu,rss,etime,tty,command -u $(whoami) 2>/dev/null")
        return output
            .components(separatedBy: "\n")
            .dropFirst()
            .compactMap { line in
                let parts = line
                    .trimmingCharacters(in: .whitespaces)
                    .components(separatedBy: .whitespaces)
                    .filter { !$0.isEmpty }

                guard parts.count >= 7,
                      let pid = Int(parts[0]),
                      let ppid = Int(parts[1]),
                      let cpu = Double(parts[2]),
                      let rssKB = Int(parts[3])
                else { return nil }

                return RawProcess(
                    pid: pid,
                    ppid: ppid,
                    cpu: cpu,
                    memoryMB: rssKB / 1024,
                    etime: parts[4],
                    tty: parts[5],
                    command: parts[6...].joined(separator: " ")
                )
            }
    }

    // MARK: - Parse lsof for ports (cached)

    private func parseLSOF() -> [Int: Int] {
        let now = Date()
        if now.timeIntervalSince(lastPortScan) < portScanInterval {
            return portCache
        }

        let output = runShell("lsof -iTCP -sTCP:LISTEN -P -n -F pcn 2>/dev/null")
        var result: [Int: Int] = [:]
        var currentPid: Int?

        for line in output.components(separatedBy: "\n") {
            if line.hasPrefix("p"), let pid = Int(line.dropFirst()) {
                currentPid = pid
            } else if line.hasPrefix("n"), let pid = currentPid {
                if let portStr = line.split(separator: ":").last,
                   let port = Int(portStr) {
                    result[pid] = port
                }
            }
        }

        portCache = result
        lastPortScan = now
        return result
    }

    // MARK: - TTY filter (primary gate)

    private func filterTerminalProcesses(_ processes: [RawProcess]) -> [RawProcess] {
        processes.filter { $0.tty != "??" && $0.tty != "-" && !$0.tty.isEmpty }
    }

    // MARK: - Whitelist + port filter

    private func filterByWhitelistOrPort(_ processes: [RawProcess], portMap: [Int: Int]) -> [RawProcess] {
        let whitelist = AppSettings.shared.whitelist
        let portDetection = AppSettings.shared.portDetection
        return processes.filter { proc in
            matchesWhitelist(proc.command, whitelist: whitelist)
                || (portDetection && portMap[proc.pid] != nil)
        }
    }

    private func matchesWhitelist(_ command: String, whitelist: [String]) -> Bool {
        let cmd = command.lowercased()
        return whitelist.contains { keyword in
            let kw = keyword.lowercased().trimmingCharacters(in: .whitespaces)
            guard !kw.isEmpty else { return false }
            if !kw.contains(" ") {
                let escaped = NSRegularExpression.escapedPattern(for: kw)
                return cmd.range(of: "(^|[/ ])\(escaped)(\\s|$)", options: .regularExpression) != nil
            }
            return cmd.contains(kw)
        }
    }

    // MARK: - Attach ports

    private func attachPorts(_ processes: [RawProcess], portMap: [Int: Int]) -> [RawProcess] {
        processes.map { proc in
            var p = proc
            p.port = portMap[proc.pid]
            return p
        }
    }

    // MARK: - Group by parent

    private func groupByParent(_ processes: [RawProcess], allProcesses: [RawProcess]) -> [DevProcess] {
        let filteredPidSet = Set(processes.map { $0.pid })
        // Use all processes for tree walking so we can traverse through non-whitelisted parents
        let allPidMap = Dictionary(grouping: allProcesses, by: { $0.pid }).compactMapValues { $0.first }
        let filteredPidMap = Dictionary(grouping: processes, by: { $0.pid }).compactMapValues { $0.first }

        func findRoot(_ startPid: Int) -> Int {
            var rootPid = startPid
            var current = allPidMap[startPid]
            while let c = current {
                guard let parent = allPidMap[c.ppid] else { break }
                if filteredPidSet.contains(parent.pid) {
                    rootPid = parent.pid
                }
                current = parent
            }
            return rootPid
        }

        var groups: [Int: [RawProcess]] = [:]
        for proc in processes {
            let rootPid = findRoot(proc.pid)
            groups[rootPid, default: []].append(proc)
        }

        return groups.compactMap { rootPid, children in
            guard let root = filteredPidMap[rootPid] ?? children.first else { return nil }
            let time = TimeFormatter.parse(root.etime)
            return DevProcess(
                id: rootPid,
                pid: rootPid,
                ppid: root.ppid,
                name: DisplayNameParser.parse(root.command),
                command: root.command,
                cpu: children.map(\.cpu).max() ?? 0,
                memoryMB: children.map(\.memoryMB).reduce(0, +),
                uptime: time.display,
                uptimeSeconds: time.seconds,
                port: children.compactMap(\.port).first,
                tty: root.tty,
                childCount: children.count
            )
        }
    }

    // MARK: - Exclude self

    private func excludeSelf(_ processes: [DevProcess]) -> [DevProcess] {
        let myPID = Int(ProcessInfo.processInfo.processIdentifier)
        return processes.filter { $0.pid != myPID }
    }
}
