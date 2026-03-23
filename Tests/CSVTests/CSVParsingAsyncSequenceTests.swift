import CSV
import Testing

@Suite("CSVParsingAsyncSequence")
struct CSVParsingAsyncSequenceTests {
    @Test("Decodes rows, skipping header")
    func decodesRows() async throws {
        let csv = "x,y\n1,2\n3,4\n5,6\n"
        let chunks = csv.utf8.map { [$0] }  // one byte per chunk — stress test
        let seq = CSVParsingAsyncSequence<_, PointDTO>(
            backingSequence: chunks.async, lineEnding: UInt8(ascii: "\n"))

        var points: [PointDTO] = []
        for try await pt in seq { points.append(pt) }

        #expect(points.count == 3)
        #expect(points[0].x == 1 && points[0].y == 2)
        #expect(points[1].x == 3 && points[1].y == 4)
        #expect(points[2].x == 5 && points[2].y == 6)
    }

    @Test("Handles file without trailing newline")
    func noTrailingNewline() async throws {
        let csv = "x,y\n10,20"  // no \n at end
        let chunks: [[UInt8]] = [Array(csv.utf8)]
        let seq = CSVParsingAsyncSequence<_, PointDTO>(backingSequence: chunks.async)

        var points: [PointDTO] = []
        for try await pt in seq { points.append(pt) }

        #expect(points.count == 1)
        #expect(points[0].x == 10 && points[0].y == 20)
    }

    @Test("Skips empty rows")
    func skipsEmptyRows() async throws {
        struct Permissive: CSVDecodableDTO {
            let value: String
            init(elements: [String]) throws {
                guard let first = elements.first, !first.isEmpty else {
                    throw CSVDecodableError.emptyRow
                }
                value = first
            }
        }

        let csv = "v\nhello\n\nworld\n"
        let chunks: [[UInt8]] = [Array(csv.utf8)]
        let seq = CSVParsingAsyncSequence<_, Permissive>(backingSequence: chunks.async)

        var values: [String] = []
        for try await row in seq { values.append(row.value) }
        #expect(values == ["hello", "world"])
    }
}
