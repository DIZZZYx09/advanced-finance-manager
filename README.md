# Advanced Personal Finance Manager (Flutter)

An offline-first, intermediate-level personal finance management application built with **Flutter**, **Dart**, **Riverpod**, and **SQLite**. Designed to help individuals track cash flow, enforce monthly/category budgets, manage savings milestones, analyze spending visually, and export verified financial reports.

## Features
- **Interactive Dashboard:** Slate-to-teal gradient hero card with animated balance counter, live savings-rate badge, income/expense summaries, Budget Health preview, and recent activity.
- **Transaction Management:** Full CRUD for income and expenses with search, type filtering, tap-to-expand inline details (`Edit` / `Delete`), and strict form validation.
- **Budget Management:** Monthly and category-specific budgets with month switcher, animated progress bars, and `On Track` / `Near Limit` / `Over Budget` status badges.
- **Savings Goals:** Active vs. Completed goal tracking, target dates, remaining amount indicators, atomic SQLite contribution transactions, and quick-amount preset chips.
- **Financial Reports:** Net cash flow and savings-rate summary strip, touch-interactive Income vs. Expense bar chart, and tap-to-expand Category Spending donut chart (`fl_chart`).
- **CSV Export:** Export and share transaction records matching stored SQLite data via the system share sheet.
- **Settings & Persistence:** Live app-wide currency selector (`NGN`, `USD`, `GBP`, `EUR`), Light/Dark/System theme toggle persisted via `SharedPreferences`, and double-confirmed data reset.

## Tech Stack & Architecture
- **Framework:** Flutter & Dart (Material 3)
- **State Management:** Riverpod (`flutter_riverpod`) with `AsyncNotifier` and derived providers
- **Local Database:** SQLite (`sqflite`) with `PRAGMA foreign_keys = ON`, relational tables, indexes, and schema versioning
- **Charts & Export:** `fl_chart`, `csv`, `path_provider`, `share_plus`, `intl`
- **Architecture:** Feature-first clean layering (`presentation` → `providers` → `repositories` → `data`)

```text
lib/
├── core/        # config, database, theme, utils, reusable widgets
└── features/    # dashboard, transactions, budgets, savings, reports, settings
test/
├── unit/        # validators & CSV export tests
├── database/    # SQLite CRUD & foreign-key tests (sqflite_common_ffi)
└── widget/      # shared widget & navigation smoke tests

Known Limitations & Future Improvements
Recurring transaction catch-up generator table (recurring_rules) is defined in the schema and ready for a dedicated management screen.

Reports currently aggregate across stored transactions; adding a custom date-range picker and monthly trend line chart is planned for v1.1.

Offline-first by design (no bank sync or cloud backup in v1.0).