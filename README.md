# SmartPots

A Swift digital wallet engine for automatic micro-savings, based on my research internship on AI in digital banking (The Scarlet Project, Heriot-Watt University).

## Why it works this way
In our user research (24 participants), people trusted human advisers more than chatbots, and almost 85% did not want AI in their banking at all. So SmartPots uses no AI. It uses simple rules the user picks, explains every automatic move, and hands control back to the user or a person whenever money is at risk.

## Features
- **Round-up pots:** every purchase is rounded up (with an optional boost) and the difference goes into a savings pot
- **Human in the loop guardrails**
  - Small savings happen automatically
  - Savings over the user's limit wait for their approval
  - Saving pauses if it would take the balance below a safety buffer
  - Unusually large purchases are escalated to a human adviser and never automated
- **Proactive budget alerts** at 80% and 100% of a category budget
- **Audit log** recording every decision and its reason
- **CardKit:** card number validation (Luhn), network detection and Wallet-style masking
- XCTest unit tests, built and tested on macOS and Linux with GitHub Actions

## See it as an iPhone app
Open `docs/preview.html` in any browser for an interactive iPhone-style preview. It runs the same rules as the Swift engine on the demo week: tap **Pay** to make each purchase, approve or decline savings, and check the pots, budgets and audit log. It is a design preview only; a real iPhone app would be built with SwiftUI on a Mac.

## Run it
1. Install Swift from https://www.swift.org/install and the Swift extension for VS Code.
2. `swift test` runs the tests.
3. `swift run wallet-demo` simulates a week of spending.

Money is stored as whole pence (Int), never as decimals, to avoid rounding errors.
