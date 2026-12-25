// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

import "../src/EpochStake.sol";
import "forge-std/Test.sol";

contract Boundaries is Test {
    address actor = address(0xA11CE);
    DemoAsset coin;
    Pass pass;
    EpochStake pool;

    function setUp() public {
        vm.startPrank(actor);
        coin = new DemoAsset();
        pass = new Pass(actor);
        pool = new EpochStake(pass, coin, 1000, 2);
        coin.faucet(address(pool), 2000);
        pass.setApprovalForAll(address(pool), true);
        vm.stopPrank();
    }

    function testReservations() public {
        vm.startPrank(actor);
        vm.expectRevert();
        new EpochStake(pass, coin, 0, 1);
        pool.stake(1);
        vm.expectRevert();
        pool.stake(2);
        vm.expectRevert();
        pool.stake(1);
        vm.stopPrank();
        vm.expectRevert();
        pool.exit(1, true);
        vm.warp(pool.end());
        vm.prank(actor);
        vm.expectRevert();
        pool.stake(2);
    }
}
