# Café Nahum POS

A point-of-sale app for **Café Nahum** — beans, bakes, books — in Jaro, Iloilo City.

It installs like any POS app from the Play Store or App Store and runs entirely on a single device — a phone, a tablet or a desktop. It needs no internet, account or printer, and everything stays inside the app on the device: selling, orders, tables, menu, stock, customers, reports and backups. Receipts are handwritten, and the app shows exactly what to write.

## Status

Phase 1 (Sell) is done. The app sells, saves everything on the device, takes every payment method with optional references and receipt photos, keeps pay-later tabs, shows where the money is, helps write the booklet receipt, keeps order history, signs staff in with PINs, and opens and closes the day. Phase 2 (orders and tables) is done too: senior/PWD and promo discounts, voids and refunds with an activity log, the making queue, order types, split bills, and tables. Phase 3 (back office) is done as well: menu editing with sold-out switches and suggestions, expenses, reports saved as spreadsheets, café settings with VAT and payment QR codes, backups and restore, and first-run setup. Since then it has gained its signature look, stock and costing, regulars with accounts and stamp cards, cake orders, a time clock, insights, built-in help and a practice mode. What is left is a pilot week at the café. See the full plan in [docs/MASTER_PLAN.md](docs/MASTER_PLAN.md).

## Repository layout

| Path | What it holds |
|---|---|
| `apps/pos/` | The Flutter app for phones, tablets and desktops (Android, iOS/iPadOS, Windows, macOS) |
| `packages/nahum_domain/` | Pure Dart business rules: money, pricing, VAT and senior/PWD discounts, business day |
| `packages/nahum_data/` | The on-device database (Drift and SQLite): orders, payments, photos, cash, days and staff |
| `packages/nahum_ui/` | Design tokens and components in the Café Nahum brand |
| `data/seed/` | The preloaded Café Nahum menu |
| `tool/` | Scripts, such as the menu seed generator |
| `installer/` | The Windows installer |
| `docs/` | The plan, and guides for the [owner](docs/OWNER_GUIDE.md), the [cashier](docs/CASHIER_GUIDE.md), the [accountant](docs/ACCOUNTANT_NOTES.md) and [releases](docs/RELEASING.md) |

## Getting started

Requirements: Flutter 3.x with Dart 3.

```powershell
cd packages/nahum_domain; dart pub get; dart test
```

```powershell
cd apps/pos; flutter pub get; flutter run
```
