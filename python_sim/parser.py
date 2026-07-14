import struct
from itch_types import *

def parse_add_order(stream: bytes) -> AddOrder:
    assert len(stream) == 35, f"Expected 35 bytes, got {len(stream)}"

    stock_locate = struct.unpack('!H', stream[0:2])[0]
    tracking_num = struct.unpack('!H', stream[2:4])[0]
    timestamp = int.from_bytes(stream[4:10], byteorder='big')
    order_ref_num = struct.unpack('!Q', stream[10:18])[0]
    buy_sell = (stream[18:19] == b'B')
    shares = struct.unpack('!I', stream[19:23])[0]
    stock = stream[23:31].decode('ascii').strip()
    price = struct.unpack('!I', stream[31:35])[0]

    return AddOrder(
        stock_locate=stock_locate,
        tracking_num=tracking_num,
        timestamp=timestamp,
        order_ref_num=order_ref_num,
        buy_sell= buy_sell,
        shares=shares,
        stock=stock,
        price=price
    )