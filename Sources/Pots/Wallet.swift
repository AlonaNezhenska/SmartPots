public struct PendingSaving: Equatable, Sendable {
    public let id: Int
    public let amount: Pence
    public let potName: String
    public let transaction: Transaction
    public let reason: String
}

public enum Outcome: Equatable, Sendable {
    case saved(Pence, pot: String, explanation: String)
    case waitingForYou(PendingSaving)
    case paused(reason: String)
    case sentToHuman(reason: String)
    case nothingToSave
}

public struct ProcessResult: Equatable, Sendable {
    public let outcome: Outcome
    public let alerts: [BudgetAlert]
}

/// Every automatic action is written down with its reason, so the user
/// (or an adviser) can always see what happened and why.
public struct AuditEntry: Equatable, Sendable {
    public let day: Int
    public let message: String
}

public struct Wallet: Sendable {
    public private(set) var balance: Pence
    public private(set) var pots: [Pot]
    public private(set) var pending: [PendingSaving] = []
    public private(set) var auditLog: [AuditEntry] = []
    public private(set) var spentByCategory: [Category: Pence] = [:]

    public var activePot: String
    public var rule: SavingRule
    public var policy: GuardrailPolicy
    public var budgets: [Category: Pence]

    private var nextPendingID = 1
    private var alertedLevels: [Category: BudgetAlert.Level] = [:]

    public init(balance: Pence,
                pots: [Pot],
                activePot: String,
                rule: SavingRule = .roundUp(toNearest: 100),
                policy: GuardrailPolicy = GuardrailPolicy(),
                budgets: [Category: Pence] = [:]) {
        self.balance = balance
        self.pots = pots
        self.activePot = activePot
        self.rule = rule
        self.policy = policy
        self.budgets = budgets
    }

    // MARK: Paying

    public mutating func process(_ transaction: Transaction) -> ProcessResult {
        balance -= transaction.amount
        spentByCategory[transaction.category, default: 0] += transaction.amount
        let alerts = checkBudget(for: transaction.category)

        let saving = rule.saving(for: transaction.amount)
        guard saving > 0 else {
            log(transaction.day, "\(transaction.merchant) \(Money.format(transaction.amount)): nothing to round up")
            return ProcessResult(outcome: .nothingToSave, alerts: alerts)
        }

        let explanation = explain(saving, for: transaction)
        let outcome: Outcome

        switch policy.decide(saving: saving, transaction: transaction, balanceAfterSpend: balance) {
        case .autoApprove:
            move(saving, to: activePot)
            log(transaction.day, "Auto-saved \(Money.format(saving)) to \(activePot). \(explanation)")
            outcome = .saved(saving, pot: activePot, explanation: explanation)

        case .askUser(let reason):
            let item = PendingSaving(id: nextPendingID, amount: saving, potName: activePot,
                                     transaction: transaction, reason: reason)
            nextPendingID += 1
            pending.append(item)
            log(transaction.day, "Asked you to approve \(Money.format(saving)): \(reason)")
            outcome = .waitingForYou(item)

        case .pause(let reason):
            log(transaction.day, "Paused saving on \(transaction.merchant): \(reason)")
            outcome = .paused(reason: reason)

        case .escalateToHuman(let reason):
            log(transaction.day, "Escalated to a human adviser: \(reason)")
            outcome = .sentToHuman(reason: reason)
        }

        return ProcessResult(outcome: outcome, alerts: alerts)
    }

    // MARK: The user stays in control

    /// Returns false if the saving no longer exists or would now break the safety buffer.
    @discardableResult
    public mutating func approve(pendingID: Int, day: Int) -> Bool {
        guard let index = pending.firstIndex(where: { $0.id == pendingID }) else { return false }
        let item = pending[index]
        guard balance - item.amount >= policy.safetyBuffer else {
            log(day, "Couldn't approve \(Money.format(item.amount)): your balance is now too close to your safety buffer")
            return false
        }
        pending.remove(at: index)
        move(item.amount, to: item.potName)
        log(day, "You approved \(Money.format(item.amount)) to \(item.potName)")
        return true
    }

    @discardableResult
    public mutating func decline(pendingID: Int, day: Int) -> Bool {
        guard let index = pending.firstIndex(where: { $0.id == pendingID }) else { return false }
        let item = pending.remove(at: index)
        log(day, "You declined \(Money.format(item.amount)) for \(item.transaction.merchant)")
        return true
    }

    // MARK: Helpers

    private mutating func move(_ amount: Pence, to potName: String) {
        guard let index = pots.firstIndex(where: { $0.name == potName }) else { return }
        balance -= amount
        pots[index].balance += amount
    }

    private mutating func log(_ day: Int, _ message: String) {
        auditLog.append(AuditEntry(day: day, message: message))
    }

    private func explain(_ saving: Pence, for transaction: Transaction) -> String {
        switch rule {
        case .roundUp:
            return "Rounded \(Money.format(transaction.amount)) at \(transaction.merchant) up to \(Money.format(transaction.amount + saving))"
        case .roundUpMultiplied(_, let times):
            let base = times > 0 ? saving / times : 0
            return "Rounded \(Money.format(transaction.amount)) at \(transaction.merchant) up by \(Money.format(base)), boosted \(times)x"
        case .fixed:
            return "Your fixed \(Money.format(saving)) saving per purchase"
        }
    }

    private mutating func checkBudget(for category: Category) -> [BudgetAlert] {
        guard let limit = budgets[category], limit > 0 else { return [] }
        let spent = spentByCategory[category] ?? 0

        let level: BudgetAlert.Level?
        if spent >= limit {
            level = .over
        } else if spent * 100 >= limit * 80 {
            level = .warning
        } else {
            level = nil
        }

        // Alert once per level, never repeat or step back down.
        guard let level, alertedLevels[category] != level, alertedLevels[category] != .over else { return [] }
        alertedLevels[category] = level
        return [BudgetAlert(category: category, spent: spent, limit: limit, level: level)]
    }
}
