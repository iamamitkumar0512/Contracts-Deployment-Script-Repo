// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

/**
 * @title IYearnV3Factory
 * @notice Interface for Yearn V3 Vault Factory
 * @dev Based on Yearn V3 Factory contract
 */
interface IYearnV3Factory {
    /**
     * @notice Deploy a new vault
     * @param asset The address of the underlying ERC-20 token
     * @param name The name of the vault token
     * @param symbol The symbol of the vault token
     * @param role_manager The address that will manage roles
     * @param profit_max_unlock_time The time in seconds for profit unlocking
     * @return vault The address of the newly deployed vault
     */
    function deploy_new_vault(
        address asset,
        string memory name,
        string memory symbol,
        address role_manager,
        uint256 profit_max_unlock_time
    ) external returns (address vault);

    /**
     * @notice Event emitted when a new vault is deployed
     */
    event NewVault(address indexed vault, address indexed asset);
}
