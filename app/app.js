// TapeGate web app — no build step, no wallet needed for the read/verify path.
const RPCS = ["https://rpc.xlayer.tech", "https://tapeout.net/rpc-xlayer"];
const FACTORY = "0x1f09daefa827f02cbb40967cc91b259763760761";

// X Layer testnet (chain 1952) attestation anchor.
// TODO (Milestone 2): fill in the real anchor address after the testnet deploy
// (see docs/DEPLOYMENT.md). Zero address = not deployed yet; the UI says so.
const TESTNET_RPC = "https://testrpc.xlayer.tech";
const ANCHOR_TESTNET = "0x1F0a5b061A9efFF3d27bCEfCe16E5F890b73f6A9";
const TESTNET_EXPLORER = "https://www.oklink.com/xlayer-test";

async function rpcTestnet(method, params) {
  const r = await fetch(TESTNET_RPC, { method: "POST", headers: { "Content-Type": "application/json" },
    body: JSON.stringify({ jsonrpc: "2.0", id: 1, method, params }) });
  const j = await r.json();
  if (j.result === undefined) throw new Error("testnet RPC failed");
  return j.result;
}

// Read-only anchor state: owner(), tapeoutFactory(), attestationCount().
// Selectors: owner 0x8da5cb5b, tapeoutFactory 0x21917e8c, attestationCount 0xa15b9321.
async function refreshAnchor() {
  const el = document.getElementById("anchor-status");
  const link = document.getElementById("anchor-link");
  if (ANCHOR_TESTNET === "0x0000000000000000000000000000000000000000") {
    el.textContent = "not deployed yet — testnet deploy pending (see docs/DEPLOYMENT.md)";
    link.textContent = "";
    return;
  }
  try {
    const block = await rpcTestnet("eth_blockNumber", []);
    const call = async (data) => {
      const hex = await rpcTestnet("eth_call", [{ to: ANCHOR_TESTNET, data }, block]);
      return hex;
    };
    const ownerHex = await call("0x8da5cb5b");
    const factoryHex = await call("0x21917e8c");
    const countHex = await call("0xa15b9321");
    const owner = "0x" + ownerHex.slice(-40);
    const factory = "0x" + factoryHex.slice(-40);
    const count = parseInt(countHex, 16);
    el.textContent = `live on X Layer testnet (chain 1952) — owner ${owner}, factory ${factory}, ${count} attestation(s)`;
    link.href = `${TESTNET_EXPLORER}/address/${ANCHOR_TESTNET}`;
    link.textContent = ANCHOR_TESTNET;
  } catch (e) {
    el.textContent = "anchor read failed (offline?)";
    link.textContent = "";
  }
}

async function rpc(method, params) {
  for (const url of RPCS) {
    try {
      const r = await fetch(url, { method: "POST", headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ jsonrpc: "2.0", id: 1, method, params }) });
      const j = await r.json();
      if (j.result !== undefined) return j.result;
    } catch (e) { /* try next node */ }
  }
  throw new Error("all RPC nodes failed");
}

async function refreshLive() {
  try {
    const block = await rpc("eth_blockNumber", []);
    const countHex = await rpc("eth_call", [{ to: FACTORY, data: "0xa94da8a7" }, block]);
    document.getElementById("block").textContent = parseInt(block, 16);
    document.getElementById("cpu-count").textContent = parseInt(countHex, 16);
  } catch (e) {
    document.getElementById("cpu-count").textContent = "unavailable (offline?)";
  }
}

// NAND simulator — must stay in lockstep with circuits/netlist.py (7 gates)
function simulate(delivery, deadline, dispute, within) {
  const nand = (a, b) => 1 - (a & b);
  const notDispute = nand(dispute, dispute);
  const andDD = nand(nand(delivery, deadline), nand(delivery, deadline));
  const andNW = nand(nand(notDispute, within), nand(notDispute, within));
  return nand(nand(andDD, andNW), nand(andDD, andNW));
}

function updateGate() {
  const v = id => document.getElementById(id).checked ? 1 : 0;
  const rel = simulate(v("in-delivery"), v("in-deadline"), v("in-dispute"), v("in-within"));
  document.getElementById("out-release").textContent = rel ? "YES" : "NO";
}

document.getElementById("refresh").addEventListener("click", refreshLive);
["in-delivery", "in-deadline", "in-dispute", "in-within"]
  .forEach(id => document.getElementById(id).addEventListener("change", updateGate));
refreshLive(); updateGate(); refreshAnchor();
