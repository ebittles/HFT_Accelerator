import struct
from itch_types import *
from parser import parse_add_order

def build_add_order_test():
    payload = (
        struct.pack('!H', 1)                          # stock_locate, 2
        + struct.pack('!H', 0)                         # tracking_number, 2
        + (34200000000000).to_bytes(6, byteorder='big')  # timestamp: 9:30:00.000 AM in ns, 6
        + struct.pack('!Q', 123456789)                 # order_ref, 8
        + b'B'                                          # buy/sell, 1
        + struct.pack('!I', 100)                        # shares, 4
        + b'AAPL    '                                       # stock, 8
        + struct.pack('!I', 1422500)                     # price: $142.2500, 4
    )
    assert len(payload) == 35, f"Expected size 35, got {len(payload)}"
    return payload

def test_parse_add_order():
    payload = build_add_order_test()
    order = parse_add_order(payload)

    assert order.stock_locate == 1
    assert order.order_ref_num == 123456789
    assert order.buy_sell is True
    assert order.shares == 100
    assert order.stock == "AAPL", f"Expected AAPL got {order.stock}"
    assert order.price == 1422500
    print(order)

test_parse_add_order()