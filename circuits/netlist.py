"""NAND-only synthesis + simulator for the TapeGate release gate.

TapeOut circuits are NAND (compute) + LATCH (memory) netlists. This gate is
purely combinational, so it needs NAND only.

Primitives built from NAND:
  NOT a    = NAND(a, a)
  AND a b  = NOT(NAND(a, b))
  release  = AND( AND(delivery, deadline), AND(NOT dispute, within_limit) )

Gate count: NOT x2 (dispute invert + final ANDs) + NAND stages = 7 NAND gates.
Run tests:  python3 -m pytest circuits/test_release_gate.py  (or plain python3)
"""
from __future__ import annotations

# Wire naming: inputs keep their names; internal wires are w1, w2, ...
INPUTS = ["delivery_confirmed", "deadline_passed", "dispute_open", "amount_within_limit"]
OUTPUT = "release"


def build_netlist() -> list[tuple[str, str, str]]:
    """Return list of (out_wire, in_a, in_b) NAND gates."""
    return [
        ("w_not_dispute", "dispute_open", "dispute_open"),          # NOT dispute
        ("w_nand_dd", "delivery_confirmed", "deadline_passed"),     # NAND(delivery, deadline)
        ("w_and_dd", "w_nand_dd", "w_nand_dd"),                     # AND(delivery, deadline)
        ("w_nand_nw", "w_not_dispute", "amount_within_limit"),      # NAND(not_dispute, within)
        ("w_and_nw", "w_nand_nw", "w_nand_nw"),                     # AND(not_dispute, within)
        ("w_nand_all", "w_and_dd", "w_and_nw"),                     # NAND(left, right)
        ("release", "w_nand_all", "w_nand_all"),                    # AND(left, right) = release
    ]


def simulate(inputs: dict[str, int], netlist=None) -> int:
    netlist = netlist or build_netlist()
    wires = {k: int(v) & 1 for k, v in inputs.items()}
    missing = [i for i in INPUTS if i not in wires]
    if missing:
        raise ValueError(f"missing inputs: {missing}")
    for out, a, b in netlist:
        wires[out] = 1 - (wires[a] & wires[b])  # NAND
    return wires[OUTPUT]


def reference(delivery: int, deadline: int, dispute: int, within: int) -> int:
    return int(bool(delivery) and bool(deadline) and not bool(dispute) and bool(within))


def export_netlist_json(path: str = "release_gate.netlist.json") -> str:
    import json
    data = {"inputs": INPUTS, "output": OUTPUT,
            "gates": [{"out": o, "a": a, "b": b, "type": "NAND"} for o, a, b in build_netlist()]}
    with open(path, "w") as f:
        json.dump(data, f, indent=2)
    return path


if __name__ == "__main__":
    gates = build_netlist()
    print(f"gates: {len(gates)} (NAND only)")
    ok = True
    for d in (0, 1):
        for dl in (0, 1):
            for di in (0, 1):
                for w in (0, 1):
                    got = simulate({"delivery_confirmed": d, "deadline_passed": dl,
                                    "dispute_open": di, "amount_within_limit": w})
                    exp = reference(d, dl, di, w)
                    if got != exp:
                        ok = False
                        print("MISMATCH", d, dl, di, w, got, exp)
    print("exhaustive 16/16:", "PASS" if ok else "FAIL")
    print("netlist exported:", export_netlist_json())
