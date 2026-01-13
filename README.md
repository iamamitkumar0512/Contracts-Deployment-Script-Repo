## Yearn V3 Vault Deployment

This project contains scripts and interfaces for deploying Yearn V3 vaults on testnet using Foundry.

### Quick Start

1. **Set up environment variables**:

   ```bash
   cp env.example .env
   # Edit .env with your values
   ```

2. **Deploy Token and Vault together** (Recommended):

   ```bash
   source .env
   forge script script/DeployTokenAndVault.s.sol:DeployTokenAndVault \
     --rpc-url $SEPOLIA_RPC_URL \
     --broadcast \
     --verify \
     -vvvv
   ```

   Or deploy separately:
   ```bash
   # Deploy token first
   forge script script/DeployERC20.s.sol:DeployERC20 \
     --rpc-url $SEPOLIA_RPC_URL --broadcast --verify -vvvv
   
   # Then deploy vault (update ASSET_ADDRESS in .env first)
   forge script script/DeployYearnV3Vault.s.sol:DeployYearnV3Vault \
     --rpc-url $SEPOLIA_RPC_URL --broadcast --verify -vvvv
   ```

3. **See [DEPLOYMENT_GUIDE.md](./DEPLOYMENT_GUIDE.md) for detailed instructions**

## Foundry

**Foundry is a blazing fast, portable and modular toolkit for Ethereum application development written in Rust.**

Foundry consists of:

- **Forge**: Ethereum testing framework (like Truffle, Hardhat and DappTools).
- **Cast**: Swiss army knife for interacting with EVM smart contracts, sending transactions and getting chain data.
- **Anvil**: Local Ethereum node, akin to Ganache, Hardhat Network.
- **Chisel**: Fast, utilitarian, and verbose solidity REPL.

## Documentation

- Foundry: https://book.getfoundry.sh/
- Yearn V3: https://docs.yearn.fi/developers/v3/

## Usage

### Build

```shell
$ forge build
```

### Test

```shell
$ forge test
```

### Format

```shell
$ forge fmt
```

### Gas Snapshots

```shell
$ forge snapshot
```

### Anvil

```shell
$ anvil
```

### Deploy

```shell
$ forge script script/Counter.s.sol:CounterScript --rpc-url <your_rpc_url> --private-key <your_private_key>
```

### Cast

```shell
$ cast <subcommand>
```

### Help

```shell
$ forge --help
$ anvil --help
$ cast --help
```
