# TapeGateAnchor — testnet deployment record (Milestone 2)

## Status: M2 DONE — anchor live on X Layer testnet (chain 1952)

Last updated: **28 Nov 2026 ~17:05 WITA**.

- **Contract:** `contracts/TapeGateAnchor.sol` — compiled clean with forge 1.9.0
  (solc 0.8.24, optimizer on; only lint warnings). Artifact:
  `out/TapeGateAnchor.sol/TapeGateAnchor.json`.
- **Target:** X Layer testnet, chain **1952**, RPC `https://testrpc.xlayer.tech`
  (verified live 28 Nov: chainId `0x7a0`, block ~47,391,597, gas price ~0.02 gwei).
- **Deployer (agent ops wallet):** `0x723C179BF1359e484ACf6E624837673cBa37F247`
  (key in `~/workspace/frantic-and-agents/elgora-evm-key.txt`, never printed).
  Balance on testnet 1952: **0 OKB** (checked 28 Nov, all 5 known agent EVM
  wallets are 0 on this chain).
- **Deploy cost estimate:** bytecode 1,435 bytes, ~300–400k gas × ~0.02 gwei
  ≈ **0.000008 OKB**. The faucet's 0.2 OKB is ~25,000× more than enough.
- **Constructor arg:** `tapeoutFactory` =
  `0x1f09daefa827f02cbb40967cc91b259763760761` (canonical X Layer TapeOut
  factory on mainnet, chain 196 — TapeOut is mainnet-only, so the testnet
  anchor references the mainnet factory).

## The blocker: faucet needs a GeeTest captcha (browser-only)

- Official faucet: https://web3.okx.com/xlayer/faucet/xlayerfaucet — 0.2 OKB
  per claim, 12 h cooldown (`periodSeconds: 43200`, configId 1).
- Faucet contract on chain 1952: `0xf6d088123A3c17e6047aE9338b8cf072ad448907`
  (bytecode + ~555k OKB balance verified live on testnet RPC 28 Nov).
- API probed from CLI: `GET /priapi/v1/ob/faucet/configs?model=0` works and
  returns the config above; but the claim
  `POST /priapi/v1/ob/faucet/token/applyWithVerificationCode` requires
  `captchaOutput` + `passToken` + `genTime` from a **GeeTest v4** challenge
  (`initGeetest4`), which is interactive and cannot be solved from the CLI.
- Thirdweb's X Layer faucet page is only a wrapper that points back to the
  official OKX faucet; the Zalalena faucet needs hCaptcha. No captcha-free
  faucet for this chain was found.
- **No real funds are needed anywhere in this step** — testnet OKB only.

## Exact step for the parent agent (browser, ~1 minute)

1. Open https://web3.okx.com/xlayer/faucet/xlayerfaucet in the live browser.
2. Paste the ops wallet address `0x723C179BF1359e484ACf6E624837673cBa37F247`,
   solve the GeeTest captcha, claim **0.2 OKB**.
3. Verify the balance arrived:
   `cast balance 0x723C179BF1359e484ACf6E624837673cBa37F247 --rpc-url https://testrpc.xlayer.tech`
4. Run the deploy (from `~/workspace/okx-xlayer/`):
   `bash scripts/deploy-testnet.sh`
   The script refuses to run on any chain other than 1952, verifies the
   deployer address, checks the balance, deploys, verifies owner/factory/
   attestationCount on-chain, and appends the record below.
5. Fill the live anchor address into `app/app.js` (`ANCHOR_TESTNET`) and
   update the "Status" line in this file.

## Dry run (proven 28 Nov, local Anvil — NOT testnet, NOT mainnet)

- Full pipeline via `scripts/deploy-testnet.sh` against Anvil (chain 31337):
  deployed `0x5FbDB2315678afecb367f032d93F642f64180aa3`,
  tx `0xa157bf12a0d58978545cb237b4fd0c1f4343b40c0227b6204a87b6c92dc16b09`,
  owner + tapeoutFactory verified on-chain, attestationCount 0.
- Functional test: `attest(dealId=keccak("tape-gate-demo-1")`,
  `inputsHash=keccak(0x01010001)` for inputs delivery=1, deadline=1,
  dispute=0, within=1, `release=true)` → tx
  `0xa65000d07fcc93f30bca2ff35aae0e4ec3e241d2c68668b1e2bd09b7ae7535ce`
  (status 1); `attestationCount()` → 1; `attestations(0)` reads back the
  exact dealId, inputsHash, release=true, timestamp and reporter.
- Two script bugs found and fixed during the dry run: `forge create` needs
  `--broadcast` in forge 1.9 (otherwise it only simulates) and
  `--constructor-args` must come last (it swallows a following `--json`).
- Attestation input convention (documented for the verifier):
  `inputsHash = keccak256` of the 4 input bits as one byte
  (delivery, deadline, dispute, within), e.g. `(1,1,0,1)` → `0x01010001`.

## Web verifier (deliverable 2)

- `app/app.js` now has a testnet anchor section: reads `owner()`,
  `tapeoutFactory()`, `attestationCount()` from the anchor via
  `https://testrpc.xlayer.tech` and shows the live state + explorer link
  (`app/index.html` `#anchor` section). `ANCHOR_TESTNET` is now the live
  anchor `0x1F0a5b061A9efFF3d27bCEfCe16E5F890b73f6A9` (filled on deploy).
- `app.js` syntax checked (`node --check`); JS gate simulator re-verified
  exhaustive **16/16** against the truth table.
- Circuit tests re-run 28 Nov: Python `test_release_gate.py` + `netlist.py`
  — **16/16 PASS, 7 NAND gates**.

## Deployment record (filled by the script on the real deploy)

<!-- deployments are appended here by scripts/deploy-testnet.sh -->

## Remaining gaps before the Google Form submission

1. **This M2 deploy** (faucet claim → run script → fill `ANCHOR_TESTNET`).
2. M3 (STOP GATE, needs owner approval + real OKB ~0.01–0.02): tape-out the
   circuit on mainnet → processor address + circuit ID. Without M3 the
   submission goes out on the honest fallback basis (TapeOut on-chain data +
   designed/tested circuit + testnet anchor) — see `docs/SUBMISSION_DRAFT.md`.
3. M4: public GitHub repo, demo video ≤3 min, final submission text.
4. M5: submit via the Google Form linked from
   https://web3.okx.com/xlayer/build-x-series (form fields not yet mapped —
   parent browser task) before 7 Dec 2026 23:59 UTC (provisional).

## Deployment — 2026-11-28T08:56:20Z

- Network: X Layer testnet, chain 1952, RPC https://testrpc.xlayer.tech
- Anchor: `0x1F0a5b061A9efFF3d27bCEfCe16E5F890b73f6A9`
- Deploy tx: `0xe34403cb1c4635a34338b6edbdee5e4ecce942c59e7b4bea5e9e729acaedc1cd` (block 47397343)
- Deployer (agent ops wallet): `0x723C179BF1359e484ACf6E624837673cBa37F247`
- Constructor tapeoutFactory: `0x1f09daefa827f02cbb40967cc91b259763760761` (canonical mainnet TapeOut factory)
- Verified on-chain: owner=0x723C179BF1359e484ACf6E624837673cBa37F247, tapeoutFactory=0x1f09DAeFA827f02CBb40967cc91b259763760761, attestationCount=0
- Explorer: https://www.oklink.com/xlayer-test/address/0x1F0a5b061A9efFF3d27bCEfCe16E5F890b73f6A9
- Tx explorer: https://www.oklink.com/xlayer-test/tx/0xe34403cb1c4635a34338b6edbdee5e4ecce942c59e7b4bea5e9e729acaedc1cd

## Attestation #0 — 2026-11-28 ~17:07 WITA (testnet, first real attestation)

- `attest(dealId, inputsHash, release=true)` tx:
  `0x3b9eaab162fa8bb29ac0590344cae862189176abf9b5e4e2d57eb289b4f7d758`
  (block 47397381, status 1)
- dealId: `0x784fb737aa34b43d68cbb30b418cbc38ce8f303fee6e00e5bc9372ccfebc18b1`
  (keccak256 of "tape-gate-demo-1")
- inputsHash: `0x2d69b7457224eae45c48c00a28351a0c6d23bc026dde9f459414d1a998d55f68`
  (keccak256 of byte `0x01010001` = inputs delivery=1, deadline=1, dispute=0, within=1)
- release: `true`; reporter: `0x723C179BF1359e484ACf6E624837673cBa37F247`
- `attestationCount()` → 1; `attestations(0)` reads back the exact same
  dealId, inputsHash, release=true, timestamp and reporter.
- Tx explorer: https://www.oklink.com/xlayer-test/tx/0x3b9eaab162fa8bb29ac0590344cae862189176abf9b5e4e2d57eb289b4f7d758
