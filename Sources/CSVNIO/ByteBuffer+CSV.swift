import CSV
import NIOCore

extension CSVParser {
    /// Appends the *readable* bytes of a `ByteBuffer` without copying twice.
    ///
    /// `ByteBufferView` is a `RandomAccessCollection<UInt8>`, so this delegates
    /// directly to the generic `append(bytes:)` overload on `CSVParser`.
    @usableFromInline
    mutating func append(buffer: ByteBuffer) {
        append(bytes: buffer.readableBytesView)
    }
}

extension AsyncSequence where Element == ByteBuffer, Self: Sendable {
    /// Returns a ``CSVParsingAsyncSequence`` that decodes rows of type `T` from
    /// this `ByteBuffer`-producing sequence.
    ///
    /// `ByteBufferView` (the mapped element type) already conforms to
    /// `RandomAccessCollection<UInt8> & Sendable`, so no bridging is needed.
    ///
    /// ```swift
    /// let rows: some AsyncSequence<MyDTO> = request.body
    ///     .csvParsed(as: MyDTO.self)
    /// ```
    public func csvParsed<T: CSVDecodableDTO>(
        as type: T.Type = T.self,
        lineEnding: UInt8 = UInt8(ascii: "\n")
    ) -> CSVParsingAsyncSequence<AsyncMapSequence<Self, ByteBufferView>, T> {
        CSVParsingAsyncSequence(
            backingSequence: map(\.readableBytesView),
            lineEnding: lineEnding
        )
    }
}
