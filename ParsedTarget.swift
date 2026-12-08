import Foundation

struct ParsedTarget {
    let scheme: String
    let host: String
    let port: Int?
    let path: String
    let display: String

    init?(_ raw: String) {
        var s = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !s.isEmpty else { return nil }

        let lower = s.lowercased()
        if !lower.hasPrefix("http://") && !lower.hasPrefix("https://") {
            s = "https://" + s
        }
        guard let comps = URLComponents(string: s), let h = comps.host, !h.isEmpty else {
            return nil
        }

        scheme = (comps.scheme ?? "https").lowercased()
        host = h
        port = comps.port
        path = comps.path.isEmpty ? "/" : comps.path
        display = s
    }

    var tcpPort: UInt16 {
        if let p = port, let v = UInt16(exactly: p) { return v }
        return scheme == "https" ? 443 : 80
    }

    var hitHost: String {
        if let p = port { return "\(host):\(p)" }
        return host
    }
}
