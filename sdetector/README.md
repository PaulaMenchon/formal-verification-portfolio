# sdetector — 4-State Mealy FSM

Verilog implementation of a 4-state Mealy finite state machine (FSM).
Exercise from Chapter 3 of Harris & Harris —
*Digital Design and Computer Architecture*.

## Description

The `sdetector` module has two data inputs (`a`, `b`) and produces
an output `y` that depends on the current state and inputs (Mealy FSM).

## State Transition Table

| Current state | a | Next state | y |
|---------------|---|------------|---|
| S0 (00)       | 0 | S0         | 0 |
| S0 (00)       | 1 | S1         | 0 |
| S1 (01)       | 0 | S2         | b |
| S1 (01)       | 1 | S3         | b |
| S2 (10)       | 0 | S0         | b |
| S2 (10)       | 1 | S1         | b |
| S3 (11)       | 0 | S2         | 1 |
| S3 (11)       | 1 | S3         | 1 |

## Minimized Boolean Equations

Derived by hand from the state transition table:

```
ns1 = s0                          (direct wire — no gates)
ns0 = a                           (direct wire — no gates)
y   = (s0 & s1) | b & (s0 | s1)  (2× AND, 2× OR)
```

The next-state logic reduces to two crossed wires.
All combinational logic cost is in the output `y`.

## Files

| File              | Description          |
|-------------------|----------------------|
| `sdetector.v`     | RTL implementation   |
| `tb_sdetector.v`  | Simulation testbench |

## TODO

- [ ] Rewrite in modern SystemVerilog (`always_ff`, `always_comb`, `logic`)
- [ ] Add SVA assertions capturing the FSM invariants
- [ ] Formally verify with SymbiYosys (k-induction)

## How to simulate

Using Icarus Verilog:

```bash
iverilog -o sim sdetector.v tb_sdetector.v
vvp sim
```

Expected output: 8 PASS, 0 errors.
