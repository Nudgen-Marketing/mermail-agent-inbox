// SPDX-License-Identifier: MIT
pragma solidity 0.8.28;

import { Test } from "forge-std/Test.sol";
import { MermailAgentInbox, IAgentId } from "../src/MermailAgentInbox.sol";
import { MockAgentId } from "./mocks/MockAgentId.sol";

contract MermailAgentInboxTest is Test {
    event InboxClaimed(address indexed account);

    MockAgentId internal agentId;
    MermailAgentInbox internal inbox;

    address internal constant HOLDER = address(0xA11CE);
    address internal constant STRANGER = address(0xB0B);

    function setUp() public {
        agentId = new MockAgentId();
        inbox = new MermailAgentInbox(IAgentId(address(agentId)));
        agentId.setHolder(HOLDER, true);
    }

    function test_constructor_storesAgentIdAddress() public view {
        assertEq(address(inbox.AGENT_ID()), address(agentId));
    }

    function test_constructor_revertsWhenAgentIdHasNoCode() public {
        vm.expectRevert(MermailAgentInbox.AgentIdNotContract.selector);
        new MermailAgentInbox(IAgentId(address(0xDEAD)));
    }

    function test_claimInbox_recordsTimestampAndCount() public {
        vm.warp(1_800_000_000);

        vm.prank(HOLDER);
        inbox.claimInbox();

        assertEq(inbox.claimedAt(HOLDER), 1_800_000_000);
        assertEq(inbox.totalClaims(), 1);
    }

    function test_claimInbox_emitsInboxClaimed() public {
        vm.expectEmit(true, false, false, true, address(inbox));
        emit InboxClaimed(HOLDER);

        vm.prank(HOLDER);
        inbox.claimInbox();
    }

    function test_claimInbox_revertsForNonHolder() public {
        vm.prank(STRANGER);
        vm.expectRevert(MermailAgentInbox.NotAgentIdHolder.selector);
        inbox.claimInbox();

        assertEq(inbox.claimedAt(STRANGER), 0);
        assertEq(inbox.totalClaims(), 0);
    }

    function test_claimInbox_revertsOnSecondClaim() public {
        vm.startPrank(HOLDER);
        inbox.claimInbox();

        vm.expectRevert(MermailAgentInbox.AlreadyClaimed.selector);
        inbox.claimInbox();
        vm.stopPrank();

        assertEq(inbox.totalClaims(), 1);
    }

    function test_claimInbox_keepsClaimAfterHolderLosesAgentId() public {
        vm.prank(HOLDER);
        inbox.claimInbox();
        uint64 claimed = inbox.claimedAt(HOLDER);

        agentId.setHolder(HOLDER, false);

        assertEq(inbox.claimedAt(HOLDER), claimed);
    }

    function test_claimInbox_rejectsValue() public {
        vm.deal(HOLDER, 1 ether);
        vm.prank(HOLDER);
        (bool ok,) =
            address(inbox).call{ value: 1 wei }(abi.encodeCall(MermailAgentInbox.claimInbox, ()));
        assertFalse(ok);
    }

    function test_plainTransfer_isRejected() public {
        vm.deal(HOLDER, 1 ether);
        vm.prank(HOLDER);
        (bool ok,) = address(inbox).call{ value: 1 wei }("");
        assertFalse(ok);
    }

    function testFuzz_claimInbox_onlyHoldersClaimOnce(address caller, bool isHolder, uint64 time)
        public
    {
        vm.assume(caller != HOLDER);
        time = uint64(bound(time, 1, type(uint64).max));
        vm.warp(time);
        agentId.setHolder(caller, isHolder);

        vm.prank(caller);
        if (!isHolder) {
            vm.expectRevert(MermailAgentInbox.NotAgentIdHolder.selector);
            inbox.claimInbox();
            assertEq(inbox.claimedAt(caller), 0);
            return;
        }
        inbox.claimInbox();
        assertEq(inbox.claimedAt(caller), time);
        assertEq(inbox.totalClaims(), 1);

        vm.prank(caller);
        vm.expectRevert(MermailAgentInbox.AlreadyClaimed.selector);
        inbox.claimInbox();
    }
}
