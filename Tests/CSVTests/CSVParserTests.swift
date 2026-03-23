import Testing

@testable import CSV

@Suite("CSVParser")
struct CSVParserTests {
    @Test("Parses a simple two-row CSV")
    func simpleCSV() {
        var parser = CSVParser()
        parser.append(bytes: "name,age\nAlice,30\nBob,25\n".utf8)

        guard case .line(let h) = parser.next() else {
            Issue.record("expected header")
            return
        }
        #expect(h.split() == ["name", "age"])

        guard case .line(let r1) = parser.next() else {
            Issue.record("expected row 1")
            return
        }
        #expect(r1.split() == ["Alice", "30"])

        guard case .line(let r2) = parser.next() else {
            Issue.record("expected row 2")
            return
        }
        #expect(r2.split() == ["Bob", "25"])

        #expect(parser.next() == .needMoreData)
    }

    @Test("Handles CRLF line endings")
    func crlfLineEndings() {
        var parser = CSVParser()
        parser.append(bytes: "a,b\r\n1,2\r\n".utf8)

        guard case .line(let h) = parser.next() else {
            Issue.record("expected header")
            return
        }
        #expect(h.split() == ["a", "b"])

        guard case .line(let r) = parser.next() else {
            Issue.record("expected row")
            return
        }
        #expect(r.split() == ["1", "2"])
    }

    @Test("Quoted field containing a comma")
    func quotedComma() {
        var parser = CSVParser()
        parser.append(bytes: "\"London, UK\",42\n".utf8)

        guard case .line(let line) = parser.next() else {
            Issue.record("expected line")
            return
        }
        #expect(line.split() == ["London, UK", "42"])
    }

    @Test("Quoted field spanning a newline does not split early")
    func quotedNewline() {
        var parser = CSVParser()
        parser.append(bytes: "\"line1\nline2\",value\n".utf8)

        // The \n inside quotes must NOT be treated as a row separator.
        guard case .line(let line) = parser.next() else {
            Issue.record("expected line")
            return
        }
        #expect(line.split() == ["line1\nline2", "value"])
    }

    @Test("Handles chunked delivery of bytes")
    func chunkedInput() {
        var parser = CSVParser()

        parser.append(bytes: "a,b".utf8)
        #expect(parser.next() == .needMoreData)

        parser.append(bytes: ",c\n1,2,3\n".utf8)

        guard case .line(let h) = parser.next() else {
            Issue.record("expected header")
            return
        }
        #expect(h.split() == ["a", "b", "c"])

        guard case .line(let r) = parser.next() else {
            Issue.record("expected row")
            return
        }
        #expect(r.split() == ["1", "2", "3"])
    }

    @Test("state.parsing exposes the unterminated final line")
    func stateParsingForFinalLine() {
        var parser = CSVParser()
        parser.append(bytes: "header\n1,2,3".utf8)

        guard case .line = parser.next() else {
            Issue.record("expected header")
            return
        }
        #expect(parser.next() == .needMoreData)
        guard case .parsing(let remaining) = parser.state else {
            Issue.record("expected .parsing state")
            return
        }
        #expect(String(decoding: remaining, as: UTF8.self) == "1,2,3")
    }

    @Test("state is .parsing with empty buffer after all lines are consumed")
    func stateAfterConsumption() {
        var parser = CSVParser()
        parser.append(bytes: "a\n".utf8)
        _ = parser.next()  // consume the line
        guard case .parsing(let remaining) = parser.state else {
            Issue.record("expected .parsing state")
            return
        }
        #expect(remaining.isEmpty)
        #expect(parser.next() == .needMoreData)
    }
}
