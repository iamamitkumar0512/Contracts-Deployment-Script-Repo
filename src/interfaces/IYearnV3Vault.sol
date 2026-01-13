// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

/**
 * @title IYearnV3Vault
 * @notice Interface for Yearn V3 Vault (ERC-4626 compliant)
 * @dev Based on Yearn V3 Vault contract
 */
interface IYearnV3Vault {
    /**
     * @notice Set roles for an account
     * @param account The address to assign roles to
     * @param role The role bitmap (bitwise OR of role values)
     */
    function set_role(address account, uint256 role) external;

    /**
     * @notice Add a role to an account's existing roles
     * @param account The address to add role to
     * @param role_to_add The role to add
     */
    function add_role(address account, uint256 role_to_add) external;

    /**
     * @notice Remove a role from an account
     * @param account The address to remove role from
     * @param role_to_remove The role to remove
     */
    function remove_role(address account, uint256 role_to_remove) external;

    /**
     * @notice Set the deposit limit for the vault
     * @param new_limit The new deposit limit
     */
    function set_deposit_limit(uint256 new_limit) external;

    /**
     * @notice Get the current deposit limit
     * @return The current deposit limit
     */
    function deposit_limit() external view returns (uint256);

    /**
     * @notice Get the underlying asset address
     * @return The address of the underlying asset
     */
    function asset() external view returns (address);
}
