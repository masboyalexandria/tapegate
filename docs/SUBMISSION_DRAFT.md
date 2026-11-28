# Submission draft — DO NOT SUBMIT without explicit approval (see PROGRESS.md)

Submit via the official submission form linked from
https://web3.okx.com/xlayer/build-x-series before **7 Dec 2026, 23:59 UTC**
(deadline marked provisional on the official page).

## Fields to prepare

- **Project name:** TapeGate — Verifiable Release Gate for P2P Escrow
- **Builder:** masboyalexandria (solo)
- **Product/service:** A TapeOut circuit on X Layer that computes an escrow
  release decision from 4 verifiable inputs, plus a free web verifier that
  re-runs the circuit (on-chain reads are free) and an anchor contract that
  logs verification hashes for later audit.
- **Target users:** P2P traders, freelancers and their clients, small
  marketplaces / OTC desks on X Layer.
- **How to reach them:** open-source release, X Layer + TapeOut community
  channels (official Telegram), integration outreach to ecosystem apps.
- **Revenue model:** free verification; Pro per-deal attestation (~0.5 USDT)
  and marketplace API subscription. Users pay for anchoring/audit trail and
  integration, never for checking a result.
- **Why users pay & stay:** the release rule becomes neutral infrastructure —
  neither counterparty nor platform can quietly change it; every decision is
  re-checkable forever from on-chain data.
- **TapeOut usage:** (a) live reads of the TapeOut factory/processors on
  X Layer mainnet (chain 196); (b) own 7-NAND-gate circuit taped out on an
  existing processor — **processor address + circuit ID: TBD after Milestone 3
  (funding-gated, not yet done)**; (c) static verifier app, DeWEB/TapeKit
  hosting as stretch goal.
- **Access link:** TBD (public repo + hosted static app; optional tape:// name)
- **Demo video:** ≤3 min, script in `docs/DEMO_SCRIPT.md`.
- **New development during the event:** the entire project (started 18 Nov 2026).
- **Recipient wallet (only if asked / if winning):**
  `0xdcd738BCe2c3047D723527B98455AB731E5B7CA7` (self-custodial, X Layer / EVM).

## Honesty notes for the final submit

- If Milestone 3 (mainnet tape-out) has not happened by submission day, submit
  under the "uses TapeOut on-chain data on X Layer + developer tool" basis,
  which the rules expressly allow, and describe the circuit as designed,
  simulated and testnet-anchored — never claim a mainnet circuit ID that
  does not exist (fabricated functionality is a disqualification ground,
  Terms §10).
