// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {Script, console} from "forge-std/Script.sol";
import {IYearnV3Factory} from "../src/interfaces/IYearnV3Factory.sol";
import {IYearnV3Vault} from "../src/interfaces/IYearnV3Vault.sol";

/**
 * @title DeployYearnV3Vault
 * @notice Script to deploy a Yearn V3 vault on testnet
 * @dev This script deploys a vault using the Yearn V3 Factory
 * 
 * Usage:
 *   forge script script/DeployYearnV3Vault.s.sol:DeployYearnV3Vault \
 *     --rpc-url $SEPOLIA_RPC_URL \
 *     --broadcast \
 *     --verify \
 *     -vvvv
 */
contract DeployYearnV3Vault is Script {
    // Yearn V3 Factory addresses
    // NOTE: Yearn V3 factories use create2 for deterministic addresses across all EVM chains (including testnets)
    // These addresses are the same on mainnet and testnets
    // Check: https://docs.yearn.fi/developers/v3/v3_contract_addresses
    // Latest factory version (recommended): 3.0.4
    address constant FACTORY_V3_0_4 = 0x770D0d1Fb036483Ed4AbB6d53c1C88fb277D812F;
    address constant FACTORY_V3_0_3 = 0x5577EdcB8A856582297CdBbB07055E6a6E38eb5f;
    address constant FACTORY_V3_0_2 = 0x444045c5C13C246e117eD36437303cac8E250aB0;
    address constant FACTORY_V3_0_1 = 0xE9E8C89c8Fc7E8b8F23425688eb68987231178e5;
    
    // Default to latest version (3.0.4)
    address constant SEPOLIA_FACTORY = FACTORY_V3_0_4;
    address constant BASE_SEPOLIA_FACTORY = FACTORY_V3_0_4;
    
    // Vault configuration - UPDATE THESE VALUES
    address constant ASSET = 0x0000000000000000000000000000000000000000; // ERC-20 token address (e.g., USDC, WETH)
    string constant VAULT_NAME = "My Test Vault";
    string constant VAULT_SYMBOL = "MTV";
    uint256 constant PROFIT_MAX_UNLOCK_TIME = 86400; // 1 day in seconds
    
    // Role configuration
    // Role values (bitwise flags):
    // ADD_STRATEGY_MANAGER = 1
    // REVOKE_STRATEGY_MANAGER = 2
    // FORCE_REVOKE_MANAGER = 4
    // ACCOUNTING_MANAGER = 8
    // DEBT_MANAGER = 16
    // REPORTING_MANAGER = 32
    // DEPOSIT_LIMIT_MANAGER = 64
    // WITHDRAW_LIMIT_MANAGER = 128
    // EMERGENCY_MANAGER = 256
    // DEBT_PURCHASER = 512
    // DEBT_MANAGER_ADMIN = 1024
    // DEBT_PURCHASER_ADMIN = 2048
    // ACCOUNTING_ADMIN = 4096
    // ALL_ROLES = 16383
    uint256 constant INITIAL_ROLES = 16383; // All roles for the deployer (you can customize this)
    uint256 constant DEPOSIT_LIMIT = 1000000e18; // Set your desired deposit limit (adjust decimals based on asset)

    function run() external {
        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");
        address deployer = vm.addr(deployerPrivateKey);
        
        console.log("Deployer address:", deployer);
        console.log("Deployer balance:", deployer.balance);
        
        // Get factory address from environment or use default
        address factoryAddress = vm.envOr("FACTORY_ADDRESS", SEPOLIA_FACTORY);
        require(factoryAddress != address(0), "Factory address not set");
        
        // Get asset address from environment or use default
        address assetAddress = vm.envOr("ASSET_ADDRESS", ASSET);
        require(assetAddress != address(0), "Asset address not set");
        
        IYearnV3Factory factory = IYearnV3Factory(factoryAddress);
        
        console.log("Factory address:", factoryAddress);
        console.log("Asset address:", assetAddress);
        
        vm.startBroadcast(deployerPrivateKey);
        
        // Deploy the vault
        console.log("Deploying vault...");
        address vault = factory.deploy_new_vault(
            assetAddress,
            VAULT_NAME,
            VAULT_SYMBOL,
            deployer, // role_manager
            PROFIT_MAX_UNLOCK_TIME
        );
        
        console.log("Vault deployed at:", vault);
        
        IYearnV3Vault vaultContract = IYearnV3Vault(vault);
        
        // Set roles for the deployer
        console.log("Setting roles...");
        vaultContract.set_role(deployer, INITIAL_ROLES);
        
        // Set deposit limit
        console.log("Setting deposit limit...");
        vaultContract.set_deposit_limit(DEPOSIT_LIMIT);
        
        console.log("Deposit limit set to:", vaultContract.deposit_limit());
        
        vm.stopBroadcast();
        
        console.log("\n=== Deployment Summary ===");
        console.log("Vault Address:", vault);
        console.log("Asset:", vaultContract.asset());
        console.log("Deposit Limit:", vaultContract.deposit_limit());
        console.log("Role Manager:", deployer);
    }
}
