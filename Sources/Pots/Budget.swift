/// Proactive budgeting alert: warns at 80% of a category budget, then again when it is spent.
public struct BudgetAlert: Equatable, Sendable {
    public enum Level: Equatable, Sendable {
        case warning
        case over
    }

    public let category: Category
    public let spent: Pence
    public let limit: Pence
    public let level: Level

    public var message: String {
        switch level {
        case .warning:
            let percent = limit > 0 ? spent * 100 / limit : 0
            return "Heads up: you've used \(percent)% of your \(category.rawValue) budget (\(Money.format(spent)) of \(Money.format(limit)))"
        case .over:
            return "You're over your \(category.rawValue) budget: \(Money.format(spent)) of \(Money.format(limit))"
        }
    }
}
