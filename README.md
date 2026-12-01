# Mermail Agent Inbox

A single small contract on BNB Chain. An [Agent ID](https://bscscan.com/address/0x60b9262456de011f7d15a54cdd8c48baaa8b022f)
holder calls `claimInbox()` once to record that they want a Mermail inbox bound to their wallet.
Mermail reads `claimedAt(address)` and provisions the inbox off-chain.

| | |
|---|---|
| Network | BNB Chain (chain id 56) |
| Contract | [`0x62a0ae0Ab5e4F88F05093825F8fBeFA278Ff4598`](https://bscscan.com/address/0x62a0ae0Ab5e4F88F05093825F8fBeFA278Ff4598) |
| Deploy block | `136823701` ([tx](https://bscscan.com/tx/0xd790bd2a725f5fa7a8cf736debf9ac752269ebfbb6bc92b3c4d783fa74f5532e)) |
| Agent ID registry | `0x60b9262456de011f7d15a54cdd8c48baaa8b022f` |
| Compiler | solc 0.8.28, optimizer 200 runs, EVM `cancun` |

## What it does

- `claimInbox()` succeeds only if the caller holds an Agent ID and has not claimed before.
  It stores the block timestamp, increments `totalClaims`, and emits `InboxClaimed(account)`.
- `claimedAt(address)` returns the claim time, or `0`.
- Selectors: `claimInbox()` = `0x31233506`, `claimedAt(address)` = `0x8d64422d`.

## Permissions and funds

**There are no privileged roles.** The contract has no owner, no admin, no upgrade proxy, no
pause, no mint, no fee and no blacklist. It is not payable, has no `receive` or `fallback`, never
touches tokens and never asks for an approval, so it cannot hold or move anyone's funds.
The Agent ID registry address is immutable. Nothing about a holder's name is stored or emitted.

## Develop

```bash
forge build
forge test
forge coverage --no-match-contract Fork
```

The fork tests run against the live Agent ID registry and are skipped unless `BSC_RPC_URL` is set.
Set `AGENT_ID_HOLDER` to an address that holds an Agent ID to also exercise a real claim:

```bash
BSC_RPC_URL=https://bsc-dataseed.bnbchain.org AGENT_ID_HOLDER=0x... forge test --match-contract Fork
```

## Deploy

Never put a private key in a file or an environment variable. Import the deployer into Foundry's
encrypted keystore once (`cast wallet import deployer --interactive`) or use `--ledger`.

Testnet (deploy `test/mocks/MockAgentId.sol` first and use its address):

```bash
AGENT_ID_ADDRESS=0x... forge script script/Deploy.s.sol --rpc-url bsc_testnet --account deployer --broadcast --verify
```

Mainnet:

```bash
AGENT_ID_ADDRESS=0x60b9262456de011f7d15a54cdd8c48baaa8b022f forge script script/Deploy.s.sol --rpc-url bsc --account deployer --broadcast --verify
```

`--verify` needs `ETHERSCAN_API_KEY`. After deploying, confirm on the explorer that the source is
verified, then check the wiring:

```bash
cast call <contract> "AGENT_ID()(address)" --rpc-url bsc
```

## License

MIT
