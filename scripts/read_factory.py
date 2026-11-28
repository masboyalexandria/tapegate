"""Read-only TapeOut factory reader for X Layer mainnet (chain 196).

Stdlib only, no API key, no wallet, no gas. Method follows the publicly
documented approach: factory.cpuCount() / cpuAt(i) via eth_call, pinned block.

Factory (X Layer): 0x1f09daefa827f02cbb40967cc91b259763760761
Selectors: cpuCount() = 0xa94da8a7, cpuAt(uint256) = 0x4bc7cbbd
Usage: python3 scripts/read_factory.py [--limit 10]
"""
import argparse, json, urllib.request

RPCS = ["https://rpc.xlayer.tech", "https://tapeout.net/rpc-xlayer"]
FACTORY = "0x1f09daefa827f02cbb40967cc91b259763760761"

def rpc(method, params):
    body = json.dumps({"jsonrpc": "2.0", "id": 1, "method": method, "params": params}).encode()
    last = None
    for url in RPCS:
        try:
            req = urllib.request.Request(url, body, {"Content-Type": "application/json"})
            return json.loads(urllib.request.urlopen(req, timeout=30).read())["result"]
        except Exception as e:  # try next node; multi-node agreement is done by caller for critical reads
            last = e
    raise RuntimeError(f"all RPCs failed: {last}")

def word_int(h): return int(h[2:66] or "0", 16) if h else 0
def word_addr(h): return "0x" + h[26:66] if h and len(h) >= 66 else None

if __name__ == "__main__":
    ap = argparse.ArgumentParser(); ap.add_argument("--limit", type=int, default=10)
    a = ap.parse_args()
    block = rpc("eth_blockNumber", [])
    count = word_int(rpc("eth_call", [{"to": FACTORY, "data": "0xa94da8a7"}, block]))
    print(f"block={int(block,16)} factory={FACTORY} processors={count}")
    for i in range(min(count, a.limit)):
        data = "0x4bc7cbbd" + "%064x" % i
        print(i, word_addr(rpc("eth_call", [{"to": FACTORY, "data": data}, block])))
