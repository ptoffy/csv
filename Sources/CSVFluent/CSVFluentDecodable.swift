import CSV
import FluentKit

/// A Fluent-backed repository capable of persisting CSV-decoded DTOs.
///
/// Conform your service types to this protocol and associate them with a
/// ``CSVFluentDecodableDTO`` via its `Repository` associated type.
public protocol CSVRepository<DTO>: Sendable {
    associatedtype DTO: CSVDecodableDTO

    /// Persist a single decoded row.
    func save(_ dto: DTO, on database: any Database) async throws

    /// Persist multiple decoded rows.  The default implementation calls
    /// ``save(_:on:)`` for each element; override for batch-insert support.
    func saveBatch(_ dtos: some Collection<DTO> & Sendable, on database: any Database) async throws
}

extension CSVRepository {
    public func saveBatch(
        _ dtos: some Collection<DTO> & Sendable,
        on database: any Database
    ) async throws {
        for dto in dtos {
            try await save(dto, on: database)
        }
    }
}

/// A ``CSVDecodableDTO`` that carries an associated Fluent ``CSVRepository``.
///
/// Use this protocol instead of ``CSVDecodableDTO`` when you need to import CSV
/// data directly into a Fluent database.
///
/// ```swift
/// struct UserDTO: CSVFluentDecodableDTO {
///     typealias Repository = UserRepository
///     let name: String
///     let email: String
///
///     init(elements: [String]) throws {
///         guard elements.count == 2 else {
///             throw CSVDecodableError.invalidNumberOfElements(elements.count, expected: 2)
///         }
///         name  = elements[0]
///         email = elements[1]
///     }
/// }
/// ```
public protocol CSVFluentDecodableDTO: CSVDecodableDTO {
    associatedtype Repository: CSVRepository<Self>
}
