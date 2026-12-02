# TapeGate — Verifiable Release Gate for P2P Escrow on X Layer

**The escrow release decision, computed by a 7-gate NAND circuit that anyone can re-run for free — and anchored on X Layer so every decision can be audited later.**

[![Demo video](https://i.ytimg.com/vi/9qVzP7ejQrs/hqdefault.jpg)](https://youtu.be/9qVzP7ejQrs)

▶ **Demo video:** https://youtu.be/9qVzP7ejQrs
**Entry:** OKX Web3 Developer Challenge — X Layer TapeOut Accelerate (100,000 USDT pool)
**Status:** Submitted 28 Nov 2026 via the official submission form · **Mainnet tape-out DONE 2 Dec 2026** (circuit 6, see proof below) · Deadline 7 Dec 2026, 23:59 UTC
**Builder:** masboyalexandria (solo) · Telegram: @ramone_01
**Payout wallet (self-custodial):** `0xdcd738BCe2c3047D723527B98455AB731E5B7CA7`

## TL;DR — what is proven today

| Claim | Proof (verify it yourself below) |
|---|---|
| Release logic is a 7-NAND-gate TapeOut circuit | `circuits/release_gate.v` + `circuits/netlist.py`, netlist exported to `circuits/release_gate.netlist.json` |
| Circuit is correct on **every** input | Exhaustive test: **16/16** input combinations pass (`python3 circuits/netlist.py`) |
| Circuit is **taped out on X Layer mainnet** (chain 196) | Processor `0x10af08dc3a03076d6e58054392c357ba22873c24`, **circuit ID 6**, tape-out tx `0xd524a2f3d37ae71d21d02ada7896ab556f511160af01babcd0f599324612c184` |
| On-chain `eval` agrees on **every** input | `eval(6, x)` = release only at word 11 — **16/16** verified via public RPC (commands below) |
| Mainnet anchor records the canonical circuit + a real attestation | `TapeGateAnchor` at `0x2424639753f73b56781127522cf8b61f0905d03c` (`circuitSet = true`, `attestationCount = 1`) |
| Attestation anchor is live on X Layer testnet (chain 1952) | `TapeGateAnchor` at `0x1F0a5b061A9efFF3d27bCEfCe16E5F890b73f6A9` |
| A real verification run is anchored on-chain | Attestation #0, `release = true`, tx `0x3b9eaab162fa8bb29ac0590344cae862189176abf9b5e4e2d57eb289b4f7d758` |
| Web verifier reads live X Layer data | `app/` reads the TapeOut factory + circuit 6 eval + anchors on mainnet/testnet, no wallet needed |

## The problem

In P2P trades and freelance escrow, the moment money is released is decided by
opaque platform logic or by trusting one side. Neither party can independently
check that the agreed release conditions were actually computed as agreed.
Disputes are settled with screenshots and support tickets.

TapeGate makes the release rule itself public, tiny, and re-runnable: if the
circuit says `release = 1`, anyone — buyer, seller, marketplace, arbitrator —
can re-execute the same 7 gates with the same inputs and get the same answer,
for free, forever. The argument stops being "trust our backend" and becomes
"run the gates yourself."

## How it works

Four boolean inputs decide every release:

| Input | Meaning |
|---|---|
| `delivery_confirmed` | Buyer/platform confirms the goods or work were delivered |
| `deadline_passed` | The agreed release deadline / inspection window has passed |
| `dispute_open` | A dispute is currently open (blocks release) |
| `amount_within_limit` | The amount is within the agreed limit (pre-computed comparison bit — see Design notes) |

```
release = delivery_confirmed AND deadline_passed AND (NOT dispute_open) AND amount_within_limit
```

Exactly **1 of the 16** input combinations releases funds: delivered, deadline
passed, no dispute, amount in limit. Every other combination holds.

### The 7 NAND gates

TapeOut circuits are NAND (compute) + LATCH (memory) netlists. This gate is
purely combinational, so it needs NAND only — the native TapeOut primitive.
The hand synthesis in `circuits/netlist.py` is:

| # | Output wire | NAND inputs | What it computes |
|---|---|---|---|
| 1 | `w_not_dispute` | `dispute_open`, `dispute_open` | NOT dispute |
| 2 | `w_nand_dd` | `delivery_confirmed`, `deadline_passed` | NAND(delivery, deadline) |
| 3 | `w_and_dd` | `w_nand_dd`, `w_nand_dd` | AND(delivery, deadline) |
| 4 | `w_nand_nw` | `w_not_dispute`, `amount_within_limit` | NAND(no-dispute, within-limit) |
| 5 | `w_and_nw` | `w_nand_nw`, `w_nand_nw` | AND(no-dispute, within-limit) |
| 6 | `w_nand_all` | `w_and_dd`, `w_and_nw` | NAND(left, right) |
| 7 | `release` | `w_nand_all`, `w_nand_all` | AND(left, right) = **release** |

Why NAND-only, and why so small:

- **Native to TapeOut.** No translation layer between the logic judges read
  here and the logic that gets taped out.
- **Exhaustively verifiable.** 4 inputs → 16 combinations. Correctness is not
  sampled or fuzzed; it is proven over the entire input space, in this repo,
  in one command.
- **Minimum tape-out cost.** 7 gates is close to the smallest useful escrow
  rule, which keeps the mainnet tape-out (Milestone 3, below) at minimum cost.
- **Free to check.** Reading/executing a taped-out circuit is a read-only
  on-chain call — verification costs nobody gas. That is the trust pitch:
  nobody pays to *check* a result.

### System overview

```
deal inputs (4 bits)
      │
      ▼
┌─────────────────────────────┐     ┌──────────────────────────────┐
│ Release-gate circuit        │     │ Web verifier (app/)          │
│ Verilog + 7-NAND netlist    │◄────│ live factory read (mainnet)  │
│ exhaustive 16/16 tests      │     │ anchor status (testnet)      │
└─────────────────────────────┘     │ interactive gate simulator   │
      │ tape-out DONE 2 Dec 2026    └──────────────┬───────────────┘
      ▼                                            │ attest()
┌─────────────────────────────┐                    ▼
│ TapeOut processor, X Layer  │     ┌──────────────────────────────┐
│ mainnet (existing processor)│     │ TapeGateAnchor (testnet 1952)│
└─────────────────────────────┘     │ attestation log, holds no    │
                                    │ funds — audit trail only     │
                                    └──────────────────────────────┘
```

### The web verifier (`app/`)

A dependency-free static page (no build step, no wallet, no backend) that:

1. Reads the live TapeOut factory on X Layer mainnet (`cpuCount()` / block
   height) so judges see real ecosystem data, not a mock.
2. Reads the testnet `TapeGateAnchor` status (attestation count) live.
3. Lets anyone toggle the 4 inputs and watch the 7-gate logic decide —
   the simulator mirrors `circuits/netlist.py` exactly.

The circuit is taped out on mainnet (2 Dec 2026), and the same page executes
it on-chain: it reads the mainnet anchor + circuit 6 status and runs
`eval(6, x)` for all 16 inputs, comparing each on-chain result with the local
simulation live (16/16 match; release only at input word 11).

### The attestation anchor (`contracts/TapeGateAnchor.sol`)

V1 deliberately **holds no funds**. It anchors two things on X Layer:

1. Which TapeOut circuit is the canonical release gate (`setCircuit`, owner-only).
2. A hash of each verification run (`attest(dealId, inputsHash, release)`),
   emitting an `Attested` event — so any marketplace can audit any past
   release decision, and anyone can re-run the gates and dispute a bad
   attestation. Fund-holding escrow is a post-hackathon step and must be
   audited before use; we do not pretend otherwise.

## On-chain proof (X Layer mainnet, chain 196) — processor + circuit ID

Taped out 2 Dec 2026 (route A: existing processor, fork-verified preview in
`docs/M3-PREVIEW.md`; full tx list + exact costs in `docs/DEPLOYMENT.md`).
Verified live via public RPC, independent of the execution script:

| Item | Value |
|---|---|
| **Processor contract address** | `0x10af08dc3a03076d6e58054392c357ba22873c24` ("Tapeout", factory index 12) — https://www.oklink.com/xlayer/address/0x10af08dc3a03076d6e58054392c357ba22873c24 |
| **Circuit ID** | **6** — `circuitInfo(6) = (4, 1, 0, 7)`, `ownerOf(6)` = `0x723C179BF1359e484ACf6E624837673cBa37F247` (builder ops wallet), `netlist(6)` byte-identical to `circuits/release_gate.tapeout.json` |
| Tape-out tx | `0xd524a2f3d37ae71d21d02ada7896ab556f511160af01babcd0f599324612c184` — https://www.oklink.com/xlayer/tx/0xd524a2f3d37ae71d21d02ada7896ab556f511160af01babcd0f599324612c184 |
| Mainnet `TapeGateAnchor` | `0x2424639753f73b56781127522cf8b61f0905d03c` — https://www.oklink.com/xlayer/address/0x2424639753f73b56781127522cf8b61f0905d03c |
| Anchor wiring | `owner()` = ops wallet · `tapeoutFactory()` = `0x1f09daefa827f02cbb40967cc91b259763760761` · `processor()` = processor above · `circuitId()` = 6 · `circuitSet()` = true · `attestationCount()` = 1 |
| **Eval result (16/16)** | `eval(6, x)` returns `01` **only at input word 11** (`delivery=1, deadline=1, dispute=0, within=1`; packing bit0=delivery, bit1=deadline, bit2=dispute, bit3=within) and `00` for the other 15 words |
| Tape-out cost | 0.002048145480907274 OKB total (mint + fee + gas); leftover returned to the builder wallet, ops wallet ends at 0 |

Verify without trusting this README — public RPC, no key needed:

```bash
# eval(6, word 11) -> bytes 0x01 (release); word 10 -> 0x00 (dispute bit flips it off)
curl -s -X POST https://rpc.xlayer.tech -H 'Content-Type: application/json' \
  -d '{"jsonrpc":"2.0","method":"eth_call","params":[{"to":"0x10af08dc3a03076d6e58054392c357ba22873c24","data":"0x934d06ea0000000000000000000000000000000000000000000000000000000000000006000000000000000000000000000000000000000000000000000000000000004000000000000000000000000000000000000000000000000000000000000000010b00000000000000000000000000000000000000000000000000000000000000"},"latest"],"id":1}'

# anchor circuitId() -> 6
curl -s -X POST https://rpc.xlayer.tech -H 'Content-Type: application/json' \
  -d '{"jsonrpc":"2.0","method":"eth_call","params":[{"to":"0x2424639753f73b56781127522cf8b61f0905d03c","data":"0x030c9d5c"},"latest"],"id":2}'
```

(With Foundry: `cast call 0x10af08dc3a03076d6e58054392c357ba22873c24 "eval(uint256,bytes)(bytes)" 6 0x0b --rpc-url https://rpc.xlayer.tech` → `0x01`.)

## On-chain proof (X Layer testnet, chain 1952)

Verified live via public RPC on 2 Dec 2026:

| Item | Value |
|---|---|
| `TapeGateAnchor` | `0x1F0a5b061A9efFF3d27bCEfCe16E5F890b73f6A9` |
| Deploy tx | `0xe34403cb1c4635a34338b6edbdee5e4ecce942c59e7b4bea5e9e729acaedc1cd` |
| Attestation #0 tx | `0x3b9eaab162fa8bb29ac0590344cae862189176abf9b5e4e2d57eb289b4f7d758` (block 47,397,765, status success, `Attested` event, `release = true`) |
| `attestationCount()` | `1` |
| `owner()` | `0x723C179BF1359e484ACf6E624837673cBa37F247` (builder ops wallet) |

Verify without trusting this README — public RPC, no key needed:

```bash
# attestationCount() -> 1
curl -s -X POST https://testrpc.xlayer.tech -H 'Content-Type: application/json' \
  -d '{"jsonrpc":"2.0","method":"eth_call","params":[{"to":"0x1F0a5b061A9efFF3d27bCEfCe16E5F890b73f6A9","data":"0xa15b9321"},"latest"],"id":1}'

# attestation #0 receipt -> status 0x1, Attested log from the anchor
curl -s -X POST https://testrpc.xlayer.tech -H 'Content-Type: application/json' \
  -d '{"jsonrpc":"2.0","method":"eth_getTransactionReceipt","params":["0x3b9eaab162fa8bb29ac0590344cae862189176abf9b5e4e2d57eb289b4f7d758"],"id":2}'
```

(With Foundry: `cast call 0x1F0a5b061A9efFF3d27bCEfCe16E5F890b73f6A9 "attestationCount()(uint256)" --rpc-url https://testrpc.xlayer.tech`.)

## Verify it yourself in 2 minutes

```bash
git clone https://github.com/masboyalexandria/tapegate && cd tapegate

python3 circuits/netlist.py            # expect: gates: 7 (NAND only) / exhaustive 16/16: PASS
python3 circuits/test_release_gate.py  # expect: all tests PASS
python3 scripts/read_factory.py        # live TapeOut factory read, X Layer mainnet (read-only)
python3 -m http.server -d app 8000     # web verifier at http://localhost:8000
```

No dependencies, no wallet, no API keys. If the exhaustive test does not print
`16/16: PASS`, the circuit is wrong and this README is wrong — that is the
point of shipping the proof with the claim.

## TapeOut / X Layer usage & milestone path (eligibility)

Per the official rules, a project must use TapeOut circuits, contracts, or
on-chain data on X Layer, or run on X Layer DeWEB. TapeGate's position,
stated plainly:

**Live today (zero cost, verifiable now):**

- The app and `scripts/read_factory.py` read the TapeOut processor factory on
  X Layer mainnet (chain 196, `0x1f09daefa827f02cbb40967cc91b259763760761`)
  via public RPC — live `cpuCount()` / `cpuAt(i)` data.
- The release-gate circuit is fully synthesized to a 7-NAND netlist
  (`circuits/release_gate.netlist.json`) and exhaustively tested.
- `TapeGateAnchor` is deployed on X Layer testnet with a real attestation.

**Milestone path (prizes are milestone-based; this is the honest sequence):**

1. **Mainnet tape-out — DONE 2 Dec 2026:** the 7-gate netlist is taped out on
   an existing X Layer TapeOut processor (the FAQ allows reusing existing
   processors; designing one from scratch is not required) — processor
   `0x10af08dc3a03076d6e58054392c357ba22873c24`, circuit ID **6** — and the
   processor address + circuit ID are recorded in the mainnet anchor via
   `setCircuit` and in this README (proof above).
2. **On-chain execution in the verifier — DONE:** the web app executes the
   taped-out circuit read-only (`eval(6, x)`, all 16 inputs) and compares it
   against the local simulation, live.
3. **Marketplace integration:** anchored attestations as a paid API for P2P /
   freelance platforms (below); DeWEB hosting of the static verifier as a
   stretch goal.

Interfaces and computation outside the circuit are explicitly allowed by the
official FAQ.

## Design notes & honest limits

- `amount_within_limit` is a pre-computed comparison bit: the amount check
  happens off-circuit and only its boolean result enters the gate. This keeps
  the circuit at 7 gates; the attestation's `inputsHash` commits to the exact
  inputs used, so a wrong bit is detectable after the fact.
- The anchor attests that a run happened with given inputs; it cannot force
  honesty by itself — its power is that anyone can re-run the gates and
  publicly dispute a false attestation. Fund custody stays with the
  marketplace/escrow contract in v1.
- Delivery/deadline/dispute signals come from the integrating platform. The
  circuit guarantees the *computation* is the agreed one; it does not
  manufacture ground truth about the physical world. No escrow product can.

## Target users & revenue model

- **Users:** P2P traders, freelancers/clients, small marketplaces and OTC
  desks on X Layer who need a neutral, checkable release rule.
- **Reach:** open-source verifier + integrations pitched to X Layer ecosystem
  apps; demo in the TapeOut/X Layer community.
- **Revenue:** verification is free (it costs nothing on-chain). Pro tier:
  per-deal anchored attestation (~0.5 USDT) and a marketplace API (flat
  monthly). Nobody pays to *check* a result — that is the trust pitch.

## Networks

| | X Layer mainnet | X Layer testnet |
|---|---|---|
| Chain ID | 196 | 1952 |
| RPC | `https://rpc.xlayer.tech` (alt: `https://tapeout.net/rpc-xlayer`) | `https://testrpc.xlayer.tech` |
| Gas token | OKB | OKB (faucet: 0.2 OKB/day, official X Layer faucet) |
| TapeOut factory | `0x1f09daefa827f02cbb40967cc91b259763760761` | n/a (TapeOut is mainnet) |
| TapeGate circuit | Processor `0x10af08dc3a03076d6e58054392c357ba22873c24`, circuit **6** | n/a (TapeOut is mainnet) |
| TapeGateAnchor | `0x2424639753f73b56781127522cf8b61f0905d03c` | `0x1F0a5b061A9efFF3d27bCEfCe16E5F890b73f6A9` |

## Repo layout

- `circuits/` — Verilog source, NAND synthesis + simulator, exhaustive tests, netlist JSON
- `contracts/` — `TapeGateAnchor.sol` (attestation log, holds no funds)
- `app/` — static web verifier (live factory read + anchor status + gate simulator)
- `scripts/` — read-only chain tools (`read_factory.py`, testnet deploy)
- `docs/` — submission draft, demo-video script
- `PROGRESS.md` — build log: status, rules summary, milestones, open gates

## License

MIT — see `LICENSE`.
