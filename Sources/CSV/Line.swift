import Foundation

/// A single CSV line, ready for field extraction.
public struct Line: Sendable, Hashable {
    public let data: String

    public init(data: String) {
        self.data = data
    }

    /// Splits the line into fields, respecting RFC 4180 quoting.
    public func split(separator: Character = ",") -> [String] {
        var elements: [String] = []
        var current = ""
        var insideQuotes = false

        for ch in data {
            switch ch {
            case "\"":
                insideQuotes.toggle()
            case separator where !insideQuotes:
                elements.append(current.trimmingCharacters(in: .whitespacesAndNewlines))
                current = ""
            default:
                current.append(ch)
            }
        }

        elements.append(current.trimmingCharacters(in: .whitespacesAndNewlines))
        return elements
    }
}
