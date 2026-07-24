class DirectMappingBook:
    def __init__(self, min_price: int, max_price: int, tick_size: int):
        assert (max_price - min_price) % tick_size == 0, f"min,max price must be multiples of {tick_size}"
        self.min_price = min_price
        self.max_price = max_price
        self.tick_size = tick_size
        self.n_indices = (max_price - min_price) // tick_size + 1
        self.orders = [0] * self.n_indices
        self.order_ids = {}

    def price_to_index(self, price: int) -> int:
        if not (self.min_price <= price <= self.max_price):
            raise ValueError(f"Price outside of range")
        if not (price % self.tick_size == 0):
            raise ValueError(f"Price not multiple of tick size")
        return (price - self.min_price) // self.tick_size


    def add_order(self, order_id: int, price: int, quantity: int):
        if (order_id in self.order_ids):
            raise ValueError(f"Duplicate ID: {order_id}")
        index = self.price_to_index(price=price)
        self.orders[index] += quantity
        self.order_ids[order_id] = {
            "price": price,
            "quantity": quantity
        }

    def cancel_order(self, order_id: int, quantity: int):
        if not (order_id in self.order_ids):
            raise KeyError(f"ID not found: {order_id}")
        if (self.order_ids[order_id]["quantity"] < quantity):
            raise ValueError(f"Quantity to remove ({quantity}) is greater than quantity available ({self.order_ids[order_id]["quantity"]})")
        self.order_ids[order_id]["quantity"] -= quantity
        index = self.price_to_index(self.order_ids[order_id]["price"])
        self.orders[index] -= quantity
        if (self.order_ids[order_id]["quantity"] == 0):
            del self.order_ids[order_id]


def test_cancel_order():
    book = DirectMappingBook(min_price=1400000, max_price=1450000, tick_size=100)

    book.add_order(order_id=1, price=1422500, quantity=100)
    book.add_order(order_id=2, price=1422500, quantity=50)  # same price, different order
    idx = book.price_to_index(1422500)
    assert book.orders[idx] == 150

    # partial cancel on order 1 only
    book.cancel_order(order_id=1, quantity=30)
    assert book.orders[idx] == 120          # aggregate: 150 - 30
    assert book.order_ids[1]['quantity'] == 70  # order 1's own remaining size

    # full cancel on order 2 should remove it from order_ids entirely
    book.cancel_order(order_id=2, quantity=50)
    assert book.orders[idx] == 70            # only order 1's remainder left
    assert 2 not in book.order_ids

    # canceling more than remaining should raise, not go negative
    try:
        book.cancel_order(order_id=1, quantity=999)
        assert False, "should have raised"
    except ValueError:
        pass

    # canceling a nonexistent/already-removed order should raise
    try:
        book.cancel_order(order_id=2, quantity=1)
        assert False, "should have raised"
    except KeyError:
        pass

    print("Day 9 passed")

test_cancel_order()