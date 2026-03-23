import CSV
import Testing

@Suite("Line Tests")
struct LineTests {
    @Test("Basic comma split")
    func basicSplit() {
        #expect(Line(data: "a,b,c").split() == ["a", "b", "c"])
    }

    @Test("Quoted field preserving interior comma")
    func quotedField() {
        #expect(Line(data: "\"a,b\",c").split() == ["a,b", "c"])
    }

    @Test("Whitespace trimming")
    func whitespace() {
        #expect(Line(data: " a , b , c ").split() == ["a", "b", "c"])
    }

    @Test("Custom separator")
    func customSeparator() {
        #expect(Line(data: "a;b;c").split(separator: ";") == ["a", "b", "c"])
    }

    @Test("Empty fields")
    func emptyFields() {
        #expect(Line(data: "a,,c").split() == ["a", "", "c"])
    }
}
