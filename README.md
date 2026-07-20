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

## Roadmap
- [ ] Python reference model
  - [x] ITCH message parser
  - [ ] Order book (linear + price-ladder)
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
