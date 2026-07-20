import struct
from itch_types import *
from parser import (
    parse_add_order,
    parse_execute_order,
    parse_cancel_order,
    parse_delete_order,
    parse_replace_order,
)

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

def build_execute_order_test():
    payload = (
        struct.pack('!H', 2)                             # stock_locate, 2
        + struct.pack('!H', 3)                           # tracking_number, 2
        + (34200000000001).to_bytes(6, byteorder='big')  # timestamp, 6
        + struct.pack('!Q', 987654321)                   # order_ref, 8
        + struct.pack('!I', 50)                          # shares, 4
        + struct.pack('!Q', 555555555)                   # match_num, 8
    )
    assert len(payload) == 30, f"Expected size 30, got {len(payload)}"
    return payload

def test_parse_execute_order():
    payload = build_execute_order_test()
    order = parse_execute_order(payload)

    assert order.stock_locate == 2
    assert order.tracking_num == 3
    assert order.timestamp == 34200000000001
    assert order.order_ref_num == 987654321
    assert order.shares == 50
    assert order.match_num == 555555555
    print(order)

def build_cancel_order_test():
    payload = (
        struct.pack('!H', 4)                             # stock_locate, 2
        + struct.pack('!H', 5)                           # tracking_number, 2
        + (34200000000002).to_bytes(6, byteorder='big')  # timestamp, 6
        + struct.pack('!Q', 222222222)                   # order_ref, 8
        + struct.pack('!I', 25)                          # shares, 4
    )
    assert len(payload) == 22, f"Expected size 22, got {len(payload)}"
    return payload

def test_parse_cancel_order():
    payload = build_cancel_order_test()
    order = parse_cancel_order(payload)

    assert order.stock_locate == 4
    assert order.tracking_num == 5
    assert order.timestamp == 34200000000002
    assert order.order_ref_num == 222222222
    assert order.shares == 25
    print(order)

def build_delete_order_test():
    payload = (
        struct.pack('!H', 6)                             # stock_locate, 2
        + struct.pack('!H', 7)                           # tracking_number, 2
        + (34200000000003).to_bytes(6, byteorder='big')  # timestamp, 6
        + struct.pack('!Q', 333333333)                   # order_ref, 8
    )
    assert len(payload) == 18, f"Expected size 18, got {len(payload)}"
    return payload

def test_parse_delete_order():
    payload = build_delete_order_test()
    order = parse_delete_order(payload)

    assert order.stock_locate == 6
    assert order.tracking_num == 7
    assert order.timestamp == 34200000000003
    assert order.order_ref_num == 333333333
    print(order)

def build_replace_order_test():
    payload = (
        struct.pack('!H', 8)                             # stock_locate, 2
        + struct.pack('!H', 9)                           # tracking_number, 2
        + (34200000000004).to_bytes(6, byteorder='big')  # timestamp, 6
        + struct.pack('!Q', 444444444)                   # original order_ref, 8
        + struct.pack('!Q', 444444445)                   # new order_ref, 8
        + struct.pack('!I', 75)                          # shares, 4
        + struct.pack('!I', 1435000)                     # price, 4
    )
    assert len(payload) == 34, f"Expected size 34, got {len(payload)}"
    return payload

def test_parse_replace_order():
    payload = build_replace_order_test()
    order = parse_replace_order(payload)

    assert order.stock_locate == 8
    assert order.tracking_num == 9
    assert order.timestamp == 34200000000004
    assert order.og_order_ref_num == 444444444
    assert order.new_order_ref_num == 444444445
    assert order.shares == 75
    assert order.price == 1435000
    print(order)

test_parse_add_order()
test_parse_execute_order()
test_parse_cancel_order()
test_parse_delete_order()
test_parse_replace_order()