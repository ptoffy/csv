/// An `AsyncSequence` that wraps any byte-producing async sequence and emits
/// decoded CSV rows, skipping the header line automatically.
///
/// The backing sequence's element type must be a `Collection<UInt8>`, which
/// covers `[UInt8]`, `ArraySlice<UInt8>`, NIO's `ByteBufferView`, and so on.
/// A file without a trailing newline is handled by inspecting `parser.state`
/// once the upstream is exhausted.
///
/// ```swift
/// let rows = CSVParsingAsyncSequence<_, MyDTO>(
///     backingSequence: urlSession.bytes.map(Array.init)
/// )
/// for try await row in rows { … }
/// ```
public struct CSVParsingAsyncSequence<BackingSequence, TableElement>: AsyncSequence, Sendable
where
    BackingSequence: AsyncSequence & Sendable,
    BackingSequence.Element: Collection<UInt8> & Sendable,
    TableElement: CSVDecodableDTO
{
    public typealias Element = TableElement

    private let backingSequence: BackingSequence
    private let lineEnding: UInt8

    public init(
        backingSequence: BackingSequence,
        lineEnding: UInt8 = UInt8(ascii: "\n")
    ) {
        self.backingSequence = backingSequence
        self.lineEnding = lineEnding
    }

    public struct AsyncIterator: AsyncIteratorProtocol {
        public typealias Element = TableElement

        var parser: CSVParser
        var iterator: BackingSequence.AsyncIterator
        var headerEmitted = false
        var isExhausted: Bool = false

        public mutating func next() async throws -> TableElement? {
            while true {
                if isExhausted { return nil }
                switch parser.next() {
                case .line(let line):
                    if headerEmitted == false {
                        headerEmitted = true
                        continue
                    }
                    do {
                        return try TableElement(line: line)
                    } catch CSVDecodableError.emptyRow {
                        continue
                    }
                case .eof: return nil
                case .needMoreData:
                    if let next = try await iterator.next() {
                        parser.append(bytes: next)
                    } else {
                        switch parser.state {
                        case .finished: return nil
                        case .parsing(let buffer):
                            if buffer.isEmpty { return nil }
                            // Likely end of file without a trailing newline.
                            let line = Line(data: String(decoding: buffer, as: UTF8.self))
                            do {
                                self.isExhausted = true
                                return try TableElement(line: line)
                            } catch CSVDecodableError.emptyRow {
                                return nil
                            }
                        }
                    }
                }
            }
        }
    }

    public func makeAsyncIterator() -> AsyncIterator {
        AsyncIterator(
            parser: CSVParser(lineEnding: lineEnding),
            iterator: backingSequence.makeAsyncIterator()
        )
    }
}
