// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {Script, console} from "forge-std/Script.sol";
import {TestERC20} from "../src/TestERC20.sol";

/**
 * @title DeployERC20
 * @notice Script to deploy a test ERC-20 token
 * @dev This script deploys a simple ERC-20 token for use with Yearn V3 vaults
 * 
 * Usage:
 *   forge script script/DeployERC20.s.sol:DeployERC20 \
 *     --rpc-url $SEPOLIA_RPC_URL \
 *     --broadcast \
 *     --verify \
 *     -vvvv
 */
contract DeployERC20 is Script {
    // Token configuration - UPDATE THESE VALUES
    string constant TOKEN_NAME = "Test Token";
    string constant TOKEN_SYMBOL = "TEST";
    uint256 constant INITIAL_SUPPLY = 1000000; // 1 million tokens (will be multiplied by decimals)

    function run() external {
        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");
        address deployer = vm.addr(deployerPrivateKey);
        
        console.log("Deployer address:", deployer);
        console.log("Deployer balance:", deployer.balance);
        
        // Get token configuration from environment or use defaults
        string memory tokenName = vm.envOr("TOKEN_NAME", string(abi.encodePacked(TOKEN_NAME)));
        string memory tokenSymbol = vm.envOr("TOKEN_SYMBOL", string(abi.encodePacked(TOKEN_SYMBOL)));
        uint256 initialSupply = vm.envOr("INITIAL_SUPPLY", INITIAL_SUPPLY);
        
        console.log("Token Name:", tokenName);
        console.log("Token Symbol:", tokenSymbol);
        console.log("Initial Supply:", initialSupply);
        
        vm.startBroadcast(deployerPrivateKey);
        
        // Deploy the ERC-20 token
        console.log("Deploying ERC-20 token...");
        TestERC20 token = new TestERC20(
            tokenName,
            tokenSymbol,
            initialSupply
        );
        
        console.log("Token deployed at:", address(token));
        console.log("Total Supply:", token.totalSupply());
        console.log("Deployer Balance:", token.balanceOf(deployer));
        
        vm.stopBroadcast();
        
        console.log("\n=== Deployment Summary ===");
        console.log("Token Address:", address(token));
        console.log("Token Name:", token.name());
        console.log("Token Symbol:", token.symbol());
        console.log("Decimals:", token.decimals());
        console.log("Total Supply:", token.totalSupply());
        console.log("\nUse this token address as ASSET_ADDRESS in your vault deployment!");
    }
}
