// SPDX-License-Identifier: MIT
pragma solidity 0.8.28;

/// @notice Test double for the Agent ID registry. Only models holder balance.
contract MockAgentId {
    mapping(address account => uint256 balance) public balanceOf;

    /// @notice Mark `account` as an Agent ID holder (or not).
    function setHolder(address account, bool isHolder) external {
        balanceOf[account] = isHolder ? 1 : 0;
    }
}
