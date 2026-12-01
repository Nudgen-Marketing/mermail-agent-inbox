// SPDX-License-Identifier: MIT
pragma solidity 0.8.28;

import { Script, console2 } from "forge-std/Script.sol";
import { MermailAgentInbox, IAgentId } from "../src/MermailAgentInbox.sol";

/// @notice Deploys MermailAgentInbox. Reads the registry address from `AGENT_ID_ADDRESS`.
/// @dev The signer comes from the forge CLI (`--account` keystore or `--ledger`), never from env.
contract Deploy is Script {
    function run() external returns (MermailAgentInbox inbox) {
        address agentId = vm.envAddress("AGENT_ID_ADDRESS");

        vm.startBroadcast();
        inbox = new MermailAgentInbox(IAgentId(agentId));
        vm.stopBroadcast();

        console2.log("MermailAgentInbox:", address(inbox));
        console2.log("Agent ID registry:", agentId);
        console2.log("Deploy block:", block.number);
    }
}
