import CardKit
import Pots

// A week of spending on one card, showing what the wallet does with each purchase.

let card = CardNumber("4111 1111 1111 1111")!
print("SmartPots wallet")
print("Paying with \(card.network.rawValue) \(card.masked) (\(card.isValid ? "valid" : "invalid") card)\n")

var wallet = Wallet(
    balance: 120_000,
    pots: [Pot(name: "Holiday", goal: 50_000), Pot(name: "Emergency", goal: 100_000)],
    activePot: "Holiday",
    rule: .roundUpMultiplied(toNearest: 100, times: 2),
    policy: GuardrailPolicy(autoApproveLimit: 150, safetyBuffer: 5_000, highRiskTransaction: 50_000),
    budgets: [.eatingOut: 2_500, .groceries: 20_000]
)

func show(_ t: Transaction, _ result: ProcessResult) {
    print("Day \(t.day)  \(t.merchant)  \(Money.format(t.amount))")
    switch result.outcome {
    case .saved(let amount, let pot, let explanation):
        print("   [AUTO]   Saved \(Money.format(amount)) to \(pot). \(explanation)")
    case .waitingForYou(let item):
        print("   [ASK]    Approve \(Money.format(item.amount))? \(item.reason)")
    case .paused(let reason):
        print("   [PAUSE]  \(reason)")
    case .sentToHuman(let reason):
        print("   [HUMAN]  \(reason)")
    case .nothingToSave:
        print("   [-]      Nothing to round up")
    }
    for alert in result.alerts {
        print("   [BUDGET] \(alert.message)")
    }
}

let week: [Transaction] = [
    Transaction(merchant: "Pret", amount: 340, category: .eatingOut, day: 1),
    Transaction(merchant: "Tesco", amount: 2_315, category: .groceries, day: 1),
    Transaction(merchant: "TfL", amount: 280, category: .transport, day: 2),
    Transaction(merchant: "Deliveroo", amount: 1_890, category: .eatingOut, day: 3),
    Transaction(merchant: "Apple Store", amount: 64_950, category: .shopping, day: 4),
    Transaction(merchant: "Rent", amount: 45_050, category: .bills, day: 5),
    Transaction(merchant: "Wagamama", amount: 1_260, category: .eatingOut, day: 6)
]

for (index, transaction) in week.enumerated() {
    show(transaction, wallet.process(transaction))

    // After day 2 the user opens the app and approves the waiting saving.
    if index == 2, let item = wallet.pending.first {
        let approved = wallet.approve(pendingID: item.id, day: 2)
        print("   [YOU]    \(approved ? "Approved" : "Couldn't approve") \(Money.format(item.amount)) from \(item.transaction.merchant)")
    }
}

print("\nBalance: \(Money.format(wallet.balance))")
for pot in wallet.pots {
    print("\(pot.name) pot: \(Money.format(pot.balance)) of \(Money.format(pot.goal)) (\(Int(pot.progress * 100))%)")
}

print("\nAudit log")
for entry in wallet.auditLog {
    print("Day \(entry.day): \(entry.message)")
}
