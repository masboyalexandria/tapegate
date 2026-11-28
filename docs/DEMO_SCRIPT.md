# Demo video script (target ≤ 3:00 — required coverage per judging criteria)

- **0:00–0:25 — Problem.** P2P/freelance escrow: release decisions are opaque;
  disputes run on screenshots. Show a mock disputed deal.
- **0:25–0:55 — Product.** TapeGate: the release rule as a 7-NAND-gate TapeOut
  circuit. Show `circuits/release_gate.v` + the exhaustive 16/16 test passing.
- **0:55–1:45 — Live demo.** Open the app: it reads the real TapeOut factory on
  X Layer (processor count updating live). Toggle the 4 inputs; release flips
  only when delivery ✓, deadline ✓, no dispute, amount within limit. If the
  circuit is taped out by then: run it on-chain, show local == on-chain.
- **1:45–2:20 — Anchor & audit.** Show an attestation recorded by
  `TapeGateAnchor` (testnet or mainnet, labelled honestly) and how a third
  party re-verifies it.
- **2:20–3:00 — Users & business model.** Who it's for, how they find it,
  free-verify / Pro-attestation pricing, roadmap (audited fund-holding escrow
  only after the hackathon).
