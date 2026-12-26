# Café Nahum POS

An offline-first point of sale for **Café Nahum**, a café, bakery and bookshop in Iloilo City, Philippines. One Flutter codebase runs it on a tablet, a phone, a Windows computer or in a browser.

**[Open the live app](https://zneb21.github.io/cafe_pos/)** · choose any 4 digits to start · whatever you enter stays in your own browser

![The register: a menu board on the left and the order as a paper slip on the right](docs/images/register.png)

| Drink builder | Night Shift, after 10 PM |
|---|---|
| ![Choosing size, sweetness, ice, milk and add-ons for a latte](docs/images/drink-builder.png) | ![The register as a chalkboard with a dark theme](docs/images/night-shift.png) |

## Why it is different
Most POS apps assume an account, a connection and a receipt printer. This café has one device, unreliable internet and a booklet of handwritten receipts. So the app needs none of those: it keeps everything on the device, and after each sale it shows exactly what to write in the booklet.

## What it does
- **One bar to everywhere:** selling, the queue, unpaid orders, tables and money are always one tap away, and the queue can stay open beside the menu.
- **Selling:** a menu board, a drink builder, split bills, tables, pay later, and cash, GCash, Maya, card and bank payments with an optional photo of the receipt.
- **Philippine tax rules:** 12% VAT, plus senior citizen, PWD and national athlete discounts, each with its own VAT treatment.
- **Cash control:** opening and closing counts, expenses, and an activity log of every void, refund and price change.
- **Stock and costing:** recipes, deliveries, waste, counts, and the margin on each item.
- **Regulars:** stamp cards, vouchers, customer accounts, cake orders with deposits, and book lending.
- **Insight:** reports, a monthly story in plain sentences, and CSV and PDF export.
- **Training:** a practice mode that never touches the real records, and built-in help.

![The monthly story: sales, the best day, the favourite drink and the busiest hour in plain sentences](docs/images/story.png)

## Engineering highlights
- **Money is never a decimal number.** Amounts are whole centavos, and pricing, VAT and discounts live in a pure Dart package with no Flutter in it.
- **A crash loses nothing.** A sale is saved in one database transaction, and the order being built comes back after a restart. A restore checks the backup and keeps a safety copy before it changes anything.
- **The browser version is just as careful.** SQLite runs as WebAssembly on a small file system written for this app. It saves each finished transaction to IndexedDB in one step, so a closed tab never leaves half a sale.
- **Locked backups.** Backups are encrypted with ChaCha20-Poly1305 and open on another device with a recovery code. On Windows the database is encrypted too.
- **Upgrades are tested.** Sample databases from older versions are upgraded in the tests.
- **Checked on every push.** Unit, widget, picture and browser tests run on GitHub, along with an Android build. Another test runs a whole café day through the real app.

## Built with
Flutter and Dart · Riverpod · Drift and SQLite · WebAssembly · GitHub Actions

| Folder | What it holds |
|---|---|
| `apps/pos` | The app: screens, state, backups and device storage |
| `packages/nahum_domain` | Business rules: money, pricing, VAT, discounts, stock, reports |
| `packages/nahum_data` | The database, its queries and its upgrades |
| `packages/nahum_ui` | The design system: colours, type, components and themes |
| `tool`, `installer` | Build scripts and the Windows installer |

## Run it
You need Flutter 3.41 or newer.

```powershell
cd apps/pos
flutter pub get
flutter run
```

```powershell
flutter test
```

## Status
The app is feature-complete, and a pilot week at the café comes next. It has been run on Windows and in a browser. The Android version builds but is still to be tried on a tablet, and native iPhone, iPad and Mac versions have not been built.

More to read: [master plan](docs/MASTER_PLAN.md) · [owner guide](docs/OWNER_GUIDE.md) · [cashier guide](docs/CASHIER_GUIDE.md) · [accountant notes](docs/ACCOUNTANT_NOTES.md) · [releasing](docs/RELEASING.md)
