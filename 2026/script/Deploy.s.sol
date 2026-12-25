// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

import "../src/EpochStake.sol";
import "forge-std/Script.sol";

contract Deploy is Script {
    function run() external {
        address actor = msg.sender;
        vm.startBroadcast(actor);
        DemoAsset coin = new DemoAsset();
        Pass pass = new Pass(actor);
        EpochStake pool = new EpochStake(pass, coin, 1000, 2);
        coin.faucet(address(pool), 2000);
        pass.setApprovalForAll(address(pool), true);
        vm.stopBroadcast();
    }
}

contract LocalDemo is Script {
    function run() external {
        address actor = msg.sender;
        vm.startBroadcast(actor);
        DemoAsset coin = new DemoAsset();
        Pass pass = new Pass(actor);
        EpochStake pool = new EpochStake(pass, coin, 1000, 2);
        coin.faucet(address(pool), 2000);
        pass.setApprovalForAll(address(pool), true);
        pool.stake(1);
        vm.stopBroadcast();
    }
}
