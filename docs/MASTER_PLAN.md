# Café Nahum POS — master plan

> A point-of-sale **app**, like the ones on the Play Store and App Store (Loyverse, Square POS, StoreHub), installed on a single device at the counter — a phone, a tablet or a desktop/laptop. It works fully offline, needs no account, internet or printer, and keeps everything inside the app. We build it better than those apps: made for this café, simpler to use, and complete without a subscription or a website back office.

---

## 0. What we are building
**Café Nahum** (18 Commission Civil St, Jaro, Iloilo City) — "beans, bakes, books". Open late (Mon–Fri 10AM–2AM, Sat 10AM–12AM, Sun 2PM–2AM). It serves coffee, matcha, fruit teas, milk drinks, frappés, snacks, sandwiches, silog, rice meals and pasta, plus custom cakes and books.

**Fixed decisions**

| Decision | Choice |
|---|---|
| Kind of product | A POS app installed from the Play Store or App Store (or as an APK) |
| Device | Any single device runs everything: Android or iOS phone, Android tablet or iPad, or a Windows desktop/laptop (macOS too). Phone, tablet and desktop are all first-class, each with its own layout. Each install stands alone and keeps its own data |
| Internet | Not needed, ever. No cloud, no sync, no online services, no account sign-up |
| Data | Stored only on the device, in an encrypted local database |
| Receipts | Handwritten. The café writes them in its own receipt or invoice booklet. The app does not print |
| Hardware | None besides the device itself. No printer, cash drawer, kitchen screen, customer display or card terminal integration |

Brand sources (use these exact assets, from `C:\Users\TUF\cafe-nahum`):
- Colours from `css/universal.css`: cream `#F8EBD3`, paper `#FFF8E7`, sand `#E4C58A`, tan `#F3DFB8`, rust `#89330A`, rust-dark `#6B2606`, orange `#D0680F`, olive `#4F5A1E`, text `#3B2414`. Radii 14/10/pill. Motion 150/250/400ms.
- Fonts in `fonts/`: Cubano for display, Poppins for the interface, Gorditas for handwritten touches.
- Logo `images/nahumlogo.webp` and the café photos.
- Menu from `services.html`: 76 items in 12 categories, with sizes and add-ons.

---

## 1. Why ours beats the store apps
| Typical store POS app | Café Nahum POS |
|---|---|
| Needs an account and internet to set up; back office lives on a website | No account. Everything, including the back office, is inside the app |
| Key features behind a monthly subscription | Everything included |
| Generic look for any shop | Café Nahum's own brand, built for a café |
| Offline mode is limited, and data is lost if it never syncs | Offline is the only mode. Data is safe on the device, with automatic backups |
| Generic modifiers | A drink builder made for this menu (sizes, milk, add-ons, extra shot) |
| Not made for the Philippines | Senior citizen and PWD discounts computed correctly, GCash and Maya, peso formatting, a business day that runs past midnight |
| Assumes a receipt printer | Built for handwritten receipts: it shows exactly what to write and tracks booklet numbers |
| Crowded screens | Simple: each person sees only their job, with one main action per screen |
| Looks like every other register | Looks and feels like Café Nahum: a paper ticket, the menu board, a cup that fills, a cake board (see §1b) |

---

## 1b. Not a common POS: the signature experience
Common POS apps all look alike: a grey grid of buttons, a list of numbers, and a back office full of tables. Café Nahum POS must look and feel like **Café Nahum**, not like a register skin. These are the ideas that make it its own, and every one of them still follows the simplicity rules in §3.

- **The order is a paper ticket, not a list.** The current order looks like a café order slip, tucked in place with tape. Items are "written" onto it with a soft ink animation, and the total sits at the bottom like a handwritten sum. A finished order slides away like a slip handed to the barista.
- **The menu is the café's menu board.** Categories and items keep the café's real menu style: the paper look by day and a chalkboard at night (Night Shift). It is not a generic tile grid. Item cards carry the drink photo and a small cup icon that shows the sizes it comes in.
- **A cup that fills as you build.** In the drink builder a simple cup illustration changes with the choices: taller for 16oz, ice for iced, a milk layer for oat or almond, whipped cream on top. One look confirms the order is right.
- **Regulars before buttons.** Type or tap a regular's name and the app greets them: "Hi Ana — the usual Iced Spanish Latte, less ice?" One tap adds it. Their stamp card appears right there as a little punched card.
- **Made for handwriting.** The receipt helper is laid out exactly like the café's booklet page, so copying it is line-for-line. No store app does this.
- **The day is a story, not a spreadsheet.** "Today at Nahum" is a notebook page:
  - "Busy from 8 to 11 PM";
  - "Biscoff Latte led again";
  - "12 study sessions";
  - "₱320 short at close — check the paid-outs".

  Charts are one tap away, never the first thing shown.
- **Study café features.** Tables show as little desks with session timers. A gentle nudge appears when a long session might want a refill. Study groups share one open tab.
- **The cake board.** Cake orders appear as polaroids pinned on a corkboard, arranged by pickup day, with the reference photo, the dedication and the deposit status.
- **Closing the day is a ritual.** The closing wizard ends with a calm summary card and Papa's verse (Nahum 1:7) — a quiet tribute to why the café exists.
- **Gestures that feel natural.**
  - Swipe a line away to remove it (with Undo).
  - Long-press an item to add it again.
  - Drag an order onto a table.
  - Pull the ticket down to park it.
- **Insights in sentences.** "Oat milk add-ons are up 20% this month", "You'll run out of matcha by Friday". The insight is written plainly first, with the number behind it.
- **Monthly memory.** At the end of each month there is a keepsake recap card: best seller, busiest night, most loyal Nahuman (first name only, with consent), cakes made and books sold.
- **Sound and touch with restraint.** A soft "cup down" sound when a sale completes, gentle haptics, and nothing that beeps at customers.

**Guardrail:** each signature idea must make the job faster or clearer, or it is cut. Brand flavour never adds taps, hides prices or slows the counter. Night Shift and reduce-motion turn the animations down.

## 2. Platform and architecture
- **Flutter (Dart):** one codebase for Android phones and tablets, iPhone and iPad, Windows and macOS. iOS and macOS builds need a Mac, or a cloud build service, only for building, not for running.
- **Browser version** (December 2026): the same app at <https://zneb21.github.io/cafe_pos/>, added to an iPad's Home Screen from Safari. It works offline and keeps its records in the browser, unencrypted, so copies off the device matter more there.
- **Local database:** SQLite through Drift, encrypted with SQLCipher. Photos are kept in the app's private storage.
- **State and navigation:** Riverpod and go_router.
- **Offline by design:** the Android release build has no INTERNET permission. This proves nothing leaves the device.
- **Core rules:**
  - Money is stored as whole centavos.
  - Tax and discount maths live in the pure-Dart `nahum_domain` package and are fully tested.
  - Every sale is saved the moment it is paid, in a crash-safe transaction.
  - An audit log records sensitive actions.
- **Packages:**
  - `nahum_domain`: business rules.
  - `nahum_data`: the database and repositories.
  - `nahum_ui`: design system.
  - `apps/pos`: the app.

---

## 3. Simplicity first: easy to use, easy to follow, never crowded
These rules come before any feature and win any conflict with one.
- **Each person sees only their job.** Roles decide what appears. A cashier sees Sell, Orders, Tables and Customers. The owner also sees Menu, Stock, Reports, Staff and Settings.
- **One main action per screen.** It is a single large rust button (Add, Pay, Done). Rare actions sit behind "More".
- **Show more only when asked.** The register shows the menu and the order. Discounts, notes, split bill and refunds open on tap. Drink extras stay folded under "Customize".
- **Sensible defaults.** The most common size is preselected. A single-price item adds in one tap. Builder steps with nothing to choose are skipped.
- **Space limits.** At most 3 navigation levels, about 7 choices per group (more go into search or "More"), generous spacing, and one scroll area per screen.
- **Plain words.** Write "Senior/PWD discount" and "Close the day", never jargon or codes.
- **Guided flows for rare jobs.** First-time setup, closing the day, counting cash, receiving stock and restoring a backup run as step-by-step wizards.
- **Never lose work.** Undo after every removal. Confirmation only for money actions and deletes.
- **Learnable in 15 minutes.** A first-run tour, tips the first time a screen opens, and Training mode. Test: a new cashier completes a sale without help on day one.
- **Calm visuals.** One accent colour per screen, and badges only when action is needed. Empty states say what to do next.
- **Usability check every phase.** Someone who has never seen the app tries the main tasks, and anything they stumble on is simplified first.

---

## 4. Design language
- **Feel:** "paper café, professional counter." Cream and paper surfaces, rust primary, olive for success, orange for attention. A faint paper grain. Tape and polaroid touches only in empty states and celebrations.
- **Type:** Cubano for titles, order numbers and totals. Poppins for the interface, with tabular figures for prices. Gorditas for small human touches ("Salamat, Nahuman!").
- **Every screen size is first-class:**
  - Desktop/laptop: categories, menu and order side by side, with keyboard shortcuts (`/` search, `Enter` pay) and mouse hover.
  - Tablet landscape: menu and order side by side. Tablet portrait: menu with the order panel below.
  - Phone: one column with an order bar at the bottom, designed for one hand, with all the same features.
- **Ergonomics:** 48dp minimum tap targets (56dp for register buttons), press scale 0.96, light haptics, WCAG AA contrast, reduce-motion support, large-text mode.
- **Themes:**
  - Paper (day).
  - Night Shift: warm and dark, turning on automatically from 10PM to the 5AM cutoff.
  - High Contrast.
- **Speed budget:** a tap responds in under 100ms, the app opens in under 2.5s, and payment saves in under 300ms.

---

## 5. App sections and features
**Changed on 26 Dec 2026, asked for by the owner:**
- ID number, name and reason are optional on every discount. BIR rules still ask the café to record a senior or PWD's name and ID number, so the app suggests writing them in the booklet.
- A bar that never goes away leads to Sell, Queue, Unpaid, Tables, Orders, Money and More. It replaces the menu panel, and More lists every place with a line about it.
- The categories have a column of their own, so they stay in view when the queue is open beside the menu.
- Screens away from the register share the café's look: a tan counter, a sign with the name, and paper to read from.
- Menu & prices has a search and a filter by category.

Main navigation is a side rail on desktop and tablet landscape, and a bottom bar on phones and tablet portrait. Each role sees only its own sections.

### 5.1 Sell (register)
- **Browsing:** menu by category, search that ignores accents, favourites, and a "popular now" row based on this device's own sales history.
- **Drink builder:** size (Iced 16oz, Iced 12oz, Hot 12oz, Hot 8oz, Tea/Soda, 20oz), milk substitute, add-ons, extra shot, syrup, sweetness and ice level, with a live price. Unavailable sizes are hidden.
- **Each line:** quantity, notes, the customer's name for the cup, and a repeat-last-order button.
- **Order types:** dine-in (table), take-out, pick-up, and delivery (Foodpanda/Grab entered by hand, with their own prices).
- **Open orders:** park and resume orders, open tabs for study groups, and split the bill (by item, equally or by amount).
- **Sold-out:** "sold out" and "coming soon" switches, plus automatic sold-out when stock reaches zero.
- **Discounts:**
  - Senior citizen, PWD, NAAC, solo parent and Medal of Valor discounts (12% VAT removed, then 20% off), with the ID number and name recorded.
  - Group-bill sharing for these discounts.
  - Promos, employee meals, and manual discounts with a reason.
- **Owner-set upsell hints,** never blocking (e.g. "Add a Biscoff biscuit, ₱25?").

### 5.2 Payments (recorded, not processed)
- **Cash:** quick amounts (Exact, ₱100/200/500/1000) and a large change-due display.
- **GCash / Maya:** the app shows the café's own QR image, saved in Settings, full screen for the customer to scan with their own phone. The cashier checks the customer's confirmation on their phone. The device itself stays offline.
- **Proof of payment, both optional:** a reference number field, and a **photo of the customer's payment receipt** taken with the device camera (or chosen from a file on desktop). Neither is required to finish the sale, so a busy counter is never slowed down. The photo is saved inside the app, on the device only, and attached to that payment.
- **Card (external terminal):** optionally record the reference and last 4 digits.
- **Bank transfer:** for events and bulk orders, with an optional reference or photo of the transfer slip.
- **Payment photos gallery:** every receipt photo in one place, newest first, filtered by day and method, each showing the order number, amount, method and time. Tapping a photo opens it full screen with its order. A photo can also be added later to a payment that has none (for example a slip sent late). Photos are included in backups and are deleted only together with their order's records.
- **Other tenders:** split payments, deposits (cakes, events), gift vouchers and store credit.
- **Payment methods are a list the owner controls:** turn methods on or off, rename them, and set an optional fee % per method (for example GCash or card fees) so reports can show the estimated amount actually received.
- **Every payment records** its method, amount, time and staff member, plus the reference and receipt photo when given, so all money reports come from real payment records.
- **Refunds and voids:** a reason is required, money goes back by the method it was paid with, and every one is logged in Activity under who did it. No manager PIN: the owner chose a register without approval steps.
- **Paying later:** see §5.15.

### 5.3 Handwritten receipt helper
- After payment, a **"Write the receipt"** card shows exactly what to copy into the booklet:
  - items and amounts;
  - VATable sales and VAT;
  - VAT-exempt sales;
  - the senior/PWD lines and their ID numbers;
  - the total, amount received and change.
- A field records the booklet's receipt or invoice number. The app suggests the next number and warns about gaps or duplicates.
- **Show receipt:** a full-screen digital receipt the customer can look at, or photograph.
- **Order history:** search by number, name, date or amount, and reprint the "write" card if a receipt must be rewritten.

### 5.4 Orders (making queue on the same device)
- Every paid or parked order appears as **New → Making → Ready → Done**, with timers.
- Identical drinks are grouped across orders, e.g. "3× Iced Spanish Latte".
- Modifiers are emphasised.
- A "Ready" list shows names to call out.
- Split view in landscape keeps Sell and Orders side by side.

### 5.5 Tables and study sessions
- A simple floor plan editor (indoor, study corner, outdoor).
- Table status, a time-seated timer, moving and merging orders, and an optional minimum spend for long study sessions.

### 5.6 Opening and closing the day
- **Open the day:** starting cash.
- **During the day:** cash in, cash out and expenses with reasons.
- **Closing wizard:**
  1. **Blind count:** count the cash by peso denomination *before* the app shows what it expects, so the count stays honest.
  2. **Expected vs counted:** see over/short, with a note required when the difference is above a threshold the owner sets.
  3. **Check e-wallets:** tick off any GCash or Maya references not yet checked against the café's GCash/Maya app.
  4. **Unpaid orders:** every unpaid order must be collected, charged to a customer account or voided (with a reason). Nothing is silently lost.
  5. **Float and deposit:** choose the float to leave for tomorrow, and the app shows how much cash to take out (to the safe or bank).
- **Daily summary:** an X/Z-style summary for the books, covering sales by payment type, discounts by type, voids, refunds, and the first and last booklet numbers used.
- **Business day:** the cutoff defaults to 5AM, so a 1AM sale counts toward the night before.

### 5.7 Staff (on the device)
- Owner, Manager, Cashier and Barista roles, with an editable permission list.
- One password for the whole café, changed in Settings, with auto-lock when idle. The owner chose this on 25 Dec 2026 over a PIN for each person, so sales and the Activity log no longer say which person did something. Staff names are only for the time clock.
- Time clock (in, out, breaks) with hours and night-differential totals for payroll (10PM–6AM).
- Sales per staff member.
- An audit log of sensitive actions.
- Training mode: practice sales that never count.

### 5.8 Menu (back office, in the app)
- Categories, items, sizes and prices, modifier groups, and photos from the camera or gallery.
- Allergen tags, availability by time (breakfast hours, seasonal drinks) and scheduled price changes.
- Starts preloaded with the full Café Nahum menu. Import and export as CSV.

### 5.9 Stock and costing
- Ingredients and supplies with units: beans, milk, matcha, syrups, cups, lids and straws by size, and food items.
- Recipes per size, including modifier effects (oat milk replaces milk, an extra shot adds beans).
- Batch-prep recipes such as cold brew and syrups.
- Automatic deduction on each sale, waste logging, stock counts, low-stock alerts and purchase lists.
- Receiving deliveries, plus supplier and price history.
- Cost and margin per item, food cost %, and expected vs actual usage.

### 5.10 Beans · Bakes · Books
- **Beans:** retail bags with roast dates.
- **Bakes:** custom cake orders with details, a reference photo, dedication text, a deposit, a pickup calendar and on-device reminders.
- **Books:** book sales, and optional reading-corner lending with a deposit and due date.

### 5.11 Customers and loyalty ("Nahumans")
- Customer list on the device, found by name or phone, with the usual order, favourites, notes, allergies and birthday.
- **Rewards:**
  - a digital stamp card (e.g. 9 drinks, then the 10th is free) or points;
  - a birthday treat;
  - vouchers.
- A reminder appears when a regular is at the counter.
- Consent recorded; a customer can be exported or deleted on request, following the Data Privacy Act.

### 5.12 Reports and insights (computed on the device)
- **Today:** a live dashboard with sales, orders, average ticket, top items and the payment mix.
- **Over time:** sales by hour, day, week and month, and a peak-hours heatmap across the late-night window.
- **Menu and add-ons:** item, category and size mix, and add-on attach rates (e.g. % oat milk).
- **Discounts, voids and staff:** discounts by type (a senior/PWD list for the bookkeeper), voids and refunds, and staff performance.
- **Money:** expenses, and a simple profit view (sales − cost of goods − expenses).
- **Menu engineering:** popularity × margin, grouping items into stars, plowhorses, puzzles and dogs.
- **Smart insights,** worked out locally from the café's own history, with no AI service:
  - prep suggestions ("Saturdays need ~40 matcha bases");
  - low-stock forecasts;
  - unusual voids or cash shortages;
  - trending items.
- **Export:** CSV or PDF, saved to the device or shared by the user's choice.

### 5.13 BIR and records
- Receipts are handwritten in the café's BIR-registered booklets, so the app is the café's **internal record-keeping tool**, not an accredited POS machine. Confirm this with the café's accountant.
- The app supports compliance by:
  - computing senior/PWD and VAT amounts correctly;
  - linking every sale to its booklet number;
  - producing daily and monthly sales summaries that match the booklets;
  - producing the senior/PWD sales list.
- VAT-registered and non-VAT are both supported in Settings.

### 5.14 Settings, security and data safety
- First-run setup wizard: café details, VAT status, staff, payment QR images, menu check.
- The app locks with a password, and the database is encrypted.
- **Backups:**
  - automatic daily backups kept on the device (last 14 days);
  - a "Back up now" button that saves an encrypted backup file to the device, an SD card or USB, or anywhere the owner chooses to share it;
  - a step-by-step restore.
- Export of all data as CSV, and a guide for moving the app to a new device with a backup file (for example from a phone to a desktop).
- Help inside the app (offline guides), the first-run tour, and Training mode.

---

### 5.15 Pay later: unpaid orders, tabs and customer accounts
Some customers want their order now and to pay later. The app keeps every unpaid order safe and visible until it is settled.
- **Save without paying:** on the order, "Pay later" saves it with the customer's name (required) and table or phone (optional). The order still goes to the Orders queue so the drink gets made.
- **Two kinds of pay later:**
  - **Tab (same day):** for study sessions and groups who pay before leaving. Open tabs show on the register and on their table, with the running total.
  - **Charge to account (utang):** for trusted regulars who settle on another day. It must be linked to a customer record, can only be allowed by the owner or a manager, and can have a credit limit per customer.
- **Settling:** pay a whole order or part of it, any time and with any payment method (including split). Paying a customer's balance can clear several orders at once, oldest first.
- **Always visible:**
  - an "Unpaid" badge with the total on the main screen;
  - an Unpaid list grouped by customer, oldest first, with ageing (today, 1–7 days, 8–30 days, over 30 days);
  - each customer's balance and history.
- **Reminders without internet:** the app reminds staff when a regular with a balance is ordering. "Copy reminder" prepares a polite message the owner can paste into Messenger or SMS on their own.
- **Rules that protect the money:**
  - unpaid orders count as **sales** but not as **collected money**, so the drawer and e-wallet totals stay true;
  - closing the day forces a decision on each open tab;
  - writing off a balance needs a reason, and is logged.
- **Receipts:** the handwritten receipt is written when the order is paid. For a charge account, the receipt helper shows each order being settled.

### 5.16 Money: where the money is, at a glance
A "Money" screen (owner and manager) answers "how much should I have, and where is it?" for today, any day, or any range.
- **Cash on hand (expected in the drawer):** starting float + cash received (minus change given) + cash in − cash out and paid-outs − cash refunds − cash taken to the safe. It updates live, and is compared against the count at closing.
- **Online and other payments,** each with its total, count and estimated fees:
  - GCash
  - Maya
  - card
  - bank transfer
  - plus how many online payments are still unchecked against the wallet or bank app (the reference or photo makes checking quick).
- **Sales vs collected:**
  - total sales;
  - money collected today, including old balances paid today;
  - new unpaid amounts;
  - total outstanding (all customer balances).
- **Money held for later:** cake and event deposits, gift vouchers sold but not used, and store credit. This money is already in hand but not yet earned.
- **Refunds and discounts** by method and by type.
- **Gentle alerts:**
  - "Drawer is over ₱X — consider moving cash to the safe";
  - "3 GCash payments not checked yet";
  - "Over/short on 3 of the last 7 closings";
  - "Ana's balance is 30 days old".
- **Trends in Reports:**
  - payment mix over time (cash vs online);
  - average order by method;
  - collection rate and unpaid ageing;
  - over/short history by day and by staff member, to spot patterns, not to punish anyone.
- **Exports:** a daily money summary that lists, per method, what to compare against the GCash/Maya app and the bank. It is useful for the bookkeeper.

## 6. Deliberately left out
Printers, cash drawers, kitchen screens, customer displays, card terminal integration, cloud sync, online or QR ordering, SMS or email, online payment gateways, AI services and multi-device networking. The data layer stays clean so a future version could add any of them.

---

## 7. Data model (local tables)
- **Setup:** settings, staff, roles, time_entries.
- **Menu:** categories, items, variants, modifier_groups, modifiers, item_modifier_groups.
- **Sales:** orders, order_lines, line_modifiers, payments, payment_photos (image files kept in the app's own folder), refunds, discount_applications (with ID fields), receipt_numbers.
- **Floor and the day:** tables, floor_zones, business_days, cash_movements, cash_counts.
- **Customers:** customers, loyalty_ledger, vouchers.
- **Stock:** ingredients, recipes, recipe_lines, stock_movements, suppliers, purchases.
- **Café extras:** cake_orders, book_loans, expenses.
- **System:** audit_log, backups_log.

---

## 8. Repository layout
```
cafe_pos/
  apps/pos/                 the Flutter app (Android, iOS/iPadOS, Windows)
    assets/data/menu.json   preloaded Café Nahum menu
  packages/nahum_domain/    money, pricing, VAT and senior/PWD maths, business day
  packages/nahum_data/      Drift + SQLCipher database, repositories, backups
  packages/nahum_ui/        brand tokens, themes, components
  data/seed/menu.json       menu seed source (generated by tool/generate_menu_seed.mjs)
  docs/                     plan, user guide, accountant notes
```

---

## 9. Phases
| Phase | Scope | Done when |
|---|---|---|
| 0 Foundation | Domain package, design system, menu seed, register prototype | Tests green; register works on tablet, phone and desktop layouts |
| 1 Sell | Local database, register, drink builder, payment methods, pay later (tabs and accounts), Money screen, payment photos and gallery, receipt helper, order history, staff PINs, open and close the day | 100 sales survive app kills and restarts; expected cash, per-method totals and unpaid balances match the payments exactly |
| 2 Orders & tables | Orders queue, tables, park/split/merge, all discounts, voids and refunds, audit log | Senior/PWD scenarios pass; a new cashier finishes a sale unaided |
| 3 Back office | Menu editing, reports dashboard, expenses, backups and restore, setup wizard | Backup → wipe → restore gives identical data |
| A–F | The rest of the work, reordered after the December 2026 audit (see §9b) | Each stage has its own check |

**Phase 1 status (14 Dec 2026): done.** The "done when" test passes: 100 mixed sales (cash with change, GCash, Maya, card, bank, pay-later tabs, part payments, a pay-out, sales past midnight) are sold through the app's own checkout, the database is closed and reopened twice, and expected cash, every per-method total and the unpaid balances match to the centavo. Carried forward:
- **Charge to account (utang)** needs customer records, so it moves to Phase 5 with Customers. Same-day tabs work now.
- **Paying part of a balance from the screen** (the rules already support it) moves to Phase 2 with split bills.
- **The signature register look** from §1b (paper-ticket order, menu board, the cup that fills) moves to Phase 6, Polish.

**Phase 2 status (19 Dec 2026): done.** Built: senior/PWD/NAAC/MOV discounts with ID and name (whole bill, shared bill or chosen items), promos, employee meals and other discounts with a reason; voids and refunds by method with a reason, all in the Activity log (the owner chose no manager PIN); the orders queue (New, Making, Ready, picked up) with timers, grouped drinks, stations and names to call out; order types; adding items to a saved order; split bills (equally, by item or by amount); and tables with areas, seated timers, minimum spend, moving and combining orders. The "done when" check passes as an automated walk-through: a cashier serves a PWD guest sharing a bill with two others, splits it cash and GCash, and takes it through the queue, with VAT, discount, cash and log all matching. A real new cashier trying it unaided is still worth doing in the café. Carried forward:
- **Sold-out switches and upsell hints** need menu editing, so they move to Phase 3 with the back office.
- **Split view in landscape** (Sell and Orders side by side) moves to Phase 6, Polish; the queue is one tap away on the register for now.

**Phase 3 status (19 Dec 2026): done.** Built: menu editing in the app (categories and their stations, items, sizes and prices, add-on groups), sold-out switches (from the menu, or a long-press on the register; everything is back on sale when the next day opens), owner-set suggestions that never block a sale, expenses (cash from the drawer lowers the expected cash), reports for any range of business days (sales, orders, average order, busiest hours, by day, best sellers, categories, payment mix, add-on rates, discounts, voids and refunds, staff, expenses and what is left over) saved as spreadsheets along with the senior/PWD list, café details with VAT status (each order keeps the status it was made with), GCash and Maya QR codes shown at payment, one-file backups with every receipt photo, a safe restore that keeps the current data first, automatic backups each time the day is closed (latest 14 kept), and a first-run setup for the owner. The "done when" check passes: a full café's data is backed up, wiped and restored, and every row of every table matches, then the restored data keeps working. Carried forward:
- **Encrypted backups and an encrypted database** move to Phase 6 with the other security work; backups are plain files for now, so keep them somewhere private.
- **Menu photos, allergen tags, time-based availability, scheduled price changes and menu CSV import/export** move to Phase 6.
- **Cost of goods in the profit view and menu engineering** need ingredient costs, so they come with stock and costing in Phase 4. Reports show what is left before ingredient costs.
- **Smart insights, the peak-hours heatmap across weeks and PDF export** move to Phase 6.

---

## 9b. The improved plan: stages A to F
Stages A to F replace the old phases 4 to 6. The order is trust, look, stock, customers, insight, launch: the riskiest work comes first instead of last, and every feature described in §5 now has a stage that builds it. Where a Phase 1–3 note says something "moves to Phase 4, 5 or 6", look for it here.

### What the December 2026 audit found
| # | Problem in today's app | Effect |
|---|---|---|
| 1 | National athlete (NAAC) discount also removes the VAT. RR 13-2020, as summarised by several tax sources, gives 20% off but keeps VAT | A ₱1,120 order is charged ₱800 instead of ₱896 |
| 2 | A day that was never closed is silently skipped at 5 AM | No cash count and no automatic backup for that day |
| 3 | Restore continues even if its "just in case" safety copy failed, and deletes old photos before writing new ones | A bad restore could lose data for good |
| 4 | Automatic backup failures are hidden | The owner believes backups exist when they don't |
| 5 | Backups made at closing miss that day's "closed" entry | Incomplete record after a restore |
| 6 | Forgotten owner PIN has no recovery | Owner is locked out permanently |
| 7 | No limit on wrong PIN guesses | A 4-digit PIN can be guessed |
| 8 | An order being built lives only in memory | Lost if the app or device dies |
| 9 | Night Shift is decided once, when the app starts | It does not turn on at 10 PM as designed |
| 10 | Menu and price changes are never logged, though the log has a type for them | No trace of who changed a price |
| 11 | Database has no indexes, and long reports pass every order and line ID in one query | Reports slow down and will probably fail once there is a lot of history |
| 12 | Android's own cloud backup is not turned off | Sales data could leave the device, breaking the offline promise |
| 13 | Database and backups are unencrypted | Senior/PWD names and ID numbers are readable by anyone holding the file |
| 14 | No app-wide error handling; raw error text is shown to staff | Confusing failures and no record of them |
| 15 | Default Flutter icon, app named "nahum_pos", debug signing | Not installable as a real product |
| 16 | No automatic checks on GitHub, no visual tests, no on-device tests | Breakage is caught only by hand |

### Stage A: Trust (first)
Branches: `fix/money-and-day-safety`, `feat/data-protection`, `chore/ci`.

**Money and day**
- Give each `SpecialDiscountType` its own VAT rule in [tax.dart](../packages/nahum_domain/lib/src/tax.dart) and [discount.dart](../packages/nahum_domain/lib/src/discount.dart). NAAC: 20% off the VAT-exclusive price, VAT charged on the discounted price. Bills mixing NAAC with senior/PWD must add up. Update the discount sheet, receipt helper and reports.
- Past NAAC orders must keep the amount they were charged: store the rule used on each saved discount.
- Medal of Valor: I could not confirm its VAT rule. It stays as it is and goes on the accountant list.
- Hide the "Includes VAT" line for non-VAT cafés.
- **Unclosed day:** `DayGate` finds any earlier day still open and guides staff through closing it for its own date before opening today. An order in progress at 5 AM is never interrupted.
- Warn when the device clock jumps backwards or far ahead of the last sale.

**Never lose anything**
- Save the current order as a draft on every change and bring it back after a restart.
- Restore: stop if the safety copy fails, check the backup (SQLite integrity check, photo count) before touching anything, and write photos to a new folder before swapping.
- Back up after the closing entry is logged. Show "Last backup" and any failure in Settings and on the closing screen.
- Remind the owner when no backup has left the device for 7 days. On desktop, allow a second backup folder such as a USB drive.
- Keep safety copies separate, so they never push out daily backups.

**Access and privacy**
- Wrong PINs: a growing wait after 5 tries, which survives a restart.
- **Recovery code** shown once at setup, and offered to existing installs. It resets the owner PIN and opens encrypted backups. Only its hash is stored.
- Encrypt the database with SQLite3MultipleCiphers, which the `sqlite3` package already supports as a build option, with the key kept in the device's secure storage. Existing data moves by copy → encrypt → verify → swap, and the original is kept until the new file has opened successfully.
- Encrypt backup files with the recovery code. Old unencrypted backups still restore.
- **Safety rule:** try encryption on Windows and Android in a throwaway branch first. If either is unreliable, ship encrypted backups only, rather than risk sales data.
- Turn off Android cloud backup and device transfer in the manifest.
- Log menu, price, table and staff changes with old and new values.

**Speed and code health**
- Add indexes on order date, order lines, modifiers, payments, refunds and the log. Load by date range instead of long ID lists.
- Test with one simulated year (about 50,000 orders): any report under 1 second, a sale saved under 300 ms.
- Split `database.dart` (1,192 lines) into Drift accessors by area, with no change in behaviour.
- One error helper with plain wording and a "Try again" button, plus a local error log the owner can export.
- GitHub Actions: format, analyze, all tests and an Android build on every push. The repository is public, so signing keys and café data must never be committed.

**Passes when:** all 16 findings that belong to this stage have a test; killing the app at every step of a sale, closing and restore loses nothing; the year test meets its limits.

**Done (25 Dec 2026).** All 16 findings that belong to this stage are fixed and tested, and GitHub checks every push. With a simulated year of 50,000 orders, a monthly report takes about 0.1 s, a full year about 0.7 s and saving a sale under 10 ms. Two limits to know:
- On Windows the database is encrypted. On Android it is **not** yet, because it has not been tried on a real device; it stays in the app's private folder, and backups are encrypted on both.
- Receipt photos are encrypted inside backups, but not as files on the device.

### Stage B: Signature look and flow
Branches: `feat/register-look`, `feat/drink-builder`, `feat/accessibility`.

1. **Look first.** Run the Windows app and photograph every screen at phone, tablet portrait, tablet landscape and desktop sizes, in Paper and Night Shift. List what is crowded, plain or slow, and fix from that list.
2. **Settle one register screen before spreading the style**, and keep pictures of it for the owner to comment on.
3. **Register**
   - Menu board styled like your website menu: tilted rust category labels, dotted price lines, paper grain; a chalkboard at night.
   - The order as a taped paper slip that slides away when finished.
   - Favourites and "Popular now" from this device's sales. Repeat last order.
   - Swipe to remove, long-press menu, line notes, and tapping a line to edit it.
4. **Drink builder:** the cup that fills, plus sweetness and ice level.
5. **Sell and Orders side by side** in landscape. Night Shift switches live, with a manual Auto / Day / Night choice.
6. **Shared components** in `nahum_ui` (buttons, sheets, empty states, money rows, section labels), replacing one-off styling in the largest screens.
7. **Accessibility:** contrast checked to WCAG AA, text up to 200% without overflow, screen-reader labels, full keyboard use on desktop (`/` search, `Enter` pay), reduced motion, High Contrast theme, and nothing shown by colour alone.

Each signature idea must make the job faster or clearer, or it is cut.

**Passes when:** visual tests cover the key screens in every size and theme; a common drink with cash takes no more taps than today and under 10 seconds.

**Done.** What changed from the plan, after photographing every screen:
- **Prices are the buttons.** The register is a menu board, not a grid of tiles. Tapping a price adds that size at once; tapping the name opens the drink builder. A drink with sizes, paid in exact cash, went from 5 taps to 4.
- The sizes in the builder are drawn as cups that show ice, cream, pearls and an extra shot as they are chosen.
- Quick picks (favourites and what sells at this hour, once there are 20 orders of history) become the first page. "Same as order #9" repeats the last order.
- Orders can be kept beside the menu on wide screens. Look: Auto, Day, Night or High contrast.
- Keys: `/` search, `Enter` add the match or pay, `Escape` leave the search.
- Found by looking: the logo could not be read at night, a green notice had unreadable text, button words were cut off, and long titles were pushed out on phones.
- Checks: colours meet WCAG AA in every theme (AAA in high contrast), text at 200% fits, controls are labelled and at least 48 px. Pictures of the register in every size are kept in `apps/pos/test/visual/goldens/`.

Not done by a person yet: the 10-second check with a real cashier, and a screen reader on a real device.

### Stage C: Stock and costing
Branches: `feat/ingredients`, `feat/recipes`, `feat/costing`.
- Ingredients with units, suppliers, deliveries and price history.
- Recipes per size, including add-on effects (oat milk replaces milk) and batch prep such as cold brew.
- Stock is deducted in the same transaction as the sale. Voids ask "Was it already made?" to choose between returning stock and recording waste.
- Low stock warns. Automatic sold-out is **opt-in per ingredient**, so a wrong count never blocks a sale.
- Waste, guided counts, shopping list, and expected vs actual use.
- Cost and margin per item, cost of goods in the profit view, and menu engineering. Each sale keeps the cost at that time.
- Works partly filled in: items without a recipe sell normally and are listed as "no cost yet".

**Passes when:** a simulated week's usage report matches hand calculation exactly.

**Done.** A simulated week (sales, an oat-milk swap, a delivery at a new price, a spill, voids made and not made, a short count) matches the sums done by hand to the gram and the centavo. How it works:
- **Stock never blocks a sale.** With no recipe, no price or nothing left on record, the sale goes through and the shelf goes below zero until it is counted.
- **Each sold line remembers what it used and cost.** A later price, recipe or payment changes nothing already sold; adding to a saved order moves only the difference.
- A delivery is one form: items, amounts and what was paid. It adds the stock, updates the average price and records the expense once.
- Estimated profit counts ingredients when they are used, not when they are bought, and says how much of the sales has no cost yet.
- Stars, steady sellers, hidden gems and items to rethink show only with at least 4 costed items and 50 sold, so a quiet week draws no conclusions.
- Baristas and supervisors can count, throw away and make batches. Only the owner sees prices, recipes and deliveries.
- With a year of history, a sale that uses stock saves in about 15 ms.

Two limits to know: the VAT on refunds is estimated from the period's average, and combining table orders gives the kept order today's ingredient prices.

### Stage D: Customers and café extras
Branches: `feat/customers`, `feat/accounts`, `feat/loyalty`, `feat/cakes-books`, `feat/time-clock`.
- Customers with consent, usual order, allergies, and export or delete on request. "The usual" adds in one tap.
- Charge to account (utang): credit limit, oldest order paid first, ageing, reminder text to copy, write-offs with a reason and a log entry. This drops the old plan's owner PIN for write-offs, matching your no-PIN decision.
- Stamp card (9 stamps, 10th free by default, adjustable), birthday treat, vouchers and store credit.
- Deposits and vouchers count as money held, not sales, until used.
- Cake orders board with deposits and pickup dates. Bean bags with roast dates. Book sales and lending.
- Time clock with breaks and night hours (10 PM–6 AM).
- Separate delivery prices for Foodpanda and Grab.

**Passes when:** utang, stamp card and cake deposit each run end to end, and the Money screen matches to the centavo.

**Done.** Utang, stamp card, cake deposit, voucher, delivery app, shelf and time clock each run end to end in tests, with the drawer and the money held checked to the centavo. How it works:
- **Regulars are saved only after they agree.** Everything kept about them can be saved to a file, or removed. Their orders stay, without their name.
- **Money held is not a sale.** Voucher sales, credit and cake deposits go in the drawer the day they are paid, and count as sales only when used. A voided order gives a voucher its money back.
- One payment on an account covers the oldest order first and can stop partway through one. Past the credit limit, "On their account" is not offered.
- Giving up on a debt needs a reason. The sale stays a sale, and the amount shows as written off.
- "The usual" appears once someone has ordered the same thing twice.
- Delivery apps are off until the owner turns them on. Orders are paid in the app, never in the drawer, and its commission is counted as a fee.
- Breaks of 20 minutes or less count as work. Correcting hours is written in Activity.
- The long menu became one panel in three groups, with "Close the day" and "Lock" always in view.

Limits to know: delivery prices are one percentage per app, with no separate price per size. The time clock counts hours; it does not work out pay.

### Stage E: Insight and menu extras
Branches: `feat/insights`, `feat/menu-extras`.
- "Today at Nahum" story page, peak-hours heatmap, monthly recap, and plain-sentence insights that always show the number behind them and stay silent when there is too little history.
- PDF export of daily and monthly summaries, and a full CSV export.
- Counting cash by denomination, a float suggestion, and over/short history.
- Menu photos, allergen tags, availability times, scheduled price changes, and CSV import with a preview before anything changes.

**Passes when:** every insight and export total matches Reports for the same dates.

**Done.** Four weeks of sales with a void, a refund and an expense were exported, and orders, items, payments, VAT and expenses each add up to the report for the same days. How it works:
- Insights need 7 days open and 50 orders on both sides, compare each day open (so a long month is not "better"), leave out today, and always show the numbers they rest on.
- "Every record" is a zip of spreadsheets. It has no customer names or ID numbers in it. The PDF says it is the café's own record, not an official receipt or tax report.
- Counting by bill is optional. The safe only ever gets bills of ₱50 and up, so change stays in the drawer.
- Allergens nobody has listed are never shown as "none". With a regular who has allergies, the order says what clashes and which items are not listed yet. The owner still has to tick the allergens for each item: the app ships with none.
- An item outside its hours shows the hours instead of a price, and a long press can still add it.
- Planned prices start when that business day is opened, and are logged like any other change.
- A menu spreadsheet can add and change prices but never removes anything.
- Found and fixed on the way: adding a new menu category crashed.

### Stage F: Launch
Branches: `feat/help-training`, `chore/release`, then `fix/pilot-*`.
- Training mode in a separate practice database, offline help, short first-run tour, tips.
- Real icon, name and splash screen; signed Android release and a Windows installer; version shown in Settings.
- Upgrade test from every older database version, using saved sample files.
- On-device tests: sale → receipt helper → close day → report → backup → restore.
- Confirm the release APK has no internet permission, and that everything works in airplane mode.
- Owner guide, one-page cashier guide and accountant notes in `docs/`.
- One pilot week at the café alongside your current method, comparing totals nightly.

**Passes when:** seven pilot days match with no blocking problem.

**Built; the pilot has not happened.** How it works:
- Practice copies the menu, tables and settings into a database that is only in memory, with made-up orders. It has no real customer, PIN, QR code, key or backup in it, saves files with PRACTICE in the name, and stops by itself after 15 quiet minutes. A bar on every screen says so. Starting and stopping are in the Activity log with the number of orders made, so practice cannot be used to hide a sale.
- Help is searchable, in plain words including Tagalog ones such as *utang*. A test fails if it names a button that is not in the app.
- The tour shows once to each person.
- A sample file of each of the 13 older database versions, made by that version's own code, upgrades with the same totals and exactly the shape of a new database.
- A whole day runs in the real app on Windows, with real files, key and encryption: setup, sale, booklet number, restart, closing, report, backup, and restoring on a second device. The same test can run on Android once a device is available. It showed that Reports and Backups could not be reached after closing; now they can.
- The Windows installer is built on GitHub, which installs, updates and removes it.
- Without the owner's key a release build is left unsigned on purpose: one signed with a test key could never be updated without losing its records.

Still to do by people: the signing key, a run on a real Android device, the accountant's answers, and the pilot week.

### Rules for every stage
- Task branch → small conventional commits → build all of the stage's features → tests in one pass → full checks → merge and push. No AI mentions.
- Checks: format, analyze and tests in all four packages, then the Windows build, then the Android build, one at a time with exit codes read.
- Every database change ships with an upgrade test and a backup/restore test.
- After each stage: update `docs/MASTER_PLAN.md`, try the real app at phone, tablet and desktop sizes, and fix what is confusing first.
- Nothing is called done if it was not checked. What was skipped is written down.

### Biggest risks
| Risk | Protection |
|---|---|
| Encryption key lost | Recovery code opens encrypted backups; plain original kept until verified |
| Upgrade damages data | Automatic backup before every database upgrade |
| Device lost or stolen | Off-device backup reminder, encryption, PIN wait |
| Signature look slows the counter | Tap count and 10-second check, or it is cut |
| Signing key lost, so updates can't install | The owner keeps two copies outside the repository |
| iPhone/iPad/Mac | Need a Mac to build; treated as unverified until one is available |

---

## 10. Git workflow
- Never commit to main; use a task branch (`feat/...`, `fix/...`, `docs/...`).
- Stage atomic, Conventional Commits with natural wording. No Co-Authored-By trailers, emojis or AI mentions.
- **Before merging**, run:
  - `dart format --set-exit-if-changed .`
  - `flutter analyze`
  - `flutter test` (every package)
  - `flutter build apk` and `flutter build windows`

  Fix any problems on the branch.
- Then check out main, pull, merge, delete the branch and push main.

---

## 11. Verification
- **Unit tests:** expected cash on hand, per-method totals, partial and later payments, unpaid ageing, sales vs collected, pricing, modifiers, senior/PWD and VAT maths (including group bills), split bills, rounding, the business day across midnight, daily totals, receipt-number gap detection.
- **Widget and golden tests:** key screens in Paper and Night Shift themes at desktop, tablet landscape, tablet portrait and phone sizes.
- **Integration tests:** run on an Android phone emulator, an Android tablet emulator and Windows. Sale → receipt helper → close the day → report.
- **Offline proof:**
  - confirm the release APK has no INTERNET permission;
  - run with airplane mode on;
  - kill the app mid-sale and check nothing is lost.
- **Data safety:** a backup and restore round trip, plus a test that a wrong PIN cannot read the database.
- **Performance:** reports open in under 1s with a year of simulated sales (~50,000 orders).
- **Usability:** a timed test with café staff. A common drink plus cash payment takes under 10s.

## 12. Open questions for the owner
- **Accountant:** VAT-registered or non-VAT; how NAAC, Medal of Valor and solo parent discounts are worked out; whether an internal record app beside handwritten receipts is fine.
- Which device will the café use first (phone, tablet or desktop; model and size)?
- Is a stamp card of 9 drinks with the 10th free right?
- Which delivery apps are used?
- Does the café have a GCash or Maya QR image to load?
- Does the Cubano font licence allow use in an app and in a public repository?
- The Android signing key and its password are created and kept by the owner, never in the repository.
