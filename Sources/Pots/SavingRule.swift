/// How much to put aside for each purchase. Simple, predictable rules the user picks:
/// no AI deciding for them.
public enum SavingRule: Equatable, Sendable {
    /// £3.40 rounded up to the nearest £1 saves 60p.
    case roundUp(toNearest: Pence)
    /// Same as roundUp, then multiplied (a "2x boost" saves £1.20 on £3.40).
    case roundUpMultiplied(toNearest: Pence, times: Int)
    /// The same amount every time.
    case fixed(Pence)

    public func saving(for amount: Pence) -> Pence {
        switch self {
        case .roundUp(let step):
            return Self.gapToNext(amount, step: step)
        case .roundUpMultiplied(let step, let times):
            return Self.gapToNext(amount, step: step) * max(times, 0)
        case .fixed(let pence):
            return max(pence, 0)
        }
    }

    static func gapToNext(_ amount: Pence, step: Pence) -> Pence {
        guard step > 0, amount > 0 else { return 0 }
        let remainder = amount % step
        return remainder == 0 ? 0 : step - remainder
    }
}
