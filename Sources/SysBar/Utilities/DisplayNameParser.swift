import Foundation

struct DisplayNameParser {
    private static let maxLength = 30

    static func parse(_ command: String) -> String {
        let result = parseFull(command)
        return result.count > maxLength ? String(result.prefix(maxLength - 1)) + "…" : result
    }

    private static func parseFull(_ command: String) -> String {
        // npm run dev / npm start
        if let range = command.range(of: #"npm\s+(run\s+\w+|start)"#, options: .regularExpression) {
            return command[range]
                .split(separator: " ")
                .filter { !$0.isEmpty }
                .joined(separator: " ")
        }

        // pnpm
        if command.contains("pnpm") {
            if let range = command.range(of: #"pnpm\s+(run\s+)?[\w:.-]+"#, options: .regularExpression) {
                let raw = command[range].replacingOccurrences(of: "run ", with: "")
                let parts = raw.split(separator: " ").filter { !$0.isEmpty }
                if parts.count >= 2 {
                    return "\(parts[0]) \(parts[1])"
                }
                return String(raw)
            }
        }

        // yarn
        if command.contains("yarn") {
            if let range = command.range(of: #"yarn\s+(run\s+)?[\w:.-]+"#, options: .regularExpression) {
                let raw = command[range].replacingOccurrences(of: "run ", with: "")
                let parts = raw.split(separator: " ").filter { !$0.isEmpty }
                if parts.count >= 2 {
                    return "\(parts[0]) \(parts[1])"
                }
                return String(raw)
            }
        }

        // Known tools — match as binary name or path component
        let knownTools = [
            "vite", "next", "turbo", "tsx", "nodemon", "webpack",
            "esbuild", "parcel", "uvicorn", "gunicorn", "flask",
            "hugo", "jekyll", "claude", "nuxt", "remix", "astro",
            "ts-node", "http-server", "live-server", "streamlit"
        ]

        let lowered = command.lowercased()
        for tool in knownTools {
            let boundary = "(^|[/ ])\(NSRegularExpression.escapedPattern(for: tool))([ /]|$)"
            if lowered.range(of: boundary, options: .regularExpression) != nil {
                return extractToolWithArg(command: command, tool: tool)
            }
        }

        // Fallback: binary name + first non-flag arg
        let parts = command.split(separator: " ").map(String.init)
        let binary = String(parts.first?.split(separator: "/").last ?? Substring(command))
        if parts.count > 1 {
            let arg = parts[1]
            if !arg.hasPrefix("-") {
                return "\(binary) \(arg)"
            }
        }
        return binary
    }

    private static func extractToolWithArg(command: String, tool: String) -> String {
        let parts = command.split(separator: " ").map(String.init)
        for (i, part) in parts.enumerated() {
            let pl = part.lowercased()
            if pl == tool || pl.hasSuffix("/\(tool)") {
                if i + 1 < parts.count {
                    let next = parts[i + 1]
                    if !next.hasPrefix("-") {
                        return "\(tool) \(next)"
                    }
                }
                return tool
            }
        }
        return tool
    }
}
