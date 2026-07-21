# budgetmon

Track your expenses and understand where your money is going, your way.

## What it does

budgetmon helps you stay on top of your spending with the flexibility to model your finances however fits your life:

- **Flexible budgeting** — set a monthly budget, or skip the cap entirely and just track spend.
- **Recurring fixed expenses** — configure recurring items like rent, subscriptions, or utilities on a weekly, fortnightly, or monthly cadence so they're accounted for automatically.
- **Easy expense entry** — add expenses manually through a simple interface.

Planned features on the roadmap include spend insights, receipt import, and charts — see [Roadmap](#roadmap).

## Goal

Give you a clear picture of your finances without forcing you into a single budgeting style — whether you're a strict monthly-budget person or just want to observe your patterns.

## Architecture

budgetmon is offline-first and local-only. The app is fully functional with no account and no network connection — your financial data lives on your device, not on a server. This is both a design principle and a privacy guarantee: nothing leaves your phone unless you explicitly opt into a future sharing feature.

### Core principles

- **Local database is the source of truth.** Every action writes to on-device storage first and the UI updates instantly — no spinners waiting on a network.
- **Private by default.** No sign-up, no cloud, no tracking for the core experience.
- **Forward-compatible.** Records are structured so that future opt-in cloud features can be layered on without reshaping or migrating existing data.

### Tech stack

- **Flutter** — single codebase for iOS and Android.
- **Isar** — fast, type-safe local NoSQL database with an embedded engine. Collections are defined as annotated Dart classes and queried with a generated, compile-time-checked query API. Indexed fields on `occurredAt` and `periodStart` keep the date-range filters behind every aggregation fast, and Isar's `watch` streams let the UI update automatically as data changes.
- **intl** — currency and date formatting (essential for a finance app across locales).
- **path_provider** — resolves the on-device directory where the Isar database lives.
- **uuid** — device-generated unique identifiers, available for records that need portable, collision-free IDs.

### Data model

- Amounts are stored as integer cents, not floats, to avoid rounding errors in financial math.
- Currency is stored per-record (ISO 4217 code) so historical entries keep their original currency even if the user's default changes.
- Budgets have a nullable cap — a `null` limit means "track only, no budget," which is what makes the flexible budgeting feature work with no special-casing.
- Recurring fixed expenses are embedded on their parent budget (`BudgetItem`) rather than stored as a separate collection, since a recurrence rule has no meaning outside its budget.
- Expenses are decoupled from budgets by design: an expense isn't linked to a budget, it simply falls inside one, and attribution is derived at query time by matching its date against a budget's period.
- Records carry an `updatedAt` timestamp and use soft deletes (a `deleted` flag rather than row removal), so history stays consistent and the data is ready for future sync.

### Key subsystems

- **Recurring engine** — recurring fixed expenses (rent, subscriptions, utilities) are modeled as recurrence rules with a cadence (weekly / fortnightly / monthly) and are designed to materialize into concrete expense entries on schedule, so they're accounted for without manual re-entry. The schema carries a `lastMaterializedAt` cursor per rule so a rule is never materialized twice.

## Roadmap

These features are planned and not part of the current build:

- **Receipt import** — read stored receipt images via on-device OCR (e.g. ML Kit text recognition) to extract amount and merchant, pre-filling an expense for the user to confirm. The `receiptPath` / `merchant` fields and the `receipt` expense source are already reserved in the schema. Keeping OCR on-device preserves the offline-first and privacy guarantees.
- **Spend insights** — aggregation queries that surface spending patterns and flag categories where spend looks unnecessary or unusually high.
- **Visualizations** — graphs and charts that show where your money is going at a glance.
- **Cloud & sharing** — shared budgeting as a premium feature. When introduced, it will sync only shared budgets to a backend (Supabase), leaving personal data local. The current data model — per-record timestamps, soft deletes, and budget/expense decoupling — is already shaped to support this additively, so enabling it will not require migrating or rewriting existing local data.
