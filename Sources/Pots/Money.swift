/// Money is stored as whole pence (Int) so there are no floating point rounding errors.
/// Banks do the same: £3.40 is stored as 340.
public typealias Pence = Int

public enum Money {
    public static func format(_ pence: Pence) -> String {
        let sign = pence < 0 ? "-" : ""
        let value = abs(pence)
        let pounds = value / 100
        let remainder = value % 100
        let penceText = remainder < 10 ? "0\(remainder)" : "\(remainder)"
        return "\(sign)£\(pounds).\(penceText)"
    }
}
