// TapeGate — Verifiable Release Gate (logic source of truth)
// Target: TapeOut NAND-only synthesis (Yosys -> NAND netlist, or circuits/netlist.py)
//
// Release rule (all must hold):
//   release = delivery_confirmed
//           & deadline_passed
//           & ~dispute_open
//           & amount_within_limit   // pre-computed off-chain comparison bit, see README
//
// Keeping the circuit to 4 inputs / 1 output keeps the gate count tiny
// (~7 NAND gates with the hand synthesis in netlist.py), which keeps any
// future mainnet tape-out cost at the minimum and makes exhaustive
// verification (all 16 input combinations) trivial.

module release_gate (
    input  wire delivery_confirmed,
    input  wire deadline_passed,
    input  wire dispute_open,
    input  wire amount_within_limit,
    output wire release
);
    assign release = delivery_confirmed
                   & deadline_passed
                   & ~dispute_open
                   & amount_within_limit;
endmodule
