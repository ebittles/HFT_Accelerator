# HFT Accelerator

## Project Overview
This project is an end-to-end simulation and hardware implementation of a low-latency HFT trading pipeline, based on NASDAQ's ITCH protocol. It covers ingesting exchange market data, maintaining a real-time order book, and generating trading decisions from that book state.

This project was born out of a desire to learn about reading and manipulating live market data while brushing up on my HDL/RTL design skills.

## Background
High-frequency trading (HFT) systems react to market data as fast as possible: parsing an exchange's data feed, updating an internal representation of the market (the order book), and submitting orders in response — all with deterministic, minimal latency. NASDAQ distributes its market data feed using the ITCH protocol, a compact binary format describing order additions, cancellations, executions, and trades.

This project implements:
1. An **ITCH message parser** — decodes the raw binary feed into structured order events.
2. An **order book** — maintains best bid/ask per stock, built two ways: a simple linear implementation and a tick-quantized price-ladder implementation with O(1) cancel and O(log n) best-price lookup.
3. **Trading logic** — computes minimum-variance portfolio target positions from a live covariance estimate of stock returns, using QR decomposition (Givens rotations) to avoid explicit, numerically unstable matrix inversion.

## Modules
### Python Order Book
The reference model (`python_sim/`) implements the same order book three times, each version fixing a limitation of the last:

1. **`LinearBook`** — a dict of `order_id -> {price, quantity, buy_sell}`. Add/cancel/delete are O(1) dict operations, but `get_best_price` scans every live order, so it's O(n) per lookup. This is the correctness baseline the other two are checked against.
2. **`DirectMappingBook`** — since ITCH prices are integer ticks, resting quantity is stored in a flat array indexed by `(price - min_price) / tick_size`, one slot per price level, with a side dict (`order_ids`) tracking each order's own remaining quantity so partial cancels only touch that order. Add/cancel are O(1), but finding the best bid/ask still means walking the price array from the top or bottom.
3. **`ReductionTreeBook`** — layers a binary reduction (tournament) tree over the same price ladder. Each leaf holds its own index if that price level is occupied, `None` otherwise; each internal node just forwards whichever child is non-`None` (ties favor the higher index, i.e. the better price), so the root always holds the index of the best occupied level. Updating a leaf and re-propagating to the root is O(log n), so both cancel and best-price lookup are O(log n) instead of the O(n)/O(price range) of the earlier two models.

`ReductionTreeBook` is cross-checked against `DirectMappingBook` with a randomized fuzz test (`test_persistent_tree`) that replays 200 random adds through both and asserts the best price agrees with a brute-force scan after every one — this is also the structure the RTL order book below is meant to mirror in hardware.

The parser (`parser.py`, `itch_types.py`) is not yet wired into any of the three books — right now it only decodes raw ITCH messages (`AddOrder`, `ExecuteOrder`, `CancelOrder`, `DeleteOrder`, `ReplaceOrder`) off disk (see `parse_20_orders.py`) and prints them.

### RTL Order Book
**(Dev)** The front end is a byte-serial capture FSM: it accepts one byte per cycle from the feed, watches for a message-type byte (A, E, X, D, U — the types the pipeline currently supports), and once one is seen, streams bytes into a fixed-width capture buffer until the message is complete:
| State | Condition | NEXT State |
| ----- | --------- | ---------- |
| IDLE | byte_known | CAPTURE | 
| IDLE | byte_unknown | IDLE |
| CAPTURE | msg_valid, buffer_not_full | CAPTURE |
| CAPTURE | msg_valid, buffer_full | IDLE |

This presents a number of issues:
- **Throughput.** One byte/cycle caps out around 1.25 Gbps at a comfortable 156.25 MHz — nowhere near saturating a 10G feed, which needs on the order of 8 bytes/cycle at that clock. Getting there means widening the datapath (barrel-shifted multi-byte alignment into the capture buffer) rather than staying byte-serial.
- **Dead cycles.** Identifying the message type and only then capturing its fields costs a full cycle of latency before any useful field extraction starts.
- **Error recovery.** An unrecognized/misaligned byte is just dropped and the FSM resyncs on the next one — there's no sequence-number cross-check against the feed, so a single corrupted message can silently desync the parser rather than being caught.

None of that touches the order book itself, which is still unimplemented in RTL. Getting there means translating the Python reference model into hardware primitives rather than porting it directly:
- `LinearBook`'s approach doesn't translate — scanning every live order for the best price has no viable hardware analog at line rate.
- `DirectMappingBook` maps onto a BRAM-backed price ladder: one memory word per tick, addressed combinationally by `(price - min_price) / tick_size`, holding the aggregate resting quantity at that level. Add/cancel become single-cycle read-modify-writes.
- `ReductionTreeBook`'s tournament tree has to become a pipelined structure instead of software recursion up to the root: one comparison per pipeline stage, so best bid/ask falls out after `log2(n_price_levels)` cycles of latency instead of consuming those cycles as a scan. Recovering a price index from an `order_ref_num` for cancel/delete (the `order_ids` dict in the Python model) needs a CAM or a hash-indexed BRAM to stay close to O(1) in hardware.

## Roadmap
- [ ] Python reference model
  - [x] ITCH message parser
  - [x] Order book (linear + reduction tree)
  - [ ] Covariance estimator
  - [ ] QR solver + portfolio weight computation
  - [ ] Fixed-point emulation of the above
  - [ ] End-to-end pipeline integration
- [ ] SystemVerilog RTL implementation
  - [ ] Parser
  - [ ] Order book
  - [ ] Trading logic (covariance update, CORDIC-based QR, linear solve)
  - [ ] Full integration
- [ ] UVM testbench
  - [ ] Functional coverage model defined
  - [ ] Target: 98% functional coverage across RTL modules
