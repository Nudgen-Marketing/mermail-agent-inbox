// SPDX-License-Identifier: MIT
pragma solidity 0.8.28;

import { Test } from "forge-std/Test.sol";
import { MermailAgentInbox, IAgentId } from "../src/MermailAgentInbox.sol";

/// @notice Runs against the live Agent ID registry on BNB Chain.
/// @dev Skipped unless `BSC_RPC_URL` is set. Set `AGENT_ID_HOLDER` to also test a real claim.
contract MermailAgentInboxForkTest is Test {
    address internal constant AGENT_ID = 0x60B9262456dE011F7d15a54CdD8c48bAaa8B022F;

    MermailAgentInbox internal inbox;
    bool internal forked;

    function setUp() public {
        string memory rpc = vm.envOr("BSC_RPC_URL", string(""));
        if (bytes(rpc).length == 0) return;
        vm.createSelectFork(rpc);
        forked = true;
        inbox = new MermailAgentInbox(IAgentId(AGENT_ID));
    }

    function testFork_deploysAgainstLiveAgentId() public {
        if (!forked) {
            vm.skip(true);
            return;
        }
        assertEq(block.chainid, 56);
        assertEq(address(inbox.AGENT_ID()), AGENT_ID);
    }

    function testFork_nonHolderCannotClaim() public {
        if (!forked) {
            vm.skip(true);
            return;
        }
        address stranger = makeAddr("mermail-fork-stranger");
        vm.prank(stranger);
        vm.expectRevert(MermailAgentInbox.NotAgentIdHolder.selector);
        inbox.claimInbox();
    }

    function testFork_realHolderCanClaim() public {
        address holder = vm.envOr("AGENT_ID_HOLDER", address(0));
        if (!forked || holder == address(0)) {
            vm.skip(true);
            return;
        }
        assertGt(IAgentId(AGENT_ID).balanceOf(holder), 0);
        vm.prank(holder);
        inbox.claimInbox();
        assertEq(inbox.claimedAt(holder), uint64(block.timestamp));
    }
}
