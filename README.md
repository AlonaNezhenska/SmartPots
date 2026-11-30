# SmartPots

A Swift digital wallet engine for automatic micro-savings. I built it from my research internship on AI in digital banking (The Scarlet Project, Heriot-Watt University).

**[▶ Try the iPhone preview in your browser](https://alonanezhenska.github.io/SmartPots/)**: no install, works on a phone or a laptop.

[![SmartPots preview: an iPhone-style wallet next to a summary of what's built](docs/images/preview.png)](https://alonanezhenska.github.io/SmartPots/)

## Why it works this way
In our user research (24 participants), people trusted human advisers more than chatbots, and almost 85% did not want AI in their banking at all. So SmartPots uses no AI. It uses simple rules the user picks, explains every automatic move, and hands control back to the user or a person whenever money is at risk.

## What it does
Every card payment is rounded up to the next pound, and the difference goes into a savings pot. Before any money moves, the engine checks it against the user's guardrails, so every saving goes one of four ways:

| | What happens | When |
|---|---|---|
| **Saved** | Moves to the pot automatically | Small and safe (up to £1.50) |
| **Approve?** | Waits for the user to approve or decline | Over their auto-save limit |
| **Paused** | Nothing moves | It would take the balance below the £50 safety buffer |
| **Adviser** | Goes to a person, never to automation | Purchases of £500 or more |

<p align="center">
  <img src="docs/images/phone-activity.png" width="260" alt="Activity tab: a large Apple Store purchase is sent to an adviser, a Deliveroo round-up is saved automatically">
  <img src="docs/images/phone-pots.png" width="260" alt="Pots tab: Holiday and Emergency pots with progress bars, and an Eating out budget that has gone over">
  <img src="docs/images/phone-log.png" width="260" alt="Audit log tab: every decision with the day and the reason">
</p>
<p align="center"><sub>Activity · Pots and budgets · Audit log</sub></p>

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
**[Open the preview](https://alonanezhenska.github.io/SmartPots/)** in any browser. It runs the same rules as the Swift engine on the demo week: tap **Pay** to make each purchase, approve or decline savings, and check the pots, budgets and audit log. Tap **Start week again** to reset.

You can also open [`docs/preview.html`](docs/preview.html) straight from your computer after cloning the repo. It is one file with no dependencies.

It is a design preview only. A real iPhone app would be built with SwiftUI on a Mac.

## Run it
1. Install Swift from https://www.swift.org/install and the Swift extension for VS Code.
2. `swift test` runs the tests.
3. `swift run wallet-demo` simulates a week of spending.

Money is stored as whole pence (Int), never as decimals, to avoid rounding errors.
