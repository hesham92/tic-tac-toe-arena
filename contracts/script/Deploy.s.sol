// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Script.sol";
import "../src/TicTacToeArena.sol";

contract DeployScript is Script {
    function run() external {
        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");

        vm.startBroadcast(deployerPrivateKey);

        // Deploy TicTacToeArena
        TicTacToeArena arena = new TicTacToeArena();
        console.log("TicTacToeArena deployed at:", address(arena));

        vm.stopBroadcast();

        console.log("\n=== Deployment Summary ===");
        console.log("Contract:", address(arena));
        console.log("Network: Monad Testnet (Chain ID: 10143)");
        console.log("Game: Tic-Tac-Toe Arena - Best of 3 Tournament");
    }
}
