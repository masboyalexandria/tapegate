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

## Mainnet tape-out (M3, route A) — 2026-12-02T14:41:44Z

- Network: X Layer mainnet, chain 196, RPC https://rpc.xlayer.tech
- Processor: `0x10af08dc3a03076d6e58054392c357ba22873c24` ("Tapeout", factory
  index 12) — https://www.oklink.com/xlayer/address/0x10af08dc3a03076d6e58054392c357ba22873c24
- Circuit ID: **6** (7 NAND, 4 in / 1 out; `circuitInfo(6) = (4, 1, 0, 7)`;
  `ownerOf(6)` = ops wallet `0x723C179BF1359e484ACf6E624837673cBa37F247`;
  `netlist(6)` byte-identical to `circuits/release_gate.tapeout.json`)
- Anchor: `0x2424639753f73b56781127522cf8b61f0905d03c` — https://www.oklink.com/xlayer/address/0x2424639753f73b56781127522cf8b61f0905d03c
  (owner = ops wallet; tapeoutFactory =
  `0x1f09daefa827f02cbb40967cc91b259763760761`; processor + circuitId wired via
  `setCircuit`; `circuitSet = true`; `attestationCount = 1`)
- State file: docs/M3-EXECUTION-STATE.json (tx hashes + returned amounts);
  preview: docs/M3-PREVIEW.md; execution script: scripts/tapeout-mainnet.sh

### Transactions (all status 1, gas price 20,000,001 wei)

| Step | Tx | Gas used | Value (wei) |
|---|---|---|---|
| mint 7 NAND | `0x699f49eb6e050bb62d9b4cb5137b3de488f67c50cf15b0af1c6f29094ce170f9` | 86,399 | 730,000,000,000,000 |
| tapeout → circuit 6 | `0xd524a2f3d37ae71d21d02ada7896ab556f511160af01babcd0f599324612c184` | 238,807 | 1,300,000,000,000,000 |
| deploy TapeGateAnchor | `0xa8fa3d1a106fc63b356354c22461ea54abca66bd9cb6cdbcf2cccaecc81bf73f` | 376,611 | 0 |
| setCircuit(processor, 6) | `0x028aa7409564d01ca44c6f3524bd2d0340413d5d7b3e3e460fa523c4f692f034` | 91,990 | 0 |
| attest (release=true) | `0x26ae3fd05fe5fc05f2dfc9ab6ad9eb09290d6b86add7ad9e5149bd4ddc20acb1` | 113,467 | 0 |
| return leftover to builder wallet | `0x53c49e0f364e99b67092cf9fbc4859bf3a36891f1204f4e99b97df86303f7e21` | 21,000 | 22,192,834,519,050,726 |
| final dust sweep (ops → 0) | `0xb3b0297d05e9b80b7e5a6c14bfc2cae45ad4799f3930721819fc0914867a45e6` | 21,000 | 21,000 |

Explorer: https://www.oklink.com/xlayer/tx/<tx-hash> for each row.

### Costs (exact, reconciled to the wei)

- Tape-out total (mint value + tapeout fee + gas of the 5 tape-out steps):
  **2,048,145,480,907,274 wei = 0.002048145480907274 OKB** — matches the
  fork-verified preview (0.002048 OKB) and stays under the 0.0021 OKB cap.
- Funded: 24,241,820,000,000,000 wei (0.02424182 OKB). Returned to builder
  wallet `0xdcd738BCe2c3047D723527B98455AB731E5B7CA7`:
  22,192,834,519,071,726 wei (0.022192834519071726 OKB) across the two return
  txs; return gas 840,000,021,000 wei total. Ops wallet final balance: **0**.

### Independent verification (read back via JSON-RPC, not script output)

- `ownerOf(6)` = ops wallet; `circuitInfo(6) = (4, 1, 0, 7)`;
  `netlist(6)` = `0x00000004000004000000020000030000000700000700000006000005000000090000090000000800000a0000000b00000b`
- `eval(6, x)` for x = 0..15: `01` only at x = 11, `00` elsewhere (**16/16**;
  input packing bit0=delivery, bit1=deadline, bit2=dispute, bit3=within)
- Anchor: `owner()` = ops wallet, `tapeoutFactory()` =
  `0x1f09daefa827f02cbb40967cc91b259763760761`, `processor()` =
  `0x10af08dc3a03076d6e58054392c357ba22873c24`, `circuitId()` = 6,
  `circuitSet()` = true, `attestationCount()` = 1;
  `attestations(0)` = (dealId `0x784fb737…c18b1`, inputsHash `0x2d69b745…55f68`,
  release = true, reporter = ops wallet)
- Web verifier (`app/`) re-runs the same reads live: mainnet anchor + circuit
  status and the 16/16 eval-vs-simulator comparison render in the browser.
