// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {Script, console} from "forge-std/Script.sol";
import {TestERC20} from "../src/TestERC20.sol";
import {IYearnV3Factory} from "../src/interfaces/IYearnV3Factory.sol";
import {IYearnV3Vault} from "../src/interfaces/IYearnV3Vault.sol";

/**
 * @title DeployTokenAndVault
 * @notice Combined script to deploy an ERC-20 token and a Yearn V3 vault for that token
 * @dev This script deploys both the token and vault in one transaction
 * 
 * Usage:
 *   forge script script/DeployTokenAndVault.s.sol:DeployTokenAndVault \
 *     --rpc-url $SEPOLIA_RPC_URL \
 *     --broadcast \
 *     --verify \
 *     -vvvv
 */
contract DeployTokenAndVault is Script {
    // Token configuration
    string constant TOKEN_NAME = "Test Token";
    string constant TOKEN_SYMBOL = "TEST";
    uint256 constant INITIAL_SUPPLY = 1000000; // 1 million tokens
    
    // Yearn V3 Factory addresses
    // NOTE: Yearn V3 factories use create2 for deterministic addresses across all EVM chains (including testnets)
    // Latest factory version (recommended): 3.0.4
    // Check: https://docs.yearn.fi/developers/v3/v3_contract_addresses
    address constant FACTORY_V3_0_4 = 0x770D0d1Fb036483Ed4AbB6d53c1C88fb277D812F;
    address constant SEPOLIA_FACTORY = FACTORY_V3_0_4;
    
    // Vault configuration
    string constant VAULT_NAME = "Test Token Vault";
    string constant VAULT_SYMBOL = "tTEST";
    uint256 constant PROFIT_MAX_UNLOCK_TIME = 86400; // 1 day in seconds
    
    // Role configuration
    uint256 constant INITIAL_ROLES = 16383; // All roles for the deployer
    uint256 constant DEPOSIT_LIMIT = 1000000e18; // 1 million tokens with 18 decimals

    function run() external {
        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");
        address deployer = vm.addr(deployerPrivateKey);
        
        console.log("Deployer address:", deployer);
        console.log("Deployer balance:", deployer.balance);
        
        // Get configuration from environment or use defaults
        string memory tokenName = vm.envOr("TOKEN_NAME", string(abi.encodePacked(TOKEN_NAME)));
        string memory tokenSymbol = vm.envOr("TOKEN_SYMBOL", string(abi.encodePacked(TOKEN_SYMBOL)));
        uint256 initialSupply = vm.envOr("INITIAL_SUPPLY", INITIAL_SUPPLY);
        
        address factoryAddress = vm.envOr("FACTORY_ADDRESS", SEPOLIA_FACTORY);
        require(factoryAddress != address(0), "Factory address not set");
        
        string memory vaultName = vm.envOr("VAULT_NAME", string(abi.encodePacked(VAULT_NAME)));
        string memory vaultSymbol = vm.envOr("VAULT_SYMBOL", string(abi.encodePacked(VAULT_SYMBOL)));
        uint256 depositLimit = vm.envOr("DEPOSIT_LIMIT", DEPOSIT_LIMIT);
        
        vm.startBroadcast(deployerPrivateKey);
        
        // Step 1: Deploy the ERC-20 token
        console.log("\n=== Step 1: Deploying ERC-20 Token ===");
        console.log("Token Name:", tokenName);
        console.log("Token Symbol:", tokenSymbol);
        console.log("Initial Supply:", initialSupply);
        
        TestERC20 token = new TestERC20(
            tokenName,
            tokenSymbol,
            initialSupply
        );
        
        console.log("Token deployed at:", address(token));
        console.log("Total Supply:", token.totalSupply());
        console.log("Deployer Balance:", token.balanceOf(deployer));
        
        // Step 2: Deploy the Yearn V3 vault
        console.log("\n=== Step 2: Deploying Yearn V3 Vault ===");
        console.log("Factory address:", factoryAddress);
        console.log("Asset address (token):", address(token));
        console.log("Vault Name:", vaultName);
        console.log("Vault Symbol:", vaultSymbol);
        
        IYearnV3Factory factory = IYearnV3Factory(factoryAddress);
        
        address vault = factory.deploy_new_vault(
            address(token),
            vaultName,
            vaultSymbol,
            deployer, // role_manager
            PROFIT_MAX_UNLOCK_TIME
        );
        
        console.log("Vault deployed at:", vault);
        
        // Step 3: Configure the vault
        console.log("\n=== Step 3: Configuring Vault ===");
        IYearnV3Vault vaultContract = IYearnV3Vault(vault);
        
        // Set roles for the deployer
        console.log("Setting roles...");
        vaultContract.set_role(deployer, INITIAL_ROLES);
        
        // Set deposit limit
        console.log("Setting deposit limit...");
        vaultContract.set_deposit_limit(depositLimit);
        
        console.log("Deposit limit set to:", vaultContract.deposit_limit());
        
        vm.stopBroadcast();
        
        // Final summary
        console.log("\n=== Deployment Summary ===");
        console.log("Token Address:", address(token));
        console.log("Token Name:", token.name());
        console.log("Token Symbol:", token.symbol());
        console.log("Token Decimals:", token.decimals());
        console.log("Token Total Supply:", token.totalSupply());
        console.log("");
        console.log("Vault Address:", vault);
        console.log("Vault Asset:", vaultContract.asset());
        console.log("Deposit Limit:", vaultContract.deposit_limit());
        console.log("Role Manager:", deployer);
        console.log("Deployment complete!");
        console.log("\nNext steps:");
        console.log("1. Approve the vault to spend your tokens:");
        console.log("   token.approve(vaultAddress, amount)");
        console.log("2. Deposit tokens into the vault:");
        console.log("   vault.deposit(amount, deployer)");
    }
}
