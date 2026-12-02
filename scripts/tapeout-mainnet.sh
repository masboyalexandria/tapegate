#!/usr/bin/env bash
# TapeGate M3 — mainnet tape-out execution (X Layer chain 196). REAL FUNDS.
#
# Refuses to run without:  --confirm I_APPROVE_TAPEOUT
# Preview + measured costs: docs/M3-PREVIEW.md (fork-verified 2 Dec 2026).
#
# Usage:
#   bash scripts/tapeout-mainnet.sh --route A --confirm I_APPROVE_TAPEOUT
#   bash scripts/tapeout-mainnet.sh --route B --confirm I_APPROVE_TAPEOUT
#
# Route A: tape out on existing processor "Tapeout" (OKB-paid mint, no BEM).
# Route B: create own "TapeGate" processor (needs 0.11 BEM on X Layer + OKB).
#
# Safety properties:
#   - verifies chain 196, signer == ops wallet, balances, and re-reads every
#     price/fee live; aborts if totals exceed the preview caps
#   - re-encodes the netlist from circuits/release_gate.netlist.json (TAP-02)
#     and aborts unless it byte-matches circuits/release_gate.tapeout.json
#   - verifies on-chain state after every step; resume-safe via
#     docs/M3-EXECUTION-STATE.json (completed steps are detected, not repeated)
#   - returns leftover OKB (and BEM dust on route B) to Mas's main wallet
set -euo pipefail
cd "$(dirname "$0")/.."
export PATH="$HOME/.foundry/bin:$PATH"

ROUTE="A"; CONFIRM=""
while [[ $# -gt 0 ]]; do
  case "$1" in
    --route) ROUTE="$2"; shift 2;;
    --confirm) CONFIRM="$2"; shift 2;;
    *) echo "unknown arg: $1" >&2; exit 2;;
  esac
done
if [[ "$CONFIRM" != "I_APPROVE_TAPEOUT" ]]; then
  echo "REFUSING: mainnet tape-out spends real OKB." >&2
  echo "Read docs/M3-PREVIEW.md first, then re-run with: --route $ROUTE --confirm I_APPROVE_TAPEOUT" >&2
  exit 1
fi
[[ "$ROUTE" == "A" || "$ROUTE" == "B" ]] || { echo "route must be A or B" >&2; exit 2; }

RPC="${TAPE_RPC:-https://rpc.xlayer.tech}"
KEY_FILE="${TAPE_KEY_FILE:-$HOME/workspace/frantic-and-agents/elgora-evm-key.txt}"
OPS="0x723C179BF1359e484ACf6E624837673cBa37F247"
MAS_WALLET="0xdcd738BCe2c3047D723527B98455AB731E5B7CA7"
FACTORY="0x1f09daefa827f02cbb40967cc91b259763760761"
CPU_A="0x10af08dc3a03076d6e58054392c357ba22873c24"   # processor "Tapeout" (factory idx 12)
STATE="docs/M3-EXECUTION-STATE.json"
RECORD="docs/DEPLOYMENT.md"
DEAL_ID="0x784fb737aa34b43d68cbb30b418cbc38ce8f303fee6e00e5bc9372ccfebc18b1"
INPUTS_HASH="0x2d69b7457224eae45c48c00a28351a0c6d23bc026dde9f459414d1a998d55f68"

state_get() { python3 -c "
import json,sys
try: d=json.load(open('$STATE'))
except Exception: d={}
print(d.get(sys.argv[1],''))
" "$1"; }
state_set() { python3 -c "
import json,sys
try: d=json.load(open('$STATE'))
except Exception: d={}
d[sys.argv[1]]=sys.argv[2]
json.dump(d,open('$STATE','w'),indent=2)
" "$1" "$2"; }

call() { cast call "$@" --rpc-url "$RPC" | sed 's/ \[[^]]*\]//g'; }
send_tx() { # send_tx <desc> <to> <sig> [args...] --value <wei>
  local desc="$1"; shift
  echo ">> $desc"
  local out
  out="$(cast send --private-key "$PRIVATE_KEY" --rpc-url "$RPC" --json "$@")" || { echo "FAILED: $desc" >&2; exit 1; }
  echo "$out" | python3 -c "
import sys,json
d=json.load(sys.stdin); r=d.get('receipt',d)
assert r['status']=='0x1', 'tx reverted'
print('   ok gasUsed=%d tx=%s' % (int(r['gasUsed'],16), r['transactionHash']))
" || { echo "FAILED (reverted): $desc" >&2; exit 1; }
  LAST_TX="$(echo "$out" | python3 -c "import sys,json; d=json.load(sys.stdin); print(d.get('receipt',d)['transactionHash'])")"
  LAST_CONTRACT="$(echo "$out" | python3 -c "import sys,json; d=json.load(sys.stdin); print(d.get('receipt',d).get('contractAddress') or '')")"
}

# ---------- preflight: identity, chain, netlist ----------
PRIVATE_KEY="$(tr -d ' \n\r' < "$KEY_FILE")"
case "$PRIVATE_KEY" in 0x*) ;; *) PRIVATE_KEY="0x$PRIVATE_KEY";; esac
SIGNER="$(cast wallet address --private-key "$PRIVATE_KEY")"
[[ "$SIGNER" == "$OPS" ]] || { echo "ERROR: key maps to $SIGNER, expected ops wallet $OPS" >&2; exit 1; }
CHAIN_ID="$(cast chain-id --rpc-url "$RPC")"
[[ "$CHAIN_ID" == "196" ]] || { echo "ERROR: chain id $CHAIN_ID, expected 196 (X Layer mainnet)" >&2; exit 1; }
GAS_PRICE="$(cast gas-price --rpc-url "$RPC" | awk '{print $1}')"
BALANCE="$(cast balance "$OPS" --rpc-url "$RPC" | awk '{print $1}')"
echo "signer=$SIGNER chain=$CHAIN_ID gasPrice=${GAS_PRICE}wei balance=${BALANCE}wei route=$ROUTE"

NETLIST="$(python3 - <<'PYEOF'
import json
nl = json.load(open('circuits/release_gate.netlist.json'))
sig = {name: 2+i for i, name in enumerate(nl['inputs'])}
out = bytearray()
for g in nl['gates']:
    assert g['type'] == 'NAND'
    out.append(0x00)
    out += sig[g['a']].to_bytes(3, 'big'); out += sig[g['b']].to_bytes(3, 'big')
    sig[g['out']] = 2 + len(nl['inputs']) + (len(out)//7 - 1)
encoded = '0x' + bytes(out).hex()
expected = json.load(open('circuits/release_gate.tapeout.json'))['netlist']
assert encoded == expected, f'netlist mismatch: {encoded} != {expected}'
print(encoded)
PYEOF
)"
echo "netlist verified: $NETLIST"

# ---------- route-specific funding checks + mint ----------
if [[ "$ROUTE" == "A" ]]; then
  CPU="$CPU_A"
  T="$(call "$CPU" 'transistorsContract()(address)')"
  MINT_PRICE="$(call "$T" 'mintPrice()(uint256)')"
  PROTOCOL_FEE="$(call "$T" 'protocolFee()(uint256)')"
  NAND_ID="$(call "$T" 'NAND()(uint256)')"
  CAP="$(call "$T" 'supplyCap()(uint256)')"; MINTED="$(call "$T" 'minted()(uint256)')"
  TAPEOUT_FEE="$(call "$CPU" 'TAPEOUT_FEE()(uint256)')"
  MINT_VALUE=$(( MINT_PRICE * 7 + PROTOCOL_FEE ))
  echo "processor=$CPU transistors=$T mintPrice=$MINT_PRICE protocolFee=$PROTOCOL_FEE fee=$TAPEOUT_FEE avail=$((CAP-MINTED))"
  [[ "$NAND_ID" == "0" ]] || { echo "ERROR: unexpected NAND id $NAND_ID" >&2; exit 1; }
  (( CAP - MINTED >= 7 )) || { echo "ERROR: transistor supply exhausted" >&2; exit 1; }
  (( MINT_VALUE <= 2000000000000000 )) || { echo "ERROR: mint value $MINT_VALUE exceeds preview cap 0.002 OKB — re-preview required" >&2; exit 1; }
  (( TAPEOUT_FEE <= 2000000000000000 )) || { echo "ERROR: TAPEOUT_FEE $TAPEOUT_FEE exceeds preview cap — re-preview required" >&2; exit 1; }
  NEED=$(( MINT_VALUE + TAPEOUT_FEE + 2000000 * GAS_PRICE ))
  (( BALANCE >= NEED )) || { echo "ERROR: balance $BALANCE < needed $NEED wei" >&2; exit 1; }
  NAND_BAL="$(call "$T" 'balanceOf(address,uint256)(uint256)' "$OPS" 0)"
  if (( NAND_BAL < 7 )); then
    MISSING=$(( 7 - NAND_BAL ))
    send_tx "mint $MISSING NAND (value $(( MINT_PRICE * MISSING + PROTOCOL_FEE )) wei)" \
      "$T" 'mint(uint256,uint256)' 0 "$MISSING" --value $(( MINT_PRICE * MISSING + PROTOCOL_FEE ))
    state_set "routeA_mint_tx" "$LAST_TX"
  fi
  NAND_BAL="$(call "$T" 'balanceOf(address,uint256)(uint256)' "$OPS" 0)"
  (( NAND_BAL >= 7 )) || { echo "ERROR: NAND balance $NAND_BAL < 7 after mint" >&2; exit 1; }
else
  BEM="$(call "$FACTORY" 'bem()(address)')"
  DEPLOY_FEE="$(call "$FACTORY" 'deployFee()(uint256)')"
  BEM_BAL="$(call "$BEM" 'balanceOf(address)(uint256)' "$OPS")"
  echo "bem=$BEM deployFee=$DEPLOY_FEE bemBalance=$BEM_BAL"
  (( DEPLOY_FEE <= 12000000 )) || { echo "ERROR: deployFee $DEPLOY_FEE exceeds preview cap — re-preview required" >&2; exit 1; }
  CPU="$(state_get routeB_cpu)"
  if [[ -z "$CPU" ]]; then
    (( BEM_BAL >= DEPLOY_FEE + 1000000 )) || { echo "ERROR: BEM balance $BEM_BAL < deployFee+protocolFee" >&2; exit 1; }
    ALLOW="$(call "$BEM" 'allowance(address,address)(uint256)' "$OPS" "$FACTORY")"
    if (( ALLOW < DEPLOY_FEE )); then
      send_tx "approve BEM -> factory ($DEPLOY_FEE)" "$BEM" 'approve(address,uint256)(bool)' "$FACTORY" "$DEPLOY_FEE"
    fi
    COUNT_BEFORE="$(call "$FACTORY" 'cpuCount()(uint256)')"
    send_tx "createCPU TapeGate" "$FACTORY" 'createCPU(string,string,string,uint256,uint256)(address)' \
      "${CPU_NAME:-TapeGate}" "${CPU_SYMBOL:-TGATE}" \
      "${CPU_STORY:-TapeGate: verifiable escrow release gate. A 7-NAND-gate circuit deciding P2P/freelance escrow release from 4 public inputs; anyone can re-run it for free.}" \
      "${CPU_CAP:-1000}" "${CPU_MINT_PRICE:-0}"
    CPU="$(call "$FACTORY" 'cpuAt(uint256)(address)' "$COUNT_BEFORE")"
    state_set "routeB_cpu" "$CPU"; state_set "routeB_create_tx" "$LAST_TX"
  fi
  [[ "$(call "$FACTORY" 'isCPU(address)(bool)' "$CPU")" == "true" ]] || { echo "ERROR: $CPU is not a factory CPU" >&2; exit 1; }
  T="$(call "$CPU" 'transistorsContract()(address)')"
  MINT_PRICE="$(call "$T" 'mintPrice()(uint256)')"; PROTOCOL_FEE="$(call "$T" 'protocolFee()(uint256)')"
  NAND_ID="$(call "$T" 'NAND()(uint256)')"; TAPEOUT_FEE="$(call "$CPU" 'TAPEOUT_FEE()(uint256)')"
  MINT_COST=$(( MINT_PRICE * 7 + PROTOCOL_FEE ))
  echo "processor=$CPU transistors=$T mintCost=$MINT_COST fee=$TAPEOUT_FEE"
  [[ "$NAND_ID" == "0" ]] || { echo "ERROR: unexpected NAND id $NAND_ID" >&2; exit 1; }
  (( MINT_COST <= 2000000 )) || { echo "ERROR: mint cost $MINT_COST exceeds preview cap — re-preview required" >&2; exit 1; }
  (( TAPEOUT_FEE <= 2000000000000000 )) || { echo "ERROR: TAPEOUT_FEE exceeds preview cap" >&2; exit 1; }
  NEED=$(( TAPEOUT_FEE + 2500000 * GAS_PRICE ))
  BALANCE="$(cast balance "$OPS" --rpc-url "$RPC" | awk '{print $1}')"
  (( BALANCE >= NEED )) || { echo "ERROR: OKB balance $BALANCE < needed $NEED" >&2; exit 1; }
  NAND_BAL="$(call "$T" 'balanceOf(address,uint256)(uint256)' "$OPS" 0)"
  if (( NAND_BAL < 7 )); then
    BEM_BAL="$(call "$BEM" 'balanceOf(address)(uint256)' "$OPS")"
    (( BEM_BAL >= MINT_COST )) || { echo "ERROR: BEM balance $BEM_BAL < mint cost $MINT_COST" >&2; exit 1; }
    ALLOW="$(call "$BEM" 'allowance(address,address)(uint256)' "$OPS" "$T")"
    if (( ALLOW < MINT_COST )); then
      send_tx "approve BEM -> transistors ($MINT_COST)" "$BEM" 'approve(address,uint256)(bool)' "$T" "$MINT_COST"
    fi
    send_tx "mint 7 NAND (BEM-paid)" "$T" 'mint(uint256,uint256)' 0 7
    state_set "routeB_mint_tx" "$LAST_TX"
  fi
  NAND_BAL="$(call "$T" 'balanceOf(address,uint256)(uint256)' "$OPS" 0)"
  (( NAND_BAL >= 7 )) || { echo "ERROR: NAND balance $NAND_BAL < 7 after mint" >&2; exit 1; }
fi

# ---------- tapeout (or reuse an identical circuit we already own) ----------
CIRCUIT_ID="$(state_get circuit_id)"
if [[ -z "$CIRCUIT_ID" ]]; then
  NEXT_ID="$(call "$CPU" 'nextId()(uint256)')"
  for (( id = NEXT_ID > 3 ? NEXT_ID - 3 : 1; id <= NEXT_ID; id++ )); do
    if [[ "$(call "$CPU" 'ownerOf(uint256)(address)' "$id" 2>/dev/null || echo none)" == "$OPS" ]] \
       && [[ "$(call "$CPU" 'netlist(uint256)(bytes)' "$id")" == "$NETLIST" ]]; then
      CIRCUIT_ID="$id"; echo "reusing existing circuit id=$id (already taped out)"
      break
    fi
  done
fi
if [[ -z "$CIRCUIT_ID" ]]; then
  send_tx "tapeout (value $TAPEOUT_FEE wei)" "$CPU" 'tapeout(bytes,uint32,uint32)(uint256)' "$NETLIST" 4 1 --value "$TAPEOUT_FEE"
  CIRCUIT_ID="$(call "$CPU" 'nextId()(uint256)')"
  state_set "tapeout_tx" "$LAST_TX"
fi
state_set "circuit_id" "$CIRCUIT_ID"; state_set "processor" "$CPU"
[[ "$(call "$CPU" 'ownerOf(uint256)(address)' "$CIRCUIT_ID")" == "$OPS" ]] || { echo "ERROR: circuit owner mismatch" >&2; exit 1; }
[[ "$(call "$CPU" 'netlist(uint256)(bytes)' "$CIRCUIT_ID")" == "$NETLIST" ]] || { echo "ERROR: stored netlist mismatch" >&2; exit 1; }
INFO="$(call "$CPU" 'circuitInfo(uint256)(uint32,uint32,uint32,uint32)' "$CIRCUIT_ID" | tr '\n' ' ')"
[[ "$INFO" == "4 1 0 7 " ]] || { echo "ERROR: circuitInfo=$INFO, expected '4 1 0 7'" >&2; exit 1; }
echo "circuit verified: processor=$CPU id=$CIRCUIT_ID info=($INFO)"

# ---------- eval 16/16 ----------
for x in $(seq 0 15); do
  OUT="$(call "$CPU" 'eval(uint256,bytes)(bytes)' "$CIRCUIT_ID" "$(printf '0x%02x' "$x")")"
  EXP="0x00"; [[ "$x" == "11" ]] && EXP="0x01"
  [[ "$OUT" == "$EXP" ]] || { echo "ERROR: eval($x)=$OUT expected $EXP" >&2; exit 1; }
done
echo "eval 16/16 OK (release only at input word 11)"

# ---------- anchor: deploy, setCircuit, attest ----------
ANCHOR="$(state_get anchor)"
if [[ -z "$ANCHOR" ]]; then
  forge build --quiet
  INITCODE="$(python3 -c "
import json
d = json.load(open('out/TapeGateAnchor.sol/TapeGateAnchor.json'))
print(d['bytecode']['object'] + '000000000000000000000000' + '1f09daefa827f02cbb40967cc91b259763760761')")"
  send_tx "deploy TapeGateAnchor" --create "$INITCODE"
  ANCHOR="$LAST_CONTRACT"
  state_set "anchor" "$ANCHOR"; state_set "anchor_deploy_tx" "$LAST_TX"
fi
[[ "$(cast code "$ANCHOR" --rpc-url "$RPC")" != "0x" ]] || { echo "ERROR: no code at anchor $ANCHOR" >&2; exit 1; }
[[ "$(call "$ANCHOR" 'owner()(address)')" == "$OPS" ]] || { echo "ERROR: anchor owner mismatch" >&2; exit 1; }
[[ "$(call "$ANCHOR" 'tapeoutFactory()(address)' | tr 'A-F' 'a-f')" == "$FACTORY" ]] || { echo "ERROR: anchor factory mismatch" >&2; exit 1; }
if [[ "$(call "$ANCHOR" 'circuitId()(uint256)')" != "$CIRCUIT_ID" || "$(call "$ANCHOR" 'processor()(address)' | tr 'A-F' 'a-f')" != "$(echo "$CPU" | tr 'A-F' 'a-f')" ]]; then
  send_tx "setCircuit($CPU, $CIRCUIT_ID)" "$ANCHOR" 'setCircuit(address,uint256)' "$CPU" "$CIRCUIT_ID"
  state_set "setcircuit_tx" "$LAST_TX"
fi
[[ "$(call "$ANCHOR" 'circuitSet()(bool)')" == "true" ]] || { echo "ERROR: circuitSet != true" >&2; exit 1; }
if [[ "$(call "$ANCHOR" 'attestationCount()(uint256)')" == "0" ]]; then
  send_tx "attest demo case (release=true)" "$ANCHOR" 'attest(bytes32,bytes32,bool)(uint256)' "$DEAL_ID" "$INPUTS_HASH" true
  state_set "attest_tx" "$LAST_TX"
fi
[[ "$(call "$ANCHOR" 'attestationCount()(uint256)')" == "1" ]] || { echo "ERROR: attestationCount != 1" >&2; exit 1; }
echo "anchor verified: $ANCHOR (attestationCount=1)"

# ---------- return leftover funds to Mas ----------
BALANCE="$(cast balance "$OPS" --rpc-url "$RPC" | awk '{print $1}')"
GAS_PRICE="$(cast gas-price --rpc-url "$RPC" | awk '{print $1}')"
RESERVE=$(( 21000 * GAS_PRICE * 2 ))
if (( BALANCE > RESERVE )); then
  SENDABLE=$(( BALANCE - RESERVE ))
  send_tx "return leftover $SENDABLE wei to Mas" "$MAS_WALLET" --value "$SENDABLE"
  state_set "return_tx" "$LAST_TX"; state_set "returned_wei" "$SENDABLE"
fi
if [[ "$ROUTE" == "B" ]]; then
  BEM_LEFT="$(call "$BEM" 'balanceOf(address)(uint256)' "$OPS")"
  if (( BEM_LEFT > 0 )); then
    send_tx "return leftover BEM $BEM_LEFT to Mas" "$BEM" 'transfer(address,uint256)(bool)' "$MAS_WALLET" "$BEM_LEFT"
    state_set "return_bem_tx" "$LAST_TX"
  fi
fi

# ---------- record ----------
{
  echo ""
  echo "## Mainnet tape-out (M3, route $ROUTE) — $(date -u +%Y-%m-%dT%H:%M:%SZ)"
  echo ""
  echo "- Processor: \`$CPU\` — https://www.oklink.com/xlayer/address/$CPU"
  echo "- Circuit ID: $CIRCUIT_ID (7 NAND, 4 in / 1 out; eval 16/16 verified)"
  echo "- Anchor: \`$ANCHOR\` — https://www.oklink.com/xlayer/address/$ANCHOR"
  echo "- State file: docs/M3-EXECUTION-STATE.json (tx hashes + returned amounts)"
} >> "$RECORD"

echo ""
echo "DONE route=$ROUTE processor=$CPU circuitId=$CIRCUIT_ID anchor=$ANCHOR"
echo "ops final balance: $(cast balance "$OPS" --rpc-url "$RPC") wei"
echo "Next: update README.md + app verifier to mainnet addresses, push repo, report to Mas with OKLink links."
