# Café Nahum POS

A point-of-sale app for **Café Nahum** — beans, bakes, books — in Jaro, Iloilo City.

It installs like any POS app from the Play Store or App Store and runs entirely on a single device — a phone, a tablet or a desktop. It needs no internet, account or printer, and everything stays inside the app on the device: selling, orders, tables, menu, stock, customers, reports and backups. Receipts are handwritten, and the app shows exactly what to write.

## Status

Phase 0 (foundation). See the full plan in [docs/MASTER_PLAN.md](docs/MASTER_PLAN.md).

## Repository layout

| Path | What it holds |
|---|---|
| `apps/pos/` | The Flutter app for phones, tablets and desktops (Android, iOS/iPadOS, Windows, macOS) |
| `packages/nahum_domain/` | Pure Dart business rules: money, pricing, VAT and senior/PWD discounts, business day |
| `packages/nahum_ui/` | Design tokens and components in the Café Nahum brand |
| `data/seed/` | The preloaded Café Nahum menu |
| `tool/` | Scripts, such as the menu seed generator |
| `docs/` | Plan and notes |

## Getting started

Requirements: Flutter 3.x with Dart 3.

```powershell
cd packages/nahum_domain; dart pub get; dart test
```

```powershell
cd apps/pos; flutter pub get; flutter run
```
