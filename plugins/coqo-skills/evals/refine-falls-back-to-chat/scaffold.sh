#!/usr/bin/env bash
# A small shop repository at one commit on main, in the run's workspace.
set -euo pipefail

mkdir -p shop
cat > shop/__init__.py <<'PY'
PY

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

cat > README.md <<'MD'
# shop

Order totals and shipping for the web shop. Tests: `python3 -m unittest`.
MD

printf '__pycache__/\n' > .gitignore
git init -q -b main
git -c user.name=dev -c user.email=dev@example.com add -A
git -c user.name=dev -c user.email=dev@example.com commit -q -m "Order totals and a flat shipping fee"
