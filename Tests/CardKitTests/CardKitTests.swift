import XCTest
@testable import CardKit

// Official test card numbers, not real cards.
final class CardKitTests: XCTestCase {

    func testLuhnAcceptsValidNumbers() {
        XCTAssertTrue(Luhn.isValid("4111111111111111"))
        XCTAssertTrue(Luhn.isValid("5555555555554444"))
        XCTAssertTrue(Luhn.isValid("378282246310005"))
    }

    func testLuhnRejectsOneWrongDigit() {
        XCTAssertFalse(Luhn.isValid("4111111111111112"))
    }

    func testCleansSpacesAndDashes() {
        XCTAssertEqual(CardNumber("4111 1111-1111 1111")?.digits, "4111111111111111")
    }

    func testRejectsLettersAndBadLengths() {
        XCTAssertNil(CardNumber("4111abcd11111111"))
        XCTAssertNil(CardNumber("4111"))
        XCTAssertNil(CardNumber(String(repeating: "4", count: 20)))
    }

    func testDetectsNetwork() {
        XCTAssertEqual(CardNumber("4111111111111111")?.network, .visa)
        XCTAssertEqual(CardNumber("5555555555554444")?.network, .mastercard)
        XCTAssertEqual(CardNumber("2223003122003222")?.network, .mastercard)
        XCTAssertEqual(CardNumber("378282246310005")?.network, .amex)
        XCTAssertEqual(CardNumber("6011111111111117")?.network, .unknown)
    }

    func testIsValidChecksLengthForNetwork() {
        XCTAssertTrue(CardNumber("378282246310005")!.isValid)
        // Passes Luhn but Amex numbers must be 15 digits
        XCTAssertFalse(CardNumber("3400000000000000")!.isValid)
    }

    func testMasked() {
        XCTAssertEqual(CardNumber("4111111111111111")?.masked, "•••• 1111")
    }

    func testFormatted() {
        XCTAssertEqual(CardNumber("4111111111111111")?.formatted, "4111 1111 1111 1111")
        XCTAssertEqual(CardNumber("378282246310005")?.formatted, "3782 822463 10005")
    }
}
