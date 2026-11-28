import itertools, os, sys
sys.path.insert(0, os.path.dirname(__file__))
from netlist import build_netlist, reference, simulate

def test_exhaustive():
    for d, dl, di, w in itertools.product((0, 1), repeat=4):
        got = simulate({"delivery_confirmed": d, "deadline_passed": dl,
                        "dispute_open": di, "amount_within_limit": w})
        assert got == reference(d, dl, di, w), (d, dl, di, w)

def test_gate_count_small():
    assert len(build_netlist()) <= 20  # keep tape-out cost minimal

def test_only_release_case():
    assert simulate({"delivery_confirmed": 1, "deadline_passed": 1,
                     "dispute_open": 0, "amount_within_limit": 1}) == 1

if __name__ == "__main__":
    test_exhaustive(); test_gate_count_small(); test_only_release_case()
    print("all tests PASS")
