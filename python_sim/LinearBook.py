class LinearBook:
    def __init__(self):
        self.orders = {}

    def add_order(self, order_id: int, price: int, quantity: int, buy_sell: bool):
        if (order_id in self.orders):
            raise ValueError(f"Duplicate ID: {order_id}")
        self.orders[order_id] = {
            "price": price,
            "quantity": quantity,
            "buy_sell": buy_sell
        }

    def cancel_order(self, order_id: int, quantity: int):
        if (order_id not in self.orders):
            raise KeyError(f"ID not found: {order_id}")
        if (self.orders[order_id]["quantity"] < quantity):
            raise ValueError(f"Quantity to remove ({quantity}) is greater than quantity available ({self.orders[order_id]["quantity"]})")
        self.orders[order_id]["quantity"] -= quantity
        if (self.orders[order_id]["quantity"] == 0):
            del self.orders[order_id]

    def delete_order(self, order_id: int):
        if (order_id not in self.orders):
            raise KeyError(f"ID not found: {order_id}")
        del self.orders[order_id]

    def get_best_price(self, buy_sell: bool):
        prices = [p["price"] for p in self.orders.values() if p["buy_sell"] == buy_sell]
        if not prices:
            return None
        return max(prices) if buy_sell == True else min(prices)

def test_linear_book():
    book = LinearBook()
    book.add_order(order_id=1, price=1422500, quantity=100, buy_sell=True)   # buy @ 142.25
    book.add_order(order_id=2, price=1423000, quantity=50, buy_sell=True)    # buy @ 142.30 (better bid)
    book.add_order(order_id=3, price=1425000, quantity=75, buy_sell=False)   # sell @ 142.50
    book.add_order(order_id=4, price=1424000, quantity=60, buy_sell=False)   # sell @ 142.40 (better ask)

    assert book.get_best_price(buy_sell=True) == 1423000   # highest bid
    assert book.get_best_price(buy_sell=False) == 1424000  # lowest ask

    book.cancel_order(order_id=2, quantity=50)  # fully cancels best bid
    assert 2 not in book.orders
    assert book.get_best_price(buy_sell=True) == 1422500  # best bid falls back to order 1

    book.cancel_order(order_id=4,  quantity=20)  # partial cancel
    assert book.orders[4]['quantity'] == 40
    assert book.get_best_price(buy_sell=False) == 1424000  # still best ask, just smaller

    print("Test passed")

test_linear_book()