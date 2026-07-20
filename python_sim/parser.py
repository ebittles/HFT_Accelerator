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

def parse_execute_order(stream: bytes) -> ExecuteOrder:
    assert len(stream) == 30, f"Expected 30 bytes, got {len(stream)}"

    stock_locate = struct.unpack('!H', stream[0:2])[0]
    tracking_num = struct.unpack('!H', stream[2:4])[0]
    timestamp = int.from_bytes(stream[4:10], byteorder='big')
    order_ref_num = struct.unpack('!Q', stream[10:18])[0]
    shares = struct.unpack('!I', stream[18:22])[0]
    match_num = struct.unpack('!Q', stream[22:30])[0]

    return ExecuteOrder(
        stock_locate=stock_locate,
        tracking_num=tracking_num,
        timestamp=timestamp,
        order_ref_num=order_ref_num,
        shares=shares,
        match_num=match_num
    )

def parse_cancel_order(stream: bytes) -> CancelOrder:
    assert len(stream) == 22, f"Expected 22 bytes, got {len(stream)}"

    stock_locate = struct.unpack('!H', stream[0:2])[0]
    tracking_num = struct.unpack('!H', stream[2:4])[0]
    timestamp = int.from_bytes(stream[4:10], byteorder='big')
    order_ref_num = struct.unpack('!Q', stream[10:18])[0]
    shares = struct.unpack('!I', stream[18:22])[0]

    return CancelOrder(
        stock_locate=stock_locate,
        tracking_num=tracking_num,
        timestamp=timestamp,
        order_ref_num=order_ref_num,
        shares=shares,
    )

def parse_delete_order(stream: bytes) -> DeleteOrder:
    assert len(stream) == 18, f"Expected 18 bytes, got {len(stream)}"

    stock_locate = struct.unpack('!H', stream[0:2])[0]
    tracking_num = struct.unpack('!H', stream[2:4])[0]
    timestamp = int.from_bytes(stream[4:10], byteorder='big')
    order_ref_num = struct.unpack('!Q', stream[10:18])[0]

    return DeleteOrder(
        stock_locate=stock_locate,
        tracking_num=tracking_num,
        timestamp=timestamp,
        order_ref_num=order_ref_num,
    )

def parse_replace_order(stream: bytes) -> ReplaceOrder:
    assert len(stream) == 34, f"Expected 34 bytes, got {len(stream)}"

    stock_locate = struct.unpack('!H', stream[0:2])[0]
    tracking_num = struct.unpack('!H', stream[2:4])[0]
    timestamp = int.from_bytes(stream[4:10], byteorder='big')
    og_order_ref_num = struct.unpack('!Q', stream[10:18])[0]
    new_order_ref_num = struct.unpack('!Q', stream[18:26])[0]
    shares = struct.unpack('!I', stream[26:30])[0]
    price = struct.unpack('!I', stream[30:34])[0]

    return ReplaceOrder(
        stock_locate=stock_locate,
        tracking_num=tracking_num,
        timestamp=timestamp,
        og_order_ref_num=og_order_ref_num,
        new_order_ref_num=new_order_ref_num,
        shares=shares,
        price=price,
    )