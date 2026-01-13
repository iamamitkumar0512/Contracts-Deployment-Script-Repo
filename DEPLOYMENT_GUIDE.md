# Yearn V3 Vault Deployment Guide

This guide will walk you through deploying a Yearn V3 vault on testnet using Foundry.

## Prerequisites

1. **Foundry installed**: If not already installed, run:

   ```bash
   curl -L https://foundry.paradigm.xyz | bash
   foundryup
   ```

2. **Testnet tokens**: Ensure you have testnet ETH for gas fees

   - Sepolia: Get from [Sepolia Faucet](https://sepoliafaucet.com/)
   - Base Sepolia: Get from [Base Sepolia Faucet](https://www.coinbase.com/faucets/base-ethereum-goerli-faucet)

3. **RPC endpoint**: Set up an RPC endpoint (Infura, Alchemy, or public RPC)

## Setup

1. **Clone and install dependencies**:

   ```bash
   cd subgraph-v2
   ```

2. **Set up environment variables**:

   ```bash
   cp .env.example .env
   ```

   Edit `.env` and fill in:

   - `PRIVATE_KEY`: Your wallet's private key (for deployment)
   - `SEPOLIA_RPC_URL`: Your Sepolia RPC endpoint
   - `FACTORY_ADDRESS`: Yearn V3 Factory address on Sepolia
   - `ASSET_ADDRESS`: The ERC-20 token address you want to create a vault for
   - `ETHERSCAN_API_KEY`: For contract verification

3. **Yearn V3 Factory address**:

   - Yearn V3 factories use `create2` for deterministic addresses across all EVM chains
   - **The same factory addresses work on both mainnet and testnets** (Sepolia, Base Sepolia, etc.)
   - The latest factory version (3.0.4) is already configured: `0x770D0d1Fb036483Ed4AbB6d53c1C88fb277D812F`
   - This address is set as the default in `env.example` and the deployment scripts
   - You can verify or find other versions at [Yearn V3 Contract Addresses](https://docs.yearn.fi/developers/v3/v3_contract_addresses)
   - Available factory versions:
     - **3.0.4** (latest): `0x770D0d1Fb036483Ed4AbB6d53c1C88fb277D812F` ✅ Recommended
     - 3.0.3: `0x5577EdcB8A856582297CdBbB07055E6a6E38eb5f`
     - 3.0.2: `0x444045c5C13C246e117eD36437303cac8E250aB0`
     - 3.0.1: `0xE9E8C89c8Fc7E8b8F23425688eb68987231178e5`

4. **Choose your asset**:

   **Option A: Deploy a new ERC-20 token** (Recommended for testing)

   - Use the provided `TestERC20.sol` contract
   - Configure token name, symbol, and initial supply in `.env`
   - Use the combined deployment script (see below)

   **Option B: Use an existing token**

   - Decide which ERC-20 token you want to create a vault for
   - Common testnet tokens:
     - WETH on Sepolia: `0x7b79995e5f793A07Bc00c21412e50Ecae098E7f9`
     - USDC: Check token contract addresses for your testnet
   - Update `ASSET_ADDRESS` in your `.env` file

## Configuration

Edit `script/DeployYearnV3Vault.s.sol` to customize:

- `VAULT_NAME`: Name of your vault token
- `VAULT_SYMBOL`: Symbol for your vault token
- `PROFIT_MAX_UNLOCK_TIME`: Time in seconds for profit unlocking (default: 86400 = 1 day)
- `INITIAL_ROLES`: Roles assigned to the deployer (default: 16383 = all roles)
- `DEPOSIT_LIMIT`: Maximum deposit amount (adjust decimals based on asset)

### Role Values

Yearn V3 uses a role-based access control system. Common role values:

- `ADD_STRATEGY_MANAGER = 1`
- `REVOKE_STRATEGY_MANAGER = 2`
- `FORCE_REVOKE_MANAGER = 4`
- `ACCOUNTING_MANAGER = 8`
- `DEBT_MANAGER = 16`
- `REPORTING_MANAGER = 32`
- `DEPOSIT_LIMIT_MANAGER = 64`
- `WITHDRAW_LIMIT_MANAGER = 128`
- `EMERGENCY_MANAGER = 256`
- `DEBT_PURCHASER = 512`
- `DEBT_MANAGER_ADMIN = 1024`
- `DEBT_PURCHASER_ADMIN = 2048`
- `ACCOUNTING_ADMIN = 4096`
- `ALL_ROLES = 16383` (bitwise OR of all roles)

To combine roles, use bitwise OR: `ADD_STRATEGY_MANAGER | REPORTING_MANAGER = 1 | 32 = 33`

## Deployment

You have three deployment options:

### Option 1: Deploy Token and Vault Together (Recommended)

This is the easiest option - it deploys both the ERC-20 token and the vault in one script:

```bash
source .env

forge script script/DeployTokenAndVault.s.sol:DeployTokenAndVault \
  --rpc-url $SEPOLIA_RPC_URL \
  --broadcast \
  --verify \
  --etherscan-api-key $ETHERSCAN_API_KEY \
  -vvvv
```

### Option 2: Deploy Token First, Then Vault

If you want to deploy them separately:

**Step 1: Deploy the ERC-20 token**

```bash
source .env

forge script script/DeployERC20.s.sol:DeployERC20 \
  --rpc-url $SEPOLIA_RPC_URL \
  --broadcast \
  --verify \
  --etherscan-api-key $ETHERSCAN_API_KEY \
  -vvvv
```

**Step 2: Update `.env` with the token address**

After deployment, copy the token address from the output and update:

```bash
ASSET_ADDRESS=<your_token_address>
```

**Step 3: Deploy the vault**

```bash
source .env

forge script script/DeployYearnV3Vault.s.sol:DeployYearnV3Vault \
  --rpc-url $SEPOLIA_RPC_URL \
  --broadcast \
  --verify \
  --etherscan-api-key $ETHERSCAN_API_KEY \
  -vvvv
```

### Option 3: Deploy Vault with Existing Token

If you already have a token address:

```bash
source .env

forge script script/DeployYearnV3Vault.s.sol:DeployYearnV3Vault \
  --rpc-url $SEPOLIA_RPC_URL \
  --broadcast \
  --verify \
  --etherscan-api-key $ETHERSCAN_API_KEY \
  -vvvv
```

### Deploy to Sepolia

```bash
# Load environment variables
source .env

# Deploy (simulate first to check)
forge script script/DeployYearnV3Vault.s.sol:DeployYearnV3Vault \
  --rpc-url $SEPOLIA_RPC_URL \
  --broadcast \
  --verify \
  --etherscan-api-key $ETHERSCAN_API_KEY \
  -vvvv
```

### Deploy to Base Sepolia

```bash
source .env

forge script script/DeployYearnV3Vault.s.sol:DeployYearnV3Vault \
  --rpc-url $BASE_SEPOLIA_RPC_URL \
  --broadcast \
  --verify \
  --etherscan-api-key $BASE_ETHERSCAN_API_KEY \
  -vvvv
```

### Dry Run (Simulation)

To test without deploying:

```bash
forge script script/DeployYearnV3Vault.s.sol:DeployYearnV3Vault \
  --rpc-url $SEPOLIA_RPC_URL \
  -vvvv
```

## Post-Deployment Setup

After deployment, the scripts automatically:

1. ✅ Deploy the ERC-20 token (if using Option 1 or 2)
2. ✅ Deploy the vault via the factory
3. ✅ Set roles for the deployer
4. ✅ Set the deposit limit

### Using Your Token and Vault

After deployment, you can interact with your token and vault:

```solidity
// Approve the vault to spend your tokens
TestERC20 token = TestERC20(tokenAddress);
token.approve(vaultAddress, amount);

// Deposit tokens into the vault
IYearnV3Vault vault = IYearnV3Vault(vaultAddress);
vault.deposit(amount, deployer);
```

### Manual Configuration (if needed)

If you need to configure the vault manually after deployment:

```solidity
// Connect to your deployed vault
IYearnV3Vault vault = IYearnV3Vault(vaultAddress);

// Set roles
vault.set_role(account, role);

// Set deposit limit
vault.set_deposit_limit(newLimit);

// Add a strategy (requires ADD_STRATEGY_MANAGER role)
// vault.add_strategy(strategyAddress);
```

## Verification

After deployment, verify the contract on Etherscan:

1. The script should automatically verify if `--verify` flag is used
2. If automatic verification fails, manually verify:
   - Go to Etherscan
   - Navigate to your contract address
   - Click "Verify and Publish"
   - Use the VaultV3.vy source code from Yearn's repository

## Troubleshooting

### "Factory address not set"

- Make sure `FACTORY_ADDRESS` is set in `.env` or update the constant in the script

### "Asset address not set"

- Make sure `ASSET_ADDRESS` is set in `.env` or update the constant in the script

### "Insufficient funds"

- Ensure you have enough testnet ETH for gas fees

### "Vault factory not found"

- Verify the factory address is correct for your testnet
- Check Yearn's documentation for the latest addresses

### Contract verification fails

- Make sure your Etherscan API key is correct
- The vault contracts are written in Vyper, not Solidity
- You may need to verify using Vyper source code from Yearn's repository

## Next Steps

After deployment:

1. **Add strategies**: Use `add_strategy()` to add yield-earning strategies
2. **Configure limits**: Adjust deposit/withdraw limits as needed
3. **Test deposits**: Make test deposits to ensure everything works
4. **Monitor**: Track vault performance and strategy allocations

## Resources

- [Yearn V3 Documentation](https://docs.yearn.fi/developers/v3/)
- [Vault Deployment Guide](https://docs.yearn.fi/developers/v3/vault_deployment)
- [V3 Contract Addresses](https://docs.yearn.fi/developers/v3/v3_contract_addresses)
- [Foundry Documentation](https://book.getfoundry.sh/)

## Security Notes

⚠️ **IMPORTANT**:

- Never commit your `.env` file with real private keys
- Use testnet private keys only
- The `role_manager` has significant control over the vault
- Review all role assignments carefully
- Test thoroughly on testnet before mainnet deployment
