from dataclasses import dataclass

@dataclass
class AddOrder:
    stock_locate: int
    tracking_num: int
    timestamp: int
    order_ref_num: int
    buy_sell: bool
    shares: int
    stock: str
    price: int

@dataclass
class ExecuteOrder:
    stock_locate: int
    tracking_num: int
    timestamp: int
    order_ref_num: int
    shares: int
    match_num: int

@dataclass
class CancelOrder:
    stock_locate: int
    tracking_num: int
    timestamp: int
    order_ref_num: int
    shares: int

@dataclass
class DeleteOrder:
    stock_locate: int
    tracking_num: int
    timestamp: int
    order_ref_num: int

@dataclass
class ReplaceOrder:
    stock_locate: int
    tracking_num: int
    timestamp: int
    og_order_ref_num: int
    new_order_ref_num: int
    shares: int
    price: int