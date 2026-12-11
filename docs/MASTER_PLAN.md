# Café Nahum OS — the master build plan ("megaprompt")

> One document that a builder (human or AI) can follow end-to-end to produce a flagship café point-of-sale for Café Nahum. Not a generic register: a complete café operating system — sell, make, stock, pay, comply, grow — wrapped in the Café Nahum brand.

---

## 0. Context
Café Nahum (18 Commission Civil St, Brgy. Marcelo H. del Pilar, Jaro, Iloilo City) — "beans, bakes, books", a tribute café named for comfort (Nahum 1:7). Open late (Mon–Fri 10AM–2AM, Sat 10AM–12AM, Sun 2PM–2AM), a study/work spot for students and young workers, sells coffee, matcha, fruit teas, milk drinks, frappés, snacks, sandwiches, silog, rice meals and pasta, plus custom cakes ("cakes by Benz") and books. It has a website (`C:\Users\TUF\cafe-nahum`, live at cafenahum.vercel.app) but no POS. Repo `C:\Users\TUF\cafe_pos` is empty (README only).

**Goal:** a premium, cross-platform (Windows desktop, Android phone/tablet, iPhone/iPad) café OS that beats what Square, Toast, Lightspeed, Dripos (US) and StoreHub, UTAK, Mosaic, Loyverse (PH) offer a café like this — and is built for the Philippines (QR Ph, GCash/Maya, BIR, SC/PWD discounts, late-night business days).

### Brand sources (use these exact assets)
- Tokens from `cafe-nahum/css/universal.css`: cream `#F8EBD3`, paper `#FFF8E7`, sand `#E4C58A`, tan `#F3DFB8`, rust `#89330A`, rust-dark `#6B2606`, orange `#D0680F`, orange-text `#A04A0A`, olive `#4F5A1E`, text `#3B2414`, footer-rust `#973B0F`, field `#FFFDF7`, line `rgba(137,51,10,.2)`; radii 14/10/pill; shadows soft/base/lift; motion 150/250/400ms, ease `cubic-bezier(0.2,0,0,1)`, drawer ease `cubic-bezier(0.32,0.72,0,1)`.
- Fonts `cafe-nahum/fonts/`: Cubano (display), Poppins 300–700 (UI), Gorditas 400/700 (handwritten accents). `Downloads/Title.pdf` brand sheet confirms Cubano + Poppins. Convert woff/woff2 → TTF for Flutter.
- Logo `cafe-nahum/images/nahumlogo.webp`, `favicon.ico`, `paper-grain.png`, `coffeecup.webp`, drink photos `drink-1..5.jpg`, café photos `nahumpic-*`.
- Menu (2 Dec 2026, 76 items, 12 categories, size matrix, add-ons): `cafe-nahum/services.html` → seed file `supabase/seed/menu.json`.

---

## 1. What we learned from the market (and how we beat it)
| Competitor | Their strength | Our answer |
|---|---|---|
| Square | Fast setup, all-round | Same speed, plus PH payments + BIR built in |
| Toast | Food menus, KDS, AI order pacing | Bar/kitchen pacing tuned for drinks + food finishing together |
| Lightspeed | Ingredient-level COGS | Recipe-per-size costing incl. modifier swaps (oat replaces milk) |
| Dripos | Coffee-only: order-ahead, loyalty, scheduling, payroll in one | All of that, plus BIR, QR Ph, cake pre-orders, book corner |
| StoreHub / UTAK | QR Ph, table QR ordering, PH delivery apps | Same, offline-first, far better design |
| Loyverse | Free, offline | Offline-first without giving up depth |

**Differentiators (the "why this is the best POS" list):**
1. **Offline-first everything** — 72h with no internet on every device, zero lost orders, conflict-free sync.
2. **Three-tap drink** — most common orders done in ≤3 taps; "usuals" for regulars in 1 tap.
3. **Barista make-line intelligence** — drink queue groups identical drinks, sequences by station, and paces food so a latte and a carbonara arrive together.
4. **Philippine-native** — QR Ph dynamic QR with auto-confirm, GCash/Maya, SC/PWD/NAAC/Solo Parent/MOV discounts computed correctly, BIR X/Z/e-journal, EIS-ready JSON.
5. **Late-night aware** — business day crosses midnight; "night shift" dark theme; study-session table timers.
6. **Beans · Bakes · Books** — retail beans with roast dates, custom-cake pre-orders with deposits and pickup calendar, book sales/lending.
7. **Owner co-pilot** — natural-language questions over sales data ("what sold best last Saturday after 10PM?"), daily narrative summary, prep forecasts, anomaly alerts (void abuse, cash short).
8. **Simple by design** — every feature exists, but each person only sees their own job; one main action per screen.
9. **Brand-grade design** — looks like the café, not like a spreadsheet; motion, sound and haptics tuned for speed.

---

## 2. Platform & architecture
**Flutter (Dart)** — single codebase, identical UI on Windows, macOS, Android, iOS/iPadOS, and Flutter web for customer ordering. Native plugin access to printers, cash drawer, scanners, second displays. Flutter is installed at `C:\flutter`. iOS/iPad builds need a Mac or cloud CI (GitHub Actions macOS / Codemagic).

| Layer | Choice |
|---|---|
| State / DI | Riverpod |
| Navigation | go_router (deep links for QR) |
| Models | freezed + json_serializable |
| Local DB | SQLite via Drift (source of truth on device) |
| Sync | PowerSync (SQLite ⇄ Postgres), Supabase connector |
| Cloud | Supabase: Postgres + RLS, Auth, Storage, Realtime, Edge Functions (Deno) |
| Payments | PayMongo (QR Ph dynamic via Payment Intent, webhooks `payment.paid`/`qrph.expired`), card terminal reference entry; abstraction for Maya later |
| Printing | ESC/POS (`esc_pos_utils_plus`) over LAN / USB / Bluetooth behind `PrinterService` |
| Messaging | SMS (PH gateway e.g. Semaphore) + email (Resend) via Edge Functions |
| AI | Claude API via Edge Function only (keys never on device), opt-in |
| Observability | Sentry (crashes), structured logs, sync health dashboard |

**Core engineering rules**
- Money = integer centavos; never floats. Tax math in pure Dart (`nahum_domain`) with exhaustive tests.
- Orders are **append-only events** (created, line added, paid, voided, refunded) → full audit and crash recovery; current state is a projection.
- Every write has a client-generated UUID + idempotency key; sync is retry-safe.
- Per-terminal sequential invoice numbers allocated locally (no network needed), BIR counters non-resettable.
- No card data ever stored (PCI scope stays with the terminal/PayMongo).
- Feature flags per store/device; remote config for prices/86s pushes in seconds.

---

## 3. Devices & apps (one app, role-based modes)
| Mode | Runs on | Purpose |
|---|---|---|
| **Register** | Windows PC, iPad, Android tablet | Counter sales |
| **Pocket** | Phone | Line-busting order taker at tables/queue, takes payment via QR |
| **Make Line (KDS)** | Tablet/monitor at bar & kitchen | Tickets, timers, bump |
| **Customer Display** | 2nd screen / small tablet | Live cart, pay QR, loyalty sign-up, thank-you |
| **Pickup Board** | TV / monitor | "Preparing / Ready" by name & number |
| **Kiosk** (optional) | Tablet on stand | Self-order + QR pay |
| **Back Office** | Desktop / tablet / web | Menu, stock, staff, reports, settings |
| **Owner** | Phone | Live dashboard, approvals, alerts, co-pilot |
| **Web Order** | Flutter web | Table QR & pick-up ordering from cafenahum.vercel.app |

Responsive: phone < 600dp, tablet 600–1200dp, desktop > 1200dp (adds keyboard shortcuts + command palette).

---

## 4. Simplicity first: easy to use, easy to follow, never crowded
Having every feature must never make a screen busy. These rules come before any feature and win any conflict with it.

- **Each person sees only their job.** Modes (§3) and roles hide everything else. A cashier never sees inventory, stock counts or settings, and a barista sees only the make line.
- **One main action per screen.** It is a single large rust button (Pay, Send to bar, Bump). Secondary actions are quieter, and rare ones go behind a "More" menu.
- **Show more only when asked.** The register shows the menu and the cart. Discounts, split bill, notes and refunds open only when tapped. Advanced settings stay collapsed under "Advanced".
- **Sensible defaults.** The most common size and options are preselected, so a plain drink is one tap. The drink builder skips any step that has nothing to choose.
- **Space limits.** At most 3 levels of navigation, at most about 7 choices per group (more go into search or "More"), 16–24dp gaps between groups, and no screen with more than one scroll area.
- **Plain words, no jargon.** Use "Senior/PWD discount", not "SC disc"; "Close the day", not "Z-read". A short helper line appears under anything unusual.
- **Guided flows for rare jobs.** Closing a shift, counting cash, receiving stock and first-time setup run as numbered step-by-step wizards with Back and Next.
- **Never lose work, always undo.** Every destructive tap offers Undo for a few seconds, and confirmation dialogs are reserved for money and BIR actions.
- **Learnable in 15 minutes.** A first-run tour, short tips the first time a screen opens, and Training mode for practice. The test: a new cashier finishes a sale without help on day one.
- **Calm visuals.** One accent colour per screen, photos only on item tiles, no badges or counters unless they need action, empty states that say what to do next.
- **Usability checks every phase.** Before a phase is done, a person who has never seen the app tries the main tasks unaided. Anything they stumble on is fixed or simplified first.

## 5. Design language
- **Feel:** "paper café, professional counter." Cream/paper surfaces, rust primary, olive success, orange for attention, paper grain at 3–5% opacity, tape/polaroid motif only in empty states, receipts preview, celebrations.
- **Type:** Cubano for screen titles, order numbers, totals; Poppins for all UI (tabular figures for prices, ₱ prefix); Gorditas for tiny human touches ("Salamat, Nahuman!").
- **Ergonomics:** 48dp minimum targets (56dp on register tiles), thumb-zone actions on phone, no hover-only UI, press scale 0.96 @150ms, haptics on mobile, distinct sounds (new order, ready, error), WCAG AA, reduce-motion, large-text mode.
- **Themes:** Paper (day), Night Shift (dark, warm, low-glare for 10PM–2AM), High Contrast.
- **Signature components:** item tile with photo + size chips; drink builder sheet (size → milk → sweetness → ice → add-ons, live price); numpad with quick-cash; ticket card with aging ring; split-bill board (drag items to guests); receipt preview that looks like real thermal paper.
- **Speed budget:** tap → UI < 100ms; item add < 50ms; cold start < 2.5s; payment complete → receipt print < 1.5s.
- Build `nahum_ui` component gallery (with golden tests) before any feature screen.

---

## 6. Feature specification

### 6.1 Register & ordering
- Menu grid by category (House Blends, Classic Blends, Barista Specials, Matcha Series, Milk Drinks, Fruit Tea, Milkshakes & Frappés, Snacks, Sandwiches, All-Day Breakfast, Rice Meals, Pasta, Beans, Bakes, Books), search, favorites, "best now" row that changes by time of day.
- Variants: Iced 16oz / Iced 12oz / Hot 12oz / Hot 8oz; Tea / Soda; 20oz frappés; unavailable combos disabled.
- Modifier groups with min/max/required, default selections, price deltas: milk (Regular +45, Oat +50, Almond +55), add-ons (Biscoff biscuit 25, Sinkers 20, Whipped cream 40), extra shot 45, syrup 15, sweetness (0/25/50/75/100%), ice (none/less/regular/extra), temp notes.
- Nested modifiers (e.g. combo → choose drink → choose size), combos/bundles with auto-pricing.
- Quantity, line notes, customer name, seat number, course/fire timing (food "hold until drinks ready").
- Order types: Dine-in (table), Take-out, Pick-up (scheduled), Delivery (Foodpanda/GrabFood with channel pricing & commission tracking), Event/catering.
- Park/hold, open tabs (study groups), transfer, merge, split (by item, seat, equal, amount), reorder last / regular's usual.
- Smart upsell prompts configured by owner (e.g. latte → "add Biscoff biscuit ₱25?"), never blocking.
- 86/sold-out and "coming soon" toggles propagate to all devices and web ordering in < 5s; auto-86 when stock hits zero.
- Open-price/custom items, price override (permissioned), age/ID prompts if needed.
- Discounts engine: SC, PWD, NAAC, Solo Parent, MOV (computed per BIR: remove 12% VAT then 20% on the eligible share; per-person share in group bills), promo codes, BOGO, happy hour, employee meal, manual % / ₱ with reason; stacking & exclusivity rules.
- Service charge (optional), tips (on card/QR), rounding rules.
- Command palette & shortcuts on desktop (e.g. `/` search, `F2` pay, `F9` cash drawer).

### 6.2 Payments
- Cash: quick tender (exact, ₱100/200/500/1000), change due shown big, drawer kick.
- QR Ph dynamic: amount-locked QR on customer display, auto-confirm via webhook → realtime to device; fallback polling; expiry handling; static QR fallback offline (manual reference capture).
- GCash/Maya/card terminal: tender with reference number + last 4 (no PAN).
- Split tender, partial payments, deposits (cakes/events), gift cards (physical code/QR), store credit, loyalty redemption.
- Refunds (full/partial, line-level, to original tender or store credit), post-payment voids; manager PIN or remote approval from Owner app; reasons required; all in audit log.
- End-of-day payment reconciliation against PayMongo payouts.

### 6.3 Receipts, labels & printing
- 58/80mm templates: logo, business name, TIN, address, VAT status, invoice no., terminal/PTU fields, items + modifiers, VATable/VAT-exempt/zero-rated breakdown, SC/PWD lines ("Less VAT exemption", "Less 20%") with ID no., name, signature line, tenders, change, cashier, order no., Wi-Fi code, Nahum 1:7, socials, feedback QR.
- Kitchen/bar tickets per station, cup sticker labels (name, drink, size, mods, order no.) on label printer, cake order slips.
- E-receipts (SMS/email/QR download), reprint (marked "REPRINT"), printer status, failover printer, print queue survives restarts.

### 6.4 Make Line (bar & kitchen display)
- Station routing (Bar, Kitchen, Pastry), per-item station overrides.
- Ticket cards with aging colours, modifiers emphasized (oat milk, less ice in bold), allergy flags.
- **Batching:** groups identical drinks across orders ("3× Iced Spanish Latte 16oz").
- **Pacing:** fires food so it finishes with drinks; target times per item; late alerts.
- Bump, recall, item-level done, reprint label, "all-day" counts, rush mode.
- Ready → Pickup Board + optional SMS "Your order is ready".
- Online/QR order throttling: cap orders per 15-min slot; auto-extend quoted wait time when the line is busy.

### 6.5 Tables, floor & study sessions
- Floor plan editor (zones: indoor, study corner, outdoor), shapes, seats.
- Status colours (free, ordered, waiting, served, needs bill), time-seated timers, optional minimum spend per hour for study tables, reservations hold.
- Table QR codes linked to web ordering.

### 6.6 Shifts & cash
- Open with float; cash in/out/paid-outs with categories; drops to safe; blind close count by PHP denominations (₱1000…₱1, coins); expected vs counted, over/short with notes.
- X-reading (any time), Z-reading (end of business day) with beginning/ending invoice nos., AGT, Z-counter, discounts by type, voids, refunds.
- Business day cutoff configurable (default 5:00 AM).
- Bank deposit log; petty cash; expense capture with receipt photo.

### 6.7 Staff, labor & security
- Roles: Owner, Manager, Shift Lead, Cashier, Barista, Kitchen, Trainee — granular permission matrix.
- PIN switch (shared devices), optional NFC badge, auto-lock, device enrolment & remote wipe.
- Time clock with breaks, geofence/device check, overtime and night-differential flags (10PM–6AM, PH labor rule).
- Scheduling: weekly grid, forecast-driven staffing suggestions, shift swaps, availability, schedule published to phones.
- Tip pooling, payroll export (hours, night diff, OT) to CSV for accountant; staff sales performance.
- Audit log for every sensitive action; anomaly alerts (repeated voids, discounts after payment, drawer opens without sale).
- Training mode (sandbox sales, excluded from reports & BIR counters).

### 6.8 Menu management
- Categories, items, variants, modifier groups, photos (cropped presets), descriptions, allergens/dietary tags, per-channel prices (in-store vs delivery), schedules (breakfast hours, seasonal like Pumpkin Spice), price scheduling (future-dated price changes), menu versions & rollback.
- Bulk edit, CSV import/export, seed from website menu, one menu powering POS, web ordering and website.
- **Menu engineering** report: popularity × margin matrix (stars, plowhorses, puzzles, dogs).

### 6.9 Inventory & costing
- Ingredients (beans, milk, matcha, syrups, cups/lids/straws by size, food items), units & conversions, suppliers, costs (latest/average).
- Recipes per variant + modifier recipes (oat swaps milk; extra shot adds 18g beans), prep/batch recipes (cold brew, syrups, sauces) with yield.
- Auto-deduct on sale, waste/spoilage logging with reasons, stock counts on phone (partial & full), transfers, par levels, low-stock alerts, suggested purchase orders, receiving with price changes, supplier price history.
- Theoretical vs actual usage variance, food & beverage cost %, item margin.
- Expiry/batch tracking for perishables; bean roast dates.

### 6.10 Beans · Bakes · Books
- **Beans:** retail bags with barcode, roast date, grind option.
- **Bakes:** custom cake pre-orders — design notes, photo reference, size/flavour, dedication text, deposit, balance on pickup, pickup calendar, production sheet, reminders by SMS.
- **Books:** book sales (barcode/ISBN), optional reading-corner lending with deposit & due dates.

### 6.11 Customers & loyalty ("Nahumans")
- Lookup by phone/QR, profile, consent, order history, the "usual", notes/allergies, birthday.
- Stamp card (e.g. 9 drinks → 10th free) and/or points; tiers (Nahuman, Regular, Family); birthday reward; referral; vouchers; expiry rules.
- Digital card via web (Apple/Google Wallet pass later), sign-up on customer display in 10 seconds.
- Campaigns: SMS/email segments (lapsed 30 days, study-night regulars), automated win-back, post-visit feedback QR → private rating to owner; nudge 5★ to Google review.
- Data Privacy Act (RA 10173): consent capture, export, delete, retention policy.

### 6.12 Online, QR & kiosk ordering
- Table QR → menu → order → pay (QR Ph) or "pay at counter" → lands on POS + Make Line.
- Pick-up pre-orders with time slots and throttling, from website link and Instagram bio.
- Kiosk mode with upsells, accessible large mode, idle reset.
- Delivery aggregator tracking (Foodpanda/GrabFood): manual entry first, API integration when available.

### 6.13 Reservations & events
- Table/study-corner reservations, private events with deposits, packages, event BEO sheet; ties to calendar and floor plan.

### 6.14 Reports & analytics
- Live dashboard: net sales, orders, avg ticket, items/hour, top items, payment mix, open orders, labor % live.
- Sales by hour/day/week/month, heatmap across the 10AM–2AM window, item/category/size/modifier attach rates (e.g. % oat milk), channel mix, discounts by type (SC/PWD book), voids/refunds by staff, ticket times (Make Line speed), customer retention & loyalty liability, inventory valuation, COGS, P&L-lite (sales − COGS − labor − expenses).
- Compare periods, export CSV/XLSX/PDF, scheduled email to owner, accounting export (Xero/QuickBooks CSV).

### 6.15 Owner co-pilot (AI, opt-in)
- Natural-language Q&A over sales/stock (read-only, server-side SQL tools).
- Daily close summary in plain language, pushed at Z-reading.
- Prep forecast: "tomorrow prep ~40 matcha bases, 3L cold brew" from history + weekday + weather + school calendar.
- Anomaly alerts: unusual voids, cash shortages, sudden item drop, stock variance.
- Menu insights: suggest price tests, retire "dogs", promote "puzzles".

### 6.16 BIR & legal compliance (Philippines)
- VAT-registered or non-VAT config; VATable, VAT-exempt, zero-rated amounts; "Sales Invoice" wording per current rules (EOPT Act).
- Per-terminal sequential invoice numbers, non-resettable Accumulated Grand Total, Z-counter, reset counter, machine identifier, PTU/accreditation fields on receipts.
- X/Z readings with discount breakdown (SC, PWD, NAAC, Solo Parent, MOV), beginning/ending invoice nos.
- E-journal (every transaction, voids, refunds), e-sales report, SC/PWD sales book, exportable in BIR formats.
- **EIS-ready:** invoice data model maps to BIR EIS JSON; signing/transmission module stubbed behind a flag (POS users become mandatory only once BIR issues separate regulations; e-invoice deadline for covered taxpayers is 31 Dec 2026 — verify with the café's accountant).
- Accreditation is applied for by the software supplier + PTU by the café: provide the docs pack (system manual, sample receipts, readings).
- Senior/PWD rules verified with tests; signature line on receipt; ID capture.

### 6.17 Settings & reliability
- Business profile, multiple branches ready (single store now), taxes, receipt editor, printers/stations/devices, hours, cutoff, roles, payment methods, loyalty rules, languages (English first; Filipino/Hiligaynon later).
- Sync status, offline banner, conflict viewer, automatic cloud backups + point-in-time restore, local encrypted backups, data export.
- App update channels (stable/beta), remote config, kill switches.

---

## 7. Hardware kit (recommended)
- Register: Windows mini-PC + 15" touch monitor, or iPad 10th gen+/Android tablet on swivel stand.
- 80mm thermal printer (LAN, ESC/POS, auto-cutter) + cash drawer (RJ11 kick).
- Label printer for cup stickers (ESC/POS/TSPL compatible, 40×30mm).
- Bar & kitchen: 15–22" tablets/monitors (wall-mounted).
- Customer display: second monitor or small Android tablet.
- 2D barcode scanner (USB/Bluetooth), optional card terminal (Maya/PayMongo partner).
- UPS for register + router; LTE backup router optional.

---

## 8. Data model (core tables)
stores, devices, terminals, staff, roles, permissions, time_entries, schedules · categories, items, variants, modifier_groups, modifiers, item_modifier_groups, price_lists, menu_versions · orders, order_events, order_lines, line_modifiers, payments, refunds, discounts, discount_applications (with SC/PWD id fields), tips · tables, floor_zones, reservations · shifts, cash_movements, readings (X/Z), bir_counters, e_journal · customers, consents, loyalty_accounts, loyalty_ledger, vouchers, gift_cards, campaigns, feedback · ingredients, units, recipes, recipe_lines, stock_levels, stock_movements, suppliers, purchase_orders, po_lines, waste_logs, counts · preorders (cakes), books_loans · audit_log, feature_flags.

---

## 9. Repository layout
```
cafe_pos/
  apps/pos/                 Flutter app: all modes (register, pocket, kds, display, kiosk, back office, owner)
  apps/web_order/           Flutter web: QR / pick-up ordering
  packages/nahum_domain/    pure Dart: money, pricing, discounts (SC/PWD), tax, order events, business day
  packages/nahum_data/      Drift schema, repositories, PowerSync
  packages/nahum_ui/        design tokens, components, gallery
  packages/nahum_printing/  ESC/POS receipt/ticket/label templates + transports + virtual printer
  packages/nahum_payments/  PayMongo QR Ph client, tender abstractions
  supabase/                 migrations, RLS, seed/menu.json, edge functions (webhooks, reports, AI, SMS)
  docs/                     architecture, BIR pack, hardware guide, runbooks
  .github/workflows/        analyze, test, build windows/android/ios/web
```

---

## 10. Phased roadmap (each phase has exit criteria)
| Phase | Scope | Exit criteria |
|---|---|---|
| 0 Foundation | Monorepo, app shell on Windows/Android/iOS, `nahum_ui` + gallery, `nahum_domain`, Supabase schema/RLS, menu seed, CI | Gallery renders on all 3 sizes; domain tests green; CI builds Windows + APK |
| 1 Sell | Register, drink builder, cart, cash + recorded e-wallet/card, receipts, PIN staff, shifts, X/Z, offline + sync | 100 test sales offline on 2 devices sync with no loss; receipt matches spec |
| 2 Make | Make Line KDS, customer display, pickup board, tables, park/split/merge, labels | Order → KDS < 1s on LAN; batching + bump work |
| 3 Comply | Discounts engine incl. SC/PWD/NAAC/SP/MOV, voids/refunds, audit, BIR counters, e-journal, reports v1 | All BIR scenario tests pass; accountant review |
| 4 Stock | Inventory, recipes, auto-deduct, POs, counts, waste, costing, menu engineering | Variance report correct on test week |
| 5 Grow | Customers, loyalty, vouchers, gift cards, e-receipts, campaigns, feedback | Sign-up < 10s; ledger balances |
| 6 Online | PayMongo QR Ph live, web/QR/kiosk ordering, throttling, pre-orders (cakes), reservations | Real ₱1 QR payment auto-confirms end-to-end |
| 7 Team | Scheduling, time clock, tip pooling, payroll export | Payroll CSV matches manual calc |
| 8 Co-pilot | AI Q&A, daily summary, forecasts, anomaly alerts | Answers verified against SQL on sample questions |
| 9 Launch | Training mode, a11y/perf pass, backups/restore drill, BIR docs pack, TestFlight/Play/Windows installer, staff onboarding | Pilot week at the café with no blocking bugs |

---

## 11. Git workflow (user's rules — override any default attribution)
- Never commit to main; branch per task (`feat/register-drink-builder`, `fix/...`, `chore/...`).
- Inspect `git status`/`git diff`; stage into separate atomic commits; Conventional Commits; natural human wording.
- **No Co-Authored-By trailers, no emojis, no AI/Claude mentions** in commits or PRs.
- Before merge: `dart format --set-exit-if-changed .`, `flutter analyze`, `flutter test` (all packages), `flutter build windows` and `flutter build apk` (+ `supabase db lint` when migrations change). Fix on the branch.
- Then `git checkout main && git pull`, merge the branch, delete it locally, `git push origin main`.

---

## 12. Verification & QA
- **Unit (nahum_domain):** pricing with variants/modifiers/combos, SC/PWD VAT-exempt math (incl. group bills and mixed eligible items), promo stacking, split bills, rounding, business-day cutoff across midnight, X/Z totals, AGT monotonicity.
- **Widget + golden tests:** every `nahum_ui` component in Paper/Night themes × phone/tablet/desktop.
- **Integration (`integration_test`)** on Windows and Android emulator: sale → pay → print to virtual printer (renders PNG for comparison) → KDS bump → shift close → Z-reading matches report.
- **Chaos/offline:** airplane-mode sales on 2–3 devices for a simulated day, kill app mid-payment, reconnect; assert no lost/duplicate orders or invoice numbers.
- **Payments:** PayMongo sandbox + one real low-value QR payment (live QR codes even with test keys — handle with care).
- **Performance:** frame timing on a mid-range Android tablet; speed budget in §5.
- **Usability:** timed task tests with café staff (target: common drink order + cash payment < 10s).
- **Manual:** run each phase's flows in the real app on Windows + Android tablet; iPad via CI build.

---

## 13. Open decisions to confirm with the owner
VAT-registered or non-VAT? · which card terminal/bank? · loyalty format (stamps vs points) · delivery platforms in use · number of registers & stations · who applies for BIR accreditation/PTU · AI co-pilot opt-in.
