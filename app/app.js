// TapeGate web app — no build step, no wallet needed for the read/verify path.
const RPCS = ["https://rpc.xlayer.tech", "https://tapeout.net/rpc-xlayer"];
const FACTORY = "0x1f09daefa827f02cbb40967cc91b259763760761";

// X Layer testnet (chain 1952) attestation anchor.
// TODO (Milestone 2): fill in the real anchor address after the testnet deploy
// (see docs/DEPLOYMENT.md). Zero address = not deployed yet; the UI says so.
const TESTNET_RPC = "https://testrpc.xlayer.tech";
const ANCHOR_TESTNET = "0x1F0a5b061A9efFF3d27bCEfCe16E5F890b73f6A9";
const TESTNET_EXPLORER = "https://www.oklink.com/xlayer-test";

// X Layer mainnet (chain 196) — M3 tape-out DONE 2 Dec 2026 (route A).
// Circuit 6 on processor "Tapeout"; anchor wired via setCircuit + attest.
// Proof + tx hashes: docs/DEPLOYMENT.md.
const PROCESSOR_MAINNET = "0x10af08dc3a03076d6e58054392c357ba22873c24";
const CIRCUIT_ID = 6;
const ANCHOR_MAINNET = "0x2424639753f73b56781127522cf8b61f0905d03c";
const MAINNET_EXPLORER = "https://www.oklink.com/xlayer";
// Input packing (circuits/release_gate.tapeout.json): bit0=delivery,
// bit1=deadline, bit2=dispute, bit3=within; release=1 only at word 11.
let onchainEval = null; // [16] of 0/1 from processor.eval, once loaded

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

const encU = (n) => n.toString(16).padStart(64, "0");
const wordAt = (hex, i) => hex.slice(2 + i * 64, 2 + (i + 1) * 64);

// Mainnet proof read: anchor wiring + circuit ownership + eval 16/16 vs simulator.
// Selectors: processor 0xce1b1d43, circuitId 0x030c9d5c, circuitSet 0xf38cf45a,
// ownerOf 0x6352211e, circuitInfo 0x084d60f1, eval 0x934d06ea.
async function refreshMainnet() {
  const status = document.getElementById("mainnet-status");
  const evalEl = document.getElementById("eval-status");
  const circuitLink = document.getElementById("circuit-link");
  const anchorLink = document.getElementById("anchor-mainnet-link");
  try {
    const block = await rpc("eth_blockNumber", []);
    const call = (to, data) => rpc("eth_call", [{ to, data }, block]);
    const aOwner = "0x" + (await call(ANCHOR_MAINNET, "0x8da5cb5b")).slice(-40);
    const aProc = "0x" + (await call(ANCHOR_MAINNET, "0xce1b1d43")).slice(-40);
    const aCircuit = parseInt(await call(ANCHOR_MAINNET, "0x030c9d5c"), 16);
    const aSet = parseInt(await call(ANCHOR_MAINNET, "0xf38cf45a"), 16) === 1;
    const aCount = parseInt(await call(ANCHOR_MAINNET, "0xa15b9321"), 16);
    const cOwner = "0x" + (await call(PROCESSOR_MAINNET, "0x6352211e" + encU(CIRCUIT_ID))).slice(-40);
    const infoHex = await call(PROCESSOR_MAINNET, "0x084d60f1" + encU(CIRCUIT_ID));
    const info = [0, 1, 2, 3].map((i) => parseInt(wordAt(infoHex, i), 16));
    status.textContent =
      `live on X Layer mainnet (chain 196) — circuit ${CIRCUIT_ID} on processor ${PROCESSOR_MAINNET}, ` +
      `owner ${cOwner}, circuitInfo (${info.join(", ")}); anchor owner ${aOwner}, ` +
      `processor ${aProc}, circuitId ${aCircuit}, circuitSet ${aSet}, ${aCount} attestation(s)`;
    circuitLink.href = `${MAINNET_EXPLORER}/address/${PROCESSOR_MAINNET}`;
    circuitLink.textContent = `processor ${PROCESSOR_MAINNET} · circuit ${CIRCUIT_ID}`;
    anchorLink.href = `${MAINNET_EXPLORER}/address/${ANCHOR_MAINNET}`;
    anchorLink.textContent = ANCHOR_MAINNET;
    // eval(uint256,bytes) for all 16 input words; compare with the simulator.
    onchainEval = [];
    let mismatches = 0;
    for (let x = 0; x < 16; x++) {
      const data = "0x934d06ea" + encU(CIRCUIT_ID) + encU(64) + encU(1) +
        x.toString(16).padStart(2, "0").padEnd(64, "0");
      const r = await call(PROCESSOR_MAINNET, data);
      const off = parseInt(wordAt(r, 0), 16);
      const len = parseInt(r.slice(2 + off * 2, 2 + off * 2 + 64), 16);
      const out = len > 0 ? parseInt(r.slice(2 + off * 2 + 64, 2 + off * 2 + 66), 16) : 0;
      onchainEval.push(out);
      const sim = simulate(x & 1, (x >> 1) & 1, (x >> 2) & 1, (x >> 3) & 1);
      if (out !== sim) mismatches++;
    }
    evalEl.textContent = mismatches === 0
      ? "on-chain eval matches the simulator 16/16 — release only at input word 11 (delivery=1, deadline=1, dispute=0, within=1)"
      : `WARNING: ${mismatches} mismatch(es) between on-chain eval and simulator`;
    updateGate();
  } catch (e) {
    status.textContent = "mainnet read failed (offline?)";
    evalEl.textContent = "on-chain eval unavailable";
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
  const d = v("in-delivery"), dl = v("in-deadline"), dis = v("in-dispute"), w = v("in-within");
  const rel = simulate(d, dl, dis, w);
  document.getElementById("out-release").textContent = rel ? "YES" : "NO";
  const oc = document.getElementById("out-onchain");
  if (oc) {
    if (onchainEval) {
      const word = d | (dl << 1) | (dis << 2) | (w << 3);
      const chain = onchainEval[word];
      oc.textContent = `circuit ${CIRCUIT_ID} eval(word ${word}) = ${chain ? "YES" : "NO"}` +
        (chain === rel ? " — matches simulator" : " — MISMATCH vs simulator");
    } else {
      oc.textContent = "loading on-chain eval…";
    }
  }
}

document.getElementById("refresh").addEventListener("click", refreshLive);
["in-delivery", "in-deadline", "in-dispute", "in-within"]
  .forEach(id => document.getElementById(id).addEventListener("change", updateGate));
refreshLive(); updateGate(); refreshAnchor(); refreshMainnet();
