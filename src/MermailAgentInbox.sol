// SPDX-License-Identifier: MIT
pragma solidity 0.8.28;

/// @title Minimal view of the Agent ID registry on BNB Chain.
interface IAgentId {
    /// @notice Number of Agent IDs held by `owner` (0 or 1; Agent IDs are non-transferable).
    function balanceOf(address owner) external view returns (uint256);
}

/// @title Mermail Agent Inbox
/// @notice Lets an Agent ID holder record, on-chain, that they want a Mermail inbox bound to
///         their wallet. Mermail reads `claimedAt` to provision the inbox off-chain.
/// @dev No owner, no upgrade path, no funds: the contract cannot be paused, changed or drained.
///      It stores one timestamp per claiming address and nothing about the holder's name.
contract MermailAgentInbox {
    /// @notice The Agent ID registry this contract checks holders against.
    IAgentId public immutable AGENT_ID;

    /// @notice Unix time at which `account` claimed an inbox, or 0 if it never did.
    mapping(address account => uint64 timestamp) public claimedAt;

    /// @notice Total number of addresses that have claimed an inbox.
    uint256 public totalClaims;

    /// @notice Emitted once per address when it claims an inbox.
    /// @param account The Agent ID holder that claimed.
    event InboxClaimed(address indexed account);

    /// @notice The constructor argument is not a deployed contract.
    error AgentIdNotContract();
    /// @notice The caller does not hold an Agent ID.
    error NotAgentIdHolder();
    /// @notice The caller has already claimed an inbox.
    error AlreadyClaimed();

    /// @param agentId Address of the Agent ID registry.
    constructor(IAgentId agentId) {
        if (address(agentId).code.length == 0) revert AgentIdNotContract();
        AGENT_ID = agentId;
    }

    /// @notice Claim a Mermail inbox for the calling wallet.
    /// @dev Reverts unless the caller holds an Agent ID and has not claimed before.
    ///      The only external call is a `view` on an immutable address, made before any write.
    function claimInbox() external {
        if (AGENT_ID.balanceOf(msg.sender) == 0) revert NotAgentIdHolder();
        if (claimedAt[msg.sender] != 0) revert AlreadyClaimed();

        claimedAt[msg.sender] = uint64(block.timestamp);
        unchecked {
            ++totalClaims;
        }

        emit InboxClaimed(msg.sender);
    }
}
