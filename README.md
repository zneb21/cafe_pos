# Café Nahum OS

A point-of-sale and café operating system for **Café Nahum** — beans, bakes, books — in Jaro, Iloilo City.

One Flutter codebase runs on Windows desktop, Android phones and tablets, and iPhone/iPad. It keeps selling with no internet, syncs when the connection returns, and is built for the Philippines: QR Ph, GCash and Maya, senior citizen and PWD discounts, and BIR readings.

## Status

Phase 0 (foundation). See the full plan in [docs/MASTER_PLAN.md](docs/MASTER_PLAN.md).

## Repository layout

| Path | What it holds |
|---|---|
| `apps/pos/` | The Flutter app (register, make line, customer display, back office) |
| `packages/nahum_domain/` | Pure Dart business rules: money, pricing, discounts, tax, business day |
| `packages/nahum_ui/` | Design tokens and components in the Café Nahum brand |
| `supabase/seed/` | Seed data, starting with the café menu |
| `docs/` | Plan, architecture and compliance notes |

## Getting started

Requirements: Flutter 3.x with Dart 3.

```powershell
cd packages/nahum_domain; dart pub get; dart test
```

```powershell
cd apps/pos; flutter pub get; flutter run -d windows
```
