import XCTest
@testable import Pots

final class SavingRuleTests: XCTestCase {
    func testRoundUpToNearestPound() {
        XCTAssertEqual(SavingRule.roundUp(toNearest: 100).saving(for: 340), 60)
    }

    func testExactPoundSavesNothing() {
        XCTAssertEqual(SavingRule.roundUp(toNearest: 100).saving(for: 400), 0)
    }

    func testBoostMultiplies() {
        XCTAssertEqual(SavingRule.roundUpMultiplied(toNearest: 100, times: 2).saving(for: 340), 120)
    }

    func testFixed() {
        XCTAssertEqual(SavingRule.fixed(50).saving(for: 999), 50)
    }
}

final class MoneyTests: XCTestCase {
    func testFormat() {
        XCTAssertEqual(Money.format(340), "£3.40")
        XCTAssertEqual(Money.format(5), "£0.05")
        XCTAssertEqual(Money.format(-1_250), "-£12.50")
    }
}

final class GuardrailTests: XCTestCase {
    let policy = GuardrailPolicy(autoApproveLimit: 100, safetyBuffer: 5_000, highRiskTransaction: 50_000)

    func coffee(_ amount: Pence) -> Transaction {
        Transaction(merchant: "Cafe", amount: amount, category: .eatingOut, day: 1)
    }

    func testSmallSavingIsAutomatic() {
        XCTAssertEqual(policy.decide(saving: 60, transaction: coffee(340), balanceAfterSpend: 10_000), .autoApprove)
    }

    func testOverLimitAsksUser() {
        if case .askUser = policy.decide(saving: 150, transaction: coffee(340), balanceAfterSpend: 10_000) {} else {
            XCTFail("Expected askUser")
        }
    }

    func testLowBalancePauses() {
        if case .pause = policy.decide(saving: 60, transaction: coffee(340), balanceAfterSpend: 5_010) {} else {
            XCTFail("Expected pause")
        }
    }

    func testLargePurchaseGoesToHumanEvenWithHighBalance() {
        if case .escalateToHuman = policy.decide(saving: 10, transaction: coffee(60_000), balanceAfterSpend: 1_000_000) {} else {
            XCTFail("Expected escalateToHuman")
        }
    }
}

final class WalletTests: XCTestCase {
    func makeWallet(balance: Pence = 100_000) -> Wallet {
        Wallet(balance: balance,
               pots: [Pot(name: "Holiday", goal: 10_000)],
               activePot: "Holiday",
               rule: .roundUp(toNearest: 100),
               policy: GuardrailPolicy(autoApproveLimit: 50, safetyBuffer: 5_000, highRiskTransaction: 50_000),
               budgets: [.eatingOut: 1_000])
    }

    func testAutoSaveMovesMoneyIntoPot() {
        var wallet = makeWallet()
        _ = wallet.process(Transaction(merchant: "Cafe", amount: 380, category: .groceries, day: 1))
        XCTAssertEqual(wallet.pots[0].balance, 20)
        XCTAssertEqual(wallet.balance, 100_000 - 380 - 20)
    }

    func testBiggerSavingWaitsThenApproves() {
        var wallet = makeWallet()
        let result = wallet.process(Transaction(merchant: "Shop", amount: 310, category: .shopping, day: 1))
        guard case .waitingForYou(let item) = result.outcome else { return XCTFail("Expected waitingForYou") }
        XCTAssertEqual(wallet.pots[0].balance, 0)
        XCTAssertTrue(wallet.approve(pendingID: item.id, day: 1))
        XCTAssertEqual(wallet.pots[0].balance, 90)
        XCTAssertTrue(wallet.pending.isEmpty)
    }

    func testDeclineRemovesPending() {
        var wallet = makeWallet()
        let result = wallet.process(Transaction(merchant: "Shop", amount: 310, category: .shopping, day: 1))
        guard case .waitingForYou(let item) = result.outcome else { return XCTFail("Expected waitingForYou") }
        XCTAssertTrue(wallet.decline(pendingID: item.id, day: 1))
        XCTAssertEqual(wallet.pots[0].balance, 0)
    }

    func testNothingSavedWhenBalanceIsLow() {
        var wallet = makeWallet(balance: 5_100)
        let result = wallet.process(Transaction(merchant: "Cafe", amount: 380, category: .groceries, day: 1))
        if case .paused = result.outcome {} else { XCTFail("Expected paused") }
        XCTAssertEqual(wallet.pots[0].balance, 0)
    }

    func testBudgetWarnsOnceThenOver() {
        var wallet = makeWallet()
        let first = wallet.process(Transaction(merchant: "A", amount: 850, category: .eatingOut, day: 1))
        XCTAssertEqual(first.alerts.map(\.level), [.warning])
        let second = wallet.process(Transaction(merchant: "B", amount: 50, category: .eatingOut, day: 1))
        XCTAssertTrue(second.alerts.isEmpty)
        let third = wallet.process(Transaction(merchant: "C", amount: 200, category: .eatingOut, day: 2))
        XCTAssertEqual(third.alerts.map(\.level), [.over])
    }

    func testEveryDecisionIsLogged() {
        var wallet = makeWallet()
        _ = wallet.process(Transaction(merchant: "Cafe", amount: 380, category: .groceries, day: 1))
        _ = wallet.process(Transaction(merchant: "Laptop", amount: 60_050, category: .shopping, day: 2))
        XCTAssertEqual(wallet.auditLog.count, 2)
        XCTAssertTrue(wallet.auditLog[1].message.contains("human"))
    }
}
