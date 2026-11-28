# TapeGate — Submission text (FINAL, M4 done 28 Nov 2026 ~17:15 WITA)

**Status:** package complete. Repo public, demo video rendered and verified,
attestation #0 recorded live on testnet. **NOT yet submitted** — the Google
Form is submitted by the parent (browser step) after the owner approves.
Deadline: **7 Dec 2026 23:59 UTC (provisional)**.

## Short description (use as the form's short/project-summary field)

> TapeGate turns P2P/freelance escrow release into a checkable rule: a
> 7-NAND-gate TapeOut circuit (release = delivery AND deadline AND NOT
> dispute AND amount-within-limit), exhaustively tested 16/16, with a web
> verifier that reads live TapeOut factory data on X Layer mainnet and an
> attestation anchor live on X Layer testnet.

(≈330 characters.)

## Long description (use as the form's description/details field)

**What it is.** TapeGate is a verifiable release gate for P2P trades and
freelance escrow on X Layer. Today, the moment escrow money is released is
decided by opaque platform logic or one party's word, and disputes run on
screenshots and support tickets. TapeGate turns the agreed release rule into
logic anyone can re-run and verify: a TapeOut circuit that outputs RELEASE
only when delivery is confirmed AND the deadline has passed AND no dispute
is open AND the amount is within the agreed limit.

**The circuit.** `circuits/release_gate.v` — 4 inputs, 1 output, synthesized
to **7 NAND gates** (`circuits/netlist.py` exports the netlist JSON).
Verified exhaustively: **all 16 input combinations pass** (Python
`test_release_gate.py`, re-run 28 Nov 2026) and the web verifier's JS
simulator matches the same truth table 16/16. Keeping the circuit tiny keeps
any future mainnet tape-out cost at the minimum.

**TapeOut on-chain data, used live today.** The web verifier reads the
canonical TapeOut factory `0x1f09daefa827f02cbb40967cc91b259763760761` on X
Layer mainnet (chain 196) — `cpuCount()` returned **456 processors** when
read live on 28 Nov 2026 (was 426 on 18 Nov). Interfaces and computation
outside the circuit are explicitly allowed by the official FAQ, and this is
the path TapeGate uses while the mainnet tape-out is pending.

**Attestation anchor — live on X Layer testnet (chain 1952).**
`TapeGateAnchor` holds no funds by design; it only logs a hash of every
verification run so any release decision can be audited later.

- Anchor: `0x1F0a5b061A9efFF3d27bCEfCe16E5F890b73f6A9`
- Deploy tx: `0xe34403cb1c4635a34338b6edbdee5e4ecce942c59e7b4bea5e9e729acaedc1cd`
  (block 47397343, 28 Nov 2026; deploy cost ~0.000008 OKB from the faucet)
- owner: `0x723C179BF1359e484ACf6E624837673cBa37F247`
- tapeoutFactory: `0x1f09DAeFA827f02CBb40967cc91b259763760761`
- **Attestation #0 recorded 28 Nov 2026** (tx
  `0x3b9eaab162fa8bb29ac0590344cae862189176abf9b5e4e2d57eb289b4f7d758`,
  block 47397381): `attest(dealId=0x784fb737…c18b1,
  inputsHash=0x2d69b745…55f68, release=true)`; `attestationCount()` is now 1
  and `attestations(0)` reads back the exact same values.
- Explorer:
  https://www.oklink.com/xlayer-test/address/0x1F0a5b061A9efFF3d27bCEfCe16E5F890b73f6A9

**The web verifier.** `app/` — static site, no build step (DeWEB-ready):
live TapeOut factory read (mainnet), gate simulator (toggle the 4 inputs;
release flips only when all four conditions hold), and a live anchor section
(owner / factory / attestationCount + explorer link). The simulator mirrors
the 7-NAND-gate circuit exactly; once the circuit is taped out on mainnet,
the page will also execute it on-chain and compare both results.

**Who uses it and why they pay.** Users: P2P traders, freelancers and their
clients, and small marketplaces — reached via the open-source verifier and
the X Layer / TapeOut community. Verification is free forever (reading a
circuit costs nothing). Revenue: Pro attestation ~0.5 USDT per deal
(anchored attestation + audit trail) and a marketplace API subscription for
release checks. Nobody pays to check a result — that is the trust pitch.

**Honest status (please read).** The circuit is designed, simulated and
exhaustively tested; the anchor is live on X Layer **testnet** with one real
attestation recorded; the verifier reads live mainnet TapeOut data. **The
circuit has NOT been taped out on X Layer mainnet yet** — mainnet tape-out
(M3) needs ~0.01–0.02 real OKB and the owner's approval, and is a separate
milestone. Nothing in this submission claims a mainnet deployment, a mainnet
circuit ID, or a mainnet processor address.

## Links

- Public repo: https://github.com/masboyalexandria/tapegate
  (commit `3fe51b7acb3709496d31d9711bd30a9c8b21a6a7`, branch `main`, MIT)
- Demo video (silent, 2:16, 1280×720): https://youtu.be/9qVzP7ejQrs
  (unlisted, uploaded 28 Nov 17:33 WITA, verified live on YouTube)
- Testnet anchor explorer:
  https://www.oklink.com/xlayer-test/address/0x1F0a5b061A9efFF3d27bCEfCe16E5F890b73f6A9
- Attestation #0 tx:
  https://www.oklink.com/xlayer-test/tx/0x3b9eaab162fa8bb29ac0590344cae862189176abf9b5e4e2d57eb289b4f7d758

## Contact / payout

- Builder: masboyalexandria (GitHub), solo
- Telegram: @ramone_01 · Discord: cryptoramone24
- Prize/recipient wallet (self-custodial, owner's collection wallet):
  `0xdcd738BCe2c3047D723527B98455AB731E5B7CA7`
- No upfront KYC was required to build/submit; identity checks only if
  selected as a winner (per the official page).

## Pre-submit checklist (parent, before pressing Submit on the form)

- [x] YouTube link pasted into this file and into the form (video uploaded,
      unlisted, ≤3 min — the mp4 is 2:16; https://youtu.be/9qVzP7ejQrs)
- [x] Form fields filled per `docs/FORM_MAPPING.md`
- [x] Mainnet tape-out is NOT claimed anywhere in the form answers
- [x] Owner (Mas) approved the final text — blanket approval for the
      fallback submission exists; show him the short + long text once

## ✅ SUBMITTED 28 Nov 2026 ~17:40 WITA

Google Form "OKX X Layer TapeOut Accelerate: Tapeout Registration"
(https://forms.gle/EoDNbxQ65dev1wFd9) — confirmation page:
"Jawaban Anda telah direkam." Full Name: Reisya Nur Huda. All 13 fields
as mapped in `docs/FORM_MAPPING.md`; website field left blank (optional).
