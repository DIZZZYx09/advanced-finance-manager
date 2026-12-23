<div align="center">

# Advanced Personal Finance Manager

An offline-first, premium fintech personal finance application built with **Flutter**, **Riverpod**, and **SQLite**.

[![Flutter](https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white)](https://dart.dev)
[![Riverpod](https://img.shields.io/badge/State-Riverpod-0D9488?style=for-the-badge)](https://riverpod.dev)
[![SQLite](https://img.shields.io/badge/SQLite-003B57?style=for-the-badge&logo=sqlite&logoColor=white)](https://www.sqlite.org)
[![Tests](https://img.shields.io/badge/Tests-11%20Passing-16A34A?style=for-the-badge)](#testing--static-analysis)
[![Platform](https://img.shields.io/badge/Platform-Android-3DDC84?style=for-the-badge&logo=android&logoColor=white)](https://www.android.com)

</div>

---

## Screenshots

| Dashboard (Light) | Dashboard (Dark) | Transactions |
| :---: | :---: | :---: |
| <img src="docs/screenshots/dashboard_light.png" width="240" alt="Dashboard Light Mode" /> | <img src="docs/screenshots/dashboard_dark.png" width="240" alt="Dashboard Dark Mode" /> | <img src="docs/screenshots/transactions.png" width="240" alt="Transactions Ledger" /> |

| Budgets | Savings Goals | Reports & Charts |
| :---: | :---: | :---: |
| <img src="docs/screenshots/budgets.png" width="240" alt="Budgets Screen" /> | <img src="docs/screenshots/savings.png" width="240" alt="Savings Goals Screen" /> | <img src="docs/screenshots/reports.png" width="240" alt="Reports Screen" /> |

---

## Key Features

- **Executive Dashboard:** Slate-to-teal gradient hero card with custom vector wave art (`HeroWavePainter`), rolling balance counter (`AnimatedAmountText`), **hide/show balance eye toggle**, `+X% saved` badge, 4 circular Quick Action shortcuts, and an urgent **Budget Health** preview.
- **Date-Grouped Transactions Ledger:** Full income/expense CRUD grouped under date headers (`Today`, `Yesterday`, etc.) with **daily net totals**, search, type pills, consolidated **Filter & Sort** modal (`Newest` / `Oldest` / `Highest amount` + category), **Date Range** picker, and tap-to-expand inline `Edit` / `Delete` actions.
- **Recurring Transactions Engine:** Schedule daily, weekly, monthly, or yearly rules with an **idempotent SQLite catch-up generator** that safely inserts missed occurrences without ever creating duplicates, plus pause/resume switches.
- **Budget Tracking:** Featured **Overall Monthly Budget** card with a teal top accent bar, distinct from individual Category Budgets, complete with animated fill bars and dot-indicator status badges (`On Track`, `Near Limit`, `Over Budget`).
- **Savings Goals:** Active vs. Completed goal views, **25% / 50% / 75% milestone progress bars**, target date captions, remaining balance indicators, and quick-amount contribution preset chips.
- **Interactive Financial Reports:** Timeframe toggle (`This Month` | `This Year` | `All Time`), Net Cash Flow & Savings Rate summary strip, touch-interactive `BarChart` tooltips, tap-to-expand category donut `PieChart` with percentage-enriched legends, and **CSV export** via the Android share sheet.
- **Live Currency & Theme Persistence:** App-wide currency switcher (`NGN`, `USD`, `GBP`, `EUR`) and Light / Dark / System theme persistence via `SharedPreferences`.

---

## Architecture & Tech Stack

- **Architecture:** Feature-first clean layering (`presentation` → `providers` → `repositories` → `data`)
- **State Management:** Riverpod (`AsyncNotifier` + derived providers)
- **Local Storage:** SQLite (`sqflite`) with `PRAGMA foreign_keys = ON`, 6 relational tables (`categories`, `transactions`, `budgets`, `recurring_rules`, `savings_goals`, `savings_contributions`), atomic transactions, and default category seeding
- **Charts & Export:** `fl_chart`, `csv`, `path_provider`, `share_plus`, `intl`, `shared_preferences`
- **Design System:** Custom Material 3 Light (`#F8FAFC`) & Dark (`#0B1120`) themes with tabular numerals (`FontFeature.tabularFigures()`)

```text
lib/
├── core/
│   ├── config/          # App constants & currency definitions
│   ├── database/        # SQLite helper, schema, foreign keys & seed data
│   ├── theme/           # Light/Dark tokens & Material 3 theme
│   ├── utils/           # Formatters, validators, icon helper, CSV exporter
│   └── widgets/         # HeroWavePainter, AnimatedAmountText, StatusBadge,
│                        # MilestoneProgressBar, BudgetProgressBar, dialogs
└── features/
    ├── dashboard/       # Hero card, Quick Actions, Budget Health, Recent 4
    ├── transactions/    # Date-grouped ledger, Filter & Sort, Date Range
    ├── recurring/       # Rules manager & idempotent catch-up generator
    ├── budgets/         # Overall monthly cap & category envelopes
    ├── savings/         # Milestone goals & atomic contributions
    ├── reports/         # Interactive Bar/Pie charts & CSV export
    └── settings/        # Live currency, theme mode, reset data

test/
├── unit/                # Validators & CSV exporter tests
├── database/            # SQLite CRUD, foreign keys & recurring idempotency
└── widget/              # Core widgets & navigation smoke tests

## Demo Video

https://github.com/user-attachments/assets/6da54b94-9ce4-46da-bb68-c201a6eb6b66

