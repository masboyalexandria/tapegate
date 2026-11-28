#!/usr/bin/env bash
# Deploy TapeGateAnchor to X Layer TESTNET (chain 1952).
#
# Prerequisite: the deployer wallet must hold testnet OKB from the official
# faucet https://web3.okx.com/xlayer/faucet/xlayerfaucet (0.2 OKB/day).
# The faucet requires a GeeTest captcha, so the claim is a BROWSER step
# (parent agent) — this script never touches mainnet and never spends real funds.
#
# Defaults (override via env for dry runs):
#   TAPE_RPC               default https://testrpc.xlayer.tech
#   TAPE_KEY_FILE          default ~/workspace/frantic-and-agents/elgora-evm-key.txt
#   TAPE_EXPECTED_DEPLOYER default 0x723C179BF1359e484ACf6E624837673cBa37F247 (agent ops wallet)
#   TAPE_OUT               default ~/workspace/okx-xlayer/docs/DEPLOYMENT.md (appended record)
#
# Usage:
#   bash scripts/deploy-testnet.sh            # real testnet deploy
#   TAPE_RPC=http://127.0.0.1:8545 TAPE_KEY_FILE=/tmp/anvil-key.txt \
#     TAPE_EXPECTED_DEPLOYER=0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266 \
#     TAPE_OUT=/tmp/dryrun.md bash scripts/deploy-testnet.sh   # anvil dry run
set -euo pipefail
cd "$(dirname "$0")/.."
export PATH="$HOME/.foundry/bin:$PATH"

RPC="${TAPE_RPC:-https://testrpc.xlayer.tech}"
KEY_FILE="${TAPE_KEY_FILE:-$HOME/workspace/frantic-and-agents/elgora-evm-key.txt}"
EXPECTED="${TAPE_EXPECTED_DEPLOYER:-0x723C179BF1359e484ACf6E624837673cBa37F247}"
OUT="${TAPE_OUT:-$HOME/workspace/okx-xlayer/docs/DEPLOYMENT.md}"
FACTORY="0x1f09daefa827f02cbb40967cc91b259763760761"  # canonical X Layer TapeOut factory (mainnet, chain 196; TapeOut is mainnet-only, so the testnet anchor references it)
CHAIN_ID_EXPECTED="${TAPE_CHAIN_ID:-1952}"

PRIVATE_KEY="$(tr -d ' \n\r' < "$KEY_FILE")"
case "$PRIVATE_KEY" in 0x*) ;; *) PRIVATE_KEY="0x$PRIVATE_KEY";; esac

DEPLOYER="$(cast wallet address --private-key "$PRIVATE_KEY")"
if [ "$DEPLOYER" != "$EXPECTED" ]; then
  echo "ERROR: key maps to $DEPLOYER, expected $EXPECTED" >&2; exit 1
fi
CHAIN_ID="$(cast chain-id --rpc-url "$RPC")"
if [ "$CHAIN_ID" != "$CHAIN_ID_EXPECTED" ]; then
  echo "ERROR: RPC chain id is $CHAIN_ID, expected $CHAIN_ID_EXPECTED (refusing — mainnet is 196)" >&2; exit 1
fi
BAL="$(cast balance "$DEPLOYER" --rpc-url "$RPC")"
echo "deployer=$DEPLOYER chain=$CHAIN_ID balance=${BAL} wei rpc=$RPC"
if [ "$BAL" = "0" ]; then
  echo "ERROR: deployer has 0 testnet OKB — claim the faucet first: https://web3.okx.com/xlayer/faucet/xlayerfaucet" >&2; exit 1
fi

echo "compiling..."
forge build --quiet

echo "deploying TapeGateAnchor(factory=$FACTORY)..."
RAW="$(forge create contracts/TapeGateAnchor.sol:TapeGateAnchor \
  --rpc-url "$RPC" --private-key "$PRIVATE_KEY" --broadcast --json \
  --constructor-args "$FACTORY")"
ADDR="$(echo "$RAW" | python3 -c "import sys,json; print(json.load(sys.stdin)['deployedTo'])")"
TX="$(echo "$RAW" | python3 -c "import sys,json; print(json.load(sys.stdin)['transactionHash'])")"
echo "anchor=$ADDR tx=$TX"

echo "verifying on-chain..."
CODE="$(cast code "$ADDR" --rpc-url "$RPC")"
[ "$CODE" != "0x" ] || { echo "ERROR: no code at $ADDR" >&2; exit 1; }
OWNER="$(cast call "$ADDR" "owner()(address)" --rpc-url "$RPC")"
TFACTORY="$(cast call "$ADDR" "tapeoutFactory()(address)" --rpc-url "$RPC")"
COUNT="$(cast call "$ADDR" "attestationCount()(uint256)" --rpc-url "$RPC")"
echo "owner=$OWNER tapeoutFactory=$TFACTORY attestationCount=$COUNT"
[ "$OWNER" = "$DEPLOYER" ] || { echo "ERROR: owner mismatch" >&2; exit 1; }
[ "$(echo "$TFACTORY" | tr 'A-F' 'a-f')" = "$(echo "$FACTORY" | tr 'A-F' 'a-f')" ] || { echo "ERROR: factory mismatch" >&2; exit 1; }

BLOCK="$(cast block-number --rpc-url "$RPC")"
DATE_UTC="$(date -u +%Y-%m-%dT%H:%M:%SZ)"
{
  echo ""
  echo "## Deployment — $DATE_UTC"
  echo ""
  echo "- Network: X Layer testnet, chain $CHAIN_ID, RPC $RPC"
  echo "- Anchor: \`$ADDR\`"
  echo "- Deploy tx: \`$TX\` (block $BLOCK)"
  echo "- Deployer (agent ops wallet): \`$DEPLOYER\`"
  echo "- Constructor tapeoutFactory: \`$FACTORY\` (canonical mainnet TapeOut factory)"
  echo "- Verified on-chain: owner=$OWNER, tapeoutFactory=$TFACTORY, attestationCount=$COUNT"
  echo "- Explorer: https://www.oklink.com/xlayer-test/address/$ADDR"
  echo "- Tx explorer: https://www.oklink.com/xlayer-test/tx/$TX"
} >> "$OUT"
echo "record appended to $OUT"
echo "DONE anchor=$ADDR tx=$TX"
