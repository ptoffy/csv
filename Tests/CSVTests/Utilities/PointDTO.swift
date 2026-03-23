import CSV

struct PointDTO: CSVDecodableDTO {
    let x: Int
    let y: Int

    init(elements: [String]) throws {
        guard elements.count == 2 else {
            throw CSVDecodableError.invalidNumberOfElements(elements.count, expected: 2)
        }
        guard let x = Int(elements[0]), let y = Int(elements[1]) else {
            throw CSVDecodableError.invalidValue("Non-integer coordinate(s)")
        }
        self.x = x
        self.y = y
    }
}
