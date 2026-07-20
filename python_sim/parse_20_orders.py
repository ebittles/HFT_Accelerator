import struct
from parser import *

FILEPATH = "NASDAQ_ITCH50_Data/07302019.NASDAQ_ITCH50"

message_types = [b'A', b'E', b'X', b'D', b'U']

def iterate_itch_message(filepath):
    with open(filepath, 'rb', buffering=1024 * 1024) as f:
        while True:
            byte_buff = f.read(2)
            if (len(byte_buff) < 2):
                break
            o_len = struct.unpack('!H', byte_buff)[0]
            order = f.read(o_len)
            if (len(order) < o_len):
                break
            yield order

count = 0
for i, order in enumerate(iterate_itch_message(FILEPATH)):
    o_type = order[0:1]
    if (o_type in message_types):
        order = order[1:]
        match o_type:
            case b'A':
                order = parse_add_order(order)
            case b'E':
                order = parse_execute_order(order)
            case b'X':
                order = parse_cancel_order(order)
            case b'D':
                order = parse_delete_order(order)
            case b'U':
                order = parse_replace_order(order)
        count += 1
        print(order)
        if (count > 10):
            break