// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

import "../src/EpochStake.sol";
import "forge-std/Test.sol";

contract Suite is Test {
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

    function testWorkflow() public {
        vm.startPrank(actor);
        pool.stake(1);
        vm.expectRevert();
        pool.exit(1, false);
        vm.warp(pool.end());
        pool.exit(1, false);
        assertEq(coin.balanceOf(actor), 2000);
        assertEq(pass.ownerOf(1), actor);
        vm.stopPrank();
    }

    function testFuzzExit(uint32 t) public {
        vm.startPrank(actor);
        vm.warp(block.timestamp + t % 1000);
        pool.stake(1);
        pool.exit(1, true);
        assertEq(pool.reserved(), 0);
    }

    function invariantAccounting() public view {
        assertTrue(pool.reserved() <= coin.balanceOf(address(pool)));
    }
}
