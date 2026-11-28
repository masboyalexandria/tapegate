# OKX X Layer TapeGate — Google Form mapping (M4, 28 Nov 2026)

## ⚠️ Form URL: NOT extracted — live browser step required (parent)

The official submission form could **not** be extracted from any text
source. What was tried on 28 Nov 2026:

- Official Build X page https://web3.okx.com/xlayer/build-x-series — fetched
  live; its text strips the form link (the page is JS-rendered, the link
  only appears after clicking).
- Web searches for the form (`OKX X Layer TapeGate submission form`,
  `docs.google.com/forms + TapeOut`, `forms.gle + X Layer`) returned only
  unrelated forms or aggregators pointing back to the Build X page.
- The lnkd.in/e2z3FFr7 "apply" link just redirects to the Build X page.
- hack123's listing says "Open 'X post' on this page to register" — the
  form link is most likely in an X post from X Layer / TapeOut, or behind a
  button on the Build X page.

**Parent browser step (do this, then record the URL + exact fields here):**

1. Open https://web3.okx.com/xlayer/build-x-series in the live browser.
2. Find the TapeGate / TapeOut Accelerate submission entry (button or link —
   likely "Submit", "Apply" or "Submit your project").
3. Click it. If it opens a Google Form, copy the form URL verbatim and paste
   it into the "Form URL" line below. If it opens an X post, open that post
   and follow its form link the same way.
4. Read every field on the form (including any "required" marks and any
   character limits) and update the mapping table below to match the form's
   actual fields — the table below is derived from the official page text
   and is the best available prediction, not the form itself.
5. Fill the form from `docs/SUBMISSION_DRAFT.md` (short + long description)
   and this mapping. Do NOT submit until the YouTube link is pasted in and
   Mas has approved the final text (see the checklist in
   `docs/SUBMISSION_DRAFT.md`).

**Form URL:** _to be filled by the parent after the browser step above_

## Expected fields (derived from the official Build X page text)

The page states a submission must include: project name and description
(product/service, target users, how to reach them, revenue model, why users
pay and stay); for circuit projects: processor contract address + circuit
ID; for apps/tools: access link + TapeOut features used; demo video link;
relevant addresses/links; contact info; recipient wallet (winners only).

| Likely form field | Value to enter |
|---|---|
| Project name | TapeGate — Verifiable Release Gate for P2P Escrow |
| Short description / summary | Short description from `docs/SUBMISSION_DRAFT.md` (≈330 chars) |
| Long description / details | Long description from `docs/SUBMISSION_DRAFT.md` |
| Product / service | TapeOut circuit computing an escrow release decision from 4 verifiable inputs, + free web verifier re-running the circuit + anchor contract logging verification hashes for audit |
| Target users | P2P traders, freelancers and their clients, small marketplaces / OTC desks on X Layer |
| How to reach them | Open-source release; X Layer + TapeOut community channels; integration outreach to ecosystem apps |
| Revenue model | Free verification; Pro per-deal attestation (~0.5 USDT) + marketplace API subscription. Users pay for anchoring/audit trail and integration, never for checking a result |
| Why users pay & stay | The release rule becomes neutral infrastructure — neither counterparty nor platform can quietly change it; every decision is re-checkable forever from on-chain data |
| Processor contract address + circuit ID | **NONE — state honestly:** "Circuit not yet taped out on mainnet (M3 pending, needs ~0.01–0.02 real OKB + owner approval). Testnet anchor instead: 0x1F0a5b061A9efFF3d27bCEfCe16E5F890b73f6A9 (chain 1952), attestationCount 1." Do NOT invent a circuit ID |
| TapeOut features used | (a) Live reads of the TapeOut factory/processors on X Layer mainnet (chain 196) — cpuCount() = 456, read live 28 Nov 2026; (b) own 7-NAND-gate circuit, designed + simulated + exhaustively tested 16/16, netlist exported; (c) attestation anchor contract on testnet logging verification hashes |
| Access link / repo | https://github.com/masboyalexandria/tapegate |
| Demo video link | **YouTube link — paste only after the parent uploads the mp4** (local file: `~/workspace/okx-xlayer/video/tapegate-demo.mp4`, silent, 2:16, 1280×720) |
| Relevant addresses / links | Testnet anchor: https://www.oklink.com/xlayer-test/address/0x1F0a5b061A9efFF3d27bCEfCe16E5F890b73f6A9 — Attestation #0 tx: https://www.oklink.com/xlayer-test/tx/0x3b9eaab162fa8bb29ac0590344cae862189176abf9b5e4e2d57eb289b4f7d758 — Mainnet factory: 0x1f09daefa827f02cbb40967cc91b259763760761 |
| Contact info | GitHub masboyalexandria · Telegram @ramone_01 · Discord cryptoramone24 |
| Recipient wallet (winners only) | 0xdcd738BCe2c3047D723527B98455AB731E5B7CA7 (owner's self-custodial collection wallet) |
| New development during the event | Entire project, started 18 Nov 2026 |

## Rules that constrain the answers (from the official page)

- No separate registration; no upfront KYC (identity checks only for
  winners/payment). Prizes milestone-based post-win.
- Deadline **7 Dec 2026 23:59 UTC (provisional)**.
- Fabricated functionality is a disqualification ground — never claim a
  mainnet circuit ID, processor address, or mainnet deployment that does
  not exist. The honest fallback (TapeOut on-chain data + designed/tested
  circuit + testnet anchor) is expressly allowed by the rules.
