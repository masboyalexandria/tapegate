# TapeGate — Verifiable Release Gate for P2P Escrow on X Layer

**Entry for: OKX Web3 Developer Challenge — X Layer TapeOut Accelerate**
**Pool:** 100,000 USDT · **Submission deadline:** 7 Dec 2026, 23:59 UTC (provisional, per official page)
**Builder:** masboyalexandria (solo) · **Payout wallet (if shortlisted/winning):** `0xdcd738BCe2c3047D723527B98455AB731E5B7CA7`
**Status:** In development. NOT submitted. See `PROGRESS.md`. M2 (testnet anchor)
DONE 28 Nov: anchor live on X Layer testnet (chain 1952) at
`0x1F0a5b061A9efFF3d27bCEfCe16E5F890b73f6A9`, deploy tx
`0xe34403cb1c4635a34338b6edbdee5e4ecce942c59e7b4bea5e9e729acaedc1cd`;
owner + factory verified on-chain; web verifier wired to the live anchor.

## The problem

In P2P trades and freelance escrow, the moment money is released is decided by
opaque platform logic or by trusting one party. Neither side can independently
check *that the agreed release conditions were actually computed as agreed*.
Disputes are settled by screenshots and support tickets.

## The product

TapeGate turns the release rule into a tiny **TapeOut circuit** — digital logic
built from NAND gates and written on-chain on X Layer — that **anyone can
execute read-only, for free, and verify**:

```
release = delivery_confirmed AND deadline_passed AND (NOT dispute_open) AND amount_within_limit
```

- The circuit is 7 NAND gates (`circuits/`), small enough to verify
  exhaustively: all 16 input combinations are tested in this repo.
- The web app (`app/`) reads live TapeOut data from the X Layer factory,
  runs the same logic locally, and — once the circuit is taped out — runs it
  on-chain and compares the two results.
- `TapeGateAnchor` (`contracts/`) anchors the canonical circuit reference and
  a hash of each verification run on X Layer, so marketplaces can audit any
  release decision later. V1 holds no funds by design.

## How TapeGate uses the TapeOut / X Layer ecosystem (eligibility)

Per the official rules, a project must use TapeOut circuits, contracts, or
on-chain data on X Layer, or run on X Layer DeWEB. TapeGate does, in layers:

1. **On-chain data (live today, zero cost):** the app and
   `scripts/read_factory.py` read the TapeOut processor factory on X Layer
   mainnet (chain 196) — `cpuCount()` / `cpuAt(i)` — via public RPC.
   Verified live 18 Nov 2026: 426 processors at block 76,177,083.
2. **Own circuit (Milestone 3, gated on explicit funding approval):** the
   release gate is taped out on an existing X Layer processor; the submission
   will then list the processor contract address + circuit ID, as the rules
   require for circuit projects.
3. **DeWEB-ready:** the app is a dependency-free static site, sized to be
   hosted from a circuit container (TapeKit / `tape://`) as a stretch goal.

Interfaces and computation outside the circuit are explicitly allowed by the
official FAQ; existing processors/circuits may be reused — designing a new
processor from scratch is not required.

## Networks

| | X Layer mainnet | X Layer testnet |
|---|---|---|
| Chain ID | 196 | 1952 |
| RPC | `https://rpc.xlayer.tech` (alt: `https://tapeout.net/rpc-xlayer`) | `https://testrpc.xlayer.tech` |
| Gas token | OKB | OKB (faucet: 0.2 OKB/day, official X Layer faucet) |
| TapeOut factory | `0x1f09daefa827f02cbb40967cc91b259763760761` | n/a (TapeOut is mainnet) |

## Target users & revenue model

- **Users:** P2P traders, freelancers/clients, small marketplaces and OTC
  desks on X Layer who need a neutral, checkable release rule.
- **Reach:** open-source verifier + integrations pitched to X Layer ecosystem
  apps; demo in the TapeOut/X Layer Telegram community.
- **Revenue:** verification is free (it costs nothing on-chain). Pro tier:
  per-deal anchored attestation (~0.5 USDT) and a marketplace API
  (flat monthly). Nobody pays to *check* a result — that is the trust pitch.

## Run it

```bash
python3 circuits/netlist.py            # exhaustive circuit test + netlist export
python3 circuits/test_release_gate.py  # unit tests
python3 scripts/read_factory.py        # live factory read (read-only, no wallet)
# web app: serve app/ statically, e.g.  python3 -m http.server -d app 8000
```

## Repo layout

- `circuits/` — Verilog source, NAND synthesis + simulator, tests, netlist JSON
- `contracts/` — `TapeGateAnchor.sol` (attestation log, holds no funds)
- `app/` — static web app (live factory read + gate simulator)
- `scripts/` — read-only chain tools
- `docs/` — submission draft, demo-video script
- `PROGRESS.md` — status, rules summary, milestones, open gates
