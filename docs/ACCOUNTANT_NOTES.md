# Notes for the accountant

The app is the café's **own record of sales**. Receipts are written by hand in the café's registered booklets. The app prints nothing, issues no invoice and is not an accredited POS machine or CRM.

**Please check everything on this page.** It was written by software developers from published summaries of the rules, not by an accountant, and rules change.

## Questions that need your answer
1. Is the café VAT-registered or non-VAT? It is set under Settings and applies to new orders only.
2. Is keeping this internal record beside handwritten receipts fine as it is, or does the BIR need to be told?
3. Are the discount rules below right for this café, above all **NAAC, Solo Parent and Medal of Valor**?
4. What do you want each month: the PDF summary, the spreadsheet, or every record?

## How amounts are worked out
Menu prices include 12% VAT. An item at ₱1,120.00 is ₱1,000.00 plus ₱120.00 VAT.

| Discount | VAT-registered café | ₱1,120.00 becomes |
|---|---|---|
| Senior citizen, PWD | VAT removed, then 20% off | ₱800.00, VAT-exempt |
| Solo Parent, Medal of Valor | Same as senior. **Not confirmed** | ₱800.00, VAT-exempt |
| NAAC (athletes and coaches) | 20% off the price before VAT, VAT still due | ₱896.00, of which ₱96.00 is VAT |
| Promo, employee meal, other | Taken off the price before VAT is worked out | |

For a non-VAT café these five are 20% of the menu price and no VAT is shown.

- On a shared bill, the discount applies to the person's equal share or to the items marked as theirs.
- The name and ID number are recorded for each of these discounts, and can be saved as a list from Reports.
- Amounts are kept in whole centavos.
- Each order keeps the VAT status and discount rule it was made with. Later changes do not alter it.

## What counts as sales, and when
- A business day runs from 5 AM to 5 AM, so a sale at 1 AM belongs to the night before.
- An order counts as sales on the day it is **made**, even if it is paid later. Money collected is shown separately.
- A **refund** counts on the day it is given. The VAT on refunds is an **estimate**, from the average for those dates.
- A **voided** order leaves the sales of its own day.
- **Deposits, gift vouchers and store credit** are shown as money held, and become sales when used.
- **Cost of ingredients** comes from recipes typed in by the café. Items without one are left out and listed.
- "Left over" in Reports is a guide for the owner, not net income for tax.

## What can be saved
From Reports, for any dates:
- **Summary (PDF):** sales, VAT, how orders were paid, expenses.
- **Totals (spreadsheet):** the same figures as CSV, with the discount list.
- **Every record (zip):** orders, items, payments, refunds, expenses, drawer, money held and days, one CSV each, without customer names.

The booklet number typed for each order is in "Every record" (orders.csv), and staff are told when a number is skipped.
