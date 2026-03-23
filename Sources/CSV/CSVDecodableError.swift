@nonexhaustive public enum CSVDecodableError: Error, Sendable {
    case invalidValue(String)
    case invalidNumberOfElements(Int, expected: Int)
    case emptyRow
}
