/// The Luhn checksum: the check every bank card number has to pass.
/// Starting from the right, double every second digit (subtract 9 if it goes over 9),
/// add everything up, and the total must be divisible by 10.
public enum Luhn {
    public static func isValid(_ digits: String) -> Bool {
        let numbers = digits.compactMap { $0.wholeNumberValue }
        guard numbers.count == digits.count, numbers.count >= 2 else { return false }

        var sum = 0
        for (index, digit) in numbers.reversed().enumerated() {
            if index % 2 == 1 {
                let doubled = digit * 2
                sum += doubled > 9 ? doubled - 9 : doubled
            } else {
                sum += digit
            }
        }
        return sum % 10 == 0
    }
}
