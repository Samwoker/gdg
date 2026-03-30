// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import "forge-std/Script.sol";
import "../src/SavingsBank.sol";

contract DeploySavingsBank is Script {
    function run() external {
        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");

        vm.startBroadcast(deployerPrivateKey);

        SavingsBank bank = new SavingsBank();

        console.log("SavingsBank deployed to:", address(bank));

        vm.stopBroadcast();
    }
}
