// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Script, console} from "forge-std/Script.sol";
import {PaymentSkill} from "../src/PaymentSkill.sol";

contract DeployPaymentSkill is Script {
    function run() external {
        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");

        vm.startBroadcast(deployerPrivateKey);

        PaymentSkill skill = new PaymentSkill();

        vm.stopBroadcast();

        console.log("PaymentSkill deployed at:", address(skill));
        console.log("Network Chain ID:", block.chainid);
    }
}
