public enum Category: String, CaseIterable, Sendable {
    case groceries = "Groceries"
    case eatingOut = "Eating out"
    case transport = "Transport"
    case shopping = "Shopping"
    case bills = "Bills"
}

public struct Transaction: Equatable, Sendable {
    public let merchant: String
    public let amount: Pence
    public let category: Category
    public let day: Int

    public init(merchant: String, amount: Pence, category: Category, day: Int) {
        self.merchant = merchant
        self.amount = amount
        self.category = category
        self.day = day
    }
}

public struct Pot: Equatable, Sendable {
    public let name: String
    public let goal: Pence
    public internal(set) var balance: Pence

    public init(name: String, goal: Pence, balance: Pence = 0) {
        self.name = name
        self.goal = goal
        self.balance = balance
    }

    /// 0.0 to 1.0, capped at 1 once the goal is reached.
    public var progress: Double {
        guard goal > 0 else { return 0 }
        return min(1, Double(balance) / Double(goal))
    }
}
