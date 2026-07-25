class ReductionTreeBook:
    def __init__(self, min_price: int, max_price: int, tick_size: int):
        assert (max_price - min_price) % tick_size == 0, f"min,max price must be multiples of {tick_size}"
        self.min_price = min_price
        self.max_price = max_price
        self.tick_size = tick_size
        self.n_indices = (max_price - min_price) // tick_size + 1
        self.order_ids = {}
        self.prices = [0] * self.n_indices

        self.tree_size = 1
        while self.tree_size < self.n_indices:
            self.tree_size *= 2
        self.backing_array = 2 * self.tree_size
        self.order_tree = [None] * self.backing_array

    def _update_node(self, index: int):
        pos = self.tree_size + index
        self.order_tree[pos] = index if self.prices[index] > 0 else None
        while pos > 1:
            pos //= 2
            left = self.order_tree[pos * 2]
            right = self.order_tree[pos * 2 + 1]
            self.order_tree[pos] = right if right is not None else left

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
        self.prices[index] += quantity
        self.order_ids[order_id] = {
            "price": price,
            "quantity": quantity
        }
        self._update_node(index)

    def cancel_order(self, order_id: int, quantity: int):
        if not (order_id in self.order_ids):
            raise KeyError(f"ID not found: {order_id}")
        if (self.order_ids[order_id]["quantity"] < quantity):
            raise ValueError(f"Quantity to remove ({quantity}) is greater than quantity available ({self.order_ids[order_id]["quantity"]})")
        self.order_ids[order_id]["quantity"] -= quantity
        index = self.price_to_index(self.order_ids[order_id]["price"])
        self.prices[index] -= quantity
        if (self.order_ids[order_id]["quantity"] == 0):
            del self.order_ids[order_id]
        self._update_node(index)

    def best_price(self):
        index =  self.order_tree[1]
        return None if index == None else self.min_price + index * self.tick_size

import random
from DirectMappingBook import DirectMappingBook
def test_persistent_tree():
    book = ReductionTreeBook(min_price=1400000, max_price=1450000, tick_size=100)

    assert book.tree_size == 512  # next power of 2 >= 501
    assert book.best_price() is None

    book.add_order(order_id=1, price=1422500, quantity=100)
    assert book.best_price() == 1422500, f"Expected 142300 | Got {book.best_price()}"

    book.add_order(order_id=2, price=1423000, quantity=50)
    assert book.best_price() == 1423000  # higher price now wins

    book.add_order(order_id=3, price=1410000, quantity=999)
    assert book.best_price() == 1423000  # unaffected by a lower price

    book.cancel_order(order_id=2, quantity=50)
    assert book.best_price() == 1422500  # falls back correctly

    # randomized cross-check against a brute-force linear scan
    tree_book = ReductionTreeBook(min_price=1400000, max_price=1450000, tick_size=100)
    linear_book = DirectMappingBook(min_price=1400000, max_price=1450000, tick_size=100)
    next_id = 1
    for _ in range(200):
        price = tree_book.min_price + random.randint(0, tree_book.n_indices - 1) * tree_book.tick_size
        qty = random.randint(1, 100)
        tree_book.add_order(order_id=next_id, price=price, quantity=qty)
        linear_book.add_order(order_id=next_id, price=price, quantity=qty)
        next_id += 1

        tree_best_price = tree_book.best_price()
        linear_best_price = None
        for i in range(tree_book.n_indices - 1, -1, -1):
            if linear_book.orders[i] > 0:
                linear_best_price = linear_book.min_price + i * linear_book.tick_size
                break
        assert tree_best_price == linear_best_price, f"mismatch: tree={tree_best_price}, linear={linear_best_price}"
    
    print("Persistent tree test passed")

test_persistent_tree()