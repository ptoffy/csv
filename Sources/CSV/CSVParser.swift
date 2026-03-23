package struct CSVParser: Sendable {
    enum State: Sendable {
        case parsing([UInt8])
        case finished
    }

    let lineEnding: UInt8
    var state: State = .parsing([])

    init(lineEnding: UInt8 = UInt8(ascii: "\n")) {
        self.lineEnding = lineEnding
    }

    enum ReadResult: Sendable, Equatable {
        case line(Line)
        case needMoreData
        case eof
    }

    package mutating func append<C: Collection<UInt8>>(bytes: C) {
        switch state {
        case .parsing(var buffer):
            buffer.append(contentsOf: bytes)
            state = .parsing(buffer)
        case .finished:
            break
        }
    }

    mutating func append(span: borrowing Span<UInt8>) {
        switch state {
        case .parsing(var buffer):
            span.withUnsafeBufferPointer { ptr in
                buffer.append(contentsOf: ptr)
            }
            state = .parsing(buffer)
        case .finished:
            break
        }
    }

    mutating func next() -> ReadResult {
        switch state {
        case .parsing(let buffer) where buffer.isEmpty:
            return .needMoreData
        case .parsing(let buffer):
            return nextLine(from: buffer)
        case .finished:
            return .eof
        }
    }

    private mutating func nextLine(from buffer: [UInt8]) -> ReadResult {
        switch buffer.eolIndex(eolIndicator: lineEnding) {
        case .success(let eolIndex):
            let data = buffer[...eolIndex]
            state = .parsing([UInt8](buffer[(eolIndex + 1)...]))
            return .line(Line(data: String(decoding: data, as: UTF8.self)))
        case .needMoreData:
            return .needMoreData
        }
    }
}

extension [UInt8] {
    enum EOLIndexResult {
        case success(eolIndex: Int)
        case needMoreData
    }

    func eolIndex(eolIndicator: UInt8) -> EOLIndexResult {
        var isInsideQuotes = false
        var i = 0
        while i < count {
            if self[i] == 34 {  // '"'
                isInsideQuotes.toggle()
            }
            if self[i] == eolIndicator, !isInsideQuotes {
                return .success(eolIndex: i)
            }
            i += 1
        }
        return .needMoreData
    }
}

extension CSVParser {
    public enum Error: Swift.Error, Sendable {
        case unexpectedEndOfFile
    }
}
