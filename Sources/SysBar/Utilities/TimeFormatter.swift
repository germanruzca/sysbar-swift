import Foundation

struct TimeFormatter {
    struct ParsedTime {
        let display: String
        let seconds: Int
    }

    static func parse(_ etime: String) -> ParsedTime {
        let secs = toSeconds(etime)
        return ParsedTime(display: format(secs), seconds: secs)
    }

    static func format(_ totalSeconds: Int) -> String {
        let minutes = totalSeconds / 60
        let hours = minutes / 60
        let days = hours / 24

        if days > 0 {
            let h = hours % 24
            return h > 0 ? "\(days)d \(h)h" : "\(days)d"
        } else if hours > 0 {
            let m = minutes % 60
            return m > 0 ? "\(hours)h \(m)m" : "\(hours)h"
        } else {
            return "\(minutes)m"
        }
    }

    // Parses ps etime format: [[dd-]hh:]mm:ss
    static func toSeconds(_ etime: String) -> Int {
        var days = 0
        var timePart = etime

        if etime.contains("-") {
            let parts = etime.split(separator: "-", maxSplits: 1)
            days = Int(parts[0]) ?? 0
            timePart = String(parts[1])
        }

        let components = timePart.split(separator: ":").compactMap { Int($0) }
        switch components.count {
        case 3:
            return days * 86400 + components[0] * 3600 + components[1] * 60 + components[2]
        case 2:
            return days * 86400 + components[0] * 60 + components[1]
        default:
            return 0
        }
    }
}
