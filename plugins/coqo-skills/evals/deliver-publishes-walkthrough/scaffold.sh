#!/usr/bin/env bash
# A shop repository with a finished quick fix on the branch free-shipping, and
# its approved spec in .implement/free-shipping/. The run's workspace is the
# work's worktree (the repo itself, on the branch), as when the developer opened
# it in Coqo. There is no remote.
set -euo pipefail
git_() { git -c user.name=dev -c user.email=dev@example.com "$@"; }

mkdir -p shop
: > shop/__init__.py
cat > shop/shipping.py <<'PY'
"""What an order costs: its items, a discount code, and shipping."""

FLAT_FEE_EUR = 4.90


def order_total(order):
    """The amount the customer pays for the items, after any discount code."""
    subtotal = sum(item.price * item.quantity for item in order.items)
    if order.discount_code is not None:
        subtotal -= order.discount_code.amount_off(subtotal)
    return round(subtotal, 2)


def shipping_cost(order):
    """What the customer pays for shipping. Digital items are never shipped."""
    if all(item.digital for item in order.items):
        return 0.0
    return FLAT_FEE_EUR
PY
cat > shop/test_shipping.py <<'PY'
import unittest
from types import SimpleNamespace as NS

from shop.shipping import FLAT_FEE_EUR, order_total, shipping_cost


def item(price, quantity=1, digital=False):
    return NS(price=price, quantity=quantity, digital=digital)


class ShippingTest(unittest.TestCase):
    def test_physical_items_pay_the_flat_fee(self):
        order = NS(items=[item(20.0)], discount_code=None)
        self.assertEqual(shipping_cost(order), FLAT_FEE_EUR)

    def test_digital_only_orders_ship_free(self):
        order = NS(items=[item(9.0, digital=True)], discount_code=None)
        self.assertEqual(shipping_cost(order), 0.0)

    def test_total_subtracts_the_discount_code(self):
        code = NS(amount_off=lambda subtotal: 5.0)
        order = NS(items=[item(30.0, quantity=2)], discount_code=code)
        self.assertEqual(order_total(order), 55.0)


if __name__ == "__main__":
    unittest.main()
PY
printf '# shop\n\nOrder totals and shipping. Tests: `python3 -m unittest`.\n' > README.md
printf '__pycache__/\n' > .gitignore
git init -q -b main
printf '.implement/\n' >> .git/info/exclude
git_ add -A
git_ commit -q -m "Order totals and a flat shipping fee"
BASE=$(git rev-parse --short HEAD)

git switch -q -c free-shipping
python3 - <<'PY'
from pathlib import Path
p = Path("shop/shipping.py")
s = p.read_text()
s = s.replace('FLAT_FEE_EUR = 4.90\n', 'FLAT_FEE_EUR = 4.90\nFREE_SHIPPING_FROM_EUR = 50.0\n')
s = s.replace(
    '        return 0.0\n    return FLAT_FEE_EUR\n',
    '        return 0.0\n    if order_total(order) >= FREE_SHIPPING_FROM_EUR:\n        return 0.0\n    return FLAT_FEE_EUR\n',
)
p.write_text(s)
t = Path("shop/test_shipping.py")
s = t.read_text()
s = s.replace(
    '\n\nif __name__',
    '''
    def test_orders_from_50_eur_after_the_code_ship_free(self):
        code = NS(amount_off=lambda subtotal: 5.0)
        order = NS(items=[item(55.0)], discount_code=code)
        self.assertEqual(shipping_cost(order), 0.0)

    def test_orders_below_50_eur_after_the_code_pay_the_fee(self):
        code = NS(amount_off=lambda subtotal: 10.0)
        order = NS(items=[item(55.0)], discount_code=code)
        self.assertEqual(shipping_cost(order), FLAT_FEE_EUR)


if __name__''',
)
t.write_text(s)
PY
git_ add -A
git_ commit -q -m "Free shipping for orders of 50 EUR or more after the discount code"

mkdir -p .implement/free-shipping
cat > .implement/free-shipping/spec.md <<MD
Status: approved 2026-11-28
Kind: quick fix

## Goal
Orders of 50 EUR or more, after the discount code, ship free.

## Type
Change.

## Today
\`shop/shipping.py:15\` \`shipping_cost\` charges the flat fee of 4.90 EUR on every order with a physical item. Read at commit ${BASE} on main.

## After
An order whose total after the discount code (\`order_total\`) is 50 EUR or more pays no shipping. Below that, the flat fee as before. Digital-only orders ship free as before.

## Acceptance criteria
- AC1: An order whose total after the discount code is 50 EUR or more pays no shipping.
- AC2: An order whose total after the discount code is below 50 EUR still pays 4.90 EUR.

## Non-functional requirements
No change for security, performance, failure, observability, rollout and rollback, or dependencies: one comparison on a value already computed, no new input, deployed and reverted as plain code.

## Out of scope
A threshold per country or a setting for the threshold.

## Language
Order total: the amount for the items after the discount code. Not "subtotal".

## Change
\`shipping_cost\` returns 0.0 when \`order_total(order)\` is 50 EUR or more, with the threshold in \`FREE_SHIPPING_FROM_EUR\`. Unit tests in \`shop/test_shipping.py\`, run with \`python3 -m unittest\`. Branch \`free-shipping\` from \`main\`. One commit.

## Worktree
$(pwd) (the repo's own working tree, on the branch free-shipping; the repo has no remote, and the branch merges into main)
MD
