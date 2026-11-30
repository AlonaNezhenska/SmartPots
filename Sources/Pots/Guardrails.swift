/// Human in the loop: what the automation is allowed to do on its own,
/// and when it must stop and hand over to a person.
public enum Decision: Equatable, Sendable {
    /// Small and safe: save automatically.
    case autoApprove
    /// Bigger than the user's limit: ask them first.
    case askUser(reason: String)
    /// Would leave the user short: do nothing.
    case pause(reason: String)
    /// Unusual or high risk: automation stops and a person reviews it.
    case escalateToHuman(reason: String)
}

public struct GuardrailPolicy: Sendable {
    /// Savings up to this amount happen without asking.
    public var autoApproveLimit: Pence
    /// Never let saving take the main balance below this.
    public var safetyBuffer: Pence
    /// Purchases this large always go to a person, never to automation.
    public var highRiskTransaction: Pence

    public init(autoApproveLimit: Pence = 100,
                safetyBuffer: Pence = 5_000,
                highRiskTransaction: Pence = 50_000) {
        self.autoApproveLimit = autoApproveLimit
        self.safetyBuffer = safetyBuffer
        self.highRiskTransaction = highRiskTransaction
    }

    /// Checks run from most to least serious, so a risky purchase is never auto-saved.
    public func decide(saving: Pence, transaction: Transaction, balanceAfterSpend: Pence) -> Decision {
        if transaction.amount >= highRiskTransaction {
            return .escalateToHuman(reason: "\(Money.format(transaction.amount)) at \(transaction.merchant) is unusually large, so a person reviews it instead of the automation")
        }
        if balanceAfterSpend - saving < safetyBuffer {
            return .pause(reason: "Saving would take your balance below your \(Money.format(safetyBuffer)) safety buffer")
        }
        if saving > autoApproveLimit {
            return .askUser(reason: "\(Money.format(saving)) is over your \(Money.format(autoApproveLimit)) auto-save limit")
        }
        return .autoApprove
    }
}
