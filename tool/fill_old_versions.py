"""Fills empty databases of older versions with the same small day.

The empty files came from checking out the last commit of each version and
letting that version create its own database:
    python tool/fill_old_versions.py <folder with v1.sqlite ...>
"""
import pathlib
import shutil
import sqlite3
import sys

OUT = pathlib.Path(__file__).resolve().parent.parent / (
    'packages/nahum_data/test/old_versions')
DAY = '2026-12-01'

# Sales are in the afternoon: that is the same business day in UTC, which is
# the clock of the computer that runs the checks on GitHub.


def at(hour, minute=0):
    return f'{DAY}T{hour:02}:{minute:02}:00.000+08:00'


def fill(db, version):
    def add(table, **values):
        columns = {r[1]: r for r in db.execute(f'pragma table_info("{table}")')}
        if not columns:
            return
        row = {k: v for k, v in values.items() if k in columns}
        for name, r in columns.items():
            needed = r[3] and r[4] is None and not (r[5] and r[2] == 'INTEGER')
            assert not needed or name in row, (version, table, name)
        names = ','.join(f'"{k}"' for k in row)
        db.execute(f'insert into "{table}" ({names}) values '
                   f'({",".join("?" * len(row))})', list(row.values()))

    add('staff_members', id='ana', name='Ana', role='owner', pin_salt='00',
        pin_hash='00', active=1, created_at=at(9))
    add('settings', key='name', value='Old Café')
    add('business_days', date=DAY, float=100000, opened_at=at(9),
        closed_at=at(23), counted_cash=143000, closing_note='Quiet')

    def order(n, price, quantity, method, tendered, total, vat, extra=0):
        gross = (price + extra) * quantity
        add('orders', id=f'o{n}', number=n, business_date=DAY,
            created_at=at(13 + n), customer_name=f'Guest {n}', staff_id='ana',
            gross=gross, total=total, vat=vat)
        add('order_lines', id=n, order_id=f'o{n}', position=0, item_id='latte',
            item_name='Latte', category_id='coffee', station='bar',
            variant_id='r', variant_name='Regular', variant_price=price,
            quantity=quantity, net=total)
        add('payments', id=f'p{n}', order_id=f'o{n}', method_id=method,
            method_name='Cash' if method == 'cash' else 'GCash',
            method_kind='cash' if method == 'cash' else 'eWallet',
            amount=total, tendered=tendered, at=at(13 + n, 5), staff_id='ana')

    order(1, 17500, 2, 'cash', 50000, 43000, 4607, extra=4000)
    add('line_modifiers', id=1, line_id=1, position=0, modifier_id='oat',
        name='Oat milk', price=4000)
    order(2, 17500, 1, 'gcash', 17500, 17500, 1875)
    add('refunds', id=1, order_id='o2', method_id='gcash', method_name='GCash',
        method_kind='eWallet', amount=5000, at=at(18), reason='Spilled')
    if version >= 5:
        # A senior: 112 with the VAT off is 100, less 20% is 80.
        order(3, 11200, 1, 'gcash', 8000, 8000, 0)
        add('order_discounts', order_id='o3', kind='statutory', rule_version=1)
        add('discount_holders', id=1, order_id='o3', position=0,
            type='seniorCitizen', id_number='TEST-1', name='Test Senior')


OUT.mkdir(exist_ok=True)
for file in sorted(pathlib.Path(sys.argv[1]).glob('v*.sqlite')):
    target = OUT / file.name
    shutil.copy(file, target)
    db = sqlite3.connect(target)
    fill(db, int(file.stem[1:]))
    db.commit()
    assert not db.execute('pragma foreign_key_check').fetchall()
    db.execute('pragma journal_mode=delete')
    db.execute('vacuum')
    db.close()
    print(target.name, target.stat().st_size)
