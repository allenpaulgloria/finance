# Gastos

A lightweight, offline-first Flutter Android utility built for everyday outings. Each of the five tabs is an independent scratchpad that automatically persists only your latest active input locally across app restarts.

## Features

1. **Cash (Expenses & Change Tracker)** — Enter starting cash on hand, log extra cash received mid-trip, and record itemized expenses (`label`, `qty`, `unit price`) for live **Total Cash**, **Total Spent**, and **Change to Return** (with overspend alerts).
2. **Shop (Shopping List)** — Fast checklist with optional free-text `qty / note` and optional item prices (displaying Checked & All totals when prices are entered). Checked items automatically move to the bottom with `Clear checked` and `Clear all`.
3. **Dine (Restaurant Orders)** — Streamlined table order tracker (`dish name`, inline `qty` stepper, `Served` checkbox, and optional short note) with a live `Served X / Y` progress indicator.
4. **Compare (Unit Price Comparison)** — Compare 2+ items across **Weight (`g`/`kg`)**, **Volume (`ml`/`L`)**, and **Count (`pcs`)**, including pack counts (e.g., `6 × 330 ml`), `per 100` vs `per 1` rate display, **Best Value** highlighting, and `%` difference.
5. **Cost/Use (Cost Per Use Calculator)** — Calculate **Cost / Use** via direct **Total Uses** or **Frequency × Lifespan** (with **Cost / Month** and **Cost / Year**), plus **Compare A vs B** with lower-cost winner and break-even uses.

## Running & Testing

```bash
flutter pub get
flutter analyze
flutter test
flutter build apk --release
```
