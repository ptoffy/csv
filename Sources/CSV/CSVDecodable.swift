/// A type that can be initialised from a CSV-decoded DTO.
public protocol CSVDecodable: Sendable {
    associatedtype DTO: CSVDecodableDTO
    init(from dto: DTO) throws
}

/// A DTO that can be decoded from a single CSV ``Line``.
///
/// Conforming types are expected to validate field count and types, throwing
/// ``CSVDecodableError`` on failure.
public protocol CSVDecodableDTO: Sendable {
    init(line: Line) throws
    init(elements: [String]) throws
}

extension CSVDecodableDTO {
    /// Default implementation: splits the line with the default comma separator.
    public init(line: Line) throws {
        try self.init(elements: line.split())
    }
}
