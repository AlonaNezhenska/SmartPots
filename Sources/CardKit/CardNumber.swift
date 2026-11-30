public enum CardNetwork: String, CaseIterable, Sendable {
    case visa = "Visa"
    case mastercard = "Mastercard"
    case amex = "American Express"
    case unknown = "Unknown"

    /// Card number lengths each network issues.
    var validLengths: Set<Int> {
        switch self {
        case .visa: return [13, 16, 19]
        case .mastercard: return [16]
        case .amex: return [15]
        case .unknown: return Set(12...19)
        }
    }
}

public struct CardNumber: Equatable, Sendable {
    /// Digits only, with spaces and dashes removed.
    public let digits: String

    /// Returns nil if the input contains anything other than digits, spaces or dashes,
    /// or if it is not 12 to 19 digits long.
    public init?(_ raw: String) {
        let cleaned = raw.filter { $0 != " " && $0 != "-" }
        guard (12...19).contains(cleaned.count),
              cleaned.allSatisfy({ $0.isASCII && $0.isNumber }) else { return nil }
        digits = cleaned
    }

    /// Which network issued the card, worked out from its first digits (the IIN range).
    public var network: CardNetwork {
        let firstTwo = Int(digits.prefix(2)) ?? 0
        let firstFour = Int(digits.prefix(4)) ?? 0

        if digits.hasPrefix("4") { return .visa }
        if (51...55).contains(firstTwo) || (2221...2720).contains(firstFour) { return .mastercard }
        if firstTwo == 34 || firstTwo == 37 { return .amex }
        return .unknown
    }

    /// True if the checksum passes and the length matches the network.
    public var isValid: Bool {
        Luhn.isValid(digits) && network.validLengths.contains(digits.count)
    }

    /// Shows only the last four digits, like Wallet does: "•••• 1111".
    public var masked: String {
        "•••• " + digits.suffix(4)
    }

    /// Groups digits the way they are printed on the card.
    /// Amex uses 4-6-5, everything else uses groups of 4.
    public var formatted: String {
        let groupSizes = network == .amex
            ? [4, 6, 5]
            : Array(repeating: 4, count: (digits.count + 3) / 4)

        var groups: [String] = []
        var start = digits.startIndex
        for size in groupSizes where start < digits.endIndex {
            let end = digits.index(start, offsetBy: size, limitedBy: digits.endIndex) ?? digits.endIndex
            groups.append(String(digits[start..<end]))
            start = end
        }
        return groups.joined(separator: " ")
    }
}
